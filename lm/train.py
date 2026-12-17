"""
Pre-train (or fine-tune) Big John LM.

Examples
--------
    # ~87M-parameter model on TinyStories (single RTX 3090/4090: roughly 1-2 hours per 1B tokens)
    python train.py

    # Educational web text instead
    python train.py --dataset fineweb-edu --max_steps 20000

    # Colab T4 (16 GB, no bf16): smaller micro-batch, more accumulation, fp16 + GradScaler
    python train.py --batch_size 8 --grad_accum 16

    # Fine-tune a pre-trained checkpoint on Big John's revision corpus
    python train.py --dataset text:data/bigjohn_corpus.txt --init_from out/ckpt_best.pt \
                    --lr 1e-4 --warmup_steps 100 --max_steps 2000 --out_dir out_bigjohn

    # Teach it to chat as Big John (instruction tuning), mixed with general chat data
    python train.py --dataset "chat:data/bigjohn_chat.jsonl+smoltalk" --init_from out/ckpt_best.pt \
                    --lr 1e-4 --warmup_steps 100 --max_steps 3000 --out_dir out_chat

    # Quick CPU smoke test
    python train.py --preset tiny --max_steps 50 --device cpu

Every option is a field of TrainConfig below and can be overridden with --name value.
"""

from __future__ import annotations

import argparse
import contextlib
import dataclasses
import json
import math
import os
import time
from dataclasses import dataclass

import torch

from data import Tokenizer, make_loader
from model import LanguageModel, ModelConfig


@dataclass
class TrainConfig:
    # data
    dataset: str = "tinystories"          # tinystories | fineweb-edu | any HF name | text:path.txt
    encoding: str = "gpt2"                # tiktoken encoding: gpt2 (50k) or cl100k_base (100k)
    seq_len: int = 1024
    batch_size: int = 16                  # micro-batch (sequences per forward pass)
    grad_accum: int = 8                   # 16 x 8 x 1024 = 131k tokens per optimiser step
    num_workers: int = 2
    # model
    preset: str = "base"                  # base (~87M) | small (~50M) | tiny (smoke tests)
    # optimisation
    lr: float = 6e-4
    min_lr: float = 6e-5                  # cosine decays to 10% of peak
    warmup_steps: int = 1000
    max_steps: int = 10000                # 10k x 131k = ~1.3B tokens
    weight_decay: float = 0.1
    beta1: float = 0.9
    beta2: float = 0.95
    grad_clip: float = 1.0
    # evaluation / checkpoints
    eval_interval: int = 500
    eval_iters: int = 50
    log_interval: int = 10
    sample_interval: int = 1000           # print a generated sample (0 = off)
    out_dir: str = "out"
    resume: bool = False                  # resume from out_dir/ckpt_last.pt
    init_from: str = ""                   # load weights (not optimiser) from a checkpoint to fine-tune
    # system
    device: str = "auto"                  # auto | cuda | cpu | mps
    dtype: str = "auto"                   # auto | bfloat16 | float16 | float32
    compile: bool = False                 # torch.compile (faster on recent GPUs; slow first step)
    seed: int = 1337


PRESETS = {
    # ~87M params (32M tied embedding + 55M blocks) with the 50k GPT-2 vocab
    "base": dict(dim=640, n_layers=12, n_heads=10, n_kv_heads=5),
    # ~50M params: fits a T4 easily
    "small": dict(dim=512, n_layers=10, n_heads=8, n_kv_heads=4),
    # ~7M params: CPU smoke tests only
    "tiny": dict(dim=128, n_layers=4, n_heads=4, n_kv_heads=2),
}


def parse_args() -> TrainConfig:
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    for f in dataclasses.fields(TrainConfig):
        if f.type in ("bool", bool):
            p.add_argument(f"--{f.name}", type=lambda s: s.lower() in ("1", "true", "yes", "y"), default=f.default)
        else:
            caster = {"int": int, "float": float, "str": str}.get(f.type if isinstance(f.type, str) else f.type.__name__, str)
            p.add_argument(f"--{f.name}", type=caster, default=f.default)
    return TrainConfig(**vars(p.parse_args()))


def get_lr(step: int, cfg: TrainConfig) -> float:
    """Linear warmup, then cosine decay from lr to min_lr, then flat at min_lr."""
    if step < cfg.warmup_steps:
        return cfg.lr * (step + 1) / cfg.warmup_steps
    if step >= cfg.max_steps:
        return cfg.min_lr
    progress = (step - cfg.warmup_steps) / max(1, cfg.max_steps - cfg.warmup_steps)
    return cfg.min_lr + 0.5 * (1.0 + math.cos(math.pi * progress)) * (cfg.lr - cfg.min_lr)


def pick_device_and_dtype(cfg: TrainConfig) -> tuple[str, torch.dtype]:
    device = cfg.device
    if device == "auto":
        device = "cuda" if torch.cuda.is_available() else ("mps" if torch.backends.mps.is_available() else "cpu")
    if cfg.dtype != "auto":
        return device, getattr(torch, cfg.dtype)
    if device == "cuda":
        # Ampere+ (3090/4090/A100) supports bf16: no loss scaling needed. Older (T4/V100): fp16.
        return device, torch.bfloat16 if torch.cuda.get_device_capability()[0] >= 8 else torch.float16
    return device, torch.float32


@torch.no_grad()
def evaluate(model: torch.nn.Module, loader, iters: int, device: str, autocast_ctx) -> float:
    model.eval()
    losses = []
    for i, (x, y) in enumerate(loader):
        if i >= iters:
            break
        x, y = x.to(device, non_blocking=True), y.to(device, non_blocking=True)
        with autocast_ctx:
            _, loss = model(x, y)
        losses.append(loss.item())
    model.train()
    return sum(losses) / max(1, len(losses))


def save_checkpoint(path: str, model, optimizer, scaler, step: int, best_val: float,
                    model_cfg: ModelConfig, train_cfg: TrainConfig) -> None:
    raw = getattr(model, "_orig_mod", model)  # unwrap torch.compile
    tmp = path + ".tmp"
    torch.save({
        "model": raw.state_dict(),
        "optimizer": optimizer.state_dict(),
        "scaler": scaler.state_dict() if scaler is not None else None,
        "step": step,
        "best_val": best_val,
        "model_config": model_cfg.to_dict(),
        "train_config": dataclasses.asdict(train_cfg),
    }, tmp)
    os.replace(tmp, path)  # atomic: a crash mid-save never corrupts the previous checkpoint


def main() -> None:
    cfg = parse_args()
    torch.manual_seed(cfg.seed)
    os.makedirs(cfg.out_dir, exist_ok=True)

    device, dtype = pick_device_and_dtype(cfg)
    device_type = "cuda" if device.startswith("cuda") else device
    if device_type == "cuda":
        torch.backends.cuda.matmul.allow_tf32 = True
        torch.backends.cudnn.allow_tf32 = True
    autocast_ctx = (torch.amp.autocast(device_type=device_type, dtype=dtype)
                    if dtype in (torch.bfloat16, torch.float16) and device_type in ("cuda", "cpu")
                    else contextlib.nullcontext())
    # fp16 needs loss scaling to avoid gradient underflow; bf16 has fp32's exponent range and doesn't.
    scaler = torch.amp.GradScaler("cuda") if (dtype == torch.float16 and device_type == "cuda") else None

    # ---------------- tokenizer + data
    tok = Tokenizer(cfg.encoding)
    train_loader = make_loader(cfg.dataset, "train", tok, cfg.seq_len, cfg.batch_size, cfg.num_workers, cfg.seed)
    val_loader_fn = lambda: make_loader(cfg.dataset, "val", tok, cfg.seq_len, cfg.batch_size, 0, cfg.seed)

    # ---------------- model
    start_step, best_val = 0, float("inf")
    ckpt = None
    if cfg.resume:
        ckpt = torch.load(os.path.join(cfg.out_dir, "ckpt_last.pt"), map_location="cpu")
        model_cfg = ModelConfig(**ckpt["model_config"])
    elif cfg.init_from:
        ckpt = torch.load(cfg.init_from, map_location="cpu")
        model_cfg = ModelConfig(**ckpt["model_config"])
    else:
        vocab = 64 * math.ceil(tok.n_vocab / 64)  # pad vocab for efficient matmuls
        model_cfg = ModelConfig(vocab_size=vocab, max_seq_len=cfg.seq_len, **PRESETS[cfg.preset])
    assert model_cfg.vocab_size >= tok.n_vocab, "checkpoint vocab is smaller than the tokenizer's"
    assert cfg.seq_len <= model_cfg.max_seq_len, "seq_len is longer than the model's RoPE cache"

    model = LanguageModel(model_cfg)
    if ckpt is not None:
        model.load_state_dict(ckpt["model"])
    model.to(device)
    print(f"model: {model.num_params()/1e6:.1f}M params | device {device} | dtype {dtype} | "
          f"tokens/step {cfg.batch_size * cfg.grad_accum * cfg.seq_len:,}")

    optimizer = model.configure_optimizer(cfg.weight_decay, cfg.lr, (cfg.beta1, cfg.beta2), device_type)
    if cfg.resume and ckpt is not None:
        optimizer.load_state_dict(ckpt["optimizer"])
        if scaler is not None and ckpt.get("scaler"):
            scaler.load_state_dict(ckpt["scaler"])
        start_step, best_val = ckpt["step"], ckpt["best_val"]
        print(f"resumed from step {start_step} (best val {best_val:.4f})")
    del ckpt

    train_model = torch.compile(model) if cfg.compile else model

    with open(os.path.join(cfg.out_dir, "config.json"), "w") as f:
        json.dump({"model": model_cfg.to_dict(), "train": dataclasses.asdict(cfg)}, f, indent=2)
    log_path = os.path.join(cfg.out_dir, "log.csv")
    if not os.path.exists(log_path):
        with open(log_path, "w") as f:
            f.write("step,train_loss,val_loss,lr,tokens_per_sec\n")

    # ---------------- training loop
    train_iter = iter(train_loader)
    model.train()
    t0 = time.time()
    for step in range(start_step, cfg.max_steps + 1):
        lr = get_lr(step, cfg)
        for g in optimizer.param_groups:
            g["lr"] = lr

        # periodic validation + checkpointing
        if step % cfg.eval_interval == 0 or step == cfg.max_steps:
            val_loss = evaluate(train_model, val_loader_fn(), cfg.eval_iters, device, autocast_ctx)
            print(f"step {step:6d} | val loss {val_loss:.4f} | val ppl {math.exp(min(val_loss, 20)):.1f}")
            with open(log_path, "a") as f:
                f.write(f"{step},,{val_loss:.4f},{lr:.2e},\n")
            if step > start_step:
                save_checkpoint(os.path.join(cfg.out_dir, "ckpt_last.pt"), model, optimizer, scaler,
                                step, min(best_val, val_loss), model_cfg, cfg)
                if val_loss < best_val:
                    best_val = val_loss
                    save_checkpoint(os.path.join(cfg.out_dir, "ckpt_best.pt"), model, optimizer, scaler,
                                    step, best_val, model_cfg, cfg)
                    print(f"           new best -> {cfg.out_dir}/ckpt_best.pt")
            if step == cfg.max_steps:
                break

        if cfg.sample_interval and step > 0 and step % cfg.sample_interval == 0:
            chatty = "chat:" in cfg.dataset or "smoltalk" in cfg.dataset
            from data import USER_TAG, BOT_TAG
            ptxt = (USER_TAG + "what is the multi-store model?\n" + BOT_TAG) if chatty else "Once upon a time"
            prompt = torch.tensor([tok.encode(ptxt)], device=device)
            with autocast_ctx:
                out = model.generate(prompt, 60, temperature=0.8, top_k=50, top_p=0.95)
            print("sample:", tok.decode(out[0].tolist()).replace("\n", " ")[:300])
            model.train()

        # gradient accumulation over grad_accum micro-batches
        loss_accum = 0.0
        for micro in range(cfg.grad_accum):
            x, y = next(train_iter)
            x, y = x.to(device, non_blocking=True), y.to(device, non_blocking=True)
            with autocast_ctx:
                _, loss = train_model(x, y)
                loss = loss / cfg.grad_accum
            loss_accum += loss.item()
            if scaler is not None:
                scaler.scale(loss).backward()
            else:
                loss.backward()

        if scaler is not None:
            scaler.unscale_(optimizer)  # clip the true (unscaled) gradients
        grad_norm = torch.nn.utils.clip_grad_norm_(model.parameters(), cfg.grad_clip)
        if scaler is not None:
            scaler.step(optimizer)
            scaler.update()
        else:
            optimizer.step()
        optimizer.zero_grad(set_to_none=True)

        if step % cfg.log_interval == 0:
            if device_type == "cuda":
                torch.cuda.synchronize()
            dt = time.time() - t0
            t0 = time.time()
            steps_done = cfg.log_interval if step > start_step else 1
            tps = steps_done * cfg.batch_size * cfg.grad_accum * cfg.seq_len / max(dt, 1e-9)
            print(f"step {step:6d} | loss {loss_accum:.4f} | lr {lr:.2e} | grad norm {grad_norm:.2f} | "
                  f"{tps:,.0f} tok/s")
            with open(log_path, "a") as f:
                f.write(f"{step},{loss_accum:.4f},,{lr:.2e},{tps:.0f}\n")

    print(f"done. best val loss {best_val:.4f}. checkpoints in {cfg.out_dir}/")


if __name__ == "__main__":
    main()

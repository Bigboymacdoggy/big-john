"""
Generate text from a trained Big John LM checkpoint.

    python sample.py --ckpt out/ckpt_best.pt --prompt "Once upon a time" \
                     --max_new_tokens 200 --temperature 0.8 --top_k 50 --top_p 0.95 --num_samples 3
"""

from __future__ import annotations

import argparse

import torch

from data import Tokenizer
from model import LanguageModel, ModelConfig


def load_model(path: str, device: str) -> tuple[LanguageModel, str]:
    ckpt = torch.load(path, map_location="cpu")
    model = LanguageModel(ModelConfig(**ckpt["model_config"]))
    model.load_state_dict(ckpt["model"])
    model.to(device).eval()
    encoding = ckpt.get("train_config", {}).get("encoding", "gpt2")
    return model, encoding


def main() -> None:
    p = argparse.ArgumentParser()
    p.add_argument("--ckpt", default="out/ckpt_best.pt")
    p.add_argument("--prompt", default="Once upon a time")
    p.add_argument("--max_new_tokens", type=int, default=200)
    p.add_argument("--temperature", type=float, default=0.8, help="0 = greedy")
    p.add_argument("--top_k", type=int, default=50, help="0 = off")
    p.add_argument("--top_p", type=float, default=0.95, help="1.0 = off")
    p.add_argument("--num_samples", type=int, default=1)
    p.add_argument("--seed", type=int, default=None)
    p.add_argument("--device", default="cuda" if torch.cuda.is_available() else "cpu")
    args = p.parse_args()

    if args.seed is not None:
        torch.manual_seed(args.seed)
    model, encoding = load_model(args.ckpt, args.device)
    tok = Tokenizer(encoding)
    ids = tok.encode(args.prompt) or [tok.eot_token]
    x = torch.tensor([ids] * args.num_samples, device=args.device)

    dtype = torch.bfloat16 if args.device == "cuda" and torch.cuda.is_bf16_supported() else None
    ctx = torch.amp.autocast("cuda", dtype=dtype) if dtype else torch.autocast("cpu", enabled=False)
    with ctx:
        out = model.generate(x, args.max_new_tokens, temperature=args.temperature,
                             top_k=args.top_k or None, top_p=args.top_p if args.top_p < 1 else None,
                             eos_token_id=tok.eot_token)
    for i, seq in enumerate(out.tolist()):
        gen = seq[len(ids):]
        if tok.eot_token in gen:
            gen = gen[:gen.index(tok.eot_token)]
        print(f"--- sample {i + 1} ---\n{args.prompt}{tok.decode(gen)}\n")


if __name__ == "__main__":
    main()

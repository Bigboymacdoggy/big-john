"""
Export a trained checkpoint so Big John can run it inside the website (no install, any device).

    python export_web.py --ckpt out_chat/ckpt_best.pt            # writes ../lm-web/

Produces in ../lm-web/:
    model.onnx            the network as ONNX, weights quantised to 8-bit (about 4x smaller)
    manifest.json         model settings, chat tags and file list for the browser loader
    r50k_base.tiktoken    GPT-2 tokenizer ranks (the browser tokenizer reads this)

The browser runs it with ONNX Runtime Web (WebAssembly, so it works on phones too).
"""

from __future__ import annotations

import argparse
import json
import os
import shutil

import torch

from data import BOT_TAG, USER_TAG
from model import LanguageModel, ModelConfig


class LastTokenLogits(torch.nn.Module):
    """Wraps the model so ONNX gets one input (token ids) and one output (next-token logits)."""

    def __init__(self, model: LanguageModel) -> None:
        super().__init__()
        self.model = model

    def forward(self, idx: torch.Tensor) -> torch.Tensor:
        logits, _ = self.model(idx)
        return logits[:, -1, :]


def main() -> None:
    p = argparse.ArgumentParser()
    p.add_argument("--ckpt", default="out_chat/ckpt_best.pt")
    p.add_argument("--out", default=os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "lm-web"))
    p.add_argument("--no_quantize", action="store_true", help="keep float32 weights (4x bigger)")
    p.add_argument("--context", type=int, default=0, help="max tokens the browser feeds back (0 = model max)")
    args = p.parse_args()

    ckpt = torch.load(args.ckpt, map_location="cpu")
    cfg = ModelConfig(**ckpt["model_config"])
    model = LanguageModel(cfg)
    model.load_state_dict(ckpt["model"])
    model.eval()
    os.makedirs(args.out, exist_ok=True)

    tmp = os.path.join(args.out, "model.fp32.onnx")
    dummy = torch.randint(0, cfg.vocab_size, (1, 16))
    torch.onnx.export(LastTokenLogits(model), (dummy,), tmp, input_names=["input_ids"], output_names=["logits"],
                      dynamic_axes={"input_ids": {0: "batch", 1: "seq"}, "logits": {0: "batch"}},
                      opset_version=17, dynamo=False)

    final = os.path.join(args.out, "model.onnx")
    if args.no_quantize:
        os.replace(tmp, final)
    else:
        from onnxruntime.quantization import QuantType, quantize_dynamic
        quantize_dynamic(tmp, final, weight_type=QuantType.QInt8)
        os.remove(tmp)

    # sanity check: ONNX output matches PyTorch
    import numpy as np
    import onnxruntime as ort
    sess = ort.InferenceSession(final, providers=["CPUExecutionProvider"])
    ids = torch.randint(0, 50000, (1, 24))
    ref = LastTokenLogits(model)(ids).detach().numpy()
    got = sess.run(None, {"input_ids": ids.numpy().astype(np.int64)})[0]
    agree = int(ref.argmax(-1)[0] == got.argmax(-1)[0])
    corr = float(np.corrcoef(ref.ravel(), got.ravel())[0, 1])
    print(f"ONNX check: logits correlation {corr:.4f}, same top token: {bool(agree)}")

    tok_src = os.path.join(os.path.dirname(os.path.abspath(__file__)), "tokenizer", "r50k_base.tiktoken")
    shutil.copy(tok_src, os.path.join(args.out, "r50k_base.tiktoken"))
    manifest = {
        "name": "Big John LM",
        "params": model.num_params(),
        "vocab_size": cfg.vocab_size,
        "n_vocab": 50257,
        "eot": 50256,
        "max_seq_len": args.context or cfg.max_seq_len,
        "user_tag": USER_TAG,
        "bot_tag": BOT_TAG,
        "model": "model.onnx",
        "tokenizer": "r50k_base.tiktoken",
        "trained_steps": ckpt.get("step"),
        "val_loss": ckpt.get("best_val"),
    }
    with open(os.path.join(args.out, "manifest.json"), "w") as f:
        json.dump(manifest, f, indent=2)
    size = os.path.getsize(final) / 1e6
    print(f"wrote {args.out}/model.onnx ({size:.1f} MB), manifest.json and the tokenizer")


if __name__ == "__main__":
    main()

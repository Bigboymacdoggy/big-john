"""
Correctness tests for Big John LM (run on CPU in a few seconds):  python test_lm.py

They don't need a GPU, internet access or tiktoken's downloaded vocab files.
"""

import math
import os
import sys
import tempfile

import torch

from model import LanguageModel, ModelConfig, RotaryEmbedding, sample_next_token

torch.manual_seed(0)
TINY = ModelConfig(vocab_size=320, max_seq_len=64, dim=64, n_layers=2, n_heads=4, n_kv_heads=2)


def test_shapes_and_initial_loss():
    m = LanguageModel(TINY)
    x = torch.randint(0, TINY.vocab_size, (3, 32))
    y = torch.randint(0, TINY.vocab_size, (3, 32))
    logits, loss = m(x, y)
    assert logits.shape == (3, 32, TINY.vocab_size)
    # an untrained model should be close to uniform: loss ~ ln(vocab)
    assert abs(loss.item() - math.log(TINY.vocab_size)) < 0.5, loss.item()


def test_rope_is_relative():
    """q·k after RoPE must depend only on the distance between positions."""
    rope = RotaryEmbedding(16, 128)
    q = torch.randn(1, 1, 1, 16).expand(1, 1, 128, 16)
    k = torch.randn(1, 1, 1, 16).expand(1, 1, 128, 16)
    qr, kr = rope(q.contiguous(), k.contiguous())
    d1 = (qr[0, 0, 10] * kr[0, 0, 7]).sum()
    d2 = (qr[0, 0, 50] * kr[0, 0, 47]).sum()
    assert torch.allclose(d1, d2, atol=1e-4), (d1, d2)


def test_causality():
    """Changing a future token must not change earlier logits."""
    m = LanguageModel(TINY).eval()
    x = torch.randint(0, TINY.vocab_size, (1, 20))
    y = x.clone()
    y[0, 15] = (y[0, 15] + 1) % TINY.vocab_size
    a, _ = m(x, x)
    b, _ = m(y, y)
    assert torch.allclose(a[0, :15], b[0, :15], atol=1e-5)
    assert not torch.allclose(a[0, 15:], b[0, 15:], atol=1e-5)


def test_kv_cache_matches_full_forward():
    m = LanguageModel(TINY).eval()
    prompt = torch.randint(0, TINY.vocab_size, (2, 10))
    with_cache = m.generate(prompt, 20, temperature=0, use_cache=True)
    without = m.generate(prompt, 20, temperature=0, use_cache=False)
    assert torch.equal(with_cache, without)


def test_top_k_and_top_p():
    logits = torch.tensor([[5.0, 4.0, 1.0, 0.0, -1.0]])
    for _ in range(200):
        assert sample_next_token(logits, 1.0, top_k=2).item() in (0, 1)
    # probs ~ [0.72, 0.26, 0.013, ...]: top_p=0.5 keeps only the first token
    for _ in range(200):
        assert sample_next_token(logits, 1.0, top_p=0.5).item() == 0
    assert sample_next_token(logits, 0.0).item() == 0  # greedy


def test_weight_tying_and_param_count():
    m = LanguageModel(ModelConfig())
    assert m.lm_head.weight is m.tok_emb.weight
    assert 50e6 < m.num_params() < 100e6, m.num_params()


class ByteTokenizer:
    """Offline stand-in for tiktoken used only by the training smoke test."""
    name, eot_token, n_vocab = "bytes", 256, 257
    def encode(self, t): return list(t.encode("utf-8"))
    def decode(self, ids): return bytes(i for i in ids if i < 256).decode("utf-8", "replace")


def test_training_reduces_loss():
    """End-to-end: packed local-text stream + AMP-free CPU training loop should learn quickly."""
    import data
    corpus = os.path.join(os.path.dirname(__file__), "data", "bigjohn_corpus.txt")
    if not os.path.exists(corpus):
        tmp = tempfile.NamedTemporaryFile("w", suffix=".txt", delete=False)
        tmp.write("\n\n".join(f"the cat sat on the mat number {i}." for i in range(500)))
        tmp.close()
        corpus = tmp.name
    loader = data.make_loader("text:" + corpus, "train", ByteTokenizer(), 64, 16, num_workers=0)
    cfg = ModelConfig(vocab_size=320, max_seq_len=64, dim=64, n_layers=2, n_heads=4, n_kv_heads=2)
    m = LanguageModel(cfg)
    opt = m.configure_optimizer(0.1, 3e-3, (0.9, 0.95), "cpu")
    it = iter(loader)
    losses = []
    for step in range(60):
        x, y = next(it)
        assert x.shape == (16, 64) and torch.equal(x[:, 1:], y[:, :-1])  # packing is shifted by one
        _, loss = m(x, y)
        loss.backward()
        torch.nn.utils.clip_grad_norm_(m.parameters(), 1.0)
        opt.step()
        opt.zero_grad(set_to_none=True)
        losses.append(loss.item())
    first, last = sum(losses[:5]) / 5, sum(losses[-5:]) / 5
    print(f"    loss {first:.2f} -> {last:.2f}")
    assert last < first - 1.5, (first, last)


if __name__ == "__main__":
    tests = [v for k, v in dict(globals()).items() if k.startswith("test_")]
    for t in tests:
        print(f"{t.__name__} ...")
        t()
        print("    ok")
    print(f"all {len(tests)} tests passed")

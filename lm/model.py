"""
Big John LM: a modern decoder-only Transformer (Llama-3 style), written from scratch in PyTorch.

Architecture
------------
    tokens -> embedding -> N x TransformerBlock -> RMSNorm -> lm_head (tied to embedding)

    TransformerBlock (pre-norm):
        x = x + Attention(RMSNorm(x))      # GQA + RoPE + FlashAttention (SDPA)
        x = x + FeedForward(RMSNorm(x))    # SwiGLU

Compared with GPT-2 this uses:
    * RMSNorm instead of LayerNorm (no mean-centering, no bias; cheaper and just as stable)
    * Rotary positional embeddings (RoPE) instead of a learned position table
    * SwiGLU feed-forward instead of GELU MLP
    * Grouped-Query Attention: several query heads share each key/value head (smaller KV cache)
    * torch.nn.functional.scaled_dot_product_attention, which dispatches to FlashAttention /
      memory-efficient kernels on supported GPUs
    * no bias terms anywhere, tied input/output embeddings
"""

from __future__ import annotations

import inspect
import math
from dataclasses import asdict, dataclass, field
from typing import Optional

import torch
import torch.nn as nn
import torch.nn.functional as F


# ----------------------------------------------------------------------------------------------
# Configuration
# ----------------------------------------------------------------------------------------------
@dataclass
class ModelConfig:
    """Hyperparameters of the network.

    The defaults give ~87M parameters with the GPT-2 tokenizer (50,257 tokens padded to 50,304):
    about 32M in the (tied) embedding and about 55M in the 12 transformer blocks. That trains
    comfortably on a single 24 GB consumer GPU (RTX 3090/4090) or a Colab A100, and fits a T4
    with a smaller micro-batch.
    """

    vocab_size: int = 50304          # GPT-2's 50,257 rounded up to a multiple of 64 (faster matmuls)
    max_seq_len: int = 1024          # context length used for training and the RoPE cache
    dim: int = 640                   # model (residual stream) width
    n_layers: int = 12
    n_heads: int = 10                # query heads -> head_dim = dim / n_heads = 64
    n_kv_heads: int = 5              # key/value heads for GQA (must divide n_heads); = n_heads -> MHA
    ffn_dim_multiplier: float = 1.0  # scales the SwiGLU hidden size
    multiple_of: int = 64            # SwiGLU hidden size is rounded up to a multiple of this
    norm_eps: float = 1e-5
    rope_theta: float = 10000.0      # Llama-3 uses 500000 for very long contexts; 1e4 is ideal at 1k
    dropout: float = 0.0             # pre-training at this scale works best with no dropout
    tie_embeddings: bool = True

    def __post_init__(self) -> None:
        assert self.dim % self.n_heads == 0, "dim must be divisible by n_heads"
        assert self.n_heads % self.n_kv_heads == 0, "n_heads must be divisible by n_kv_heads"
        assert (self.dim // self.n_heads) % 2 == 0, "head_dim must be even for RoPE"

    @property
    def head_dim(self) -> int:
        return self.dim // self.n_heads

    @property
    def ffn_hidden_dim(self) -> int:
        # SwiGLU uses 3 matrices instead of 2, so Llama shrinks the hidden size to 2/3 of 4*dim
        # to keep the parameter count equal to a classic 4x MLP.
        hidden = int(2 * (4 * self.dim) / 3)
        hidden = int(self.ffn_dim_multiplier * hidden)
        return self.multiple_of * math.ceil(hidden / self.multiple_of)

    def to_dict(self) -> dict:
        return asdict(self)


# ----------------------------------------------------------------------------------------------
# Building blocks
# ----------------------------------------------------------------------------------------------
class RMSNorm(nn.Module):
    """Root-mean-square layer norm: x / sqrt(mean(x^2) + eps) * weight.

    Computed in float32 for stability, then cast back to the input dtype (important under
    bf16/fp16 autocast).
    """

    def __init__(self, dim: int, eps: float = 1e-5) -> None:
        super().__init__()
        self.eps = eps
        self.weight = nn.Parameter(torch.ones(dim))

    def forward(self, x: torch.Tensor) -> torch.Tensor:
        x_f = x.float()
        normed = x_f * torch.rsqrt(x_f.pow(2).mean(dim=-1, keepdim=True) + self.eps)
        return normed.type_as(x) * self.weight


class RotaryEmbedding(nn.Module):
    """Rotary positional embeddings (Su et al., 2021).

    Each pair of channels in q and k is rotated by an angle proportional to the token position,
    so the dot product q·k depends only on the *relative* distance between tokens. No learned
    parameters; cos/sin tables are precomputed once and stored as non-persistent buffers.
    """

    def __init__(self, head_dim: int, max_seq_len: int, theta: float = 10000.0) -> None:
        super().__init__()
        inv_freq = 1.0 / (theta ** (torch.arange(0, head_dim, 2, dtype=torch.float32) / head_dim))
        t = torch.arange(max_seq_len, dtype=torch.float32)
        freqs = torch.outer(t, inv_freq)                   # (T, head_dim/2)
        emb = torch.cat((freqs, freqs), dim=-1)            # (T, head_dim) "rotate_half" layout
        self.register_buffer("cos_cached", emb.cos()[None, None], persistent=False)  # (1,1,T,D)
        self.register_buffer("sin_cached", emb.sin()[None, None], persistent=False)
        self.max_seq_len = max_seq_len

    @staticmethod
    def _rotate_half(x: torch.Tensor) -> torch.Tensor:
        x1, x2 = x.chunk(2, dim=-1)
        return torch.cat((-x2, x1), dim=-1)

    def forward(self, q: torch.Tensor, k: torch.Tensor, start_pos: int = 0) -> tuple[torch.Tensor, torch.Tensor]:
        """q: (B, Hq, T, D), k: (B, Hkv, T, D). start_pos offsets positions when using a KV cache."""
        T = q.size(-2)
        assert start_pos + T <= self.max_seq_len, "sequence longer than the RoPE cache"
        cos = self.cos_cached[:, :, start_pos:start_pos + T].to(q.dtype)
        sin = self.sin_cached[:, :, start_pos:start_pos + T].to(q.dtype)
        q_rot = q * cos + self._rotate_half(q) * sin
        k_rot = k * cos + self._rotate_half(k) * sin
        return q_rot, k_rot


class KVCache:
    """Pre-allocated key/value cache for fast autoregressive decoding (one per layer)."""

    def __init__(self, batch: int, n_kv_heads: int, max_len: int, head_dim: int, device, dtype) -> None:
        self.k = torch.zeros(batch, n_kv_heads, max_len, head_dim, device=device, dtype=dtype)
        self.v = torch.zeros_like(self.k)
        self.pos = 0  # number of tokens already stored

    def update(self, k: torch.Tensor, v: torch.Tensor) -> tuple[torch.Tensor, torch.Tensor]:
        T = k.size(2)
        self.k[:, :, self.pos:self.pos + T] = k
        self.v[:, :, self.pos:self.pos + T] = v
        self.pos += T
        return self.k[:, :, :self.pos], self.v[:, :, :self.pos]


class CausalSelfAttention(nn.Module):
    """Causal self-attention with Grouped-Query Attention, RoPE and fused SDPA kernels."""

    def __init__(self, cfg: ModelConfig) -> None:
        super().__init__()
        self.n_heads = cfg.n_heads
        self.n_kv_heads = cfg.n_kv_heads
        self.n_rep = cfg.n_heads // cfg.n_kv_heads   # query heads per key/value head
        self.head_dim = cfg.head_dim
        self.dropout = cfg.dropout

        self.wq = nn.Linear(cfg.dim, cfg.n_heads * self.head_dim, bias=False)
        self.wk = nn.Linear(cfg.dim, cfg.n_kv_heads * self.head_dim, bias=False)
        self.wv = nn.Linear(cfg.dim, cfg.n_kv_heads * self.head_dim, bias=False)
        self.wo = nn.Linear(cfg.n_heads * self.head_dim, cfg.dim, bias=False)
        self.wo.is_residual_proj = True  # flag for scaled init
        self.resid_dropout = nn.Dropout(cfg.dropout)

    def _repeat_kv(self, x: torch.Tensor) -> torch.Tensor:
        """(B, Hkv, T, D) -> (B, Hkv*n_rep, T, D) so every query head has a matching K/V head."""
        if self.n_rep == 1:
            return x
        B, H, T, D = x.shape
        return x[:, :, None].expand(B, H, self.n_rep, T, D).reshape(B, H * self.n_rep, T, D)

    def forward(self, x: torch.Tensor, rope: RotaryEmbedding, cache: Optional[KVCache] = None) -> torch.Tensor:
        B, T, _ = x.shape
        q = self.wq(x).view(B, T, self.n_heads, self.head_dim).transpose(1, 2)      # (B, Hq, T, D)
        k = self.wk(x).view(B, T, self.n_kv_heads, self.head_dim).transpose(1, 2)   # (B, Hkv, T, D)
        v = self.wv(x).view(B, T, self.n_kv_heads, self.head_dim).transpose(1, 2)

        start_pos = cache.pos if cache is not None else 0
        q, k = rope(q, k, start_pos=start_pos)
        if cache is not None:
            k, v = cache.update(k, v)

        k, v = self._repeat_kv(k), self._repeat_kv(v)

        # Causal masking: during training/prefill every query attends to itself and the past.
        # When decoding one token with a cache, the single query may see all cached keys, so no mask.
        if cache is None or start_pos == 0:
            y = F.scaled_dot_product_attention(q, k, v, is_causal=True,
                                               dropout_p=self.dropout if self.training else 0.0)
        elif T == 1:
            y = F.scaled_dot_product_attention(q, k, v, is_causal=False)
        else:
            # Chunked prefill on top of an existing cache: explicit mask aligned to the end.
            L = k.size(2)
            mask = torch.ones(T, L, dtype=torch.bool, device=x.device).tril(diagonal=L - T)
            y = F.scaled_dot_product_attention(q, k, v, attn_mask=mask)

        y = y.transpose(1, 2).contiguous().view(B, T, self.n_heads * self.head_dim)
        return self.resid_dropout(self.wo(y))


class FeedForward(nn.Module):
    """SwiGLU feed-forward: W2( SiLU(W1 x) * W3 x )."""

    def __init__(self, cfg: ModelConfig) -> None:
        super().__init__()
        hidden = cfg.ffn_hidden_dim
        self.w1 = nn.Linear(cfg.dim, hidden, bias=False)  # gate projection
        self.w3 = nn.Linear(cfg.dim, hidden, bias=False)  # up projection
        self.w2 = nn.Linear(hidden, cfg.dim, bias=False)  # down projection
        self.w2.is_residual_proj = True
        self.dropout = nn.Dropout(cfg.dropout)

    def forward(self, x: torch.Tensor) -> torch.Tensor:
        return self.dropout(self.w2(F.silu(self.w1(x)) * self.w3(x)))


class TransformerBlock(nn.Module):
    """Pre-norm residual block: attention then SwiGLU, each wrapped in RMSNorm + residual."""

    def __init__(self, cfg: ModelConfig) -> None:
        super().__init__()
        self.attn_norm = RMSNorm(cfg.dim, cfg.norm_eps)
        self.attn = CausalSelfAttention(cfg)
        self.ffn_norm = RMSNorm(cfg.dim, cfg.norm_eps)
        self.ffn = FeedForward(cfg)

    def forward(self, x: torch.Tensor, rope: RotaryEmbedding, cache: Optional[KVCache] = None) -> torch.Tensor:
        x = x + self.attn(self.attn_norm(x), rope, cache)
        x = x + self.ffn(self.ffn_norm(x))
        return x


# ----------------------------------------------------------------------------------------------
# Full model
# ----------------------------------------------------------------------------------------------
class LanguageModel(nn.Module):
    def __init__(self, cfg: ModelConfig) -> None:
        super().__init__()
        self.cfg = cfg
        self.tok_emb = nn.Embedding(cfg.vocab_size, cfg.dim)
        self.drop = nn.Dropout(cfg.dropout)
        self.rope = RotaryEmbedding(cfg.head_dim, cfg.max_seq_len, cfg.rope_theta)
        self.layers = nn.ModuleList([TransformerBlock(cfg) for _ in range(cfg.n_layers)])
        self.norm = RMSNorm(cfg.dim, cfg.norm_eps)
        self.lm_head = nn.Linear(cfg.dim, cfg.vocab_size, bias=False)
        if cfg.tie_embeddings:
            # Weight tying: input embedding and output projection share one matrix (~32M params saved).
            self.lm_head.weight = self.tok_emb.weight

        self.apply(self._init_weights)

    def _init_weights(self, module: nn.Module) -> None:
        """GPT-2/Llama style init. Residual output projections are scaled by 1/sqrt(2*n_layers) so
        the variance of the residual stream doesn't grow with depth."""
        if isinstance(module, nn.Linear):
            std = 0.02
            if getattr(module, "is_residual_proj", False):
                std = 0.02 / math.sqrt(2 * self.cfg.n_layers)
            nn.init.normal_(module.weight, mean=0.0, std=std)
            if module.bias is not None:
                nn.init.zeros_(module.bias)
        elif isinstance(module, nn.Embedding):
            nn.init.normal_(module.weight, mean=0.0, std=0.02)

    # -------------------------------------------------------------------------- utilities
    def num_params(self, non_embedding: bool = False) -> int:
        n = sum(p.numel() for p in self.parameters())  # tied weights are counted once
        if non_embedding:
            n -= self.tok_emb.weight.numel()
        return n

    def configure_optimizer(self, weight_decay: float, lr: float, betas: tuple[float, float],
                            device_type: str) -> torch.optim.Optimizer:
        """AdamW with weight decay on matrices only (no decay on norms or 1-D params)."""
        params = [p for p in self.parameters() if p.requires_grad]
        decay = [p for p in params if p.dim() >= 2]
        no_decay = [p for p in params if p.dim() < 2]
        groups = [{"params": decay, "weight_decay": weight_decay},
                  {"params": no_decay, "weight_decay": 0.0}]
        use_fused = device_type == "cuda" and "fused" in inspect.signature(torch.optim.AdamW).parameters
        return torch.optim.AdamW(groups, lr=lr, betas=betas, eps=1e-8, **({"fused": True} if use_fused else {}))

    # -------------------------------------------------------------------------- forward
    def forward(self, idx: torch.Tensor, targets: Optional[torch.Tensor] = None,
                caches: Optional[list[KVCache]] = None) -> tuple[torch.Tensor, Optional[torch.Tensor]]:
        """idx: (B, T) token ids. Returns (logits, loss).

        During training (targets given) logits cover every position. Without targets only the last
        position is projected, which saves a (B, T, vocab) matmul during generation.
        """
        B, T = idx.shape
        x = self.drop(self.tok_emb(idx))
        for i, layer in enumerate(self.layers):
            x = layer(x, self.rope, caches[i] if caches is not None else None)
        x = self.norm(x)

        if targets is not None:
            logits = self.lm_head(x)
            loss = F.cross_entropy(logits.float().view(-1, logits.size(-1)), targets.view(-1),
                                   ignore_index=-100)
            return logits, loss
        logits = self.lm_head(x[:, [-1], :])
        return logits, None

    # -------------------------------------------------------------------------- generation
    @torch.no_grad()
    def generate(self, idx: torch.Tensor, max_new_tokens: int, temperature: float = 0.8,
                 top_k: Optional[int] = 50, top_p: Optional[float] = 0.95,
                 eos_token_id: Optional[int] = None, use_cache: bool = True) -> torch.Tensor:
        """Autoregressive sampling with temperature, top-k and nucleus (top-p) filtering.

        Uses a KV cache so each new token costs one forward pass over a single position.
        If the sequence would exceed max_seq_len, it falls back to a sliding window without cache.
        """
        self.eval()
        device = idx.device
        B = idx.size(0)
        caches = None
        if use_cache and idx.size(1) + max_new_tokens <= self.cfg.max_seq_len:
            dtype = self.tok_emb.weight.dtype
            caches = [KVCache(B, self.cfg.n_kv_heads, self.cfg.max_seq_len, self.cfg.head_dim, device, dtype)
                      for _ in range(self.cfg.n_layers)]
            logits, _ = self(idx, caches=caches)  # prefill the whole prompt once
        finished = torch.zeros(B, dtype=torch.bool, device=device)

        for step in range(max_new_tokens):
            if caches is None:
                ctx = idx[:, -self.cfg.max_seq_len:]
                logits, _ = self(ctx)
            next_tok = sample_next_token(logits[:, -1, :], temperature, top_k, top_p)
            if eos_token_id is not None:
                next_tok = torch.where(finished[:, None], torch.full_like(next_tok, eos_token_id), next_tok)
                finished |= next_tok.squeeze(1) == eos_token_id
            idx = torch.cat([idx, next_tok], dim=1)
            if eos_token_id is not None and bool(finished.all()):
                break
            if caches is not None and step < max_new_tokens - 1:
                logits, _ = self(next_tok, caches=caches)
        return idx


def sample_next_token(logits: torch.Tensor, temperature: float = 1.0, top_k: Optional[int] = None,
                      top_p: Optional[float] = None) -> torch.Tensor:
    """Pick the next token from (B, vocab) logits.

    temperature <= 0 -> greedy argmax.
    top_k           -> keep only the k most likely tokens.
    top_p           -> keep the smallest set of tokens whose cumulative probability >= top_p.
    """
    logits = logits.float()
    if temperature is None or temperature <= 0:
        return logits.argmax(dim=-1, keepdim=True)
    logits = logits / temperature

    if top_k is not None and top_k > 0:
        k = min(top_k, logits.size(-1))
        kth = torch.topk(logits, k, dim=-1).values[:, [-1]]
        logits = logits.masked_fill(logits < kth, float("-inf"))

    if top_p is not None and 0.0 < top_p < 1.0:
        sorted_logits, sorted_idx = torch.sort(logits, descending=True, dim=-1)
        cum_probs = torch.cumsum(F.softmax(sorted_logits, dim=-1), dim=-1)
        # Remove tokens once the cumulative probability *before* them already exceeds top_p,
        # which always keeps at least the single most likely token.
        remove = (cum_probs - F.softmax(sorted_logits, dim=-1)) > top_p
        sorted_logits = sorted_logits.masked_fill(remove, float("-inf"))
        logits = torch.full_like(logits, float("-inf")).scatter(-1, sorted_idx, sorted_logits)

    probs = F.softmax(logits, dim=-1)
    return torch.multinomial(probs, num_samples=1)


if __name__ == "__main__":
    cfg = ModelConfig()
    model = LanguageModel(cfg)
    print(f"Default config: {model.num_params()/1e6:.1f}M parameters "
          f"({model.num_params(non_embedding=True)/1e6:.1f}M non-embedding), "
          f"head_dim={cfg.head_dim}, ffn_hidden={cfg.ffn_hidden_dim}")

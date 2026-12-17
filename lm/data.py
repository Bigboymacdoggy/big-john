"""
Streaming, packed data pipeline.

* Reads a Hugging Face dataset in streaming mode (nothing is downloaded up front, RAM stays flat).
* Tokenizes each document on the fly with tiktoken and appends an end-of-text token.
* Packs the token stream into fixed-length (seq_len + 1) windows, so there is no padding and every
  token in a batch is used for training. Inputs are window[:-1], targets are window[1:].
* Also supports a local text file (`text:path/to/file.txt`), e.g. the Big John revision corpus,
  chat data (`chat:path.jsonl` or the `smoltalk` HF dataset) where only Big John's replies are
  trained on, and mixes of sources joined with "+".
"""

from __future__ import annotations

import os
import random
from typing import Iterator, Optional

import torch
from torch.utils.data import DataLoader, IterableDataset, get_worker_info


def _local_encoding(encoding: str):
    import tiktoken
    from tiktoken.load import load_tiktoken_bpe
    if encoding not in ("gpt2", "r50k_base"):
        raise RuntimeError(f"tiktoken couldn't download '{encoding}' and only gpt2 is bundled offline")
    path = os.path.join(os.path.dirname(os.path.abspath(__file__)), "tokenizer", "r50k_base.tiktoken")
    try:
        from tiktoken_ext.openai_public import r50k_pat_str as pat  # exact official pattern
    except Exception:
        pat = r"""'(?:[sdmt]|ll|ve|re)| ?\p{L}+| ?\p{N}+| ?[^\s\p{L}\p{N}]+|\s+(?!\S)|\s+"""
    return tiktoken.Encoding(name="gpt2", pat_str=pat, mergeable_ranks=load_tiktoken_bpe(path),
                             special_tokens={"<|endoftext|>": 50256}, explicit_n_vocab=50257)


class Tokenizer:
    """Thin wrapper around tiktoken so the rest of the code doesn't depend on its API."""

    def __init__(self, encoding: str = "gpt2") -> None:
        import tiktoken
        try:
            self.enc = tiktoken.get_encoding(encoding)
        except Exception:
            # Offline / firewalled network (e.g. a college PC): build the same encoding from the copy
            # bundled in lm/tokenizer/. GPT-2 and r50k_base use identical merges and token ids.
            self.enc = _local_encoding(encoding)
        self.name = encoding
        self.eot_token: int = self.enc.eot_token
        self.n_vocab: int = self.enc.n_vocab

    def encode(self, text: str) -> list[int]:
        # encode_ordinary ignores special-token syntax inside the text (safer for web data)
        return self.enc.encode_ordinary(text)

    def decode(self, ids: list[int]) -> str:
        ids = [i for i in ids if i < self.n_vocab]  # padded vocab ids are never valid text
        return self.enc.decode(ids)


# Chat format used for instruction tuning and in the browser. Plain-text markers keep the GPT-2 vocab.
USER_TAG = "<|user|>\n"
BOT_TAG = "<|bigjohn|>\n"


def chat_segments(messages: list[dict], tok: "Tokenizer") -> list[tuple[list[int], bool]]:
    """Turn a conversation into (token ids, trainable?) segments. Only Big John's replies (plus the
    end-of-text after each reply) are trained on; the user's turns are context only."""
    segs = []
    for m in messages:
        if m.get("role") == "system":
            continue
        if m.get("role") == "user":
            segs.append((tok.encode(USER_TAG + m["content"].strip() + "\n" + BOT_TAG), False))
        else:
            segs.append((tok.encode(m["content"].strip()) + [tok.eot_token], True))
    return segs


# Known datasets: (hf name, config, train split, validation split, text field)
DATASETS = {
    "tinystories": ("roneneldan/TinyStories", None, "train", "validation", "text"),
    "fineweb-edu": ("HuggingFaceFW/fineweb-edu", "sample-10BT", "train", None, "text"),
    "smoltalk": ("HuggingFaceTB/smol-smoltalk", None, "train", "test", "messages"),  # general chat
}


class PackedStreamDataset(IterableDataset):
    """Infinite (train) or finite (validation) stream of packed (x, y) token windows."""

    def __init__(self, source: str, split: str, tokenizer: Tokenizer, seq_len: int,
                 seed: int = 1337, shuffle_buffer: int = 10_000, val_docs: int = 2_000,
                 repeat: bool = True) -> None:
        super().__init__()
        self.source, self.split, self.tok, self.seq_len = source, split, tokenizer, seq_len
        self.seed, self.shuffle_buffer, self.val_docs, self.repeat = seed, shuffle_buffer, val_docs, repeat

    # ------------------------------------------------------------------ document streams
    def _local_text_docs(self, path: str, rank: int, world: int) -> Iterator[str]:
        """Documents in a local file are separated by blank lines. The last ~5% go to validation."""
        with open(path, encoding="utf-8") as f:
            docs = [d.strip() for d in f.read().split("\n\n") if d.strip()]
        n_val = max(1, len(docs) // 20)
        docs = docs[-n_val:] if self.split == "val" else docs[:-n_val]
        epoch = 0
        while True:
            order = list(range(len(docs)))
            if self.split == "train":
                random.Random(self.seed + epoch).shuffle(order)
            for i in order[rank::world]:
                yield docs[i]
            epoch += 1
            if not (self.repeat and self.split == "train"):
                return

    def _hf_docs(self, name: str, rank: int, world: int) -> Iterator[str]:
        from datasets import load_dataset
        from datasets.distributed import split_dataset_by_node

        hf_name, config, train_split, val_split, field = DATASETS.get(name, (name, None, "train", None, "text"))
        epoch = 0
        while True:
            if self.split == "val" and val_split is not None:
                ds = load_dataset(hf_name, config, split=val_split, streaming=True).take(self.val_docs)
            elif self.split == "val":
                # no official validation split: hold out the first val_docs documents of train
                ds = load_dataset(hf_name, config, split=train_split, streaming=True).take(self.val_docs)
            else:
                ds = load_dataset(hf_name, config, split=train_split, streaming=True)
                if val_split is None:
                    ds = ds.skip(self.val_docs)  # keep the held-out documents out of training
                # approximate shuffling with a bounded buffer (RAM-safe), new order each epoch
                ds = ds.shuffle(seed=self.seed + epoch, buffer_size=self.shuffle_buffer)
            if world > 1:
                ds = split_dataset_by_node(ds, rank=rank, world_size=world)
            for ex in ds:
                doc = ex.get(field)
                if doc:
                    yield doc
            epoch += 1
            if not (self.repeat and self.split == "train"):
                return

    def _chat_jsonl(self, path: str, rank: int, world: int):
        import json
        with open(path, encoding="utf-8") as f:
            convs = [json.loads(l)["messages"] for l in f if l.strip()]
        n_val = max(1, len(convs) // 20)
        convs = convs[-n_val:] if self.split == "val" else convs[:-n_val]
        epoch = 0
        while True:
            order = list(range(len(convs)))
            if self.split == "train":
                random.Random(self.seed + epoch).shuffle(order)
            for i in order[rank::world]:
                yield convs[i]
            epoch += 1
            if not (self.repeat and self.split == "train"):
                return

    def _segments(self, source: str, rank: int, world: int):
        """Yield documents as lists of (token ids, trainable?) segments."""
        if source.startswith("chat:"):
            for conv in self._chat_jsonl(source[5:], rank, world):
                yield chat_segments(conv, self.tok)
        elif source.startswith("text:"):
            for text in self._local_text_docs(source[5:], rank, world):
                yield [(self.tok.encode(text) + [self.tok.eot_token], True)]
        else:
            for doc in self._hf_docs(source, rank, world):
                if isinstance(doc, list):  # chat dataset with a "messages" field
                    yield chat_segments(doc, self.tok)
                else:
                    yield [(self.tok.encode(doc) + [self.tok.eot_token], True)]

    # ------------------------------------------------------------------ packing
    def __iter__(self):
        info = get_worker_info()
        rank, world = (info.id, info.num_workers) if info is not None else (0, 1)

        # "a+b" mixes several sources, e.g. "chat:data/bigjohn_chat.jsonl+smoltalk"
        sources = self.source.split("+")
        streams = [self._segments(src, rank, world) for src in sources]
        rng = random.Random(self.seed + rank)

        def docs():
            live = list(range(len(streams)))
            while live:
                k = rng.choice(live)
                try:
                    yield next(streams[k])
                except StopIteration:
                    live.remove(k)

        window = self.seq_len + 1
        ids: list[int] = []
        train: list[bool] = []
        for segs in docs():
            for seg_ids, trainable in segs:
                ids.extend(seg_ids)
                train.extend([trainable] * len(seg_ids))
            while len(ids) >= window:
                x = torch.tensor(ids[:window], dtype=torch.long)
                m = torch.tensor(train[:window], dtype=torch.bool)
                y = x[1:].clone()
                y[~m[1:]] = -100  # don't train on predicting the user's words
                ids, train = ids[self.seq_len:], train[self.seq_len:]
                if bool((y != -100).any()):
                    yield x[:-1], y


def make_loader(source: str, split: str, tokenizer: Tokenizer, seq_len: int, batch_size: int,
                num_workers: int = 2, seed: int = 1337, val_docs: int = 2_000) -> DataLoader:
    ds = PackedStreamDataset(source, split, tokenizer, seq_len, seed=seed, val_docs=val_docs,
                             repeat=(split == "train"))
    return DataLoader(ds, batch_size=batch_size, num_workers=num_workers,
                      pin_memory=torch.cuda.is_available(), drop_last=True,
                      persistent_workers=num_workers > 0 and split == "train")

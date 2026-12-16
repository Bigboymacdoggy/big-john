"""
Streaming, packed data pipeline.

* Reads a Hugging Face dataset in streaming mode (nothing is downloaded up front, RAM stays flat).
* Tokenizes each document on the fly with tiktoken and appends an end-of-text token.
* Packs the token stream into fixed-length (seq_len + 1) windows, so there is no padding and every
  token in a batch is used for training. Inputs are window[:-1], targets are window[1:].
* Also supports a local text file (`text:path/to/file.txt`), e.g. the Big John revision corpus.
"""

from __future__ import annotations

import os
import random
from typing import Iterator, Optional

import torch
from torch.utils.data import DataLoader, IterableDataset, get_worker_info


class Tokenizer:
    """Thin wrapper around tiktoken so the rest of the code doesn't depend on its API."""

    def __init__(self, encoding: str = "gpt2") -> None:
        import tiktoken
        self.enc = tiktoken.get_encoding(encoding)
        self.name = encoding
        self.eot_token: int = self.enc.eot_token
        self.n_vocab: int = self.enc.n_vocab

    def encode(self, text: str) -> list[int]:
        # encode_ordinary ignores special-token syntax inside the text (safer for web data)
        return self.enc.encode_ordinary(text)

    def decode(self, ids: list[int]) -> str:
        ids = [i for i in ids if i < self.n_vocab]  # padded vocab ids are never valid text
        return self.enc.decode(ids)


# Known datasets: (hf name, config, train split, validation split, text field)
DATASETS = {
    "tinystories": ("roneneldan/TinyStories", None, "train", "validation", "text"),
    "fineweb-edu": ("HuggingFaceFW/fineweb-edu", "sample-10BT", "train", None, "text"),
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
                text = ex.get(field)
                if text:
                    yield text
            epoch += 1
            if not (self.repeat and self.split == "train"):
                return

    # ------------------------------------------------------------------ packing
    def __iter__(self) -> Iterator[tuple[torch.Tensor, torch.Tensor]]:
        info = get_worker_info()
        rank, world = (info.id, info.num_workers) if info is not None else (0, 1)

        if self.source.startswith("text:"):
            docs = self._local_text_docs(self.source[5:], rank, world)
        else:
            docs = self._hf_docs(self.source, rank, world)

        window = self.seq_len + 1
        buf: list[int] = []
        for text in docs:
            buf.extend(self.tok.encode(text))
            buf.append(self.tok.eot_token)  # document boundary
            while len(buf) >= window:
                chunk = torch.tensor(buf[:window], dtype=torch.long)
                # stride of seq_len: the last token of one window is the first input of the next
                buf = buf[self.seq_len:]
                yield chunk[:-1], chunk[1:]


def make_loader(source: str, split: str, tokenizer: Tokenizer, seq_len: int, batch_size: int,
                num_workers: int = 2, seed: int = 1337, val_docs: int = 2_000) -> DataLoader:
    ds = PackedStreamDataset(source, split, tokenizer, seq_len, seed=seed, val_docs=val_docs,
                             repeat=(split == "train"))
    return DataLoader(ds, batch_size=batch_size, num_workers=num_workers,
                      pin_memory=torch.cuda.is_available(), drop_last=True,
                      persistent_workers=num_workers > 0 and split == "train")

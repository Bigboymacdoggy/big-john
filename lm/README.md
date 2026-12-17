# Big John LM

A from-scratch, Llama-3-style decoder-only language model in PyTorch, with a streaming data pipeline, mixed-precision training and sampling. The goal is to build Big John's own neural "brain".

| File | What it does |
|---|---|
| `model.py` | `ModelConfig`, `RMSNorm`, `RotaryEmbedding`, `CausalSelfAttention` (GQA + FlashAttention via SDPA, KV cache), `FeedForward` (SwiGLU), `TransformerBlock`, `LanguageModel` (tied embeddings, `generate`), and `sample_next_token` (temperature / top-k / top-p) |
| `data.py` | tiktoken tokenizer; streams Hugging Face datasets (TinyStories, FineWeb-Edu, any dataset) or a local text file, tokenizes on the fly and packs tokens into fixed-length windows (no padding, flat RAM) |
| `train.py` | Training: bf16/fp16 autocast (with GradScaler for fp16), AdamW with weight decay on matrices only, linear warmup plus cosine decay, gradient accumulation, gradient clipping, periodic validation, atomic checkpoints (`ckpt_last.pt`, `ckpt_best.pt`), resume, fine-tuning from a checkpoint, optional `torch.compile` |
| `sample.py` | Generate text from a checkpoint |
| `export_bigjohn_corpus.js` | Turns Big John's revision knowledge (notes, knowledge base, flashcards, 700 mark schemes) into `data/bigjohn_corpus.txt`, about 108k tokens |
| `test_lm.py` | Correctness tests that run on a CPU in seconds: RoPE relativity, causality, KV cache = full forward, top-k/top-p, parameter count, and a check that loss falls during training |

## Default model (~87M parameters)

| | |
|---|---|
| Width / layers | 640 / 12 |
| Heads | 10 query, 5 key/value (GQA), head dim 64 |
| SwiGLU hidden | 1,728 |
| Context | 1,024 tokens (RoPE, θ = 10,000) |
| Vocab | GPT-2 tiktoken, 50,257 tokens padded to 50,304; embedding tied to the output |
| Params | 86.8M total (54.6M non-embedding) |

Presets: `--preset base` (~87M), `--preset small` (~55M, comfortable on a Colab T4), `--preset tiny` (smoke tests).

Using `--encoding cl100k_base` doubles the vocabulary to about 100k tokens, adding about 32M parameters to the embedding. Use it with `--preset small` to stay under 100M.

## Quick start

```bash
pip install -r requirements.txt
python test_lm.py                      # sanity checks, CPU, a few seconds

# Pre-train on TinyStories (streams, nothing is downloaded up front)
python train.py                        # RTX 3090/4090 or A100: bf16, 131k tokens per step
python train.py --batch_size 8 --grad_accum 16      # Colab T4: fp16 + GradScaler chosen automatically

# Or educational web text
python train.py --dataset fineweb-edu --max_steps 20000 --out_dir out_fineweb

# Sample
python sample.py --ckpt out/ckpt_best.pt --prompt "Once upon a time" --temperature 0.8 --top_k 50 --top_p 0.95
```

### Teach it Big John's revision knowledge

```bash
node export_bigjohn_corpus.js          # run from the repo root: writes lm/data/bigjohn_corpus.txt
cd lm
python train.py --dataset text:data/bigjohn_corpus.txt --init_from out_fineweb/ckpt_best.pt \
                --lr 1e-4 --warmup_steps 100 --max_steps 2000 --eval_interval 200 --out_dir out_bigjohn
python sample.py --ckpt out_bigjohn/ckpt_best.pt --prompt $'Subject: Psychology\nQuestion: What is the working memory model?\nAnswer:'
```

## What to expect

* **Speed.** The default config processes very roughly 100k–200k tokens per second on an RTX 4090 or A100 in bf16 with `--compile true`, and much less on a T4. So 10k steps (about 1.3B tokens) takes a few hours on a fast card.
* **Quality.** On TinyStories, a model this size writes fluent, simple children's stories. On FineWeb-Edu it learns grammar and general facts but makes things up often.
* **Fine-tuning on Big John's corpus.** The model learns the revision material's style and some facts, but about 108k tokens is a small corpus, so it will overfit quickly and still invent details. Treat it as a learning project, not a source of exam facts.

## Easiest way: train on Google Colab (free, nothing to install)

Can't use a command prompt? Open
[**train_on_colab.ipynb in Google Colab**](https://colab.research.google.com/github/Bigboymacdoggy/big-john/blob/main/lm/train_on_colab.ipynb),
pick **Runtime → Change runtime type → T4 GPU**, then **Runtime → Run all**. It saves progress to your Google Drive,
picks up where it left off if it disconnects, and downloads `bigjohn-lm-web.zip` at the end.

## Make Big John a real AI (the full recipe for the college PC)

You need a PC with an NVIDIA graphics card (check with `nvidia-smi`), Python 3.10+, and permission from IT. You don't need Claude or any Google account on it.

1. **Get the code.** On https://github.com/Bigboymacdoggy/big-john press **Code → Download ZIP** and unzip it.
2. **Install.**
   ```bash
   cd big-john/lm
   pip install -r requirements.txt
   ```
3. **Pre-train (learns English).** A few hours on a good card. You can stop any time and continue with `--resume true`.
   ```bash
   python train.py --dataset fineweb-edu --max_steps 10000 --compile true --out_dir out_base
   ```
4. **Teach it to chat as Big John.** Uses `data/bigjohn_chat.jsonl` (2,183 conversations made from Big John's knowledge, mark schemes and personality) mixed with general chat data. Only Big John's replies are trained on. About 30 to 60 minutes.
   ```bash
   python train.py --dataset "chat:data/bigjohn_chat.jsonl+smoltalk" --init_from out_base/ckpt_best.pt \
                   --lr 1e-4 --warmup_steps 100 --max_steps 3000 --eval_interval 250 --out_dir out_chat
   python sample.py --ckpt out_chat/ckpt_best.pt --prompt $'<|user|>\nwhat is the multi-store model?\n<|bigjohn|>\n'
   ```
5. **Export it for the website.**
   ```bash
   python export_web.py --ckpt out_chat/ckpt_best.pt
   ```
   This makes the `lm-web/` folder: `model.onnx` (about 90 MB, 8-bit), `manifest.json` and the tokenizer.
6. **Bring it home** on a USB stick (just the three files in `lm-web/`, not the `.pt` checkpoints), then upload them to the `lm-web/` folder of the repo on GitHub (**Add file → Upload files**), or send them to Claude to add.

When `lm-web/manifest.json` exists, a **🧠 Own AI** button appears in the chat. It loads the model into the browser's memory (nothing is saved to the device) and Big John then writes every reply with his own network. Quizzes and marking still use the built-in brain.

To rebuild the chat data after changing Big John's knowledge, run `node lm/export_bigjohn_chat.js` from the repo root.

## What the website does with it

* `lm-web/bigjohn-lm.js` runs the model with ONNX Runtime Web (WebAssembly, so phones work too). The GPT-2 tokenizer is reimplemented in JavaScript and matches tiktoken exactly.
* Replies are sampled with temperature 0.7, top-k 40, top-p 0.9 and a repetition penalty. The last 256 tokens of the chat are used as context.
* The model is downloaded with `cache: 'no-store'` and held in memory only.

The built-in Big John brain (knowledge base, Wikipedia look-ups, slang decoder) stays the default, because it's instant, works on any phone and doesn't make facts up.

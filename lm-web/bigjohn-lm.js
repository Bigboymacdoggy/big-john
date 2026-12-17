/*
 * Big John's own language model, running in the browser.
 *
 * - Loads lm-web/manifest.json, model.onnx and the GPT-2 tokenizer (r50k_base.tiktoken).
 * - Everything is kept in memory only (fetch with cache: 'no-store'), nothing is written to disk.
 * - Runs on ONNX Runtime Web (WebAssembly), so it works on phones and laptops without a GPU.
 *
 * window.BJLM = { available(), load(onProgress), reply(history, onText, opts), unload(), ready }
 * history = [['user', text], ['bot', text], ...]
 */
(function () {
  'use strict';
  const here = (document.currentScript && document.currentScript.src) || location.href;
  const BASE = new URL('./', here).href;
  const ORT_BASE = window.BJLM_ORT_BASE || 'https://cdn.jsdelivr.net/npm/onnxruntime-web@1.20.1/dist/';

  // ---------------------------------------------------------------- tokenizer (byte-level BPE)
  // Same pre-tokeniser regex as tiktoken's r50k_base / GPT-2.
  const PAT = /'s|'t|'re|'ve|'m|'ll|'d| ?\p{L}+| ?\p{N}+| ?[^\s\p{L}\p{N}]+|\s+(?!\S)|\s+/gu;

  class BPE {
    constructor(text) {
      this.ranks = new Map(); // byte string (latin1) -> rank
      this.bytes = []; // rank -> Uint8Array
      for (const line of text.split('\n')) {
        if (!line) continue;
        const sp = line.indexOf(' ');
        const bin = atob(line.slice(0, sp));
        const rank = +line.slice(sp + 1);
        this.ranks.set(bin, rank);
        const u = new Uint8Array(bin.length);
        for (let i = 0; i < bin.length; i++) u[i] = bin.charCodeAt(i);
        this.bytes[rank] = u;
      }
      this.enc = new TextEncoder();
      this.cache = new Map();
    }
    _piece(bin) {
      const hit = this.ranks.get(bin);
      if (hit !== undefined) return [hit];
      if (this.cache.has(bin)) return this.cache.get(bin);
      let parts = Array.from(bin);
      while (parts.length > 1) {
        let best = Infinity, at = -1;
        for (let i = 0; i < parts.length - 1; i++) {
          const r = this.ranks.get(parts[i] + parts[i + 1]);
          if (r !== undefined && r < best) { best = r; at = i; }
        }
        if (at < 0) break;
        parts.splice(at, 2, parts[at] + parts[at + 1]);
      }
      const out = parts.map(p => this.ranks.get(p));
      if (this.cache.size < 20000) this.cache.set(bin, out);
      return out;
    }
    encode(text) {
      const ids = [];
      for (const m of String(text).matchAll(PAT)) {
        const b = this.enc.encode(m[0]);
        let bin = '';
        for (const x of b) bin += String.fromCharCode(x);
        ids.push(...this._piece(bin));
      }
      return ids;
    }
    decode(ids) {
      const parts = ids.filter(i => this.bytes[i]).map(i => this.bytes[i]);
      const n = parts.reduce((a, p) => a + p.length, 0);
      const all = new Uint8Array(n);
      let o = 0;
      for (const p of parts) { all.set(p, o); o += p.length; }
      return new TextDecoder().decode(all);
    }
  }

  // ---------------------------------------------------------------- sampling
  function sample(logits, n, { temperature = 0.8, topK = 40, topP = 0.9, penalty = 1.15, recent = [] }) {
    const l = Float32Array.from(logits.subarray(0, n));
    for (const t of new Set(recent)) l[t] = l[t] > 0 ? l[t] / penalty : l[t] * penalty; // discourage loops
    if (temperature <= 0) { let b = 0; for (let i = 1; i < n; i++) if (l[i] > l[b]) b = i; return b; }
    // top-k
    const idx = Array.from(l.keys()).sort((a, b) => l[b] - l[a]).slice(0, Math.max(1, topK));
    const mx = l[idx[0]];
    let probs = idx.map(i => Math.exp((l[i] - mx) / temperature));
    let sum = probs.reduce((a, b) => a + b, 0);
    probs = probs.map(p => p / sum);
    // top-p (nucleus)
    let keep = 0, acc = 0;
    while (keep < probs.length) { acc += probs[keep++]; if (acc >= topP) break; }
    const k = idx.slice(0, keep), p = probs.slice(0, keep);
    sum = p.reduce((a, b) => a + b, 0);
    let r = Math.random() * sum;
    for (let i = 0; i < k.length; i++) { r -= p[i]; if (r <= 0) return k[i]; }
    return k[k.length - 1];
  }

  // ---------------------------------------------------------------- model
  const S = { ready: false, session: null, tok: null, man: null, ort: null };

  async function fetchBytes(url, onProgress, label) {
    const res = await fetch(url, { cache: 'no-store' });
    if (!res.ok) throw new Error(label + ' failed to download (' + res.status + ')');
    const total = +res.headers.get('content-length') || 0;
    if (!res.body || !total) return new Uint8Array(await res.arrayBuffer());
    const reader = res.body.getReader();
    let buf = new Uint8Array(total);
    let got = 0;
    for (;;) {
      const { done, value } = await reader.read();
      if (done) break;
      if (got + value.length > buf.length) { // server lied about size
        const bigger = new Uint8Array((got + value.length) * 2); bigger.set(buf.subarray(0, got)); buf = bigger;
      }
      buf.set(value, got); got += value.length;
      onProgress && onProgress({ progress: got / total, text: label + ' ' + (got / 1e6).toFixed(1) + ' / ' + (total / 1e6).toFixed(1) + ' MB' });
    }
    return buf.subarray(0, got);
  }

  async function available() {
    try {
      const r = await fetch(BASE + 'manifest.json', { cache: 'no-store' });
      if (!r.ok) return null;
      return await r.json();
    } catch (e) { return null; }
  }

  async function load(onProgress) {
    if (S.ready) return S.man;
    const man = await available();
    if (!man) throw new Error('No trained model has been added to the site yet');
    onProgress && onProgress({ progress: 0, text: 'Starting the AI engine…' });
    const ort = await import(ORT_BASE + 'ort.wasm.min.mjs');
    ort.env.wasm.wasmPaths = ORT_BASE;
    ort.env.wasm.numThreads = self.crossOriginIsolated ? Math.min(4, navigator.hardwareConcurrency || 2) : 1;
    const tokText = new TextDecoder().decode(await fetchBytes(BASE + man.tokenizer, null, 'Words'));
    const tok = new BPE(tokText);
    const model = await fetchBytes(BASE + man.model, onProgress, 'Big John’s brain');
    onProgress && onProgress({ progress: 1, text: 'Waking Big John up…' });
    const session = await ort.InferenceSession.create(model, { executionProviders: ['wasm'], graphOptimizationLevel: 'all' });
    Object.assign(S, { ready: true, session, tok, man, ort });
    return man;
  }

  async function unload() {
    try { S.session && (await S.session.release()); } catch (e) {}
    Object.assign(S, { ready: false, session: null, tok: null });
  }

  // Build the prompt from the chat so far, keeping only what fits in the context window.
  function promptIds(history, room) {
    const { tok, man } = S;
    let ids = [];
    for (let i = history.length - 1; i >= 0; i--) {
      const [who, text] = history[i];
      const t = who === 'user'
        ? tok.encode(man.user_tag + String(text).trim() + '\n' + man.bot_tag)
        : tok.encode(String(text).trim()).concat([man.eot]);
      if (ids.length + t.length > room && ids.length) break;
      ids = t.concat(ids);
    }
    return ids.slice(-room);
  }

  async function reply(history, onText, opts = {}) {
    if (!S.ready) throw new Error('model not loaded');
    const { tok, man, session, ort } = S;
    const maxNew = opts.maxNew || 120;
    const ctx = Math.min(man.max_seq_len, opts.context || 256);
    let ids = promptIds(history, ctx - Math.min(maxNew, 64));
    const out = [];
    let text = '';
    for (let step = 0; step < maxNew; step++) {
      const win = ids.slice(-ctx);
      const input = new ort.Tensor('int64', BigInt64Array.from(win, BigInt), [1, win.length]);
      const res = await session.run({ input_ids: input });
      const next = sample(res.logits.data, man.n_vocab, { ...opts, recent: out.slice(-48) });
      if (next === man.eot) break;
      out.push(next); ids.push(next);
      text = tok.decode(out);
      const cut = text.indexOf('<|user');
      if (cut >= 0) { text = text.slice(0, cut); break; }
      if (onText) onText(text.replace(/\uFFFD+$/, ''));
      await new Promise(r => setTimeout(r, 0)); // let the page breathe
    }
    return text.replace(/<\|[a-z]*\|?>?\s*$/, '').trim();
  }

  window.BJLM = {
    available, load, unload, reply,
    get ready() { return S.ready; },
    get info() { return S.man; },
    _BPE: BPE, _sample: sample,
  };
})();

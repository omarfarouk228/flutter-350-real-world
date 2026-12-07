# Episode 3: Flutter Web, JS vs Wasm on real phones

Same Flutter 3.50.1 app, built for JS and for Wasm, measured on real phones on Wi-Fi and on 4G in Lomé.

**Try it:** https://flutter350-wasm-bench.web.app

- `app/`: the benchmark app (it measures itself)
- `PROTOCOL.md`: how to reproduce the numbers
- `results.csv`: raw results, one line per run
- `tools/run_android.py`: automated runs on Android over adb

## Results so far (median of 5 runs, `load=4`)

| Device | Network | Variant | FPS | Frame p90 | Frames > 33 ms | First frame | Transferred |
|---|---|---|---|---|---|---|---|
| Motorola edge 5G UW (2021) | Wi-Fi | JS | 19.9 | 62.7 ms | 199 | 2.17 s | 2.26 MB |
| Motorola edge 5G UW (2021) | Wi-Fi | **Wasm** | **59.9** | **16.7 ms** | **0** | 2.17 s | 1.93 MB |
| Motorola edge 5G UW (2021) | Wi-Fi | Wasm, no COOP/COEP | 31.3 | 41.8 ms | 197 | 2.03 s | 1.93 MB |

More devices and 4G runs are in progress.

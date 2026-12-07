# Protocol: Flutter Web, JS vs Wasm on real phones

Everything needed to reproduce the numbers in `results.csv` (and to add your own).

## 1. The app

`app/` is a single Flutter 3.50.1 web app, built three times from the same code:

| Variant | Build | Served with COOP/COEP |
|---|---|---|
| `/js/` | `flutter build web` (dart2js + CanvasKit) | yes |
| `/wasm/` | `flutter build web --wasm` (dart2wasm + skwasm) | yes |
| `/wasm-noheaders/` | `flutter build web --wasm` | no |

The page is a `ListView` of 2,000 cards (image, shadow, rounded corners, a rotating icon) and a continuously animated logo.
The `?load=N` parameter (1 to 8, default 4) adds `(N - 1) × 3` rotating, shadowed chips to each card. **All reference numbers use `load=4`.**
At `load=1`, both builds hit the screen's refresh rate on every phone we tried, so it does not separate them.

Safari and Firefox need an explicit opt-in to run Wasm; `web/flutter_bootstrap.js` sets `wasmAllowList` for `blink`, `webkit` and `gecko`.
If the browser cannot run Wasm, the `/wasm/` build falls back to JS: the result card shows the mode that actually ran.

## 2. Hosting

Firebase Hosting, `https://flutter350-wasm-bench.web.app`, configured in `firebase.json`:
- `Cache-Control: no-store` on everything, so each run downloads the app again (first-visit conditions);
- `Cross-Origin-Opener-Policy: same-origin` and `Cross-Origin-Embedder-Policy: require-corp` on `/js/` and `/wasm/` only.

Rebuild and redeploy with `./build_and_deploy.sh`.

## 3. What is measured

The app measures itself, in the browser, identically in JS and Wasm:

| Column | How |
|---|---|
| `first_frame_s` | `performance.now()` at the first Flutter frame (navigation start → first frame) |
| `fps` | frames counted by a `Ticker` during a 10 s linear auto-scroll |
| `p90_frame_ms` | 90th percentile of the time between two frames during the scroll |
| `jank_frames` | frames that took more than 33 ms (two 60 Hz frames) |
| `transferred_mb` | sum of `transferSize` of the navigation and every resource (Resource Timing API) |
| `cross_origin_isolated` | `window.crossOriginIsolated` |
| `mode` | the engine that actually ran (`wasm`, or `js` if the browser fell back) |

The scroll starts 1.5 s after the first frame. When it ends, a result card appears, with a **Copy as CSV** button.

## 4. Method

- **5 runs per variant**, each in a fresh tab, and we report the **median**.
- Phone plugged in or above 50 % battery, no other app in the foreground, screen brightness unchanged between runs.
- Networks: Wi-Fi (fibre), then 4G Yas and 4G Moov with Wi-Fi off.
- Android runs are automated with `tools/run_android.py` (adb + Chrome DevTools protocol); the script only opens the page and reads `window.benchResult`, it does not measure anything itself.
- iPhone runs are manual: open the link in Safari, wait for the card, tap **Copy as CSV**.

```bash
# Android, via adb (USB, or Wi-Fi for the Wi-Fi runs)
python tools/run_android.py <adb-serial> "<device name>" <wifi|4g-yas|4g-moov> 5 4
```

## 5. Devices

| Device | Price range | RAM / cores (reported by Chrome) | Android | Browser |
|---|---|---|---|---|
| Motorola edge 5G UW (2021) | mid-range | 8 GB / 8 | 13 | Chrome 158 |

## 6. Known limits

- `navigator.deviceMemory` is rounded by Chrome and absent in Safari and Firefox.
- `transferSize` is 0 for cached resources; `no-store` avoids that, but a proxy on your network could still interfere.
- FPS is capped by the screen refresh rate (60, 90, 120 Hz depending on the phone and its power mode).
- **iPhone: turn Low Power Mode off.** With it on, Safari caps rendering at 30 FPS and every variant looks the same.
- A single scene: a list of animated cards. Your app may stress different parts of the engine.

## 7. Add your numbers

Run the test on your phone, tap **Copy as CSV**, replace `APPAREIL` and `RESEAU` with your device and network, and open a pull request that adds your lines to `results.csv`.

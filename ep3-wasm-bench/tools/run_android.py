"""Lance le benchmark N fois par variante sur un Android connecté (adb, même en Wi-Fi)
et lit window.benchResult via le protocole DevTools de Chrome.

Usage : python tools/run_android.py SERIAL "Nom appareil" reseau [passes] [charge]
"""
import asyncio, json, subprocess, sys, time, urllib.parse, urllib.request

import websockets

SITE = "https://flutter350-wasm-bench.web.app"
serial, device, network = sys.argv[1], sys.argv[2], sys.argv[3]
passes = int(sys.argv[4]) if len(sys.argv) > 4 else 5
load = int(sys.argv[5]) if len(sys.argv) > 5 else 4
adb = ["adb", "-s", serial]
subprocess.run(adb + ["forward", "tcp:9333", "localabstract:chrome_devtools_remote"], check=True, capture_output=True)


async def evaluate(ws, expr):
    await ws.send(json.dumps({"id": 1, "method": "Runtime.evaluate", "params": {"expression": expr, "returnByValue": True}}))
    while True:
        msg = json.loads(await ws.recv())
        if msg.get("id") == 1:
            return msg["result"]["result"].get("value")


async def one_run(variant):
    marker = str(time.time_ns())
    url = f"{SITE}/{variant}/?load={load}&run={marker}"
    # Nouvel onglet à chaque passe (ouvert par adb) : rien en mémoire, et no-store côté serveur
    subprocess.run(adb + ["shell", "am", "start", "-a", "android.intent.action.VIEW",
                          "-d", f"'{url}'", "-p", "com.android.chrome"], check=True, capture_output=True)
    tab = None
    for _ in range(20):
        await asyncio.sleep(0.5)
        tabs = json.load(urllib.request.urlopen("http://127.0.0.1:9333/json/list"))
        tab = next((x for x in tabs if marker in x.get("url", "")), None)
        if tab:
            break
    if not tab:
        return None
    try:
        async with websockets.connect(tab["webSocketDebuggerUrl"], max_size=None) as ws:
            for _ in range(60):
                await asyncio.sleep(1)
                res = await evaluate(ws, "window.benchResult || null")
                if res:
                    return res
    finally:
        urllib.request.urlopen(f"http://127.0.0.1:9333/json/close/{tab['id']}")
    return None


async def main():
    for variant in ("js", "wasm", "wasm-noheaders"):
        for _ in range(passes):
            line = await one_run(variant)
            if line:
                print(line.replace("APPAREIL", device).replace("RESEAU", network), flush=True)
            else:
                print(f"# {variant} : pas de résultat", flush=True)


asyncio.run(main())

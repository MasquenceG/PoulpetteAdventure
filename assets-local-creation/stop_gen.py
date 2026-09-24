"""Arrête une génération en cours : processus gen_map.py / gen_perso.py et file ComfyUI.

Arrêter la tâche côté hôte (docker exec interrompu) ne tue pas le processus
dans le conteneur, et ComfyUI finirait de toute façon l'image en cours.

Usage (depuis le conteneur tools) :
    python stop_gen.py
"""
import os
import signal
import urllib.request

COMFY = os.environ.get("COMFY_URL", "http://comfyui:8188")

moi = os.getpid()
for p in os.listdir("/proc"):
    if not p.isdigit() or int(p) == moi:
        continue
    try:
        cmd = open(f"/proc/{p}/cmdline", "rb").read().replace(b"\0", b" ").decode()
    except OSError:
        continue
    if "gen_map.py" in cmd or "gen_perso.py" in cmd:
        os.kill(int(p), signal.SIGTERM)
        print("tué", p, cmd[:80])

for chemin, corps in (("/queue", b'{"clear": true}'), ("/interrupt", b"{}")):
    req = urllib.request.Request(COMFY + chemin, data=corps, method="POST",
                                 headers={"Content-Type": "application/json"})
    urllib.request.urlopen(req).read()
print("file ComfyUI vidée")

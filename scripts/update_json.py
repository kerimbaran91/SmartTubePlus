#!/usr/bin/env python3
"""Trägt eine neue Version in update/smarttubeplus.json ein (für die Update-Funktion der App).

Aufruf: update_json.py <versionName> <versionCode> <changelog-text>
"""
import json
import os
import sys

REPO = "kerimbaran91/SmartTubePlus"
PATH = os.path.join(os.path.dirname(__file__), "..", "update", "smarttubeplus.json")

vname, vcode, changelog = sys.argv[1], int(sys.argv[2]), sys.argv[3]
base = f"https://github.com/{REPO}/releases/download/v{vname}/SmartTubePlus_v{vname}"

try:
    with open(PATH, encoding="utf-8") as f:
        data = json.load(f)
except FileNotFoundError:
    data = {}

versions = {k: v for k, v in data.items() if k != "package"}
versions[vname] = {"versionCode": vcode, "changelog": [changelog]}
# Nur die letzten 30 Versionen behalten (neueste zuerst)
versions = dict(sorted(versions.items(), key=lambda kv: -kv[1]["versionCode"])[:30])

out = {
    "package": {
        "downloadUrlList": [f"{base}_armeabi-v7a.apk"],
        "downloadUrlList_arm64-v8a": [f"{base}_arm64-v8a.apk"],
        "downloadUrlList_x86": [f"{base}_x86.apk"],
    }
}
out.update(versions)

os.makedirs(os.path.dirname(PATH), exist_ok=True)
with open(PATH, "w", encoding="utf-8") as f:
    json.dump(out, f, ensure_ascii=False, indent=2)
    f.write("\n")
print(f"update json: {vname} ({vcode})")

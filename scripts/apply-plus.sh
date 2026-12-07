#!/usr/bin/env bash
# Verwandelt den Original-SmartTube-Code in SmartTube+.
# Aufruf: scripts/apply-plus.sh <upstream-ordner> <versionCode> <versionName>
set -euo pipefail

UP="$1"
VCODE="$2"
VNAME="$3"
HERE="$(cd "$(dirname "$0")/.." && pwd)"
PKG="org.smarttube.plus"
UPDATE_URL="https://raw.githubusercontent.com/kerimbaran91/SmartTubePlus/main/update/smarttubeplus.json"

cd "$UP"

fail() { echo "::error::$1"; exit 1; }

# 1) Korrekturen (Patches). Schon im Original enthalten -> überspringen.
apply_patches() { # patch-ordner ziel-ordner
  local dir="$1" target="$2"
  for p in "$dir"/*.patch; do
    [ -e "$p" ] || continue
    local name="$(basename "$p")"
    if git -C "$target" apply --check -R "$p" 2>/dev/null; then
      echo "Patch $name ist schon im Original enthalten - übersprungen"
    elif git -C "$target" apply --check "$p" 2>/dev/null; then
      git -C "$target" apply "$p"
      echo "Patch $name angewendet ($target)"
    else
      git -C "$target" apply --check -v "$p" || true
      fail "Patch $name passt nicht mehr auf den neuen Original-Code. Es wird nichts veröffentlicht."
    fi
  done
}

apply_patches "$HERE/patches" .
# Patches für Untermodule (z. B. patches/MediaServiceCore/*.patch)
for sub in "$HERE"/patches/*/; do
  [ -d "$sub" ] || continue
  m="$(basename "$sub")"
  [ -d "$m" ] || fail "Untermodul $m fehlt"
  apply_patches "$sub" "$m"
done

# Hilfsfunktion: ersetzen und prüfen, dass es wirklich geklappt hat
replace() { # datei suchmuster(regex) ersatz
  local f="$1" pat="$2" rep="$3"
  [ -f "$f" ] || fail "Datei fehlt: $f"
  python3 - "$f" "$pat" "$rep" <<'EOF' || fail "Ersetzen fehlgeschlagen in $1 ($2)"
import re, sys
f, pat, rep = sys.argv[1:4]
s = open(f, encoding="utf-8", newline="").read()
n = re.subn(pat, lambda m: rep, s, count=1)
if n[1] == 0:
    sys.exit(1)
open(f, "w", encoding="utf-8", newline="").write(n[0])
EOF
}

G=smarttubetv/build.gradle

# 2) Eigene Paket-ID (läuft neben SmartTube und SmartTube beta)
replace "$G" 'applicationId "org\.smarttube\.beta"' "applicationId \"$PKG\""
replace "$G" 'versionCode \d+' "versionCode $VCODE"
replace "$G" 'versionName "[^"]*"' "versionName \"$VNAME\""
replace "$G" 'def project = "SmartTube"' 'def project = "SmartTubePlus"'

# Firebase-Konfig gehört zum Original-Paket und würde den Bau abbrechen
rm -f smarttubetv/google-services.json

# Suche (Sprachsuche) an neue Paket-ID anpassen
replace leanbackassistant/src/stbeta/res/values/strings.xml 'org\.smarttube\.beta' "$PKG"
sed -i "s/org\.smarttube\.beta/$PKG/g" leanbackassistant/src/stbeta/res/xml/searchable.xml
grep -q "$PKG" leanbackassistant/src/stbeta/res/xml/searchable.xml || fail "searchable.xml nicht angepasst"

# Bekannte Pakete: damit "Über" mit Update-Suche angezeigt wird
replace common/src/main/java/com/liskovsoft/smartyoutubetv2/common/utils/Utils.java \
  '"org\.smarttube\.beta",' "\"org.smarttube.beta\",
            \"$PKG\","

# 3) Name
replace smarttubetv/src/stbeta/res/values/strings.xml 'name="app_name"><!\[CDATA\[[^\]]*\]\]>' 'name="app_name"><![CDATA[SmartTube+]]>'
replace smarttubetv/src/stbeta/res/values/strings.xml 'name="browse_title"><!\[CDATA\[[^\]]*\]\]>' 'name="browse_title"><![CDATA[SmartTube+]]>'

# Logo: echtes SmartTube-Logo mit "+" (ersetzt die Beta-Bilder)
LOGO="$HERE/assets/logo"
RES=smarttubetv/src/stbeta/res
for n in app_icon app_banner app_logo app_logo_semi_grey app_logo_semi_red; do
  [ -f "$LOGO/$n.png" ] || fail "Logo fehlt: $n.png"
  cp "$LOGO/$n.png" "$RES/mipmap-nodpi/$n.png"
done
mkdir -p "$RES/mipmap-nodpi-v30"
cp "$LOGO/app_icon_v30.png" "$RES/mipmap-nodpi-v30/app_icon.png"

# 4) Update-Funktion: eigenes Repo
cat > common/src/stbeta/res/values/update_urls.xml <<EOF
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <string-array name="update_urls">
        <item>$UPDATE_URL</item>
    </string-array>
</resources>
EOF

echo "SmartTube+ $VNAME (Code $VCODE) vorbereitet"

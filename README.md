# SmartTube+

Eigene Version von [SmartTube](https://github.com/yuliskov/SmartTube) für den TV-Stick.

- **Sofort weiter:** Nach dem Videoende startet das nächste Video direkt (Korrektur für SABR-Videos, siehe SmartTube #6356).
- **Eigene Update-Funktion:** Die App sucht Updates hier im Repo.
- **Automatisch aktuell:** Jeden Tag wird geprüft, ob es beim Original neuen Code gibt. Wenn ja, wird SmartTube+ neu gebaut und veröffentlicht. Passt die Korrektur nicht mehr, wird nichts veröffentlicht.

## Installieren
Unter [Releases](https://github.com/kerimbaran91/SmartTubePlus/releases) die neueste Datei mit **universal** im Namen nehmen.

## Aufbau
- `patches/` – Korrekturen, die auf den Original-Code angewendet werden
- `scripts/apply-plus.sh` – macht aus dem Original SmartTube+ (Name, Paket `org.smarttube.plus`, Update-Adresse)
- `.github/workflows/build.yml` – täglicher Bau und Veröffentlichung
- `keystore/` – Signatur-Schlüssel (Passwort liegt als Secret `KEYSTORE_PASSWORD` in GitHub)

SmartTube ist Open Source unter der Lizenz des Original-Projekts (siehe Original-Repo).

#!/usr/bin/env bash
# Holt Metadaten, Untertitel/Transkript und Standbilder zu einem Rezept-Video.
# Nutzung: extract.sh <video-url> <ausgabe-ordner>
set -u
URL="$1"; OUT="$2"
mkdir -p "$OUT/frames"; cd "$OUT" || exit 1

# 1) Metadaten + Beschreibung (oft steht das Rezept schon in der Caption!)
yt-dlp --skip-download --write-info-json --write-description \
  --write-subs --write-auto-subs --sub-langs "de.*,en.*" --convert-subs srt \
  -o "video" "$URL" || echo "WARN: Metadaten/Untertitel fehlgeschlagen"
[ -f video.info.json ] && python3 -I - <<'PY'
import json
d=json.load(open("video.info.json"))
for k in ("title","uploader","duration","webpage_url","thumbnail"):
    print(f"{k}: {d.get(k)}")
PY

# 2) Video laden (klein halten) – nur wenn Bilder/Audio nötig
yt-dlp -f "worst[ext=mp4]/worst" -o "video.%(ext)s" "$URL" 2>/dev/null || echo "WARN: Video-Download fehlgeschlagen"
VID=$(ls video.mp4 video.webm video.mkv 2>/dev/null | head -1)
[ -z "$VID" ] && { echo "KEIN VIDEO – nur Caption/Untertitel verfügbar"; exit 0; }

# 3) Transkript per Whisper, falls keine Untertitel vorhanden
if ! ls video*.srt >/dev/null 2>&1; then
  python3 -I - "$VID" <<'PY' || echo "WARN: Whisper nicht verfügbar"
import sys
from faster_whisper import WhisperModel
m=WhisperModel("small",compute_type="int8")
segs,_=m.transcribe(sys.argv[1],vad_filter=True)
open("transcript.txt","w").write("\n".join(f"[{s.start:6.1f}s] {s.text.strip()}" for s in segs))
PY
fi

# 4) Standbilder: alle 10 s (max. 12), klein skaliert
ffmpeg -loglevel error -i "$VID" -vf "fps=1/10,scale=720:-1" -frames:v 12 frames/f_%02d.jpg
echo "Fertig: $OUT"; ls "$OUT" "$OUT/frames"

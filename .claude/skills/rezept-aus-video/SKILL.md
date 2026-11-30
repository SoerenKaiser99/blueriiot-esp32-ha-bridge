---
name: rezept-aus-video
description: Schreibt aus einem Koch-Video (YouTube, Instagram Reels, Facebook) ein Rezept auf – mit Zutatenliste, Schritten, Standbildern und Link zum Original. Verwenden, wenn der Nutzer eine Video-URL schickt und "Rezept", "aufschreiben" oder "was wird da gekocht" sagt.
---

# Rezept aus Video

Ziel: Aus einer Video-URL ein sauberes, nachkochbares Rezept auf Deutsch erzeugen.

## Ablauf

1. **Extrahieren**: `bash .claude/skills/rezept-aus-video/scripts/extract.sh "<URL>" "$SCRATCH/<slug>"`
   (benötigt `yt-dlp`, `ffmpeg`; optional `faster-whisper`. Fehlt etwas: `pip install yt-dlp faster-whisper`.)
   Liefert: `video.info.json`, `video.description`, Untertitel (`*.srt`) oder `transcript.txt`, `frames/f_NN.jpg`.
2. **Quellen auswerten, in dieser Reihenfolge** (Caption zuerst, sie ist am zuverlässigsten):
   1. Beschreibung/Caption – steht dort oft das komplette Rezept.
   2. Untertitel bzw. Whisper-Transkript – Mengen und Schritte aus der gesprochenen Anleitung.
   3. Standbilder (mit Read ansehen) – Text-Einblendungen mit Mengen, Endergebnis, Zwischenschritte.
3. **Rezept schreiben** im Format unten. Mengen, die nur geschätzt sind (nicht genannt, nur im Bild erkennbar), mit „ca." und `(geschätzt)` markieren. Nichts erfinden: Fehlt etwas, schreibe „Menge nicht genannt".
4. **Bilder** auswählen: Endergebnis + 2–4 Schlüsselschritte, ins Rezept einbinden (relative Pfade `frames/f_NN.jpg`).
5. **Speichern** als `rezept.md` im Ausgabeordner und dem Nutzer den Pfad nennen. Auf Wunsch zusätzlich in den Vault (`kb_write`).

## Ausgabeformat

```markdown
# <Titel>
Quelle: [<Kanal/Account> – <Plattform>](<Original-URL>) · Dauer Video: <mm:ss>
![Ergebnis](frames/f_NN.jpg)

**Portionen:** <n> · **Zeit:** <Vorbereitung/Kochen, falls genannt>

## Zutaten
- 200 g Mehl
- …

## Zubereitung
1. …
2. … ![Schritt](frames/f_NN.jpg)

## Tipps & Hinweise
- …
```

## Plattform-Hinweise

- **YouTube**: funktioniert zuverlässig, meist mit Untertiteln. Bei HTTP 429 später erneut versuchen.
- **Instagram/Facebook**: oft Login-Wall. Bei Fehler `--cookies-from-browser` bzw. exportierte `cookies.txt` anbieten, oder den Nutzer bitten, Caption/Video-Datei direkt zu schicken. Private Posts nie umgehen.
- Videos ohne Sprache und ohne Caption: nur aus Bildern/Einblendungen arbeiten und das klar kennzeichnen.
- Video-Dateien nach dem Auswerten löschen (nur Rezept + Bilder behalten). Urheberrecht: Rezept in eigenen Worten, immer mit Link zum Original.

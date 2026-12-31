# IRL Sidequest · Sundae on a Tuesday

Watch the four H.264 films in renders. For the local player and caption selector, run `python -m http.server 8800 --bind 127.0.0.1` from this folder and open http://127.0.0.1:8800/. All assets are local. The film has music, sound effects and on-screen copy. Fish narration remained unrecorded. See [voice clearance](audio/voiceover/RIGHTS.md).

## Rebuild

Tested with Python 3.12, FFmpeg 7.1.5 with libx264, ffprobe and Linux. Use a new copy of this folder for experiments since the render scripts replace their corresponding output. Keep the hidden .agents folder. It contains the licensed Cinetic code, the QA probe and the directing references.

```sh
python -m venv .venv
. .venv/bin/activate
python -m pip install -r requirements.txt
python scripts/verify_skills.py
python scripts/captions.py
python src/mix.py
python src/render.py main vertical square teaser --silent
bash scripts/finish.sh main vertical square teaser
```

The supplied WAVs make new audio generation unnecessary. Skip mix.py to use the supplied mix and teaser. The silent flag writes picture-only intermediates to review. The finish script then attaches the soundtrack and checks every export. To make a smaller proof with audio, run `python src/render.py main --preview 360 --fps 15`. For a single design check run `python src/render.py vertical --still 16.8 39.9`.

## Edit

- src/film.py contains the master in seconds, layout for each ratio and the seven teaser in-points. src/draw.py houses the drawing, camera, spring, masked phone and deck animation primitives.
- src/mix.py edits the instrumental, places harbour sound and synthesizes the interface clicks and shutter. The two-pass loudness reports are in review.
- scripts/captions.py writes English text and sound subtitles. The optional voice cues and offline Fish SDK preflight are under audio/voiceover.
- scripts/capture.cjs is optional. All captures ship with the project. For new captures, run Sidequest 1.7 locally at port 3000 and provide Node, Chromium and the Playwright package. Use SIDEQUEST_URL or CHROMIUM to override locations. Run `node scripts/capture.cjs` in a fresh copy. It expects the standard starter deck and opens a disposable profile. The quest selection may need adjustment if the daily deck changes.
- [Direction](CREATIVE_DIRECTION.md), [shot list](STORYBOARD.md), [script](SCRIPT.md), [skill sources](SKILLS.md), [rights](ASSET_LICENSES.md) and [checks](QA.md) are included.

The standalone package excludes redundant picture-only intermediates and preview movies. All final MP4s and the review sheets are included.

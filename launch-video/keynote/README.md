# SideQuest IRL · The Official Launch

A private two-minute English prototype, with original Fish Audio narration using Jonah. The captures are from the user's local app. This version uses the user’s complete second keynote script. The earlier cut and application remain separate.

## Watch

Open renders/SideQuest-IRL.mp4 for the 1920 × 1080 master, or renders/SideQuest-offline.html in a browser for a single-file 720p player with captions. The compact player uses renders/watch.mp4. English subtitles sit in captions and audio/voiceover. Both H.264 encodes run at 30 fps with stereo AAC. For local browser playback from this directory run `python -m http.server 8070 --bind 127.0.0.1` and visit http://127.0.0.1:8070/. The private Cloud link depends on the lifetime of that environment.

See [usage rights](audio/voiceover/RIGHTS.md) before sharing. The Fish free developer model is for private noncommercial review. Other source details are in [the asset register](ASSET_LICENSES.md).

## Edit and rebuild

Use Python 3.12 with the pinned packages, FFmpeg and ffprobe on PATH. The build uses libx264, loudnorm and AAC. Run from the keynote directory. No network, voice key or paid dependency is needed after installing the runtime. The project archive includes the source recordings, screenshots, standalone dependencies of the motion library and reference docs. The master and portable player are also included.

```sh
python -m venv .venv
. .venv/bin/activate
python -m pip install -r requirements.txt
mkdir -p review renders captions
export OPENBLAS_NUM_THREADS=1
python scripts/verify_skills.py
python src/render.py keynote --preview 540 --still 1.9 19.6 28 52 82 108 117.9
bash scripts/finish.sh all
python scripts/portable.py
python scripts/qa.py
```

The preview frames go to review. The four master reels are joined at frames 1306, 2234 and 3075. The compact copy is re-encoded and can differ slightly from the original preview. Preserve at least 1 GB of free space for intermediates. The source is the timeline. Edit src/keynote.py for the first act, src/act2.py for the journal and faith sequence and src/stage.py for shared motion, light, phone and lettering. src/speech.py places each take, uses Fish word timing and writes the subtitles. Audio processing lives in src/score.py and src/mix.py. For another language or authorized recording, update the takes, word marks and timing table together.

The initial Fish responses retain their original streaming WAV metadata. The aligned mono voice is audio/voiceover/master.wav. The stereo final mix is audio/voiceover/mix.wav. The separate audio/music-effects.wav is the pre-master bed including the voice ducking envelope. To regenerate voices, consult the voice rights file. No automatic regeneration occurs during rendering.

Optional recapture requires a running Sidequest 1.7 web build, Node.js, Playwright with Chromium and SIDEQUEST_URL pointing to the local app. Run `node scripts/capture.cjs` from a copy of the project. The bundled screenshots are sufficient. The reader and surah list are prior captures of the same application. The screens use a fresh demo profile. The illustration in the journal is a staged photo uploaded through the real completion flow.

Read SCRIPT.md, CREATIVE_DIRECTION.md, STORYBOARD.md, SKILLS.md and QA.md for the editorial record.

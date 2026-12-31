# Production skills

Ten distinct free skills were installed in this project under .agents/skills. The extra openmotion folder contains upstream connection and routing instructions. It is excluded from the ten production roles.

The Find Skills workflow used the Skills CLI to search OpenMotion, Cinetic, storyboarding, typography, motion graphics, browser recording, audio production, FFmpeg, editing, video QA and Fish Audio. Related modules were selected from the publishers’ own repositories. The links below point to the exact source revisions.

| Installed skill | License | Requirements used here | Contribution |
|---|---|---|---|
| [openmotion-director](https://github.com/nexu-io/openmotion/tree/7390abc9237e80bf1846d5975f00a532c5c5466c/skills/openmotion-director/) | Apache-2.0 | Local Markdown direction guides | Planned the changing weekday, return of the same dessert and the music break in the action script. Used the motion-phrase and sound-narrative references. |
| [openmotion-production](https://github.com/nexu-io/openmotion/tree/7390abc9237e80bf1846d5975f00a532c5c5466c/skills/openmotion-production/) | Apache-2.0 | Local production, typography and verification references | Carried brand fonts into the shots, kept one timeline across outputs and adapted export review to local frame, audio, seek and delivery checks. |
| [cinetic-studio](https://github.com/leonxlnx/cinetic/tree/07e41b240ad41e3831732b2257e491882b6c4ef3/skills/cinetic-studio/) | MIT | Python 3.10+, NumPy, FFmpeg and ffprobe for the used modules | Imported motion.row and motion.exchange for the word change and brand lockup. Ran rhythm.py against the score for tempo, phase and the cue map. Used its continuous-example and effect timing guidance. |
| [scripting-and-storyboarding](https://github.com/social-media-skills/skills/tree/f28cef2b7067ec64e79c9d85421c022c06659e03/skills/scripting-and-storyboarding/) | MIT | Markdown and its bundled references | Applied the SCENE method to the two-column script, shot numbers, timing and transitions. One complete example replaces a tour of unrelated features. |
| [better-typography](https://github.com/jakubkrehel/skills/tree/0c1a63218beb7600046ab5e8b5bd6b6518468a36/skills/better-typography/) | MIT | Markdown, app fonts, Skia | Measured glyph widths, used actual variable font weights, authored phrase breaks and checked side-by-side and stacked layouts separately. |
| [playwright-recording](https://github.com/digitalsamba/agent-video-toolkit/tree/1283258323cccf6b04b3b1db4b42d9d5ac21a236/.claude/skills/playwright-recording/) | MIT | Node, Playwright 1.62.1 and Chromium for optional recapture | Used a fixed 390 × 844 logical viewport and repeatable interactions in a fresh context. Captured sharp 2× frames for a scripted edit instead of retaining real-time browser delays. |
| [ffmpeg](https://github.com/digitalsamba/agent-video-toolkit/tree/1283258323cccf6b04b3b1db4b42d9d5ac21a236/.claude/skills/ffmpeg/) | MIT | FFmpeg, libx264, AAC | Piped frame-accurate BGRA into an SDR BT.709 H.264 stream and muxed the WAV as stereo AAC with faststart. Produced review sheets. |
| [audio-mixing](https://github.com/iamaanahmad/agents-video-editing-skills/tree/263d96de152fb725e8e01b4c7d44ee4f02a0b8a7/skills/audio-mixing/) | MIT | FFmpeg loudnorm, NumPy and SciPy | Staged location sound separately, added transient cues, automated the score around the capture and measured both WAV and encoded audio. No voice track to duck. |
| [captions-subtitles](https://github.com/iamaanahmad/agents-video-editing-skills/tree/263d96de152fb725e8e01b4c7d44ee4f02a0b8a7/skills/captions-subtitles/) | MIT | Python standard library for timed text | Split the picture text and sound cues into brief SRT and WebVTT cues for both edits. Speech recognition was unnecessary. |
| [video-qa](https://github.com/iamaanahmad/agents-video-editing-skills/tree/263d96de152fb725e8e01b4c7d44ee4f02a0b8a7/skills/video-qa/) | MIT | Python, ffprobe and FFmpeg | Ran the bundled probe.py for all final versions plus a full decode, frame cadence check, black and freeze detection, EBU R128 and contact sheets. |

## Installation and verification

Before installation, the project read the source README, license, skill entry point and tool requirements. Each selected folder and its repository license were copied without running a repository installer. This is the manual equivalent of a project-scoped Skills CLI installation. The original source files are preserved, with no shell startup changes or global plugins.

- [Revision and file manifest](.agents/sources.json) gives an exact GitHub tree URL and Git object identifiers for every installed folder. Run `python scripts/verify_skills.py` for the offline check. The manifest is a record of acquisition, not a signature by the publisher.
- For a fresh manual install, open the pinned tree, keep the complete named folder with SKILL.md and references, and copy the repository license beside it. Keep the two OpenMotion workflow folders adjacent. The provided archive already contains them all.
- Only the Cinetic motion primitives, rhythm analysis and Video QA probe are run as upstream code. The other guides supply creative, capture, typography and export methods. Optional generators, transcription services and Cinetic's external recording catalog were excluded. Rendering from the bundled assets is offline.

## Compatibility decisions

The [OpenMotion entry point](https://github.com/nexu-io/openmotion/tree/7390abc9237e80bf1846d5975f00a532c5c5466c/skills/openmotion/) directs new hosted authoring to a remote MCP session with account consent. No OpenMotion MCP authoring or export tool was present. Nothing was uploaded to that service. The installed directing and production documents informed the film. No OpenMotion Studio project or cloud render is claimed.

Cinetic Studio supports independent local renderers. The production uses its local tools with a Python/Skia frame compositor and FFmpeg. This keeps the timeline editable with no licensed template or external runtime service. The separate Sound generations are included as WAVs. [Fish Audio](audio/voiceover/RIGHTS.md) was researched separately and excluded from the ten because its service requires an authenticated account and clearance.

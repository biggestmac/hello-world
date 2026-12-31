# Sidequest

Start Claude Code from the repository root. The Flutter app lives in `sidequest/`. Read its README and DESIGN.md before changing product behavior or visuals. Everyday, Islamic and Impact use distinct palettes. Active and Progress use graphite. Photo evidence and the journal are device-local.

## Run and test
From the repository root:
```sh
cd sidequest
flutter pub get
flutter analyze
flutter test
flutter run -d chrome
```

Preserve existing quest IDs, Hive storage and invitation formats. Test photo selection, completion, journal review and reduced motion when changing those flows. Indonesian UI and quest translations are drafts in `sidequest/localization-drafts/`. Check the implementation and tests before describing language switching as available.

## Skills and media
Project skills are in `.claude/skills/`. Choose the skill for the task. Use `unslop` for interface design and `unslop-writing` for prose. See `launch-video/SKILLS.md` for film tools, sources and dependencies. See the root README to restore rendered media. Both film workspaces have their own README and asset rights register.

Billion Context is an optional external CLI. The previous workspace used npm package billion-context version 0.1.219 and its launcher command `bili claude`. Claude Code authentication, connected services and CLI installations are configured on the developer's machine. Keep credentials out of tracked files. Ask the owner before paid API calls or external publishing.

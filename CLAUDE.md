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

## Design references for Sidequest

For a UI change, name the screen, the action the user wants to take, and the detail a reference helps resolve. For example, on the quest deck the user needs to see that another card is available while the current card keeps one clearly identifiable start button.

- Use [ThinkUI](https://thinkui.xyz) for product screen references. Compare how much of the next card peeks into view on a phone. The site advertises a card-required trial. Use public previews or references the owner already has access to.
- Use [Animatix](https://animatix.dev) to study a motion example. For a sheet dismissal, record what follows the finger, what happens on release and what a second gesture can interrupt. Implement that behavior with Flutter gesture and animation APIs.
- Use [Taste Skill](https://github.com/Leonxlnx/taste-skill) to choose a visual direction and inspect the rendered screen. For Photo Journal, try the same layout with a portrait photo, a landscape photo and a long caption.
- Use [Impeccable](https://impeccable.style) to critique a specific screen. On the Impact board, check whether violet artwork, metadata and the primary button remain distinguishable in both appearances.
- Use [Emil Design Engineering](https://github.com/emilkowalski/skills) to refine a frequent interaction. Swipe halfway across a quest card, reverse direction, then release. Check that the card follows the finger and the final selection agrees with the page indicator. Repeat with reduced motion enabled.

For a visual review, save before and after captures at the same viewport and describe what changed for the user. The last three resources have project-local Claude skills. Their upstream revisions are recorded in `.claude/skill-sources.json`.

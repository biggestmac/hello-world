# hello-world
## Sidequest

[Flutter app and setup](sidequest/README.md) · [Launch film workspace](launch-video/README.md) · [Keynote film](launch-video/keynote/README.md)

The Indonesian translations in `sidequest/localization-drafts` are work in progress. The final films and review files are in the numbered parts under `media/`. From the repository root on macOS, run:

```sh
cat media/sidequest-media.part-* > sidequest-media.tar.gz
shasum -a 256 -c media/SHA256SUMS && tar -xzf sidequest-media.tar.gz
```

## Open in Claude Code on Mac
For a fresh checkout that includes the app and Claude skills:
```sh
git clone --branch master --depth 1 --filter=blob:none --sparse https://github.com/biggestmac/hello-world.git
cd hello-world
git sparse-checkout set sidequest .claude
claude
```
For an existing sparse checkout, run `git fetch origin master`, then `git switch master` (or `git switch -c master FETCH_HEAD` if your clone only tracks the old project branch), then `git merge --ff-only FETCH_HEAD` and `git sparse-checkout add .claude`. Run Claude Code from the repository root. Open the [handoff](CLAUDE.md) for development commands and project status.

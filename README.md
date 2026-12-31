# hello-world
## Sidequest

[Flutter app and setup](sidequest/README.md) · [Launch film workspace](launch-video/README.md) · [Keynote film](launch-video/keynote/README.md)

The Indonesian translations in `sidequest/localization-drafts` are work in progress. The final films and review files are in the numbered parts under `media/`. From the repository root on macOS, run:

```sh
cat media/sidequest-media.part-* > sidequest-media.tar.gz
shasum -a 256 -c media/SHA256SUMS && tar -xzf sidequest-media.tar.gz
```

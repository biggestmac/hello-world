# Voice clearance

The released cuts contain **no speech**. No Fish API key was available. No audio was generated from a voice reference. No other TTS engine was substituted. This folder therefore contains neither completed auditions nor a selected voice, individual spoken takes or an isolated narration master. The WAV named mix is the full instrumental soundtrack including ambience and effects. The captions describe the released film, without any unrecorded narration.

Find Skills returned the official [API](https://skills.sh/docs.fish.audio/fish-audio-api) and [SDK](https://skills.sh/docs.fish.audio/fish-audio-sdk) guides. The [official Python SDK](https://github.com/fishaudio/fish-audio-python) is Apache-2.0. Its [guide](https://github.com/fishaudio/fish-audio-python/blob/main/docs/guide.md) describes s3-pro-free as a zero-cost model under fair use for tests and prototypes. Authentication is still required. Neither that allowance nor the SDK license establishes commercial rights in a particular voice or in a commercial launch. See [Fish terms](https://fish.audio/terms/) and the license of the selected voice before use.

[Local Fish Speech](https://github.com/fishaudio/fish-speech) carries a [community license](https://github.com/fishaudio/fish-speech/blob/main/LICENSE) with conditions on commercial use. Its README separately reserves S2-Pro weights under a research license. This CPU-only environment had no CUDA device, suitable checkpoint or cleared reference. The production did not use local Fish inference.

## Optional future audition

The included program runs offline by default. Use the official fish-audio-sdk version supporting s3-pro-free in a separate environment. Set FISH_API_KEY, FISH_VOICE_A, FISH_VOICE_B and FISH_VOICE_C as environment variables only. Each voice should be a different synthetic voice with documented permission. Check the current service terms and free allowance before submitting. Running the following opt-in modes sends the text to Fish, never the app or photos.

```
python generate_fish.py check
python generate_fish.py audition --confirm-rights-and-send
python generate_fish.py scenes --voice B --confirm-rights-and-send
```

B illustrates the command syntax. No candidate has been auditioned. Assess naturalness, warmth, pronunciation and fit with the three performance briefs in direction.json. After recording, re-time the cue points against actual words, normalize the speech stem, duck music beneath it and regenerate the captions. Do not distribute test voices in a campaign without appropriate clearance. The SDK call is prepared against official documentation and has not been tested online.

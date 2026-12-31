# Sidequest

Find something small to do today. **Everyday** has 48 adventures, including Photo bingo, a treasure trail and a skill swap with a friend. **Islamic** has 36 activities, a dhikr counter and a Qur’an reader. **Impact** has 18 service quests. Each section offers six daily picks with a mix of solo and shared activities. The app opens on Islamic the first time and remembers your last section.

![Sidequest on the web](design/board.png)

## Try it

- Open **Read Qur’an** in Islamic. Search by Arabic name, transliteration, English title or a reference such as `2:255`. Tap the ayah number at the top to jump within a surah. **Aa** changes text size and toggles the English translation. The ribbon beside a verse adds or removes a bookmark. The matching icon in the surah list shows saved verses.
- Tap **Browse** to search the section’s library, or choose **Surprise me** on Everyday to draw a random quest that matches the current filter. You decide whether to start it.
- Open **Dhikr counter** in Islamic. Choose SubhanAllah, Alhamdulillah or Allahu Akbar. Tap the counter once per repetition. Undo removes a tap. Reset clears the selected phrase. Tap **Undo reset** within six seconds to restore its count. Counts stay on this device, independent of quests and XP.
- Tap the search icon or press **⌘K** or **Ctrl K** for commands. Type a few letters, use ↑ and ↓ to select, Enter to open, or Esc to close. You can drag across the tab bar and release on any destination.
- Swipe through the cards on any board or in **Active**. You can also drag with a mouse or use the arrows. The center card has the actions. Tap a neighboring card to bring it forward. Pick **Solo** or **Together** to filter today’s choices.
- Tap the artwork for details or tap **Start quest** on a card. Everyday and Islamic quests last 24 hours. Swiping only moves between cards.
- Open **Settings** to adjust **Glass intensity**. It starts at 90%. **Reduce transparency** keeps your preferred level for when you switch glass back on.
- Tap **Invite** or the person with a plus sign to invite a friend. In a browser, copy the link. On a phone, use the share sheet. The other person can also open **New quest**, select **Join with code** and paste the code. On a small screen, the plus button opens **New quest**.
- Create your own quest with a name, optional details and game points. Leave out private information. Anyone with a custom invite can read the text in it.
- Open **Active** to finish a quest or leave it. Each person records their own progress. An invitation does not sync progress or send a message by itself.
- **Progress** shows completed quests, game XP and a weekly calendar. XP measures app activity only. A day with a completion extends your streak once. Turn on **Rest mode** before a break to keep the streak.
- All three boards refresh at local midnight. You can shuffle each once a day. Active quests survive both changes until they expire.
- Use **Undo** within six seconds after leaving a quest or shuffling a board. Undoing a shuffle restores the day’s shuffle allowance.

## Impact

Choose **Impact → Find a cause** and search for direct service, indirect service, advocacy or research. You can also use the plus button on Impact to add your own approved project. For example, if the school gardener needs help looking after a young tree, ask how to care for it and agree on when to check back.

- **Investigating and planning** — Choose Plan quest. Record who needs help, what you learned from them and a plan with a date, responsibilities and a way to check results. Ask permission and follow your approved proposal.
- **Taking action** — Impact plans stay under Active without a timer. Tap Add photo to review the plan and attach evidence when ready. Show your work without identifying others. Record decisions, collaboration, feedback and actual results, including anything that did not work.
- **Reflecting** — Explain how a skill developed, what you learned about service and what you would change. Open the saved photo and tap Impact notes to copy the text. Notes stay in local browser or device storage. A custom invite includes the title and description, never the plan, reflection or photo. Leaving an unfinished quest discards its plan unless you undo it.

These prompts support the MYP process. Keep your official Com-Pro Journal, sources, proposal, checkpoints, feedback and exhibition evidence separately. Completing an app quest does not verify a service outcome or confer an IB grade. Version 1.8 or later opens SQ3 and SQI invites.

## Photo journal

Go to **Active → Add photo**. Choose an image or use the camera on supported devices. Check the preview, then tap **Complete quest**. A photo is required for each new completion. The app checks that the image can be read. It cannot verify what happened. Respect other people’s privacy and avoid photographing faces, personal details or private acts of worship.

The journal opens after completion. Revisit it in **Progress → Photo journal** or search for it with ⌘K. Browse by month, change the layout, tap a print to open it and swipe between memories. Older completions keep their XP and history without needing a photo.

Photos are re-encoded and kept in this device’s app storage or browser profile. Invite links do not contain photos. Save your originals separately. Clearing site data, uninstalling or resetting progress can erase the journal. There is no cloud backup.

## Updating from 1.6

Version 1.6 keeps your journal, boards, bookmarks and preferences. **Settings → Reset progress** starts a ten-second countdown. Tap **Undo** or close Settings before it ends to cancel. After that, the reset permanently clears your journal, dhikr counts, reading position and bookmarks on this device.

Version 1.4 users keep their current Islamic picks, shuffle, active quests and journal. Everyday is available immediately. Earlier `SQ1-` invitations open the original activities, `SQ2-` opens Islamic activities, and `SQC-` carries custom quests. New activities require version 1.5 or later on both devices.

## Images

The original PNG artwork stays in the source tree. Flutter and the web invitation use the WebP files in `assets/ui`. Local 60-pixel previews in `assets/thumbs` use the same crops for a soft placeholder while the full image decodes. Images load from the app itself.

## Reading and privacy

The reader uses [Quran JSON](https://quran-json.risanb.com/) for the chapter list and texts. Opening a surah requests its chapter number from the Uthmani and English Pickthall chapter endpoints over HTTPS. The server receives standard network information such as the IP address. Searches, bookmarks, journal entries and counters stay local. Reading adds no points.

The reader displays the local copy first. Each opening checks verse order, counts and both texts against the bundled edition in the background. It lays out the opening Bismillah once above the other text at the beginning of each surah that has it. Al-Fatihah retains its numbered first ayah. At-Tawbah opens without a Bismillah heading. An unavailable, delayed or mismatched response uses the bundled copy. Native builds include all files. The hosted web app needs access to its own assets when first opened. It does not install an offline service worker.

Arabic text © 2007–2021 [Tanzil Project](https://tanzil.net), Uthmani script, Hafs numbering. Keep the bundled text and its notices unchanged. See the [terms of use](https://tanzil.net/docs/text_license) and the information button in the reader. The English translation is by Marmaduke Pickthall (1930). The reader uses [Amiri Quran](assets/Amiri-OFL.txt).

## Run the app

The project uses Flutter 3.38.9, Dart 3.10.8, Riverpod and Hive. Node 24 builds the web invitation. Run the following commands in the project directory.

```sh
flutter pub get --enforce-lockfile
flutter analyze --no-pub
flutter test --no-pub
npm ci --prefix invitation --ignore-scripts
npm run build --prefix invitation
flutter run -d chrome
```

## Build and distribute

The [build workflow](.github/workflows/checks.yml) checks formatting, analysis and tests, then builds the web app, a debug APK, an Android app bundle and an unsigned iOS app. It runs in GitHub Actions after the repository is pushed with Actions enabled. It does not publish anything.

### Web

Run the two npm steps above before building for web. They generate the optional web/invite directory. Test an invitation by opening the site with `#join=SQ2-1` after the slash. Only valid invitation links request the React bundle. The web invitation uses [Liquid Glass UI](https://github.com/bilalgursen/liquid-glass) with the [Skiper UI Apple play button](https://skiper-ui.com/v1/skiper3) by @gurvinder-singh02. The main app is Flutter. The quest detail sheet uses a Flutter adaptation of the same expanding button. Native builds need only Flutter.

```sh
flutter build web --release --no-web-resources-cdn --pwa-strategy=none
python3 -m http.server 3000 --directory build/web
```

Serve the contents of `build/web` at the root of an HTTPS site. For a subdirectory, add `--base-href /sidequest/` at build time. The web build includes its renderer and fonts. It requires a server to load. Browser storage is local to one browser profile and origin. Friends need access to the same hosted site to open its links.

### Android

Use JDK 17 and the Android SDK with platform 36. Build a test APK with `flutter build apk --debug`. For a release, configure a private upload key in the ignored `android/key.properties` with storeFile, storePassword, keyAlias and keyPassword. Use an absolute path for storeFile. Run `flutter build appbundle --release` and verify its signature before submitting it. Release builds do not use the debug key.

### iPhone and iPad

On macOS, install Xcode and CocoaPods. Run `flutter pub get`, then `flutter build ios --release --no-codesign` to check compilation. Open `ios/Runner.xcworkspace`, choose the developer team, confirm the bundle identifier and set up signing. Run `flutter build ipa --release` for an archive. Test on an iPhone before TestFlight.

Native builds share a code by default. To include a web link too, pass `--dart-define=SIDEQUEST_URL=https://your-host.example/` with the deployed app URL at build time. Codes are portable across platforms that use the same catalog. Keep existing entries in their current order to preserve shared codes.

## Before a public release

1. Confirm ownership of `cz.justak.sidequest` or replace it for both stores. The original Android source used `com.example.myapp`. A new application ID creates a separate app with separate storage. If you need to update an installed build, preserve the existing ID and signing identity. The Hive migration reads earlier data within the same installation.
2. Verify reminder permission denial, time zone changes, reboot, custom invites, sharing on iPad, large text and a real device upgrade. Reminders are local to Android and iOS and use the time zone at scheduling. Switch them off and back on after changing time zones.
3. Check the store privacy forms, signing, support contact, accessible hosting and redistribution rights. The upstream README mentions MIT but its checkout at 2a79fe6 does not include a LICENSE file.

## Sources

Based on [JustakCZ/Sidequest](https://github.com/JustakCZ/Sidequest) by Jusťák. The bundled typefaces use the SIL Open Font License. See [DM Sans](assets/DMSans-OFL.txt), [Manrope](assets/Manrope-OFL.txt) and [Amiri Quran](assets/Amiri-OFL.txt). See the [design notes](design/review.md) for the illustration brief and design references.

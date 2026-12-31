# Sidequest design review

The [Switchback](brand/README.md) symbol grew out of [three sketches](concepts/choices.png).

## Version 1.6

[Everyday](everyday.png) · [Islamic](phone.png) · [Dark mode](darkphone.png) · [Commands](commands.png) · [Undo](undo.png) · [Invitation](invite.png) · [Surahs](surahs.png) · [Reading](reader.png) · [Desktop](board.png) · [Everyday on desktop](everyday-desktop.png)

The old Board tab opened only Islamic activities. Everyday and Islamic now sit beside each other. The mountain and harbor scenes show which group of quests you are browsing. The library opens from the link below the carousel. Search and the Solo or Together filter apply to the current section.

On Islamic, **Read Qur’an** sits beside **Dhikr counter**. The surah list remembers where you stopped. Typing a reference opens the matching result, and the bookmark button narrows the list to saved ayahs.

| Design decision | Implementation |
| --- | --- |
| Hick’s law | Four labeled destinations. The daily deck shows six suggestions, with the rest behind Browse. |
| Fitts’s law | At least 44 logical pixels for primary taps, including the reader controls. Arrows provide an alternative to swiping. |
| Proximity | The topic, who can join, and actions stay on each quest. The bookmark sits beside its verse number. |
| Doherty threshold | The tab follows the finger with no delay and settles in 305 ms. The illustrated trail completes in 640 ms. Both animations can be interrupted. |
| Peak-end rule | A brief starburst marks completion. It ignores pointer events and respects Reduce Motion. |

Mobbin’s public guides on [tab bars](https://mobbin.com/glossary/tab-bar), [search bars](https://mobbin.com/glossary/search-bar) and [segmented controls](https://mobbin.com/glossary/segmented-control) informed the structure. The connected Mobbin screen search required a paid plan. All screenshots here show Sidequest.

Motion references include [Apple’s motion guidance](https://developer.apple.com/design/human-interface-guidelines/motion) and [Flutter’s scroll effects](https://docs.flutter.dev/cookbook/effects/parallax-scrolling). Find Skills surfaced [Flutter Animations](https://skills.sh/madteacher/mad-agents-skills/flutter-animations) and [Laws of UX](https://skills.sh/keysjoao/laws-of-ux-skills/laws-of-ux).

[IRL Sidequests’ group challenges](https://irlsidequests.com/quest/friend-group-challenge-circuit) and [friend activities](https://irlsidequests.com/ideas/side-quests-with-friends) inspired the captain rotation, photo hunt and skill exchange. [Girls’ Life](https://girlslife.com/life/327790/side-quests-for-one-last-summer-adventure/) inspired the local tourist idea. Instagram research was deferred.

## Version 1.4

The greeting and the [dhikr counter](dhikr.png) sit above the board. The counter remembers three independent counts and the selected phrase. It gives no points, has no target and shares nothing through invitations. Activity topics appear on cards and invitations. Progress is private.

The first six cards introduce Qur’an reflection, sharing food, remembrance, prayer, quiet giving and family time. Later suggestions include caring for a plant, welcoming a newcomer and helping a neighbor.

## Version 1.3 design history

The design pass follows [Unslop by Damir Sokolovsky](https://github.com/heydamir/unslop), licensed under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). The changes below adapt its visual review to Sidequest. The requested emphasis on glass and color informed the card material.

| Pass | Change |
| --- | --- |
| Spacing | Use 16 or 20 point insets in the deck and keep the main controls at least 44 points across. |
| Color | Each daily slot has a day and night tint. The action and selected position marker follow the activity color. |
| Icons | Use Cupertino symbols for the stats and controls. Move the painted compass into the empty Active screen. |
| Labels | Show the time limit before starting from details. The empty board describes what remains without assuming every quest was completed. |
| Type | Give the day and quest titles the same serif family. Keep body text and metadata between regular and semibold. |
| Layout | Present one to three activities at a time. Keep a single active card within reach on desktop. Pair rank progress with a dated weekly trail. |
| Controls | Underline the current filter. Show Undo for reset and give a full journal wipe a ten-second cancellation window. Keep arrows as an alternative to dragging. |
| Visuals | Keep Switchback, the mountain scene and all 24 objects. The illustrations are large enough to distinguish before reading a title. |
| Motion | Follow the swipe with the glass reflection. Remove overshoot from the tab selection and keep the reflection stationary under reduced motion. |

## Design decisions

| Review | Result |
| --- | --- |
| iOS HIG and Mobile iOS Design | Keep three labeled destinations within reach, give buttons 44 pt targets, preserve safe areas and add explicit control states. |
| SwiftUI Design Skill | Pair a Manrope title with compact DM Sans text. Apply the visual guidance to Flutter. |
| Anti AI Slop UI and Avoid AI Design | Let the illustration identify each activity. Use one primary action per card. |
| Frontend Design Deslop | Use the mountain panorama, winding S and painted objects to identify the app at a glance. See [the layout and palette](../DESIGN.md). |
| Unslop Writing in the earlier version | Keep the copy conversational. Give each activity an instruction someone could try today. |
| UI UX Pro Max | Its Liquid Glass, motion sensitivity and Flutter layout searches informed the control layer, motion fallback, semantics and layout constraints. Its general marketing-page suggestion did not fit a daily task list. |
| Apple Design | Check safe areas, legibility, controls, sheet dismissal, and both appearances. Remove the redundant second dismissal on the web invite. |
| Logo Design | Compare letterform, abstract and pictorial ideas. Review the marks in one ink, run the SVG audit and check small sizes. |
| Liquid Glass | Use the original GlassCard and GlassButton in the React invitation, with the matching UI SDK versions. |

## Accessibility and material

Apple’s [Layout, Visual hierarchy](https://developer.apple.com/design/human-interface-guidelines/layout) says “Differentiate controls from content.” [Materials, Liquid Glass](https://developer.apple.com/design/human-interface-guidelines/materials) says “Use Liquid Glass effects sparingly.” [Motion, Best practices](https://developer.apple.com/design/human-interface-guidelines/motion) says “Make motion optional.” Those principles informed the layout. The palette, illustration and exact sizes are Sidequest choices.

Every quest button accent is tested for at least 4.5 to 1 contrast with white. Artwork and glass vary with the backdrop.

The glass setting starts at 90%. It scales tint, blur, highlights, magnification and supported refraction. Text stays fully opaque. Settings persist in local storage. The app honors Flutter's reduced motion flag and offers solid controls in Settings. High contrast also selects solid controls. Flutter uses Liquid Glass Easy 5.0.0 for screen controls. On Impeller the lens can sample the backdrop directly. Skia and web use the lighter material with a painted rim and frost, without a per-frame screen capture. The invitation uses the separate browser WebGL2 renderer and can fall back to CSS. A valid link loads the optional React view. The Flutter editor remains available if the module fails or solid controls are enabled. No Apple-only framework is required.

## Interaction references

[Open UI](https://github.com/21ar/open-ui) publishes interaction references. The [Bevel selector](https://github.com/21ar/open-ui/blob/main/guides/references/1641945550/DESIGN.md) informed the featured illustration, neighboring previews and short spring. The [Duolingo toast](https://github.com/21ar/open-ui/blob/main/guides/references/1564132383/DESIGN.md) informed placement and contrast for the transient messages. Sidequest adds a recovery action for shuffle, leave and reset. All motion and gestures run in Flutter or in the existing web invitation. Reference recordings are excluded from the build.

Other visual references included [Bencho’s tab bar](https://bencho.dev/blocks/tab-bar), [Transitions.dev’s carousel](https://transitions.dev/transitions/carousel/), [Arc UI’s command palette](https://uiarc.dev/components/blocks/command-palette) and [Grainient’s smooth blends](https://grainient.supply/). The two full-bleed night scenes are original generated artwork. The site review also covered [HorizonX](https://horizonx.so), [affectUI](https://affectui.com) and [BoardUI](https://boardui.com).

| Interaction | Implementation and boundaries |
| --- | --- |
| Opening the app | A static web skeleton paints before Flutter starts. Both daily boards are built and laid out. The hidden deck does no painting and receives no focus or animation ticks. Local thumbnails cover cold image decodes. |
| Reading | Skeleton rows reserve space for the surahs or ayahs. The reader immediately uses its shared cache or bundled text. Concurrent readers share one pair of verification requests per surah. |
| Navigation | The palette is reachable by search button, ⌘K and Ctrl K. Arrow keys choose a row. Movement toward the submenu delays row changes by up to 245 ms. |
| Mobile | Flutter sheets and the web invitation have draggable handles. Reader and library routes use Cupertino navigation or Android Material routes with Flutter’s predictive back transitions. Hardware testing is required for system gestures and autofill suggestions. |
| Storage | The journal appears immediately and is saved to Hive in the background. Failed writes offer a retry. Each quest instance ID identifies its completion across launches. A short tap guard prevents activating the next card accidentally. There are no payments or remote accounts. |
| Typography | Tabular figures keep counters aligned. Two-line titles use measured word boundaries when space allows and invitation headlines use CSS text balancing. |

## Art and sources

The harbor and alpine scenes set the two boards apart. OpenAI image generation produced two more sets of six illustrations for 1.5. The outings sheet includes a camera, sundae, backpack, skates, bracelets and treasure chest. The community sheet includes a mosque, envelope, olive tree, groceries, flask and baklava. The app loads the illustrations locally.

- [Skiper UI Apple play button](https://skiper-ui.com/v1/skiper3) by @gurvinder-singh02. The web invitation adapts the React and Framer Motion source. The Flutter quest detail sheet adapts its expanding capsule. [Free-use attribution](../assets/Skiper-UI.txt).
- [Liquid Glass UI](https://github.com/bilalgursen/liquid-glass/tree/2107a389cc0afecacc98e94c3ebb935123eea4d9) by Bilal Abdullah Gürşen. Components and their engine are vendored unchanged. [Notices](../invitation/public/NOTICE.txt).
- [Liquid Glass Easy](https://github.com/AhmeedGamil/liquid_glass_easy) by Ahmed Gamil, MIT. Other libraries considered included [Flutter Liquid Glass](https://github.com/whynotmake-it/flutter_liquid_glass) and [Liquid Glass Widgets](https://github.com/sdegenaar/liquid_glass_widgets). Their newest releases required a newer Flutter SDK.
- [Unslop by Damir Sokolovsky](https://github.com/heydamir/unslop), CC BY 4.0. The original responsive layout and test reviews also drew on Flutter’s [responsive layout](https://skills.sh/flutter/agent-plugins/flutter-build-responsive-layout) and [widget tests](https://skills.sh/flutter/agent-plugins/flutter-add-widget-test) guides.

## Version 1.9

[Better Typography](https://github.com/jakubkrehel/skills/tree/46f3c57bdbdf8667df2722cd2ae8a2ea6fde9df6/skills/better-typography) informed heading spacing, variable weights, line height, truncation and the mobile review. The project skill is MIT licensed. Manrope and DM Sans are variable fonts from [Google Fonts](https://github.com/google/fonts/tree/main/ofl). Both use the SIL Open Font License. The three palettes come from the supplied Summit Glow, North Star and Violet Fold references. See [DESIGN.md](../DESIGN.md) for the colors and artwork workflow.

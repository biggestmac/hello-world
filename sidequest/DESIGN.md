# Sidequest

The Switchback symbol keeps its silhouette and takes the current mode’s colors. Each mode uses a single five-stop palette in both light and dark appearances. Active and Progress use graphite at night and pearl gray by day. Only the small topic label on an Active card keeps its original mode accent. The cards in each discovery mode keep the full palette.

| Mode | Palette | Light to dark |
| --- | --- | --- |
| Everyday | Summit Glow | #FFB45C · #FF7D14 · #B0502A · #33303C · #05070D |
| Islamic | North Star | #B9EC8A · #80CD66 · #3E9C55 · #176239 · #05231A |
| Impact | Violet Fold | #F5EBFF · #DBBCFF · #894DE3 · #492285 · #0D051F |
| Active and Progress | Graphite | #F4F5F7 · #D5D8DE · #81858D · #41444B · #111216 |

Use the light end for the active indicator at night, with a darker shade for controls on pale surfaces. The primary actions use #8D3814, #105832 and #6B32BE respectively so white button labels stay readable. Each board samples six tints of its own palette for card backgrounds.

The built-in artwork on cards, shortcuts and sheets uses a tonal map from the current palette. Shadows start at the darkest stop, midtones carry the mode color and highlights reach white. Preserve transparency around the artwork. Active and Progress use Graphite throughout. Keep uploaded photos in their original colors in the preview, Photo Journal and viewer.

The original gradient fields in `design/atmospheres.cjs` render at build preparation time. The WebP files are included. To regenerate the fields, run `node design/atmospheres.cjs` from the repository root with Node and Sharp available. The app does not require Node to display them.

## Reading and motion

Show all three boards directly in the tab bar. Keep the reader and dhikr tools in Islamic. The reader uses Amiri Quran for Arabic, a quiet background and a line that follows the current ayah. Avoid decorative motion around verses.

Match the deck angle to the drag distance, then settle on center. Give each new illustration a short spring as it enters. A treasure chest reveals the Everyday surprise. A single burst celebrates completion and leaves the next action available. Under Reduce Motion, go directly to the final state.

## Layout

Choose a quest by sliding between the illustrated cards. The central card has the only primary action. Tilt the neighboring cards away from it and let their edges peek into the phone viewport. A wider window exposes the previews in full. Keep the left and right controls visible for anyone who prefers to browse without dragging. Buttons on a card start a quest or open an invitation. Tapping the illustration opens the full text and the time limit.

The app icon is a winding S at the end of a trail, with a star for its destination. Seven linked points in Progress mark the week’s walk. Filtering keeps the board color. Moving a quest into Active switches its artwork to Graphite. The category and topic are always labels. App points stay in Progress. The dhikr counter stores separate counts locally and never changes XP or streaks.

Glass intensity starts at 90%. Use the same strength across the main controls, cards and invitation. Give the card a denser tint behind its text. Keep the moving surfaces cached and paint the highlight at scroll time. Honor the solid background setting and high contrast before applying the effect.

Manrope sets the day’s heading and activity titles. DM Sans sets labels and body copy. Amiri Quran sets the Arabic verses. Use proportional line heights, 1.42 for quest descriptions and 1.1 for display headings. Heading 27–58, quest 24–30, body 15–16, metadata 14. Keep touch areas at least 44 points. The detail sheet keeps full text accessible for long activities. Respect reduced motion, keep visible focus and retain a solid alternative to glass.

## Motion in 1.10

The sky lights up once when a mode opens. The sun rises above the peak, the star brightens above the aurora, or a highlight travels along the violet fold. The 2.2-second light pass is isolated from the illustration. High contrast and Reduce Motion suppress it.

Cards rise in a 570 ms sequence. Neighbors trail the center card by 16% of the duration. A drag or arrow action ends the entrance immediately. Artwork follows the drag with up to 18 points of horizontal motion. The Qur’an illustration stays upright. No entrance runs on a background board.

Selecting a tab animates its symbol. The flag responds to a change in active count. The week fills from Monday to Sunday and the rank meter eases to the saved XP total. Journal photos expand into the viewer with a shared identity based on the quest ID. The photo transition is disabled during zoom and under Reduce Motion.

## Deck and journal in 1.13

The deck is direct manipulation. The focused card moves 1:1 with the finger from the first frame, with no drag threshold. The page indicator follows the card nearest the center while the finger is down, so it always names the card that will land. The actions and the focused card change only once the motion settles. Neighbors recede into the board's own atmosphere: a strong veil on phones, where only an edge peeks, and a light one on wide windows, where the previews stay readable. Inactive page dots keep at least 3:1 contrast. The board header's New quest is a glass control, so the focused card holds the only filled action.

Icon-sized artwork on dark glass, up to 60 points, lifts its shadows one stop up the palette so its silhouette stays readable. Display headings shrink before they break inside a word at large text sizes.

Each journal page shows the photo at its own proportions, between 3:4 and 16:9, uncropped and unfiltered on neutral paper. A tall portrait stops at 58% of the window height, or 44% at large text sizes, so its date and title stay on screen. The date heads the page, the title follows in up to three lines, and a dot in the board color names the mode and topic. The page added by a completion says New page. The empty journal explains how to add the first page and links back to the quests. Before and after comparisons are in `design/ui-review`.

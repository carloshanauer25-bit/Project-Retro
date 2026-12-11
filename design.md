# Project Retro — Design Lock

Status: locked for Prototype 0.1. Governs SwiftUI UI only. Backend and architecture follow the project requirements and the brief.

## 0. Genre

**Genre: Loud.** One genre, never mixed. The home is the product: artwork-driven, themable, expressive, and built around the idea of a device you own rather than a launcher. Character, Atmosphere, Data, and Quiet are deliberately not mixed into the primary identity.

Surface modes vary by screen, which is allowed because they are jobs, not genres:

| Screen | Surface mode | Job |
|---|---|---|
| Home | Experience | Turn the app into the console |
| Library | Operate | Find, import, and organize games |
| Game details | Read | Look at the game and its files |
| Discover | Operate | Search, authorize sources, and download |
| Music | Experience | Play and control audio (0.1) |
| Settings | Operate | Change the device |
| Emulator player | Experience | Play (runtime not implemented) |

## 1. The one signature moment

Opening the app should feel like turning on a handheld: a 3DS-style touch menu with live artwork, embedded widget panels, and one-tap play. It should read as a dedicated console, not a grid of apps. One hero element per screen; the home hero is the featured game and the menu around it.

## 2. Color tokens

One background and one accent per theme. Every other color has a semantic role. No decorative gradients anywhere. Artwork and background images are user or theme content, not UI decoration. Body text must hit 4.5:1 against its background.

**Midnight (default)**

| Role | Hex |
|---|---|
| Background | `#0B0D12` |
| Surface | `#151922` |
| Primary text | `#F2F5F7` |
| Secondary text | `#9AA4B2` |
| Accent | `#5AC8FA` |
| Success | `#3DDC97` |
| Warning | `#FFC24B` |
| Error | `#FF6B6B` |

**Paper (light theme)**

| Role | Hex |
|---|---|
| Background | `#F4F1EA` |
| Surface | `#FFFFFF` |
| Primary text | `#16181D` |
| Secondary text | `#5B6270` |
| Accent | `#B8462C` |
| Success | `#276B4E` |
| Warning | `#85540C` |
| Error | `#A93232` |

Rules: themes are swappable without changing views; selection never relies on color alone; focus and pressed states use the accent plus a shape or opacity change.

## 3. Typography

One font family: SF Pro (system). One icon weight: SF Symbols `.medium`.

| Role | Style |
|---|---|
| Display | `largeTitle`, bold |
| Screen title | `title`, bold |
| Section | `title2`, bold |
| Card title | `headline`, semibold |
| Body | `body` |
| Secondary | `callout` |
| Metadata | `caption` |

Dynamic Type scales every role. No fixed pixel sizes for body copy; display styles may cap lines. No tracked-out ALL-CAPS eyebrow labels, no middle-dot meta strings, no spaced em-dash labels, no single-word color or italic headline gimmicks.

## 4. Spacing and geometry

Spacing scale: `4 / 8 / 16 / 24 / 32`. Use only these values.

Corner radius: one token, `18`, for cards, tiles, buttons, sheets, and artwork frames. Layouts may change size and spacing, not radius.

Layout spacing uses the scale: `16` for the 3DS layout, `8` for the dense Grid layout.

## 5. Motion

Interactive feedback uses a spring: `.spring(response: 0.35, dampingFraction: 0.75)`. Page and sheet transitions use SwiftUI defaults. One hero motion per screen; no animation that delays content. Respect `@Environment(\.accessibilityReduceMotion)`: disable parallax, celebration motion, and repeated animation; use immediate or simple fades.

## 6. Icon style

SF Symbols only, `.medium` weight, no emoji used as UI icons, no icon font. Tab symbols: `house`, `library`, `magnifyingglass`, `music.note`, `gamecontroller`, `gear`. Game placeholders use system monograms or initials, not icon fonts.

## 7. Voice

Three words: **Play your way.**

Example lines:

- Your library, one home.
- Import a game you own.
- Pick a layout. Make it yours.
- No core yet. The library is ready.
- Saved. Closed. Still there.

No system jargon, no exclamation marks, no all-caps labels.

## 8. Required states

**Empty** — one icon, one short line, one primary action, one secondary path. Library empty: "Your library is empty" / "Import a game you own" / primary "Import games". Home first run: "Your console is waiting" / same import action.

**Error** — what happened, why it matters, and a concrete action. Examples: "That file could not be copied." / "Try another file or check its storage." Action: "Try again" or "Choose another file". No raw error codes in the body.

**Win** — layout switched, game saved, or imported; one-line confirmation with subtle haptics. No confetti overload. Reduced motion: static confirmation only.

## 9. Screen map and hierarchy

- **Home:** header with clock, category pills, featured game, game grid, widget strip on 3DS. One hero: the featured game.
- **Library:** search, favorites filter, game grid, import action. One hero: the library itself.
- **Game details:** artwork, title, system, summary, play state, files, actions. One hero: the artwork.
- **Settings:** grouped sections for home, appearance, about, and data. One hero: the current configuration summary.

## 10. Pass 1 — compact plan and wireframes

Tokens above. Type roles above. Alignment: left-aligned reading columns, centered artwork inside tiles. One accent per theme. Flat surfaces.

Home, 3DS:

```text
┌────────────────────────────────────┐
│ Project Retro              14:32   │
│ Play your way.                     │
│ [All] [Recent] [Favorites]         │
│ ┌────────────────────────────────┐ │
│ │         CASE ART / PLACEHOLDER │ │
│ │   Featured game title          │ │
│ │   System · 12m played          │ │
│ │                       Open >   │ │
│ └────────────────────────────────┘ │
│ ┌────┐ ┌────┐ ┌────┐ ┌────┐       │
│ │art │ │art │ │art │ │art │       │
│ │title│ │title│ │title│ │title│     │
│ └────┘ └────┘ └────┘ └────┘       │
│ [clock] [playtime] [library stats] │
└────────────────────────────────────┘
```

Library:

```text
┌────────────────────────────────────┐
│ Library                  [+ Import]│
│ [Search__________] [Favorites]     │
│ ┌──────┐ ┌──────┐ ┌──────┐         │
│ │ art  │ │ art  │ │ art  │         │
│ │title │ │title │ │title │         │
│ └──────┘ └──────┘ └──────┘         │
│ ...                                │
└────────────────────────────────────┘
```

Game details:

```text
┌────────────────────────────────────┐
│ ←  Game title                     │
│ ┌────────────────────────────────┐ │
│ │          CASE ART              │ │
│ │   System · Region              │ │
│ └────────────────────────────────┘ │
│ Play   (no core yet / no file)    │
│ Files (1)                         │
│ Summary text                      │
│ [Add case art] [Mark played]      │
└────────────────────────────────────┘
```

## 11. Pass 2 — critique and changes

The first plan used six equal cards, a purple gradient, a dot-separated metadata line, a 12pt radius, and two accent colors. Changes:

- Replaced the equal card grid with a featured hero plus a 4-column 3DS grid; the Grid preset stays dense and equal.
- Removed all decorative gradients; artwork and theme content are the only color fields.
- Removed the dot-separated metadata line; system and playtime are separate lines.
- Raised the radius to the single 18 token.
- Reduced to one accent per theme; success/warning/error are semantic states only.
- Rewrote copy to the "Play your way" voice; removed all-caps labels and em-dash labels.
- Defined Empty, Error, and Win explicitly so no screen ships without them.

## 12. Artwork rule

Case art comes with the game from the store and is part of the game payload. Local imports can attach a case image. Artwork is content, not decoration. Missing artwork uses a typographic/system monogram on the surface color, never a gradient.

## 13. Accessibility and native adaptation

Dynamic Type, VoiceOver labels, 4.5:1 body contrast, reduce motion, one-handed thumb reach, no color-only meaning, safe areas, native iOS conventions. Screens stay single-job.

## 14. Out of scope for 0.1

Emulation runtime, site-specific source adapters/extraction, save-state capture/execution, advanced widget customization beyond add/remove/reorder, and user-defined layouts. Core interfaces, the JSON catalog/download flow, local music playback, save-state storage/UI, and the add/remove/reorder editor are built; play is not possible without runtime/cores.
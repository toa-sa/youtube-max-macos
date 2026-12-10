# Mac UI Redesign + Download Resilience — Implementation Plan

> For agentic workers: this plan is executed natively in this session. Steps use `- [ ]`.

**Goal:** Ship YouTube Max 1.2 with the approved three-pane Mac UI and a download path that degrades gracefully instead of failing when a format selector stops matching.

**Architecture:** Keep the existing AppModel/DownloadEngine. Replace the view layer with a 232pt sidebar, a 56pt custom header, a queue-first content area and a 296pt inspector. Add a Settings window, a MenuBarExtra quick capture, a ⌘K command palette, and dock badge. In the engine, retry once with the safest selector when yt-dlp reports "Requested format is not available".

**Tech Stack:** SwiftUI (macOS 14+), existing yt-dlp/ffmpeg pipeline, no new dependencies.

**Spec:** `docs/design/2026-12-10-mac-ui.md`

## Global Constraints

- Colours only from `ToaColor`; page `#F2F3EF`, card/surface `#FAFAF7`, no pure white surface in light mode.
- Cairo for Arabic, Montserrat for Latin and digits; Latin digits only.
- RTL layout; sidebar right, inspector left; paths and URLs isolated LTR.
- Glass/material only on chrome (header, sidebar, palette, floating panels).
- No behaviour change to profiles or yt-dlp arguments except the retry fallback.
- Never hide or redraw the TOA symbol.

## Review Focus

- Site changes its format list (X drops `http-*`, YouTube drops `avc1`): the download must still finish through a fallback, or fail with a readable Arabic reason.
- yt-dlp is older than 90 days: the app must surface update guidance instead of silently failing.
- Long Arabic titles and Latin paths: no clipped text, ellipsis only where the row is a list row.
- Empty states and dark mode: every screen readable in both appearances.
- Missing tools: the app must stay usable and say exactly what is missing.

---

### Task 1: Theme and fonts

**Files:** `Sources/ToaColor.swift`, `Sources/Brand.swift`, `Resources/Fonts/Montserrat*.ttf`, `build.sh`

- [ ] Set light `background` to `#F2F3EF` and `surface` to `#FAFAF7`.
- [ ] Add Montserrat variable font + OFL to Resources/Fonts; register in `TOAFont.register()`.
- [ ] Add `TOAFont.latin(_:_:)` and `TOAFont.num(_:_:)` helpers.
- [ ] Add type tokens: 9.5, 10.5, 12, 13, 21, 30.

### Task 2: Shell (App.swift)

**Files:** `Sources/App.swift`, `Sources/Model.swift`

- [ ] AppModel: add `showPalette`, `sidebarVisible`, `inspectorVisible`.
- [ ] Window: min 1000×640, default 1200×760; flat ivory background (no texture image).
- [ ] Header 56: traffic-light inset, conditional paste field, primary download, palette button, inspector toggle.
- [ ] Sidebar 232: brand header, queue/library rows with counts, destinations (open folder), settings (opens Settings scene), bottom tool state + version + path.
- [ ] Settings scene, MenuBarExtra quick capture, commands with shortcuts (⌘K, ⌥⌘V, ⌘⇧F, ⌘⇧R, ⌘⌥S, ⌘⌥I).
- [ ] Drop URLs on the window: inspect and focus queue.

### Task 3: Queue + empty state

**Files:** `Sources/QueueView.swift` (new), remove `NewDownloadView.swift`

- [ ] Filter segmented control (الكل / قيد التنزيل / جاهز).
- [ ] Active rows: 64 thumb, title, meta, thin gold bar, ring, cancel; selected row gold tint + 2.5 start-edge bar.
- [ ] Done rows: 52×30 thumb, title, meta, state, play.
- [ ] Empty state: symbol, 30pt headline, 660×66 gold field, platform chips, defaults line, recent two rows.
- [ ] Ring component driven by job progress.

### Task 4: Inspector

**Files:** `Sources/InspectorView.swift` (new), remove `OptionsCard.swift`

- [ ] Preview 150, title, platform/channel/duration/views.
- [ ] Gold hairline.
- [ ] Format tiles 2×2, quality chips, speed pills.
- [ ] Folder line and CTA (start download for inspected video, open for selected done job).
- [ ] Hidden when nothing is selected and no inspected video.

### Task 5: Library + Settings

**Files:** `Sources/LibraryView.swift`, `Sources/SettingsView.swift`

- [ ] Library: `Table` with title/platform/format/quality/state/date, search field, multi-select, open/reveal/retry actions.
- [ ] Settings window: tabs عام / الأدوات / الخصوصية; folder picker; yt-dlp version + update command; tools table; privacy text; version.

### Task 6: Command palette

**Files:** `Sources/CommandPalette.swift` (new)

- [ ] Sheet overlay with search, grouped actions, keyboard navigation, `esc` close.
- [ ] Actions call AppModel (paste+inspect, download, folder, tools, settings, toggle sidebar/inspector).

### Task 7: Download resilience

**Files:** `Sources/DownloadEngine.swift`, `README.md`, `tools/format-check.sh` (new)

- [ ] Engine: on "Requested format is not available", retry once with `bv*+ba/b` (video) or `ba/b` (audio), reporting "إعادة المحاولة بصيغة بديلة".
- [ ] Surface yt-dlp version in Settings; add README "التحديث" section (brew upgrade yt-dlp) and why.
- [ ] Add `tools/format-check.sh` that verifies selectors resolve on sample YouTube/X URLs.
- [ ] Dock badge updates with active progress.

### Task 8: Build, verify, ship

**Files:** `build.sh`, `README.md`

- [ ] Build with `./build.sh`; fix warnings/errors.
- [ ] Launch, screenshot light and dark for queue, empty, library, settings, palette; check no clipped text.
- [ ] End-to-end: X URL downloads in Apple-MP4; capped YouTube works; MKV/M4A unchanged.
- [ ] Install to `/Applications`, commit as Turki, push, release 1.2 with zip.

### Task 9: Identity skill

**Files:** `toa-brand-identity/.agents/skills/toa-mac-design/SKILL.md`

- [ ] Write the skill from the approved design: shell, sizes, type table, colours, RTL, shortcuts, palette, states, anti-patterns, checklist, SwiftUI snippets.
- [ ] Branch `identity/toa-mac-design`, commit as Turki, open PR.

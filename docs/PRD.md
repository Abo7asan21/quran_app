# Quran App (Flutter) — PRD & Technical Specification

Oct 7, 2026 · @Ayman Rabeea

## 0. Context & Assumptions

This PRD rewrites the existing prototype as a production Flutter app for iOS, Android and tablets, Arabic-first, built offline-first. Where the existing project gives a decision, it is kept; everything else follows industry practice from Quran.com, Tarteel and Ayah.

| Area | Decision carried over | Source |
| --- | --- | --- |
| Working name | Mishkat (مِشكاة) — temporary | Existing project |
| Riwayah | Hafs ʿan ʿĀṣim first; Warsh and others later | Existing project |
| Scope | Reading, tafsir, listening, memorization with recitation checking, YouTube recitation reels, Quranic research platform | Existing project |
| Tafsir & research content | Licensed from hodaalquran.com (Hawza al-Huda for Islamic Studies) | Written permission held |
| Audio | Trusted external reciter sources, streamed and cached in-app | Existing project |
| Platforms | iPhone, Android, tablets + a web admin panel | Existing project |
| Prototype | HTML mockup: Home, Surah reader, Quran index, Khatma tracker, Daily Ayah | Existing project |
| Cost | No paid service or hosting without explicit cost approval | Existing project |

**Out of scope for v1:** user-generated public content, social feeds, monetization, and any riwayah other than Hafs.

**Open questions**

- [ ] Final product name and bundle IDs before store submission
- [ ] Exact scope of the Hawza al-Huda licence: offline bundling allowed, or online-only?
- [ ] Will the black-and-gold Maa AlQuran identity carry over, or does the app get its own brand?

## 1. Executive Summary & Product Vision

**Vision:** the most trustworthy Arabic-first Quran companion — one app to read, understand, listen to and memorize the Quran, fully usable offline, with scholarly tafsir from a named, credible source.

**Value proposition**

- **Authentic text:** a pixel-exact Madinah Mushaf (KFGQPC glyph fonts), verified against Tanzil, never OCR or hand-typed.
- **Scholarly depth:** licensed Hawza al-Huda tafsir and research, shown next to the ayah, not buried in a web view.
- **Offline by default:** text, translations and tafsir ship in the app; audio downloads per surah or per reciter.
- **Memorization that checks you:** hide-and-reveal, loop ranges and on-device recitation checking.
- **Calm and fast:** cold start under 1.5 s, 60 fps page turns, no ads, no dark patterns.

### Target audience

| Persona | Who | Primary jobs | Must not fail at |
| --- | --- | --- | --- |
| Daily reader | Adult Arab Muslim, reads a page or wird each day | Resume last page, daily goal, khatma | Instant resume, correct Mushaf rendering |
| Hafiz / student | Memorizing or revising with a teacher | Loop an ayah range, hide text, self-test | Precise loop timing, recitation feedback |
| Learner of meaning | Wants tafsir and word meanings | Tap ayah → tafsir, word-by-word, notes | Readable tafsir, offline access |
| Researcher | Student of Islamic studies | Root search, cross-references, research articles | Accurate search, citable sources |
| Listener | Commuter, driver, elderly user | Background audio, lock-screen controls, sleep timer | Gapless playback, no crashes in background |
| Non-Arabic speaker (secondary) | Muslim learning Arabic | Translation + transliteration | Clear RTL/LTR mixing |

### Success metrics (first 6 months after launch)

| Metric | Target |
| --- | --- |
| Crash-free sessions | ≥ 99.7% |
| Cold start (mid-range Android) | < 1.5 s to last-read page |
| Day-30 retention | ≥ 25% |
| Users with an active reading goal | ≥ 35% of weekly actives |
| Store rating | ≥ 4.7 |
| Offline sessions working with no errors | 100% of core reading flows |

## 2. Detailed Feature Requirements (MoSCoW)

Must = blocks launch · Should = v1.x within 3 months of launch · Could = nice-to-have, roadmap · Won't = explicitly not now.

### 2.1 Reading Experience

| ID | Requirement | Priority | Acceptance criteria |
| --- | --- | --- | --- |
| R-01 | Mushaf page view: 604-page Madinah Mushaf rendered with KFGQPC per-page glyph fonts (QPC V2/V4) | Must | Every page matches the printed Mushaf line-for-line; swipe RTL; 60 fps |
| R-02 | List / verse view: ayah cards with Uthmani text, translation and tafsir toggles | Must | Switch from page to list keeps the same ayah in view |
| R-03 | Tap-and-hold an ayah → action sheet (play, tafsir, translation, bookmark, note, share, copy) | Must | Works in both views; ayah highlighted while sheet is open |
| R-04 | Full tashkeel and Uthmani marks (waqf signs, sajdah, rub‘ el-hizb) | Must | No dropped or misplaced marks vs. Tanzil Uthmani text |
| R-05 | Plain (imla'i) text toggle for copy/share and search display | Must | Copy gives clean Unicode with optional reference line |
| R-06 | Surah headers, basmalah, juz/hizb/page markers in margins | Must | Markers match Mushaf metadata |
| R-07 | Font size slider (list view) and zoom/landscape two-page spread (tablet) | Must | Tablet landscape shows facing pages |
| R-08 | Tajweed colour-coded Mushaf | Should | Toggle; colour key in settings |
| R-09 | Word-by-word tap: meaning, root, morphology | Should | Tap word in list view → bottom sheet |
| R-10 | Indo-Pak and Warsh scripts | Could | Ships as downloadable script packs |
| R-11 | Night auto-dim and keep-screen-on while reading | Should | Screen never sleeps on the reader route |

### 2.2 Audio & Recitation

| ID | Requirement | Priority | Acceptance criteria |
| --- | --- | --- | --- |
| A-01 | Ayah-by-ayah playback with live ayah highlight in both views | Must | Highlight drift < 100 ms |
| A-02 | Background playback + lock-screen / Control Center / Android media notification | Must | Survives app backgrounding and screen lock for a full surah |
| A-03 | Reciter catalogue (≥ 15 Hafs reciters at launch), per-reciter streaming | Must | Reciter switch keeps current ayah |
| A-04 | Downloads per surah / juz / whole Quran, with size shown before download | Must | Resumable; works on cellular only if the user allows it |
| A-05 | Repeat: single ayah N times, range A–B N times, surah loop, delay between repeats | Must | Counter visible; exact boundaries |
| A-06 | Playback speed 0.5×–2× and sleep timer | Must | Pitch preserved |
| A-07 | Auto-scroll / page-turn following the recitation | Must | Turns page at the first ayah of the next page |
| A-08 | Gapless surah-level files with word timing (where available) | Should | Word-level highlight for supported reciters |
| A-09 | Audio cache size limits and management screen | Should | User sees and deletes per reciter |
| A-10 | CarPlay / Android Auto | Could | — |

### 2.3 Search & Navigation

| ID | Requirement | Priority | Acceptance criteria |
| --- | --- | --- | --- |
| S-01 | Jump to surah, ayah, juz, hizb, page — index screen + quick “go to” | Must | Any target in ≤ 2 taps |
| S-02 | Full-text Arabic search, diacritic-insensitive, alef/ya/ta-marbuta normalised | Must | “الرحمن” finds all forms; results < 150 ms offline |
| S-03 | Fuzzy Arabic search (typo-tolerant, partial words) | Must | Ranked by match quality; highlights matched span |
| S-04 | Translation search (per installed language) | Must | Offline, FTS-backed |
| S-05 | Root search (جذر) with derived-word list | Should | Uses Quranic Arabic Corpus morphology |
| S-06 | Search inside tafsir and research articles | Should | Separate tab in results |
| S-07 | Voice search (“which ayah is this?”) | Could | On-device ASR shared with memorization |
| S-08 | Topic index (mawdu‘i) | Could | Sourced from licensed data |

### 2.4 Translations, Tafsir & Transliteration

| ID | Requirement | Priority | Acceptance criteria |
| --- | --- | --- | --- |
| T-01 | Hawza al-Huda tafsir per ayah, Arabic, offline (if licence allows) | Must | Opens in a sheet; paragraph-level font control |
| T-02 | Classical Arabic tafsir packs (e.g. Al-Muyassar, Ibn Kathir, Al-Sa'di) as downloads | Must | Download size shown; works offline after |
| T-03 | Translations: English (Sahih International) bundled; 20+ languages downloadable | Must | Up to 3 shown at once under each ayah |
| T-04 | Transliteration (Latin) toggle | Should | Per-ayah, below translation |
| T-05 | Expandable footnotes in translations | Should | Inline tap expands |
| T-06 | Research platform: articles linked to ayat, browsable by surah and topic | Should | Content managed in the web admin |
| T-07 | Asbab al-nuzul and cross-reference ayat | Could | — |

### 2.5 Personalization

| ID | Requirement | Priority | Acceptance criteria |
| --- | --- | --- | --- |
| P-01 | Last read position (auto-saved), resume on launch | Must | Restored within 1 ayah |
| P-02 | Bookmarks (ayah and page), multiple colours/folders | Must | — |
| P-03 | Personal notes per ayah, rich text, searchable | Must | Offline, exported in backup |
| P-04 | Tags / collections | Should | — |
| P-05 | Khatma planner and reading goals (pages, juz or time per day), streaks | Must | Local reminders; catch-up plan if a day is missed |
| P-06 | Memorization tracker: hifz progress map by page/surah, review schedule (spaced repetition) | Should | Next-review queue on Home |
| P-07 | Memorization mode: hide text, reveal by word/ayah, self-grade | Should | — |
| P-08 | Smart recitation checking: user recites, app marks missed or wrong words | Should | On-device or self-hosted model; no audio leaves the device without consent |
| P-09 | Optional account + cloud sync across devices | Should | Anonymous by default; sign-in with Apple/Google |
| P-10 | Local backup / restore to file | Must | Works with no account |
| P-11 | Reading stats dashboard | Could | — |

### 2.6 Daily Islamic Tools

| ID | Requirement | Priority | Acceptance criteria |
| --- | --- | --- | --- |
| D-01 | Daily Ayah card on Home + optional widget | Must | Carried over from prototype |
| D-02 | Prayer times (offline calculation, selectable method and madhab, Jaʿfari supported) | Should | Matches reference timetables ± 1 min |
| D-03 | Adhan notifications with selectable adhan audio | Should | Fires reliably with app killed (iOS 64-notification limit handled) |
| D-04 | Qibla compass with calibration prompt | Should | ± 3° with calibrated sensor |
| D-05 | Daily adhkar and du‘a from the Quran | Could | — |
| D-06 | Hijri calendar | Could | — |

### 2.7 Media — YouTube Recitation Reels

| ID | Requirement | Priority | Acceptance criteria |
| --- | --- | --- | --- |
| M-01 | Vertical reels feed of curated recitation videos (incl. Maa AlQuran channel) | Should | Curated in admin; uses official YouTube player, no downloading |
| M-02 | Each reel linked to its surah/ayah range — “Open in Mushaf” | Should | — |

### Won't (this release)

- Public comments, social feed or user-generated reels
- Ads or paid tiers
- AI-generated tafsir or chat answers about the Quran

## 3. Flutter Technical Specifications & Architecture

Recommendation: feature-first Clean Architecture, Riverpod 3 with code generation, Drift (SQLite + FTS5) as the single local store, and just\_audio + audio\_service as the audio engine. The app reads only from the local database; the network fills that database, never the UI directly.

&#91;embedded content: layer architecture · 3 layers, 4 stores\]

Screens never call the network; the data layer fills the local stores and the UI streams from them.

### 3.1 Architecture — feature-first Clean Architecture

Each feature owns three layers; shared code lives in `core/`. Dependencies point inward only: presentation → domain ← data.

| Layer | Contains | Rules |
| --- | --- | --- |
| Presentation | Screens, widgets, Riverpod notifiers | No SQL, no HTTP; reads state via providers |
| Domain | Entities (`Ayah`, `Page`, `Bookmark`), repository interfaces, use cases | Pure Dart, 100% unit-testable, no Flutter imports |
| Data | Drift DAOs, remote sources (Dio), DTOs, mappers, repository impls | Only layer that touches disk or network |

```
lib/
  app/                # bootstrap, router (go_router), theme, l10n
  core/               # db/, network/, audio/, error/, utils/, design_system/
  features/
    mushaf/           # page view, glyph font loading
    reader/           # list/verse view, ayah actions
    audio/            # player UI, reciters, downloads
    search/
    tafsir/           # tafsir + translations + research articles
    library/          # bookmarks, notes, tags, last read
    goals/            # khatma, streaks, hifz tracker
    memorize/         # hide/reveal, recitation check
    prayer/           # times, adhan, qibla
    reels/
    settings/
      <feature>/{data,domain,presentation}/
```

### 3.2 State management — Riverpod 3 (recommended over BLoC)

| Criterion | Riverpod 3 | BLoC |
| --- | --- | --- |
| Boilerplate | Low with `@riverpod` codegen | High (events, states, blocs) |
| Async data from DB streams | `StreamProvider` / `AsyncNotifier` native | Needs manual stream subscriptions |
| Dependency injection | Built in; overrides for tests and flavors | Needs get\_it or RepositoryProvider |
| Fine-grained rebuilds (one ayah highlight) | `select` per ayah — only that widget rebuilds | Possible but more wiring |
| Offline persistence of state | Experimental built-in offline support | External |
| Team learning curve | Moderate | Moderate–high |

Why: the reader has thousands of small reactive pieces (current ayah, highlight, bookmark state per ayah). Riverpod's `family` + `select` keeps rebuilds to the one ayah that changed, which protects 60 fps during playback. BLoC remains a valid choice for a large team that wants strict event logs.

### 3.3 Local database — offline-first with Drift (SQLite)

**Choice: Drift on SQLite, with FTS5 for search.** Original Isar is no longer maintained and its community forks are young; Hive suits key-value settings only. Quran data is relational (surah → ayah → word, page → line → word) and search-heavy, which is SQLite's strength.

Two databases, so content can be replaced without touching user data:

| Database | Contents | Shipped how | Writable |
| --- | --- | --- | --- |
| `content.db` | Surahs, 6,236 ayat (Uthmani + imla'i + normalised), words, page/line layout, juz/hizb/sajdah metadata, bundled English translation, FTS5 index | Pre-built at CI, bundled in assets, copied on first launch (\~25–40 MB) | Read-only; versioned, replaced on update |
| `packs/*.db` | Extra translations, tafsir books, word-by-word, morphology | Downloaded on demand, checksummed, attached with `ATTACH DATABASE` | Read-only |
| `user.db` | Bookmarks, notes, tags, last read, goals, hifz progress, downloads registry, sync queue | Created on device | Read/write; migrations via Drift `schemaVersion` |
| `shared_preferences` | Theme, font size, selected reciter | — | Small settings only |

Key rules:

- Search column stores text with tashkeel stripped and alef forms, ya/alef maqsura and ta marbuta normalised; FTS5 with a trigram tokenizer gives fuzzy and partial matches.
- User data references ayat by `(surah, ayah)` and pages by number — never by internal row IDs — so content updates never break bookmarks.
- Sync (Phase 3): `user.db` writes go to an outbox table; last-write-wins per record with `updated_at`, synced when online.

### 3.4 Audio engine

**Stack:** `just_audio` (playback) + `audio_service` (background, lock screen, notification) + `audio_session` (interruptions, ducking).

| Concern | Design |
| --- | --- |
| Source types | Per-ayah files (EveryAyah-style) or per-surah gapless files with timing tables (Quran.com-style) |
| Playlist | A playlist of ayah files via `setAudioSources`, or one surah file with `ClippingAudioSource` for ranges |
| Highlight sync | Per-ayah: `currentIndexStream` → ayah key. Per-surah: `positionStream` (throttled to 50 ms) binary-searched against the ayah/word timestamp table |
| Repeat / loop | A `RepeatController` in the domain layer owns counters; it rebuilds the source on boundary, never relies on player `LoopMode` alone, so ranges and N-repeats are exact |
| Streaming + caching | `LockCachingAudioSource` caches while streaming; explicit downloads go to app documents via `background_downloader` and are registered in `user.db` |
| Resolution order | Downloaded file → cache → stream; offline with no file shows a clear “download needed” state |
| Background | `audio_service` handler runs in the main isolate; iOS `audio` background mode; Android foreground service with media notification |
| Interruptions | Pause on calls / other audio; resume policy per user setting |

### 3.5 Recommended packages

| Area | Package | Purpose |
| --- | --- | --- |
| State | `flutter_riverpod`, `riverpod_annotation`, `riverpod_generator` | State + DI |
| Routing | `go_router` | Deep links (`/surah/2/255`, `/page/50`) |
| Database | `drift`, `drift_flutter`, `sqlite3_flutter_libs` | SQLite + FTS5 |
| Models | `freezed`, `json_serializable` | Immutable entities, DTOs |
| Network | `dio`, `connectivity_plus` | API calls, retries, online state |
| Audio | `just_audio`, `audio_service`, `audio_session` | Playback, background, focus |
| Downloads | `background_downloader` | Resumable background downloads |
| Files | `path_provider`, `crypto` | Storage paths, checksums |
| Localization | `flutter_localizations`, `intl` (ARB files) | Arabic-first UI, RTL |
| Fonts | Bundled assets + `google_fonts` (UI only) | Mushaf fonts always bundled or downloaded, never Google Fonts at runtime |
| Lists | `scrollable_positioned_list` | Jump to any ayah in long surahs |
| Notifications | `flutter_local_notifications`, `timezone` | Goals, adhan |
| Prayer times | `adhan` | Offline calculation (methods incl. Jaʿfari / Tehran) |
| Qibla / sensors | `flutter_compass` or `flutter_qiblah`, `geolocator` | Heading + location |
| Memorization ASR | `sherpa_onnx` or `whisper` bindings (on-device) | Recitation checking |
| Reels | `youtube_player_iframe` | Official embedded player |
| Sharing | `share_plus`, `screenshot` | Share ayah as image |
| Telemetry | `firebase_crashlytics`, `firebase_analytics` (opt-in) | Crash and usage metrics |
| Testing | `mocktail`, `patrol`, `alchemist` | Unit, integration, golden tests |

Pin all versions in `pubspec.lock`; run `flutter pub outdated` monthly. Re-check each package's maintenance before Phase 1 kickoff.

### 3.6 Non-functional requirements

| NFR | Target |
| --- | --- |
| Cold start to last-read page | < 1.5 s on a mid-range Android (e.g. 4 GB RAM) |
| Page turn | 60 fps; pre-render ±2 pages |
| Search latency (offline) | < 150 ms |
| App size (store download) | < 60 MB; everything else on demand |
| Memory while reading | < 250 MB |
| Accessibility | Screen reader labels per ayah, dynamic type, contrast AA |
| Privacy | No account required; analytics opt-in; recitation audio processed on device |
| Minimum OS | iOS 15, Android 8 (API 26) |

## 4. UI/UX & Arabic Typography Requirements

The Quran text is rendered with the King Fahd Complex (KFGQPC) fonts and is never subject to UI font scaling rules, system font substitution or auto-translation. UI chrome uses a separate Arabic UI font.

### 4.1 Fonts

| Use | Font | Notes |
| --- | --- | --- |
| Mushaf page view | KFGQPC QPC V2 (or V4 with tajweed colours) — one font per page, 604 files | Text is stored as glyph codes per word; the app loads the page's font lazily and caches it. Exact line breaks match the print Mushaf |
| List / verse view | KFGQPC Uthmanic Script HAFS (Unicode) | Full Uthmani marks; needs `fontFeatures` ligatures enabled |
| Surah names | KFGQPC surah-name ligature font | One glyph per surah name |
| Tafsir & research body | Amiri or Noto Naskh Arabic | Long-form readability |
| UI (menus, buttons) | Tajawal or IBM Plex Sans Arabic | Matches existing brand (Tajawal) |
| Latin (translations) | Inter or Noto Sans | Paired x-height with Arabic UI |

Rendering rules:

- Bundle the Unicode Hafs font and page 1–20 glyph fonts; download the other pages' fonts on first use (≈ 30–60 KB each) and register them with `FontLoader`.
- Set `textScaler` to a custom slider for Quran text, independent of system scale, so page layout never reflows in page view.
- Never let `Text` fall back to a system font for Quran text: verify every glyph with a golden test per page (604 goldens in CI).
- Line height ≥ 1.9 for Uthmani text so stacked diacritics do not clip.

### 4.2 RTL & localization

- Arabic is the default locale; English UI ships at launch; more locales via ARB files.
- Use `Directionality` and `EdgeInsetsDirectional` / `AlignmentDirectional` everywhere — a lint rule bans non-directional padding.
- Mushaf swipe direction is RTL regardless of UI locale (page 1 on the right).
- Mixed content (Arabic ayah + English translation) renders each block in its own `Directionality`; ayah numbers use Arabic-Indic digits (١٢٣) in Arabic UI.
- Icons that imply direction (back, next, play-next) mirror in RTL; media play icons do not.

### 4.3 Themes & reading comfort

| Theme | Background | Text | Use |
| --- | --- | --- | --- |
| Light | #FFFFFF | #1A1A1A | Default |
| Sepia (Mushaf paper) | #F5F0E8 | #2B2118 | Long reading; matches existing brand cream |
| Dark | #0A0A0A | #E8E2D6 with gold accents #C9A84C | Matches Maa AlQuran identity |
| Night / eye-protection | #000000 (OLED) | Warm #D9C9A3, reduced blue | Night reading; optional brightness cap |

- Theme follows system by default; schedule option (sepia by day, night after Maghrib).
- Font size: 5 steps in list view (Quran text 22–40 pt); page view uses zoom.
- Ayah highlight colour per theme with ≥ 3:1 contrast against the page.
- Haptics on page turn and bookmark (toggle).

### 4.4 Key screens (from the prototype, extended)

Home (continue reading, daily ayah, goal progress, next hifz review) · Mushaf · Verse reader · Quran index (surah / juz / page tabs) · Player (mini + full) · Search · Tafsir sheet · Library (bookmarks, notes, tags) · Khatma & goals · Memorize · Prayer & Qibla · Reels · Settings & downloads.

## 5. Data Sources & APIs

Build `content.db` at CI time from open datasets, and use live APIs only for optional packs, audio and sync. The Quran.com API is now the Quran Foundation API: it requires OAuth2 client credentials, and the token must be fetched server-side — so the app needs a small proxy (a cost item to approve).

| Source | What it provides | Use in app | Access / licence | Priority |
| --- | --- | --- | --- | --- |
| [Tanzil.net](https://tanzil.net/download/) | Verified Uthmani and simple Quran text, metadata (juz, hizb, sajdah, page) | Canonical text in `content.db`; checksum source of truth | Free with attribution; text must not be altered | Must |
| [Quranic Universal Library (QUL)](https://qul.tarteel.ai/) | QPC V2/V4 page fonts + glyph layouts, word-by-word, surah-name fonts, ayah/word timing for reciters, many translations and tafsir | Mushaf layout and fonts; timing tables; packs | Free downloads; check per-resource licence | Must |
| [Quran Foundation Content API v4](https://api-docs.quran.foundation/docs/quickstart) | Chapters, verses, translations, tafsir, recitations with timestamps | Live catalogue of translations/reciters; fills gaps not bundled | OAuth2 client credentials, server-side token; request access | Should |
| [EveryAyah.com](https://everyayah.com/recitations_ayat.html) | Per-ayah MP3s for 50+ reciters (`/data/<reciter>/SSSAAA.mp3`) | Ayah-by-ayah streaming and downloads | Free; mirror or proxy recommended for reliability | Must |
| Quran.com audio CDN (via QF API) | Per-surah gapless audio with word timings | Word-level highlight (A-08) | Through the API terms | Should |
| [Quranic Arabic Corpus](https://corpus.quran.com/download/) | Morphology, roots, lemmas per word | Root search (S-05), word details (R-09) | GPL — use as data, attribute | Should |
| hodaalquran.com (Hawza al-Huda) | Tafsir and research articles | T-01, T-06 | Written permission held; confirm offline/bundling scope | Must |
| [KFGQPC fonts](https://fonts.qurancomplex.gov.sa/) | Official Hafs Uthmanic fonts | List view text | Free for use; do not modify | Must |
| `adhan` (Dart) | Prayer-time calculation | Offline D-02 | MIT | Should |
| YouTube Data API v3 | Video metadata for reels | Admin curation only, not called from the app | Free quota | Should |

### Backend (minimal, for cost approval)

| Component | Purpose | Suggested option |
| --- | --- | --- |
| API proxy | Holds QF client secret, caches responses, serves pack manifests | Cloudflare Workers or a single small VPS |
| Pack & font storage + CDN | Translation/tafsir packs, page fonts, mirrored audio | Cloudflare R2 (no egress fees) or Bunny CDN |
| Web admin panel | Manage research articles, reels list, daily ayah, Hawza al-Huda content imports | Flutter Web or Next.js + Supabase |
| Auth + sync (Phase 3) | Optional accounts, bookmarks/notes sync | Supabase or Firebase |

All of the above has a free or low tier; exact monthly costs to be quoted before anything is provisioned.

### Data pipeline

1. A CI job downloads Tanzil text + QUL layouts, verifies checksums, and builds `content.db` with FTS5 indexes.
2. A text-integrity test compares every ayah against Tanzil; any diff fails the build.
3. Packs are built the same way, versioned (`pack_id`, `version`, `sha256`) and published to the CDN with a manifest.
4. The app checks the manifest at most once a day and downloads updates on Wi-Fi.

## 6. Development Roadmap & Milestones

Four phases over about 30 weeks with a team of 2 Flutter engineers, 1 designer and a part-time QA; each phase ends at a gate that must pass before the next starts.

&#91;embedded content: roadmap · 4 phases, 30 weeks\]

Phases are shown as equal bands, not to scale; weeks are counted from kickoff.

### Phase 0 — Foundation (weeks 1–3)

- Repo, flavors (dev/staging/prod), CI (lint, tests, build), Crashlytics
- Design system: tokens, 4 themes, RTL components, Arabic typography
- Content pipeline: `content.db` built and verified from Tanzil + QUL
- **Gate:** text-integrity test passes for all 6,236 ayat; app shell boots in < 1.5 s

### Phase 1 — MVP Reader (weeks 4–11)

- Mushaf page view (R-01, R-04, R-06), verse view (R-02, R-03, R-05, R-07)
- Index and navigation (S-01), Arabic search with normalisation and fuzzy match (S-02, S-03)
- English translation + Hawza al-Huda tafsir (T-01, T-03), one classical tafsir pack
- Last read, bookmarks, notes, local backup (P-01–P-03, P-10); Home with Daily Ayah (D-01)
- **Gate:** 604 page goldens pass; closed beta (TestFlight + Play internal) with 50 readers, crash-free ≥ 99.5%

### Phase 2 — Audio & Offline (weeks 12–17)

- Audio engine: ayah playback, highlight sync, background + lock screen (A-01–A-03, A-07)
- Downloads manager, repeat/loop, speed, sleep timer (A-04–A-06, A-09)
- Downloadable translation and tafsir packs; khatma planner and goals with reminders (P-05)
- **Gate:** 1-hour background playback with no drop on iOS and Android; airplane-mode test suite green → **public launch v1.0**

### Phase 3 — Advanced (weeks 18–30)

- Memorization: hide/reveal, hifz tracker, spaced review (P-06, P-07)
- Smart recitation checking, on-device (P-08) — starts with a 4-week spike
- Word-by-word, root search, tajweed Mushaf (R-08, R-09, S-05), research articles (T-06)
- Prayer times, adhan, Qibla (D-02–D-04); YouTube reels (M-01, M-02)
- Optional account and sync (P-09); web admin panel
- **Gate:** recitation check ≥ 90% word accuracy on a test set of 20 reciters; v2.0 release

### Risks

| Risk | Impact | Mitigation |
| --- | --- | --- |
| Mushaf glyph rendering bugs on some Android OEMs | Wrong text shown — critical | Per-page goldens + device farm (Firebase Test Lab) before every release |
| Third-party audio host goes down or rate-limits | Playback fails | Mirror chosen reciters to own CDN; fallback host list |
| Hawza al-Huda licence does not cover offline bundling | Tafsir online-only | Confirm in writing before Phase 1; design tafsir sheet to work from cache |
| On-device ASR too heavy for older phones | Memorization feature limited | Spike first; ship as opt-in download; server option only with consent and cost approval |
| iOS 64 pending-notification limit for adhan | Missed adhan | Schedule a rolling 5-day window, refresh on app open and background fetch |
| Package abandonment (as happened with Isar) | Rewrite cost | Prefer Flutter-team / large-community packages; wrap each behind an interface |

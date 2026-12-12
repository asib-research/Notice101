# Notice 101 — Design System (Preliminary UI Specification)

**Provenance:** Official visuals come from `Assessment Brief.pdf` wireframes (inspected via
OCR text extraction only — no pixel-level visual inspection was possible; flagged details
await human screenshot review in Phase 16) plus the Master Prompt §8 specification.
Everything under "Proposed tokens" is an internal design decision, not an official value.

## 1. Official Palette (from brief, p.1)

| Token role | Value | Usage |
|------------|-------|-------|
| Primary | `#0891B2` (teal) | Selected chip fill, "Mark all read" action, New label, Retry button, icons |
| Accent surface | `#E6F6FA` (pale cyan) | Category-icon container, empty-state circle, subtle surfaces |
| Foreground | `#0F2530` (near-black blue) | Primary text |
| Error | `#E5484D` | Error-state icon/details |

Dark theme: derive via `ColorScheme.fromSeed`/manual tokens keeping teal identity;
exact dark values are a proposed decision pending Phase 11.

## 2. Screen States (one screen, six visual states)

### A. Notices (default)
- White/light background; compact header: bold **Notices** title left; teal **Mark all
  read** action right.
- Filter chips row beneath header, left-aligned, natural wrap: **All**, **Unread**,
  (wireframe also shows **Exams**, **Classes** → BF01 category chips).
- Selected chip: filled teal, white text. Unselected: outlined pill.
- Unread count badge integrated without breaking hierarchy (placement proposed: small
  count pill adjacent to Unread chip or header — finalize Phase 10, keep subtle).
- Cards: vertically stacked, rounded corners, subtle neutral border, small consistent gaps.
- Card anatomy: pale-cyan rounded square category-icon container (left) → title +
  time/category metadata (middle) → teal **New** label (right, unread only).
- Unread titles bold/prominent; read cards subdued foregrounds/surfaces.
- Unread must be distinguishable without color alone (bold title + New label + badge).

### B. Notice Opened
- Same header/filters/list; selected card expands in place.
- Full localized body text beneath summary inside the expanded card (wireframe's three
  placeholder lines = real text in implementation).
- "New" label removed immediately; badge decremented; no navigation.

### C. Save Failed
- Affected unread indicators and count restored (rollback).
- Dark bottom snackbar: friendly localized message + contrasting **Retry** action.
- No raw exceptions; unrelated successful operations untouched.

### D. Loading
- "Notices" heading + five skeleton rows (reference): rounded-square icon placeholder,
  longer title line, shorter metadata line. Skeletons persist the full ~5s fetch;
  no spinner replacing them.

### E. Empty
- Heading + centered group: pale-cyan circle with notice/megaphone icon, bold heading,
  muted supporting text. No unnecessary actions.

### F. Error
- Heading + centered group: pale-red circle with warning icon, bold heading, muted
  recovery guidance, compact teal rounded **Retry** button.

### G. Caught-up (Unread filter, zero unread)
- Same empty-state composition with friendly "You're all caught up" copy (FR14).

## 3. Reusable Components (responsibilities)

Global (`core/widgets`): `AppButton`, `AppFilterChip`, `AppBadge`, `AppEmptyState`,
`AppErrorState`, `AppSkeleton`/`NoticeListSkeleton`, `AppSnackbar`, `ResponsiveContainer`.
Feature (`features/notices/presentation/widgets`): `NoticeCard`, `NoticeList`,
`NoticeFilterBar`, `NoticeCategoryIcon`, `NoticeExpandedContent`,
`NoticeAttachmentChip` (BF03 only if implemented).
Rule: one canonical implementation per real responsibility; no speculative wrappers.

## 4. Proposed Design Tokens (internal decisions — to finalize Phase 05/11)

- Typography: Flutter default `TextTheme` scaled via theme; title ~20–22w700, card title
  ~15–16 (bold when unread, medium when read), metadata ~12 muted, body ~14.
- Spacing: 4pt base grid (4/8/12/16/24); card gap 8–12; screen padding 16.
- Radii: cards 12–16, chips pill (full), icon container 10–12, buttons 10–12.
- Icon sizes: category icon ~20–24 inside ~40–44 container; state icons ~48–56.
- Semantic colors: success/rollback-snackbar dark surface, skeleton shimmer/base shades —
  derived from palette, stored as `ColorScheme`/extension tokens.
- Layout: content max-width ~600–720 centered on wide screens; SafeArea; works in
  portrait/landscape, small phones, text scaling up to ~1.3 without overflow.

## 4a. Implemented Tokens (Phase 05)

- `core/constants/app_spacing.dart`: `AppSpace` (4pt grid xxs–xl), `AppRadii`
  (sm/md/lg/pill), `AppIconSizes`, `AppLayout` (maxContentWidth 680, padding 16/24,
  cardGap 12).
- `core/theme/app_colors.dart`: official palette + semantic light/dark colors.
- `core/theme/app_theme.dart`: `AppTheme.light()/dark()` → ThemeData with
  ColorScheme, TextTheme, ChipTheme, SnackBarTheme, DividerTheme +
  `AppThemeExtension` (cardBorder, mutedText, accentSurface, skeletonBase/Highlight,
  errorSurface). Dark values are project decisions pending Phase 16 review.
- `core/theme/app_text_theme.dart`: headline 22w700 / title 16w700 / body 14 /
  metadata 12 — project decisions.

## 5. Accessibility

- Unread = bold text + "New" label + badge (not color-only) — official requirement.
- Semantic labels on chips, cards, buttons, Retry; minimum 48dp touch targets.
- Contrast ≥4.5:1 for text; verify teal-on-white and white-on-teal pairs in both themes.
- Respect `MediaQuery.textScaler`; no fixed-height text containers.

## 6. Flagged for Human Visual Review (Phase 16)

- Exact badge placement/count style (OCR could not confirm precise position).
- Card border weight, corner radius, exact gaps — approximated from spec.
- Dark-mode palette values — unspecified by brief; our derived set needs review.
- Expanded-card transition style (height animation vs instant) — unspecified.
- Snackbar exact color/position — spec says "dark bottom snackbar".

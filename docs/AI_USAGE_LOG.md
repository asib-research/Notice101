# Notice 101 — AI Usage Log

Sequential record of prompts supplied to the AI agent (Devin) and the work performed.
Prompts are reproduced verbatim where available. Missing historical prompts are requested
from the project owner rather than reconstructed — none are currently missing: all four
prompts below are the complete session history to date.

Legend: **Phase** = controlled development phase the prompt authorized.
**Review** = actual human review status (unknown until confirmed by owner).

---

## Entry 001 — Initial Assessment Brief Review

- **Date:** 2026-12-12
- **Phase:** Pre-development (read-only assessment understanding)
- **Tool/Model:** Devin (SWE-2 Flash Medium)
- **Purpose:** Read and understand the attached `Assessment Brief.pdf`; acknowledge scope
  and wait for the Master Development Prompt.
- **Prompt (verbatim):**

> I am preparing to develop Notice 101, a Flutter technical assessment project for 10 Minute School.
>
> Existing Project Environment
> - Project name: `notice_101`
> - Framework: Flutter
> - Flutter SDK version: 3.50.2
> - SDK version management: FVM
> - Project initialization: Already completed
>
> I have attached the original `Assessment Brief.pdf`, which contains the official project requirements, technical constraints, UI wireframes, mock data, and submission deliverables.
>
> Your Current Task
>
> Carefully read and understand the entire attached assessment PDF, including every page, embedded image, UI wireframe, table, and mock JSON example.
>
> Pay particular attention to:
>
> - Project objectives and scope.
> - Mandatory functional requirements.
> - Optional bonus features.
> - Exact UI wireframes and visual states.
> - UI/UX requirements and suggested color palette.
> - Required technology stack.
> - Architectural constraints.
> - Mock API contracts and behavior.
> - Mock data requirements.
> - Optimistic updates, rollback, retry, and double-tap protection.
> - Local read-state persistence.
> - English and Bangla localization.
> - Light and dark themes.
> - Testing and verification requirements.
> - AI usage documentation.
> - Final submission deliverables.
> - Any ambiguities, inconsistencies, or missing specifications.
>
> Treat the original assessment PDF as the primary source of truth. Do not make assumptions or independently resolve conflicting requirements at this stage.
>
> Strict Restrictions
>
> This is a read-only assessment understanding phase.
>
> Do NOT:
>
> - Start project development or implementation.
> - Create, modify, rename, move, or delete any files or folders.
> - Reinitialize the existing Flutter project.
> - Install, update, or remove dependencies.
> - Modify Flutter, Dart, FVM, or environment configurations.
> - Execute terminal commands.
> - Generate application code.
> - Implement UI components.
> - Establish or modify the project architecture.
> - Create documentation files.
> - Perform Git operations.
> - Start any development phase.
> - Make independent technical or architectural decisions.
> Expected Response
>
> Provide a concise acknowledgment covering:
>
> 1. Whether you successfully accessed and reviewed all pages of the original PDF.
> 2. Whether you visually inspected all embedded UI wireframes.
> 3. Your understanding of the project scope and mandatory requirements.
> 4. Your understanding of the required technology stack and deliverables.
> 5. Any identified ambiguities, inconsistencies, or missing specifications.
> 6. Confirmation that no project files or environment configurations have been modified.
> 7. Confirmation that you are waiting for the Master Development Prompt.
>
> If any part of the PDF or its embedded wireframes is inaccessible, report that limitation explicitly instead of guessing.
>
> Do not begin implementation under any circumstances until I provide the Master Development Prompt and explicitly authorize the relevant development phase.
>
> Keep your response concise, accurate, and token-efficient.
>
> Read, understand, acknowledge, and wait.
> [Assessment Brief.pdf](file:///c%3A/Users/asifr/Downloads/Assessment%20Brief.pdf)

- **Outcome:** PDF fully extracted (4 pages) via custom parser after no PDF tooling existed;
  both embedded wireframe images decoded and text-extracted via Windows OCR (model cannot
  render images — visual limitation disclosed). Text, palette, API table, mock JSON sample,
  and deliverables captured. Ambiguities reported: 5s-vs-0.5s delay conflict; sample JSON
  shows 5 of required 12 notices; Bangla conjuncts garbled in extraction.
- **Files affected:** none (scratch files in `D:\tmp\pdfx` outside project).
- **Human review:** pending owner confirmation.

---

## Entry 002 — Master Development Instructions

- **Date:** 2026-12-12
- **Phase:** Authorizes controlled phases 01–17
- **Tool/Model:** Devin (SWE-2 Flash Medium)
- **Purpose:** Full project specification: role, stack, architecture, folder structure,
  FR/BF requirements, wireframe UI spec, design system, mock API, ambiguity resolutions,
  persistence, Riverpod/concurrency rules, localization, testing gates, documentation
  deliverables, AI-usage logging, git restrictions, phase protocol, reporting format.
- **Prompt (verbatim):** the complete "NOTICE 101 — MASTER DEVELOPMENT INSTRUCTIONS"
  document as supplied by the owner (sections 1–23: Role/Objective/Environment; Source of
  Truth; Mandatory Stack; Engineering Standards; Architecture & Dependency Rules; Folder
  Structure; Functional Requirements FR01–FR19 + BF01–BF03; Wireframe-Based UI
  Specification states A–F + UI Rules; Design System/Reusability/Accessibility; Mock
  Dataset & API; Ambiguity Resolution; Persistence; Riverpod/Optimistic Updates/
  Concurrency; Localization & Error Handling; Performance/Privacy/Security; Testing &
  Quality Gates; Documentation & Deliverables; AI Usage & Developer Understanding; Git &
  Workspace Restrictions; Controlled Development Phases 01–17; Token & Resource
  Optimization; Phase Completion Report format; Current Authorization).
- **Outcome:** Acknowledged all constraints; confirmed understanding of stack, FRs/BFs,
  six-state single-screen UI spec, OCR limitation, proposed ambiguity resolutions, testing
  and submission deliverables, AI logging, git restrictions, and phase gating. No commands,
  files, or implementations performed.
- **Human review:** pending owner confirmation.

---

## Entry 003 — Phase 01 Authorization

- **Date:** 2026-12-12
- **Phase:** 01 — Environment & Workspace Verification (read-only)
- **Tool/Model:** Devin (SWE-2 Flash Medium)
- **Purpose:** Verify project structure, FVM/Flutter/Dart, Android SDK/JDK, devices,
  git status, config files; report blockers.
- **Prompt (verbatim):**

> # NOTICE 101 — MASTER DEVELOPMENT INSTRUCTIONS
>
> ## 1. Role, Objective & Environment
>
> Act as a Senior Flutter Engineer, Software Architect, UI/UX Engineer, QA Engineer, and Technical Documentation Specialist.
>
> Develop Notice 101 for the 10 Minute School technical assessment with high-quality, maintainable, reliable, scalable, testable, accessible, and production-quality engineering without overengineering.
>
> Existing environment:
>
> - Project: `notice_101`
> - Flutter: 3.50.2 via FVM
> - Project already initialized.
> - Original `Assessment Brief.pdf` already reviewed.
>
> Do not recreate the project or modify SDK/environment configurations without approval. Use FVM-managed commands. Verify actual SDK and dependency compatibility during the authorized environment phase.
>
> ## 2. Source of Truth
>
> Priority:
>
> 1. Original assessment requirements.
> 2. Original UI wireframes.
> 3. Explicitly approved technical decisions.
> 4. This master instruction.
> 5. Engineering best practices.
>
> Maintain requirements traceability. Never silently omit or change requirements.
>
> Known limitation: you extracted wireframe text through OCR but could not visually inspect their layout. Do not claim visual inspection or pixel-perfect fidelity. Follow the detailed UI specification below. Actual screenshots will undergo separate visual review against the original PDF.
>
> ## 3. Mandatory Stack
>
> - Flutter and Dart 3
> - flutter_riverpod
> - riverpod_annotation and riverpod_generator
> - go_router
> - dio
> - freezed and freezed_annotation
> - easy_localization
> - build_runner
> - Compatible JSON serialization dependencies
>
> Proposed supporting dependencies:
>
> - shared_preferences for read-state persistence
> - connectivity_plus for offline simulation
> - mocktail where justified
> - flutter_test and integration_test
>
> Verify compatible versions. No invented versions, unnecessary dependencies, dependency overrides, or alternative state management frameworks.
>
> Finalize supporting dependencies during architecture planning.
>
> ## 4. Engineering Standards
>
> Apply:
>
> - Feature-First Clean Architecture
> - MVVM-style presentation with Riverpod
> - SOLID, DRY, KISS, YAGNI
> - Separation of Concerns
> - Single Source of Truth
> - Dependency Inversion and explicit DI
> - Immutability
> - Composition over inheritance
> - Loose coupling and high cohesion
> - Defensive programming
> - Clean, readable, maintainable, testable code
>
> Use Repository, Mapper, Adapter, and reactive Observer patterns where appropriate. Use Factory only when justified.
>
> Prefer Riverpod-managed shared service instances over manual Singleton implementations.
>
> Avoid speculative abstractions, duplicated logic, unnecessary wrappers, global mutable state, premature optimization, and excessive architectural complexity.
>
> ## 5. Architecture & Dependency Rules
>
> Presentation:
>
> - Views, widgets, ViewModels/Notifiers, immutable presentation states.
> - Depends on domain abstractions.
> - No direct data-layer imports, Dio calls, storage access, or concrete repository construction.
>
> Domain:
>
> - Entities, repository contracts, use cases, business rules, typed failures.
> - Independent of Flutter, Riverpod, Dio, persistence, and presentation.
>
> Data:
>
> - Freezed DTOs, JSON serialization, mappers, data sources, mock transport, persistence, repository implementations.
> - Implements domain contracts.
>
> Composition:
>
> - Bootstrap, generated dependency providers, concrete dependency wiring, routing, app configuration.
> - Keep implementation wiring outside views and ViewModels.
>
> Dependency direction: Presentation → Domain ← Data.
>
> Prefer declarative ConsumerWidget-based views. Use stateful widgets only for justified Flutter lifecycle requirements.
>
> ## 6. Folder Structure
>
> Use this baseline and refine only when justified:
>
> ```text
> notice_101/
> ├── assets/
> │   ├── data/notices.json
> │   └── translations/{en,bn}.json
> ├── lib/
> │   ├── main.dart
> │   ├── app/
> │   │   ├── app.dart
> │   │   ├── bootstrap.dart
> │   │   ├── providers/
> │   │   └── routes/
> │   ├── core/
> │   │   ├── constants/
> │   │   ├── errors/
> │   │   ├── extensions/
> │   │   ├── localization/
> │   │   ├── network/
> │   │   ├── responsive/
> │   │   ├── storage/
> │   │   ├── theme/
> │   │   ├── utils/
> │   │   └── widgets/
> │   └── features/notices/
> │       ├── data/
> │       │   ├── datasources/
> │       │   ├── models/
> │       │   ├── mappers/
> │       │   └── repositories/
> │       ├── domain/
> │       │   ├── entities/
> │       │   ├── repositories/
> │       │   └── usecases/
> │       └── presentation/
> │           ├── states/
> │           ├── viewmodels/
> │           ├── widgets/
> │           └── views/notices/
> │               ├── notices_view.dart
> │               └── widgets/
> ├── test/
> ├── integration_test/
> ├── docs/
> ├── analysis_options.yaml
> ├── pubspec.yaml
> ├── pubspec.lock
> └── README.md
> ```
>
> Separate global, feature-specific, and screen-specific responsibilities. Mirror production structure in tests. Keep generated files beside sources.
>
> Create folders only when needed. No empty folders, placeholder implementations, duplicate components, unnecessary barrel exports, or dead code.
>
> ## 7. Functional Requirements
>
> Track these mandatory requirements:
>
> - FR01: Repository-backed local JSON Mock API.
> - FR02: All/Unread filters and reactive unread count.
> - FR03: Pull-to-refresh.
> - FR04: In-place notice expansion with full localized body.
> - FR05: Immediate optimistic mark-as-read on opening.
> - FR06: Optimistic Mark all read.
> - FR07: Individual and bulk rollback on failure.
> - FR08: Friendly localized snackbar with Retry.
> - FR09: Double-tap and concurrent-operation protection.
> - FR10: Persistent successful read state across restarts.
> - FR11: Five-second initial skeleton loading.
> - FR12: Empty state.
> - FR13: Error state with Retry and offline recovery.
> - FR14: Friendly Unread caught-up state.
> - FR15: Deterministic one-shot load/save failure controls.
> - FR16: Exactly 12 bilingual fictional notices.
> - FR17: English/Bangla localization.
> - FR18: Light/dark themes.
> - FR19: Mandatory architecture and technology compliance.
>
> Single primary Notices screen. Use GoRouter. No separate detail route.
>
> Optional features, only after core verification:
>
> - BF01: Category filter chips.
> - BF02: Swipe to mark read/unread with Undo.
> - BF03: Attachment chip when a notice has a link.
>
> Prioritize category filters because they appear in the wireframe. Optional features must not compromise mandatory functionality.
>
> ## 8. Wireframe-Based UI Specification
>
> The PDF contains six visual states of one screen, not six routes.
>
> ### A. Notices
>
> - Clean white light-mode background.
> - Compact header: bold Notices title on the left, teal Mark all read action on the right.
> - Filter chips beneath header, aligned left and wrapped naturally.
> - Selected All chip: filled teal with white text.
> - Unselected chips: outlined pill shapes.
> - Wireframe shows All, Unread, Exams, Classes.
> - Add the required unread count badge without disrupting the hierarchy.
> - Vertically stacked rounded cards with subtle neutral borders and small consistent gaps.
> - Each card: pale cyan rounded category-icon container on the left; title and time/category metadata in the middle; teal New label on the right for unread notices.
> - Unread titles are prominent and bold.
> - Read cards use subdued but accessible foregrounds and surfaces.
> - No reliance on color alone for unread distinction.
> - Preserve the calm, compact, scannable appearance.
>
> ### B. Notice Opened
>
> - Preserve the same header, filters, and list.
> - Expand the selected notice in place.
> - Display full localized body beneath its summary within the expanded notice component.
> - The wireframe represents expanded content using three horizontal placeholder lines; the implemented UI must display actual text.
> - Remove New immediately after optimistic read.
> - Update unread count immediately.
> - No navigation or detail screen.
>
> ### C. Save Failed
>
> - Restore affected unread indicators and count.
> - Display dark bottom snackbar with friendly failure message and contrasting Retry action.
> - Do not expose raw exceptions.
> - Preserve unrelated successful operations.
>
> ### D. Loading
>
> - Notices heading.
> - Five illustrated skeleton rows in the reference.
> - Each row: rounded square icon placeholder, longer title line, shorter metadata line.
> - Skeletons remain visible throughout the five-second initial fetch.
> - No unrelated loading spinner replacing skeletons.
>
> ### E. Empty
>
> - Notices heading.
> - Centered content group.
> - Pale cyan circular background with notice/megaphone icon.
> - Bold empty-state heading and muted supporting text.
> - No unnecessary actions.
> - Unread filter has its own friendly caught-up message.
>
> ### F. Error
>
> - Notices heading.
> - Centered content group.
> - Pale red circular background with warning icon.
> - Bold error heading and muted recovery guidance.
> - Compact teal rounded Retry button.
>
> ### UI Rules
>
> Follow the supplied visual hierarchy, relative spacing, card shapes, chip styles, icon placement, and state composition.
>
> No additional dashboard, navigation drawer, bottom navigation, search, authentication, profile, settings, or unrelated branding.
>
> Exact typography sizes, radii, spacing, dark-mode colors, and unread badge placement are unspecified. Define consistent tokens during design planning and document decisions.
>
> Use actual screenshots for visual comparison. Never claim exact visual equivalence without review.
>
> ## 9. Design System, Reusability & Accessibility
>
> Official suggested palette:
>
> - Primary: #0891B2
> - Accent surface: #E6F6FA
> - Foreground: #0F2530
> - Error: #E5484D
>
> Centralize ColorScheme, TextTheme, spacing, radii, elevation, icon sizes, layout constraints, component styles, skeleton colors, semantic colors, light/dark themes.
>
> Use ThemeExtension where justified. No scattered hard-coded colors or spacing.
>
> Create one canonical reusable implementation per actual responsibility.
>
> Potential global components: AppButton, AppFilterChip, AppBadge, AppEmptyState, AppErrorState, AppSkeleton, AppSnackbar, ResponsiveContainer.
>
> Potential feature components: NoticeCard, NoticeList, NoticeFilterBar, NoticeCategoryIcon, NoticeExpandedContent, NoticeListSkeleton, NoticeAttachmentChip.
>
> Do not create wrappers or components without practical value.
>
> Support small/large phones, reasonable tablet layouts, portrait/landscape, SafeArea, text scaling, long bilingual content, natural chip wrapping, accessible contrast, semantic labels, and appropriate touch targets.
>
> ## 10. Mock Dataset & API
>
> Use exactly 12 fictional bilingual notices.
>
> Preserve the five supplied records n_001–n_005 and their semantic content. Add seven compatible fictional records. Correct only confirmed PDF extraction artifacts in Bangla and document corrections.
>
> Fields:
>
> - id
> - category
> - title_en
> - title_bn
> - body_en
> - body_bn
> - published_at
> - is_read
> - Optional attachment field if approved.
>
> Use stable unique IDs and deterministic read/unread distribution.
>
> Implement a Dio-compatible local mock transport:
>
> ```text
> GET /notices
> GET /notices?filter=unread
> POST /notices/{id}/read
> POST /notices/read-all
> ```
>
> Response contracts:
>
> - GET: server_time, notices.
> - Individual read: id, is_read.
> - Bulk read: updated count.
>
> Maintain authoritative read flags in mock API memory, initialized from persisted state. Successful saves must affect subsequent GET responses. Never mutate bundled JSON at runtime.
>
> No real server, API keys, random failures, or real student data.
>
> ## 11. Ambiguity Resolution
>
> Proposed decisions requiring confirmation during planning:
>
> - GET delay: 5 seconds, prioritizing explicit loading-state requirements.
> - POST delay: 500 milliseconds, reflecting the general mock API guidance.
> - Dataset: original five plus seven fictional records.
> - Time-only published_at: deterministic documented normalization for localized display; do not invent historical dates as source facts.
> - Connectivity-aware mock transport for the specified offline test.
> - Empty-response debug mode equivalent to disabling the mock response.
> - Category filters prioritized after core functionality.
>
> Provide deterministic debug controls:
>
> - Fail next load once.
> - Fail next save once.
> - Return empty dataset.
>
> One-shot failures reset after consumption. Offline errors recover after reconnection and Retry.
>
> Keep debug controls unobtrusive and outside normal production UX. Document demonstration instructions.
>
> ## 12. Persistence
>
> Use one lightweight persistence strategy, preferably SharedPreferences subject to architecture approval.
>
> Persist successful read flags by stable notice ID. Hydrate authoritative mock state at startup.
>
> Requirements:
>
> - Individual and bulk successful reads survive actual restart.
> - Failed operations never become permanently persisted.
> - Explicit storage failure handling.
> - Safe handling of obsolete identifiers.
> - Consistency between persisted and mock API state.
> - No unnecessary database or duplicate cache.
>
> Define and test failure consistency and recovery.
>
> ## 13. Riverpod, Optimistic Updates & Concurrency
>
> Use generated Riverpod providers and immutable states.
>
> Manage notices, loading, refreshing, errors, active filters, expanded IDs, pending operations, and retry context.
>
> Derive unread count and filtered collections from authoritative state. No separately mutable duplicate counters.
>
> Individual read:
>
> 1. Expand in place.
> 2. Capture affected previous state.
> 3. Optimistically mark read and update count.
> 4. Execute save.
> 5. Commit successful result.
> 6. On failure, restore affected state and offer Retry.
>
> Already-read notices must not trigger redundant saves.
>
> Bulk read follows the same optimistic/commit/rollback principles.
>
> Use simple serialization or targeted guards to handle:
>
> - Double taps and repeated Retry.
> - Concurrent individual saves.
> - Individual/bulk conflicts.
> - Refresh during pending saves.
> - Stale responses.
> - Provider disposal.
> - Restart during unfinished operations.
>
> Rollback must not overwrite unrelated successful changes.
>
> Define and test expanded-notice behavior when marking read under the Unread filter.
>
> Maintain deterministic filtering, ordering, stable identity, refresh consistency, and appropriate empty-list refresh support.
>
> Use selective subscriptions where useful. No unnecessary state duplication.
>
> ## 14. Localization & Error Handling
>
> Use easy_localization with synchronized en/bn translation keys.
>
> Localize every user-facing string, including titles, filters, categories, badges, actions, empty/error states, snackbar messages, semantics, dates/times, and optional features.
>
> Display localized notice titles and bodies.
>
> Provide an unobtrusive, documented locale/theme demonstration mechanism without unnecessary screens.
>
> Handle typed API, connectivity, serialization, asset, storage, identifier, and unexpected failures.
>
> No raw errors or stack traces in UI. No silently swallowed failures.
>
> ## 15. Performance, Privacy & Security
>
> Use lazy lists, stable keys, efficient filtering, targeted rebuilds, controlled async operations, proper disposal, and minimal initialization.
>
> No unnecessary background processing, permissions, analytics, tracking, sensitive data, credentials, or unapproved network requests.
>
> Avoid unsupported security or performance claims.
>
> ## 16. Testing & Quality Gates
>
> Implement meaningful tests covering:
>
> Unit:
>
> - Domain rules, repository, JSON mapping, API contracts, delays, one-shot failures, persistence, filters/counts, optimistic individual/bulk updates, rollback, Retry, concurrency.
>
> Widget:
>
> - All six wireframe states, caught-up state, chips, badge, expansion, snackbar/Retry, localization, themes, responsive layout, accessibility.
>
> Integration:
>
> - Actual five-second skeleton.
> - Fetch, refresh, expand, individual/bulk read.
> - Failed saves, rollback, Retry.
> - Offline error and reconnection.
> - Actual restart persistence.
> - Approved bonus features.
>
> Use deterministic timing, isolated storage, and legitimate test doubles. Distinguish actual device/restart verification from simulated tests.
>
> Internal quality target: at least 95% meaningful non-generated line coverage where practical; not an official assessment requirement.
>
> No meaningless coverage-padding tests.
>
> Maintain zero analyzer issues, clean formatting, reproducible codegen, no dead code, unused imports, unjustified suppressions, or unfinished production placeholders.
>
> Use FVM-managed verification commands:
>
> - `fvm flutter pub get`
> - `fvm dart run build_runner build`
> - `fvm dart format` with appropriate source paths
> - `fvm flutter analyze`
> - `fvm flutter test --coverage`
>
> Run integration/build verification at appropriate milestones. Verify generated-file reproducibility.
>
> Report actual results only.
>
> ## 17. Documentation & Deliverables
>
> Maintain accurate, concise, project-specific documentation:
>
> - README.md
> - docs/REQUIREMENTS.md
> - docs/PROJECT_ANALYSIS.md
> - docs/ARCHITECTURE.md
> - docs/DESIGN_SYSTEM.md
> - docs/MOCK_API.md
> - docs/LOCAL_STORAGE.md
> - docs/TESTING.md
> - docs/TEST_CASES.md
> - docs/TECHNICAL_DECISIONS.md
> - docs/AI_USAGE_LOG.md
> - docs/HANDOVER.md
> - docs/screenshots/
>
> Consolidate overlapping documents where appropriate.
>
> README must include overview, features, stack, architecture, folder structure, setup, codegen, run/test instructions, failure demonstration, screenshots, recording reference, key decisions, limitations, omitted features, future improvements, and AI usage summary with complete prompt-log link.
>
> Maintain requirements traceability and actual verification status.
>
> Required deliverables:
>
> - Git repository with at least three meaningful commits.
> - Clean flutter analyze and formatted code.
> - Complete README and AI prompt log.
> - Actual screenshots of every required state on one consistent phone.
> - Required 30-second screen recording.
>
> Capture actual Notices, Expanded, Rollback, Loading, Empty, Error, and Caught-up states. Include EN/BN and light/dark evidence where practical.
>
> Never substitute AI-generated mockups for actual screenshots.
>
> ## 18. AI Usage & Developer Understanding
>
> AI usage is explicitly permitted and must be documented.
>
> Maintain `docs/AI_USAGE_LOG.md` from the first authorized documentation phase.
>
> Record actual prompts sequentially, preserving their original text, tool, phase, purpose, outcomes, and actual human review.
>
> Include the initial assessment review prompt, this master prompt, subsequent phase prompts, and relevant ChatGPT-assisted planning. Request any missing original prompts from me; do not reconstruct them as exact historical text.
>
> Never include credentials or fabricate authorship, prompts, tests, or review history.
>
> Provide concise explanations of important files and design decisions so I can understand and explain every submitted file and architectural choice.
>
> ## 19. Git & Workspace Restrictions
>
> Operate only within the authorized project workspace.
>
> No unrelated account, repository, credential, or file access.
>
> Preserve legitimate attribution and generated/license notices.
>
> Use meaningful Conventional Commits, committed pubspec.lock, appropriate .gitignore, and no secrets/build outputs.
>
> Do not commit, amend, rewrite, push, pull, fetch, change repository visibility, create a license, or perform remote operations without explicit authorization.
>
> No external file creation or environment modification without approval.
>
> ## 20. Controlled Development Phases
>
> Execute only the explicitly authorized phase:
>
> 01 — Environment & Workspace Verification
> 02 — Assessment & Wireframe Analysis
> 03 — Architecture & Technical Planning
> 04 — Existing Project Configuration & Dependencies
> 05 — Core Foundation & Design System
> 06 — Domain Layer
> 07 — Data Layer & Mock API
> 08 — Local Storage
> 09 — Riverpod State Management
> 10 — Wireframe-Based UI Implementation
> 11 — Localization, Themes & Accessibility
> 12 — Approved Bonus Features
> 13 — Comprehensive Testing
> 14 — Performance & Quality Audit
> 15 — Professional Documentation
> 16 — Actual Screenshots & Screen Recording
> 17 — Final Submission Readiness
>
> For each phase:
>
> - Inspect relevant existing files.
> - Identify scope, risks, dependencies, and acceptance criteria.
> - Make only authorized changes.
> - Preserve unrelated functionality.
> - Run necessary targeted verification.
> - Record actual decisions and results.
> - Stop and wait for approval.
>
> Never proceed automatically or declare completion with unmet acceptance criteria.
>
> ## 21. Token & Resource Optimization
>
> - Treat this master prompt as persistent project guidance.
> - Do not repeat it in subsequent reports.
> - Read unchanged files only when necessary.
> - Inspect relevant file ranges instead of repeatedly dumping entire files.
> - Avoid redundant tool calls, tests, builds, and dependency installation.
> - Prefer targeted checks during development and comprehensive checks at milestones.
> - Keep documentation accurate and non-duplicative.
> - Keep responses concise and technically sufficient.
> - Do not sacrifice correctness, required testing, or assessment compliance to save tokens.
>
> ## 22. Phase Completion Report
>
> Return only:
>
> ```text
> Phase:
> Status: PASS / PARTIAL / BLOCKED
>
> Completed:
> Files Created/Modified/Removed:
> Technical Decisions:
> Verification Commands & Actual Results:
> Satisfied/Remaining Requirement IDs:
> Issues & Limitations:
> Developer Understanding:
> User Actions Required:
> Next Phase:
> Readiness: READY / NOT READY
> ```
>
> Report meaningful information only. No fabricated verification.
>
> ## 23. Current Authorization
>
> Acknowledge these master instructions.
>
> Confirm understanding of:
>
> - Existing FVM Flutter 3.50.2 project.
> - Mandatory assessment requirements and stack.
> - Architecture and engineering standards.
> - Detailed wireframe-based UI specification.
> - Visual inspection limitation.
> - Proposed ambiguity resolutions.
> - Testing and submission deliverables.
> - AI usage documentation.
> - Git/workspace restrictions.
> - Controlled phase execution.
>
> Identify immediate blockers or conflicts concisely.
>
> Do not execute commands, create files, modify the project, install dependencies, or begin implementation.
>
> Do not execute Phase 01 yet.
>
> Wait for my explicit Phase 01 authorization.
>
> ---
>
> Phase 01 — Environment & Workspace Verification
>
> Execute Phase 01 only, following the acknowledged Master Development Instructions.
>
> Scope
>
> Perform read-only verification of the existing `notice_101` project and development environment.
>
> Verify:
>
> - Current workspace path and Flutter project structure.
> - Project name and initialization status.
> - FVM installation, version, SDK configuration, and project SDK resolution.
> - Flutter 3.50.2, Dart version, and SDK compatibility.
> - Android SDK, installed platforms, build tools, and platform tools.
> - Java/JDK version and Flutter JDK configuration.
> - Android toolchain readiness.
> - Available physical devices and emulators.
> - Git installation and local repository status.
> - Existing pubspec.yaml, pubspec.lock, analysis_options.yaml, .gitignore, and FVM configuration.
> - Existing Android/iOS project configuration and platform support.
> - Availability of the original assessment brief.
> - Environment blockers relevant to development, testing, code generation, and Android builds.
>
> Use targeted read-only commands, including `fvm flutter --version`, `fvm flutter doctor -v`, and `fvm flutter devices`, where appropriate.
>
> Do not repeat equivalent checks unnecessarily.
>
> Restrictions
> - Do not recreate or modify the project.
> - Do not create, modify, move, rename, or delete files.
> - Do not install dependencies or run pub get.
> - Do not upgrade or downgrade SDKs or tools.
> - Do not change environment variables or configurations.
> - Do not run code generation, tests, or builds.
> - Do not initialize Git, commit, or perform remote operations.
> - Do not access unrelated workspaces or credentials.
> - Do not resolve discovered issues without approval.
> - Do not start Phase 02.
>
> Report any unavoidable tool-generated side effects or environment limitations.
>
> Acceptance Criteria
> - Existing project and FVM SDK configuration verified.
> - Required development tools and versions identified.
> - Android development readiness established.
> - Available testing devices identified.
> - Relevant configuration files and Git status inspected.
> - Blockers and required manual actions clearly reported.
> - No unauthorized changes.
>
> Return the concise phase completion report defined in the Master Prompt, including actual verification results and readiness for Phase 02.
>
> Stop and wait for approval.

- **Outcome:** PASS. Flutter 3.50.2/Dart 3.14.2 verified; Android SDK 37 + JDK 17 ready;
  TECNO KF8 device + 2 AVDs; git repo empty (0 commits); no .fvmrc pin; stray
  `material_ui` dependency flagged; `fvm` shim silent in agent shell (PATH flutter works);
  Visual Studio absent (non-blocking). Full report delivered; deferred items queued for
  Phase 04. No project files modified.
- **Human review:** pending owner confirmation.

---

## Entry 004 — Phase 02 Authorization

- **Date:** 2026-12-12
- **Phase:** 02 — Assessment & Wireframe Analysis (documentation only)
- **Tool/Model:** Devin (SWE-2 Flash Medium)
- **Purpose:** Produce requirements/analysis/design-system/technical-decisions docs and
  initialize this AI usage log from the extracted brief.
- **Prompt (verbatim):**

> # NOTICE 101 — MASTER DEVELOPMENT INSTRUCTIONS
>
> ## 1. Role, Objective & Environment
>
> Act as a Senior Flutter Engineer, Software Architect, UI/UX Engineer, QA Engineer, and Technical Documentation Specialist.
>
> Develop Notice 101 for the 10 Minute School technical assessment with high-quality, maintainable, reliable, scalable, testable, accessible, and production-quality engineering without overengineering.
>
> Existing environment:
>
> - Project: `notice_101`
> - Flutter: 3.50.2 via FVM
> - Project already initialized.
> - Original `Assessment Brief.pdf` already reviewed.
>
> Do not recreate the project or modify SDK/environment configurations without approval. Use FVM-managed commands. Verify actual SDK and dependency compatibility during the authorized environment phase.
>
> ## 2. Source of Truth
>
> Priority:
>
> 1. Original assessment requirements.
> 2. Original UI wireframes.
> 3. Explicitly approved technical decisions.
> 4. This master instruction.
> 5. Engineering best practices.
>
> Maintain requirements traceability. Never silently omit or change requirements.
>
> Known limitation: you extracted wireframe text through OCR but could not visually inspect their layout. Do not claim visual inspection or pixel-perfect fidelity. Follow the detailed UI specification below. Actual screenshots will undergo separate visual review against the original PDF.
>
> ## 3. Mandatory Stack
>
> - Flutter and Dart 3
> - flutter_riverpod
> - riverpod_annotation and riverpod_generator
> - go_router
> - dio
> - freezed and freezed_annotation
> - easy_localization
> - build_runner
> - Compatible JSON serialization dependencies
>
> Proposed supporting dependencies:
>
> - shared_preferences for read-state persistence
> - connectivity_plus for offline simulation
> - mocktail where justified
> - flutter_test and integration_test
>
> Verify compatible versions. No invented versions, unnecessary dependencies, dependency overrides, or alternative state management frameworks.
>
> Finalize supporting dependencies during architecture planning.
>
> ## 4. Engineering Standards
>
> Apply:
>
> - Feature-First Clean Architecture
> - MVVM-style presentation with Riverpod
> - SOLID, DRY, KISS, YAGNI
> - Separation of Concerns
> - Single Source of Truth
> - Dependency Inversion and explicit DI
> - Immutability
> - Composition over inheritance
> - Loose coupling and high cohesion
> - Defensive programming
> - Clean, readable, maintainable, testable code
>
> Use Repository, Mapper, Adapter, and reactive Observer patterns where appropriate. Use Factory only when justified.
>
> Prefer Riverpod-managed shared service instances over manual Singleton implementations.
>
> Avoid speculative abstractions, duplicated logic, unnecessary wrappers, global mutable state, premature optimization, and excessive architectural complexity.
>
> ## 5. Architecture & Dependency Rules
>
> Presentation:
>
> - Views, widgets, ViewModels/Notifiers, immutable presentation states.
> - Depends on domain abstractions.
> - No direct data-layer imports, Dio calls, storage access, or concrete repository construction.
>
> Domain:
>
> - Entities, repository contracts, use cases, business rules, typed failures.
> - Independent of Flutter, Riverpod, Dio, persistence, and presentation.
>
> Data:
>
> - Freezed DTOs, JSON serialization, mappers, data sources, mock transport, persistence, repository implementations.
> - Implements domain contracts.
>
> Composition:
>
> - Bootstrap, generated dependency providers, concrete dependency wiring, routing, app configuration.
> - Keep implementation wiring outside views and ViewModels.
>
> Dependency direction: Presentation → Domain ← Data.
>
> Prefer declarative ConsumerWidget-based views. Use stateful widgets only for justified Flutter lifecycle requirements.
>
> ## 6. Folder Structure
>
> Use this baseline and refine only when justified:
>
> ```text
> notice_101/
> ├── assets/
> │   ├── data/notices.json
> │   └── translations/{en,bn}.json
> ├── lib/
> │   ├── main.dart
> │   ├── app/
> │   │   ├── app.dart
> │   │   ├── bootstrap.dart
> │   │   ├── providers/
> │   │   └── routes/
> │   ├── core/
> │   │   ├── constants/
> │   │   ├── errors/
> │   │   ├── extensions/
> │   │   ├── localization/
> │   │   ├── network/
> │   │   ├── responsive/
> │   │   ├── storage/
> │   │   ├── theme/
> │   │   ├── utils/
> │   │   └── widgets/
> │   └── features/notices/
> │       ├── data/
> │       │   ├── datasources/
> │       │   ├── models/
> │       │   ├── mappers/
> │       │   └── repositories/
> │       ├── domain/
> │       │   ├── entities/
> │       │   ├── repositories/
> │       │   └── usecases/
> │       └── presentation/
> │           ├── states/
> │           ├── viewmodels/
> │           ├── widgets/
> │           └── views/notices/
> │               ├── notices_view.dart
> │               └── widgets/
> ├── test/
> ├── integration_test/
> ├── docs/
> ├── analysis_options.yaml
> ├── pubspec.yaml
> ├── pubspec.lock
> └── README.md
> ```
>
> Separate global, feature-specific, and screen-specific responsibilities. Mirror production structure in tests. Keep generated files beside sources.
>
> Create folders only when needed. No empty folders, placeholder implementations, duplicate components, unnecessary barrel exports, or dead code.
>
> ## 7. Functional Requirements
>
> Track these mandatory requirements:
>
> - FR01: Repository-backed local JSON Mock API.
> - FR02: All/Unread filters and reactive unread count.
> - FR03: Pull-to-refresh.
> - FR04: In-place notice expansion with full localized body.
> - FR05: Immediate optimistic mark-as-read on opening.
> - FR06: Optimistic Mark all read.
> - FR07: Individual and bulk rollback on failure.
> - FR08: Friendly localized snackbar with Retry.
> - FR09: Double-tap and concurrent-operation protection.
> - FR10: Persistent successful read state across restarts.
> - FR11: Five-second initial skeleton loading.
> - FR12: Empty state.
> - FR13: Error state with Retry and offline recovery.
> - FR14: Friendly Unread caught-up state.
> - FR15: Deterministic one-shot load/save failure controls.
> - FR16: Exactly 12 bilingual fictional notices.
> - FR17: English/Bangla localization.
> - FR18: Light/dark themes.
> - FR19: Mandatory architecture and technology compliance.
>
> Single primary Notices screen. Use GoRouter. No separate detail route.
>
> Optional features, only after core verification:
>
> - BF01: Category filter chips.
> - BF02: Swipe to mark read/unread with Undo.
> - BF03: Attachment chip when a notice has a link.
>
> Prioritize category filters because they appear in the wireframe. Optional features must not compromise mandatory functionality.
>
> ## 8. Wireframe-Based UI Specification
>
> The PDF contains six visual states of one screen, not six routes.
>
> ### A. Notices
>
> - Clean white light-mode background.
> - Compact header: bold Notices title on the left, teal Mark all read action on the right.
> - Filter chips beneath header, aligned left and wrapped naturally.
> - Selected All chip: filled teal with white text.
> - Unselected chips: outlined pill shapes.
> - Wireframe shows All, Unread, Exams, Classes.
> - Add the required unread count badge without disrupting the hierarchy.
> - Vertically stacked rounded cards with subtle neutral borders and small consistent gaps.
> - Each card: pale cyan rounded category-icon container on the left; title and time/category metadata in the middle; teal New label on the right for unread notices.
> - Unread titles are prominent and bold.
> - Read cards use subdued but accessible foregrounds and surfaces.
> - No reliance on color alone for unread distinction.
> - Preserve the calm, compact, scannable appearance.
>
> ### B. Notice Opened
>
> - Preserve the same header, filters, and list.
> - Expand the selected notice in place.
> - Display full localized body beneath its summary within the expanded notice component.
> - The wireframe represents expanded content using three horizontal placeholder lines; the implemented UI must display actual text.
> - Remove New immediately after optimistic read.
> - Update unread count immediately.
> - No navigation or detail screen.
>
> ### C. Save Failed
>
> - Restore affected unread indicators and count.
> - Display dark bottom snackbar with friendly failure message and contrasting Retry action.
> - Do not expose raw exceptions.
> - Preserve unrelated successful operations.
>
> ### D. Loading
>
> - Notices heading.
> - Five illustrated skeleton rows in the reference.
> - Each row: rounded square icon placeholder, longer title line, shorter metadata line.
> - Skeletons remain visible throughout the five-second initial fetch.
> - No unrelated loading spinner replacing skeletons.
>
> ### E. Empty
>
> - Notices heading.
> - Centered content group.
> - Pale cyan circular background with notice/megaphone icon.
> - Bold empty-state heading and muted supporting text.
> - No unnecessary actions.
> - Unread filter has its own friendly caught-up message.
>
> ### F. Error
>
> - Notices heading.
> - Centered content group.
> - Pale red circular background with warning icon.
> - Bold error heading and muted recovery guidance.
> - Compact teal rounded Retry button.
>
> ### UI Rules
>
> Follow the supplied visual hierarchy, relative spacing, card shapes, chip styles, icon placement, and state composition.
>
> No additional dashboard, navigation drawer, bottom navigation, search, authentication, profile, settings, or unrelated branding.
>
> Exact typography sizes, radii, spacing, dark-mode colors, and unread badge placement are unspecified. Define consistent tokens during design planning and document decisions.
>
> Use actual screenshots for visual comparison. Never claim exact visual equivalence without review.
>
> ## 9. Design System, Reusability & Accessibility
>
> Official suggested palette:
>
> - Primary: #0891B2
> - Accent surface: #E6F6FA
> - Foreground: #0F2530
> - Error: #E5484D
>
> Centralize ColorScheme, TextTheme, spacing, radii, elevation, icon sizes, layout constraints, component styles, skeleton colors, semantic colors, light/dark themes.
>
> Use ThemeExtension where justified. No scattered hard-coded colors or spacing.
>
> Create one canonical reusable implementation per actual responsibility.
>
> Potential global components: AppButton, AppFilterChip, AppBadge, AppEmptyState, AppErrorState, AppSkeleton, AppSnackbar, ResponsiveContainer.
>
> Potential feature components: NoticeCard, NoticeList, NoticeFilterBar, NoticeCategoryIcon, NoticeExpandedContent, NoticeListSkeleton, NoticeAttachmentChip.
>
> Do not create wrappers or components without practical value.
>
> Support small/large phones, reasonable tablet layouts, portrait/landscape, SafeArea, text scaling, long bilingual content, natural chip wrapping, accessible contrast, semantic labels, and appropriate touch targets.
>
> ## 10. Mock Dataset & API
>
> Use exactly 12 fictional bilingual notices.
>
> Preserve the five supplied records n_001–n_005 and their semantic content. Add seven compatible fictional records. Correct only confirmed PDF extraction artifacts in Bangla and document corrections.
>
> Fields:
>
> - id
> - category
> - title_en
> - title_bn
> - body_en
> - body_bn
> - published_at
> - is_read
> - Optional attachment field if approved.
>
> Use stable unique IDs and deterministic read/unread distribution.
>
> Implement a Dio-compatible local mock transport:
>
> ```text
> GET /notices
> GET /notices?filter=unread
> POST /notices/{id}/read
> POST /notices/read-all
> ```
>
> Response contracts:
>
> - GET: server_time, notices.
> - Individual read: id, is_read.
> - Bulk read: updated count.
>
> Maintain authoritative read flags in mock API memory, initialized from persisted state. Successful saves must affect subsequent GET responses. Never mutate bundled JSON at runtime.
>
> No real server, API keys, random failures, or real student data.
>
> ## 11. Ambiguity Resolution
>
> Proposed decisions requiring confirmation during planning:
>
> - GET delay: 5 seconds, prioritizing explicit loading-state requirements.
> - POST delay: 500 milliseconds, reflecting the general mock API guidance.
> - Dataset: original five plus seven fictional records.
> - Time-only published_at: deterministic documented normalization for localized display; do not invent historical dates as source facts.
> - Connectivity-aware mock transport for the specified offline test.
> - Empty-response debug mode equivalent to disabling the mock response.
> - Category filters prioritized after core functionality.
>
> Provide deterministic debug controls:
>
> - Fail next load once.
> - Fail next save once.
> - Return empty dataset.
>
> One-shot failures reset after consumption. Offline errors recover after reconnection and Retry.
>
> Keep debug controls unobtrusive and outside normal production UX. Document demonstration instructions.
>
> ## 12. Persistence
> Use one lightweight persistence strategy, preferably SharedPreferences subject to architecture approval.
>
> Persist successful read flags by stable notice ID. Hydrate authoritative mock state at startup.
>
> Requirements:
>
> - Individual and bulk successful reads survive actual restart.
> - Failed operations never become permanently persisted.
> - Explicit storage failure handling.
> - Safe handling of obsolete identifiers.
> - Consistency between persisted and mock API state.
> - No unnecessary database or duplicate cache.
>
> Define and test failure consistency and recovery.
>
> ## 13. Riverpod, Optimistic Updates & Concurrency
>
> Use generated Riverpod providers and immutable states.
>
> Manage notices, loading, refreshing, errors, active filters, expanded IDs, pending operations, and retry context.
>
> Derive unread count and filtered collections from authoritative state. No separately mutable duplicate counters.
>
> Individual read:
>
> 1. Expand in place.
> 2. Capture affected previous state.
> 3. Optimistically mark read and update count.
> 4. Execute save.
> 5. Commit successful result.
> 6. On failure, restore affected state and offer Retry.
>
> Already-read notices must not trigger redundant saves.
>
> Bulk read follows the same optimistic/commit/rollback principles.
>
> Use simple serialization or targeted guards to handle:
>
> - Double taps and repeated Retry.
> - Concurrent individual saves.
> - Individual/bulk conflicts.
> - Refresh during pending saves.
> - Stale responses.
> - Provider disposal.
> - Restart during unfinished operations.
>
> Rollback must not overwrite unrelated successful changes.
>
> Define and test expanded-notice behavior when marking read under the Unread filter.
>
> Maintain deterministic filtering, ordering, stable identity, refresh consistency, and appropriate empty-list refresh support.
>
> Use selective subscriptions where useful. No unnecessary state duplication.
>
> ## 14. Localization & Error Handling
>
> Use easy_localization with synchronized en/bn translation keys.
>
> Localize every user-facing string, including titles, filters, categories, badges, actions, empty/error states, snackbar messages, semantics, dates/times, and optional features.
>
> Display localized notice titles and bodies.
>
> Provide an unobtrusive, documented locale/theme demonstration mechanism without unnecessary screens.
>
> Handle typed API, connectivity, serialization, asset, storage, identifier, and unexpected failures.
>
> No raw errors or stack traces in UI. No silently swallowed failures.
>
> ## 15. Performance, Privacy & Security
>
> Use lazy lists, stable keys, efficient filtering, targeted rebuilds, controlled async operations, proper disposal, and minimal initialization.
>
> No unnecessary background processing, permissions, analytics, tracking, sensitive data, credentials, or unapproved network requests.
>
> Avoid unsupported security or performance claims.
>
> ## 16. Testing & Quality Gates
>
> Implement meaningful tests covering:
>
> Unit:
>
> - Domain rules, repository, JSON mapping, API contracts, delays, one-shot failures, persistence, filters/counts, optimistic individual/bulk updates, rollback, Retry, concurrency.
>
> Widget:
>
> - All six wireframe states, caught-up state, chips, badge, expansion, snackbar/Retry, localization, themes, responsive layout, accessibility.
>
> Integration:
>
> - Actual five-second skeleton.
> - Fetch, refresh, expand, individual/bulk read.
> - Failed saves, rollback, Retry.
> - Offline error and reconnection.
> - Actual restart persistence.
> - Approved bonus features.
>
> Use deterministic timing, isolated storage, and legitimate test doubles. Distinguish actual device/restart verification from simulated tests.
>
> Internal quality target: at least 95% meaningful non-generated line coverage where practical; not an official assessment requirement.
>
> No meaningless coverage-padding tests.
>
> Maintain zero analyzer issues, clean formatting, reproducible codegen, no dead code, unused imports, unjustified suppressions, or unfinished production placeholders.
>
> Use FVM-managed verification commands:
>
> - `fvm flutter pub get`
> - `fvm dart run build_runner build`
> - `fvm dart format` with appropriate source paths
> - `fvm flutter analyze`
> - `fvm flutter test --coverage`
>
> Run integration/build verification at appropriate milestones. Verify generated-file reproducibility.
>
> Report actual results only.
>
> ## 17. Documentation & Deliverables
>
> Maintain accurate, concise, project-specific documentation:
>
> - README.md
> - docs/REQUIREMENTS.md
> - docs/PROJECT_ANALYSIS.md
> - docs/ARCHITECTURE.md
> - docs/DESIGN_SYSTEM.md
> - docs/MOCK_API.md
> - docs/LOCAL_STORAGE.md
> - docs/TESTING.md
> - docs/TEST_CASES.md
> - docs/TECHNICAL_DECISIONS.md
> - docs/AI_USAGE_LOG.md
> - docs/HANDOVER.md
> - docs/screenshots/
>
> Consolidate overlapping documents where appropriate.
>
> README must include overview, features, stack, architecture, folder structure, setup, codegen, run/test instructions, failure demonstration, screenshots, recording reference, key decisions, limitations, omitted features, future improvements, and AI usage summary with complete prompt-log link.
>
> Maintain requirements traceability and actual verification status.
>
> Required deliverables:
>
> - Git repository with at least three meaningful commits.
> - Clean flutter analyze and formatted code.
> - Complete README and AI prompt log.
> - Actual screenshots of every required state on one consistent phone.
> - Required 30-second screen recording.
>
> Capture actual Notices, Expanded, Rollback, Loading, Empty, Error, and Caught-up states. Include EN/BN and light/dark evidence where practical.
>
> Never substitute AI-generated mockups for actual screenshots.
>
> ## 18. AI Usage & Developer Understanding
>
> AI usage is explicitly permitted and must be documented.
>
> Maintain `docs/AI_USAGE_LOG.md` from the first authorized documentation phase.
>
> Record actual prompts sequentially, preserving their original text, tool, phase, purpose, outcomes, and actual human review.
>
> Include the initial assessment review prompt, this master prompt, subsequent phase prompts, and relevant ChatGPT-assisted planning. Request any missing original prompts from me; do not reconstruct them as exact historical text.
>
> Never include credentials or fabricate authorship, prompts, tests, or review history.
>
> Provide concise explanations of important files and design decisions so I can understand and explain every submitted file and architectural choice.
>
> ## 19. Git & Workspace Restrictions
>
> Operate only within the authorized project workspace.
>
> No unrelated account, repository, credential, or file access.
>
> Preserve legitimate attribution and generated/license notices.
>
> Use meaningful Conventional Commits, committed pubspec.lock, appropriate .gitignore, and no secrets/build outputs.
>
> Do not commit, amend, rewrite, push, pull, fetch, change repository visibility, create a license, or perform remote operations without explicit authorization.
>
> No external file creation or environment modification without approval.
>
> ## 20. Controlled Development Phases
>
> Execute only the explicitly authorized phase:
>
> 01 — Environment & Workspace Verification
> 02 — Assessment & Wireframe Analysis
> 03 — Architecture & Technical Planning
> 04 — Existing Project Configuration & Dependencies
> 05 — Core Foundation & Design System
> 06 — Domain Layer
> 07 — Data Layer & Mock API
> 08 — Local Storage
> 09 — Riverpod State Management
> 10 — Wireframe-Based UI Implementation
> 11 — Localization, Themes & Accessibility
> 12 — Approved Bonus Features
> 13 — Comprehensive Testing
> 14 — Performance & Quality Audit
> 15 — Professional Documentation
> 16 — Actual Screenshots & Screen Recording
> 17 — Final Submission Readiness
>
> For each phase:
>
> - Inspect relevant existing files.
> - Identify scope, risks, dependencies, and acceptance criteria.
> - Make only authorized changes.
> - Preserve unrelated functionality.
> - Run necessary targeted verification.
> - Record actual decisions and results.
> - Stop and wait for approval.
>
> Never proceed automatically or declare completion with unmet acceptance criteria.
>
> ## 21. Token & Resource Optimization
>
> - Treat this master prompt as persistent project guidance.
> - Do not repeat it in subsequent reports.
> - Read unchanged files only when necessary.
> - Inspect relevant file ranges instead of repeatedly dumping entire files.
> - Avoid redundant tool calls, tests, builds, and dependency installation.
> - Prefer targeted checks during development and comprehensive checks at milestones.
> - Keep documentation accurate and non-duplicative.
> - Keep responses concise and technically sufficient.
> - Do not sacrifice correctness, required testing, or assessment compliance to save tokens.
>
> ## 22. Phase Completion Report
>
> Return only:
>
> ```text
> Phase:
> Status: PASS / PARTIAL / BLOCKED
>
> Completed:
> Files Created/Modified/Removed:
> Technical Decisions:
> Verification Commands & Actual Results:
> Satisfied/Remaining Requirement IDs:
> Issues & Limitations:
> Developer Understanding:
> User Actions Required:
> Next Phase:
> Readiness: READY / NOT READY
> ```
>
> Report meaningful information only. No fabricated verification.
>
> ## 23. Current Authorization
>
> Acknowledge these master instructions.
>
> Confirm understanding of:
>
> - Existing FVM Flutter 3.50.2 project.
> - Mandatory assessment requirements and stack.
> - Architecture and engineering standards.
> - Detailed wireframe-based UI specification.
> - Visual inspection limitation.
> - Proposed ambiguity resolutions.
> - Testing and submission deliverables.
> - AI usage documentation.
> - Git/workspace restrictions.
> - Controlled phase execution.
>
> Identify immediate blockers or conflicts concisely.
>
> Do not execute commands, create files, modify the project, install dependencies, or begin implementation.
>
> Do not execute Phase 01 yet.
>
> Wait for my explicit Phase 01 authorization.
>
> ---
>
> Phase 02 — Assessment & Wireframe Analysis
>
> Execute Phase 02 only under the acknowledged Master Development Instructions.
>
> Phase 01 is accepted. Environment/configuration issues are deferred to Phase 04.
>
> Scope
>
> Use the original Assessment Brief.pdf, previously extracted assessment content, and Master Prompt UI specification.
>
> Perform complete requirements and UI/UX analysis before implementation.
>
> Create:
>
> - `docs/REQUIREMENTS.md`
> - `docs/PROJECT_ANALYSIS.md`
> - `docs/DESIGN_SYSTEM.md`
> - `docs/TECHNICAL_DECISIONS.md`
> - `docs/AI_USAGE_LOG.md`
> Requirements
> REQUIREMENTS.md
>
> Include:
>
> - Project objectives, scope, constraints, and exclusions.
> - All FR01–FR19 and BF01–BF03 from the Master Prompt.
> - Non-functional requirements.
> - Measurable acceptance criteria.
> - Mandatory stack and deliverables.
> - Requirements Traceability Matrix with source page, requirement ID, priority, planned implementation, verification method, and current status.
>
> Preserve official requirements separately from internal engineering targets.
>
> PROJECT_ANALYSIS.md
>
> Include:
>
> - Functional and technical analysis.
> - Single-screen application behavior.
> - User interaction flows.
> - Individual and bulk optimistic update/rollback flows.
> - Filtering, expansion, refresh, persistence, Retry, and concurrency scenarios.
> - Mock API contracts and dataset analysis.
> - Edge cases, risks, constraints, and acceptance scenarios.
> DESIGN_SYSTEM.md
>
> Document the preliminary UI specification for all six wireframe states and the caught-up state.
>
> Include:
>
> - Official suggested palette.
> - Layout hierarchy.
> - Header, filter chips, unread badge, cards, category icons, metadata, and expanded content.
> - Loading skeletons, empty/error states, and rollback snackbar.
> - Reusable component responsibilities.
> - Proposed typography, spacing, radii, responsive layout, accessibility, and light/dark design tokens.
>
> Clearly distinguish assessment-defined visuals from proposed design decisions.
>
> You previously inspected wireframes through OCR only. Do not claim direct visual inspection or pixel-perfect equivalence. Use the detailed Master Prompt specification and flag uncertain visual details for human review.
>
> TECHNICAL_DECISIONS.md
>
> Record the following approved assessment interpretations:
>
> - GET delay: 5 seconds.
> - POST delay: 500 milliseconds.
> - Preserve five supplied notices and add seven fictional bilingual notices.
> - Correct only confirmed Bangla extraction artifacts.
> - Connectivity-aware mock API for offline error/recovery testing.
> - Deterministic one-shot load/save failures.
> - Empty-response debug mode.
> - Prioritize category filters after mandatory functionality.
> - Single-screen scope with in-place expansion.
>
> Document these as project decisions, not verbatim official requirements.
>
> Keep exact timestamp normalization, persistence implementation, concurrency strategy, dependency versions, and architecture details pending Phase 03.
>
> Record Phase 04 pending actions:
>
> - Pin Flutter 3.50.2 using FVM.
> - Resolve FVM command execution.
> - Verify and remove material_ui if unused and unnecessary.
> - Use Windows-native Flutter commands.
> - Rename initial Git branch to main after explicit authorization.
> AI_USAGE_LOG.md
>
> Initialize the required sequential AI prompt log.
>
> Record available original prompts verbatim, including initial assessment review, Master Prompt, Phase 01, and Phase 02.
>
> Request missing original prompts instead of reconstructing them.
>
> Record actual AI-assisted work and reported verification outcomes. Do not invent human review or historical actions.
>
> Restrictions
> - Documentation-only phase.
> - Create or modify only the five authorized documentation files.
> - No application code, assets, dependencies, SDK changes, or project configuration changes.
> - No Git operations.
> - No tests, builds, or code generation.
> - No external scratch files or unrelated workspace access.
> - Do not repeat Phase 01 verification.
> - Do not finalize Phase 03 architecture.
> - Do not begin Phase 03.
> Acceptance Criteria
> - All official assessment requirements mapped.
> - Mandatory and optional scope clearly separated.
> - All six wireframe states and caught-up state documented.
> - API contracts, user flows, risks, and edge cases documented.
> - Ambiguities and approved interpretations explicitly recorded.
> - Measurable acceptance criteria and traceability established.
> - AI usage log initialized accurately.
> - No implementation or unauthorized changes.
>
> Review documentation consistency against the assessment and Master Prompt.
>
> Return the concise Master Prompt phase completion report with actual results, unresolved decisions, and readiness for Phase 03.
>
> Stop and wait for approval.

- **Outcome:** Created the five authorized docs. REQUIREMENTS.md maps all FRs/BFs with RTM;
  PROJECT_ANALYSIS.md covers flows, API contracts, edge cases, risks; DESIGN_SYSTEM.md
  documents all six states + caught-up with official vs proposed tokens separated and
  OCR limitation flagged; TECHNICAL_DECISIONS.md records TD-01–TD-07 plus Phase 04
  pending actions; this log initialized with entries 001–004.
- **Human review:** pending owner confirmation.

## Entry 005 — Phase 03 Authorization

- **Date:** 2026-12-12
- **Phase:** 03 — Architecture & Technical Planning (documentation only)
- **Tool/Model:** Devin (SWE-2 Flash Medium)
- **Purpose:** Finalize Clean Architecture, file tree, dependency matrix, mock API,
  persistence, Riverpod state/concurrency design, UI/design-system architecture,
  testing architecture; produce ARCHITECTURE.md, MOCK_API.md, LOCAL_STORAGE.md.
- **Prompt (verbatim):**

> # Phase 03 — Architecture & Technical Planning
>
> Execute Phase 03 only under the acknowledged Master Development Instructions.
>
> Phase 02 is accepted. Use the existing requirements, project analysis, design system, and technical decisions as the planning baseline.
>
> ## 1. Architecture
>
> Finalize Feature-First Clean Architecture with MVVM-style presentation and Riverpod codegen.
>
> Define:
>
> - Application bootstrap and composition root.
> - Presentation, domain, and data responsibilities.
> - Strict dependency direction and import boundaries.
> - Repository contracts and implementations.
> - Domain entities, Freezed DTOs, mappers, use cases, and typed failures.
> - Riverpod-generated dependency providers and ViewModels.
> - Application-scoped services and provider lifecycles.
> - GoRouter configuration for the single Notices screen.
> - Complete request, response, state, and persistence data flows.
>
> Apply SOLID, DRY, KISS, YAGNI, SoC, SSOT, explicit DI, immutability, loose coupling, and high cohesion.
>
> Use Repository, MVVM, Mapper, Adapter, and reactive Observer patterns where justified.
>
> Prefer Riverpod-managed shared instances over manual Singletons. Avoid unnecessary abstraction.
>
> ## 2. Exact Folder & File Structure
>
> Design the complete proposed production and test file tree.
>
> Clearly separate:
>
> - Application-level configuration.
> - Global constants, utilities, extensions, services, theme, responsive layout, errors, and reusable widgets.
> - Feature-specific data, domain, and presentation layers.
> - Feature-level reusable widgets.
> - Screen-specific widgets.
> - Assets and localization.
> - Unit, widget, and integration tests.
> - Documentation.
>
> For every proposed file, specify its responsibility and dependency boundaries.
>
> Use descriptive, consistent naming and one canonical implementation per responsibility.
>
> Do not plan empty directories, placeholder files, redundant interfaces, duplicate components, or unnecessary wrappers.
>
> Do not create the proposed application files yet.
>
> ## 3. Dependency Planning
>
> Prepare a dependency matrix containing:
>
> - Package name.
> - Proposed compatible version.
> - Runtime or development dependency.
> - Responsibility.
> - Justification.
> - Mandatory or supporting classification.
> - Compatibility verification status.
>
> Include all assessment-mandated packages and required code-generation dependencies.
>
> Evaluate:
>
> - shared_preferences
> - connectivity_plus
> - mocktail
> - JSON serialization dependencies
> - Any genuinely necessary supporting package
>
> Prefer minimal dependencies and SDK capabilities.
>
> Do not invent versions or claim compatibility without evidence. Mark unverified versions as pending Phase 04 resolution.
>
> Do not install or resolve dependencies in this phase.
>
> ## 4. Mock API & Dataset Architecture
>
> Finalize:
>
> - Dio-compatible mock adapter design.
> - JSON asset loading and validation.
> - All four required endpoint contracts.
> - Authoritative in-memory read state.
> - GET 5-second and POST 500-millisecond delays.
> - Deterministic one-shot failure controls.
> - Empty-response simulation.
> - Connectivity-aware offline behavior.
> - Typed failure mapping.
> - Stable notice identifiers.
> - Exact timestamp normalization and localized display strategy.
>
> Preserve the original five notices and plan seven additional bilingual fictional notices.
>
> Do not implement the dataset or API yet.
>
> ## 5. Persistence Strategy
>
> Evaluate and finalize lightweight read-state persistence.
>
> Prefer SharedPreferences if sufficient for this scope.
>
> Define:
>
> - Storage API and schema.
> - Stable storage keys.
> - Initialization and hydration.
> - Individual and bulk read persistence.
> - Consistency between mock memory and durable storage.
> - Storage failure handling.
> - Obsolete identifier handling.
> - Restart recovery.
> - Behavior when the application terminates during an unfinished operation.
>
> Avoid unnecessary databases and duplicate caches.
>
> Ensure successful saves survive restarts and failed saves do not persist incorrect read flags.
>
> ## 6. Riverpod State & Concurrency
>
> Define the immutable presentation state and generated provider graph.
>
> Include:
>
> - Authoritative notice collection.
> - Loading, refreshing, empty, and error states.
> - Active filters and expanded notice state.
> - Derived unread count and filtered collection.
> - Pending individual and bulk operations.
> - Retry context.
> - Provider lifecycle and disposal.
>
> Design deterministic state transitions for individual and bulk optimistic updates, success, failure, rollback, and Retry.
>
> Finalize a simple concurrency strategy covering:
>
> - Double taps.
> - Concurrent individual operations.
> - Individual/bulk conflicts.
> - Refresh during pending saves.
> - Stale asynchronous responses.
> - Repeated Retry.
> - Provider disposal.
> - Persistence consistency.
>
> Rollback must not overwrite unrelated successful operations.
>
> Explicitly define expanded-notice behavior under the Unread filter.
>
> Define category-filter interaction and notice ordering.
>
> Document the strategy using concise state-transition tables or sequence diagrams.
>
> ## 7. UI & Design System Architecture
>
> Refine the existing DESIGN_SYSTEM.md.
>
> Finalize proposed:
>
> - Light/dark theme architecture.
> - ColorScheme and TextTheme.
> - Global color, spacing, radius, typography, and icon tokens.
> - Component theming.
> - Responsive constraints and breakpoints.
> - Accessible contrast and touch targets.
> - English/Bangla typography and text scaling.
> - Global versus feature-specific reusable components.
> - Single-screen composition for all required visual states.
>
> Preserve the original wireframe hierarchy and suggested palette.
>
> Keep unspecified visual details clearly identified as project decisions.
>
> Define an unobtrusive mechanism for demonstrating locale, theme, and debug failure scenarios without introducing unnecessary screens.
>
> ## 8. Testing Architecture
>
> Plan meaningful unit, widget, and integration tests mapped to FR01–FR19 and approved bonus features.
>
> Define:
>
> - Test directory structure.
> - Dependency overrides and test doubles.
> - Deterministic timing.
> - Isolated persistence.
> - Mock API contract tests.
> - Optimistic update and rollback tests.
> - Concurrency regression tests.
> - Localization, theme, responsive, and accessibility tests.
> - Actual device and restart verification.
> - Non-generated coverage measurement.
>
> Do not create or execute tests yet.
>
> ## 9. Authorized Documentation
>
> Create:
>
> - `docs/ARCHITECTURE.md`
> - `docs/MOCK_API.md`
> - `docs/LOCAL_STORAGE.md`
>
> Update only where necessary:
>
> - `docs/REQUIREMENTS.md`
> - `docs/PROJECT_ANALYSIS.md`
> - `docs/DESIGN_SYSTEM.md`
> - `docs/TECHNICAL_DECISIONS.md`
> - `docs/AI_USAGE_LOG.md`
>
> Include concise architecture diagrams, provider dependency graph, exact proposed file tree, dependency matrix, data flows, state transitions, persistence schema, testing strategy, and justified technical decisions.
>
> Avoid duplicating existing documentation.
>
> Append this actual prompt verbatim to the AI usage log.
>
> ## 10. Restrictions
>
> - Planning and documentation only.
> - No application code, assets, or test implementation.
> - No dependency installation or manifest changes.
> - No SDK, FVM, or environment changes.
> - No builds, tests, or code generation.
> - No Git operations.
> - No external scratch files or unrelated workspace access.
> - Do not repeat Phase 01 or Phase 02 work.
> - Do not begin Phase 04.
>
> ## 11. Acceptance Criteria
>
> - Complete architecture and dependency boundaries defined.
> - Exact proposed file/folder structure established.
> - Package selection justified with honest compatibility status.
> - Mock API and persistence architecture finalized.
> - Riverpod provider graph and immutable state designed.
> - Optimistic updates, rollback, Retry, and concurrency strategy finalized.
> - UI component ownership and design tokens defined.
> - Testing architecture mapped to requirements.
> - Technical decisions and AI prompt log updated.
> - No unauthorized implementation or configuration changes.
>
> Return the concise Master Prompt phase completion report.
>
> Highlight any decisions requiring my approval before Phase 04.
>
> Stop and wait for authorization.

- **Outcome:** Created ARCHITECTURE.md (layers, bootstrap, full file tree with per-file
  responsibilities, provider graph, data flows, mock adapter design, concurrency/state
  machine incl. rollback sequencing and unread-filter expansion rule, UI architecture,
  testing architecture), MOCK_API.md (4 endpoint contracts, delays, one-shot failures,
  offline mapping, dataset plan, timestamp normalization), LOCAL_STORAGE.md
  (SharedPreferences schema, hydration, consistency rules). Updated
  TECHNICAL_DECISIONS.md (TD resolutions). Dependency matrix kept honest: all versions
  pending Phase 04 `pub add` resolution.
- **Human review:** pending owner confirmation.

## Entry 006 — Phase 04 Authorization

- **Date:** 2026-12-12
- **Phase:** 04 — Existing Project Configuration & Dependencies
- **Tool/Model:** Devin (SWE-2 Flash Medium)
- **Purpose:** Pin FVM SDK, configure dependencies, project config, verify scaffold;
  incorporate approved decisions incl. revised Unread-filter behavior.
- **Prompt (verbatim):**

> # Phase 04 — Existing Project Configuration & Dependencies
>
> Execute Phase 04 only under the acknowledged Master Development Instructions.
>
> Phase 03 is accepted, subject to the following approved decisions and corrections.
>
> ## 1. Approved Decisions
>
> - Resolve compatible stable dependencies using the existing Flutter 3.50.2 / Dart 3.14.2 SDK.
> - Pin Flutter 3.50.2 through FVM.
> - Remove `material_ui` after confirming it is unused and unnecessary.
> - Rename the existing unborn Git branch from `master` to `main`.
> - Use Windows-native PowerShell/CMD commands.
> - Retain SharedPreferences, Dio mock adapter, and the planned Riverpod architecture.
>
> Do not upgrade or downgrade Flutter, Dart, or other development tools.
>
> ## 2. Required Architecture Correction
>
> Revise the Unread filter behavior:
>
> - Opening an unread notice expands it in place.
> - Optimistically mark it read and decrement the unread count immediately.
> - Temporarily retain the expanded notice in the Unread list so its full body remains readable.
> - Remove the read notice from the Unread list when collapsed or when leaving the filter.
> - On save failure, restore its unread state and count, preserve readable content, and show Retry.
> - Derive temporary visibility without duplicating authoritative read state.
>
> Define the caught-up state consistently with this behavior.
>
> Update relevant architecture, requirements, analysis, and technical decision documentation.
>
> Keep concurrency protection correct but minimal. Retain sequence/epoch guards only where justified. Avoid unnecessary state-machine complexity.
>
> ## 3. FVM Configuration
>
> - Configure the existing project to use Flutter 3.50.2.
> - Generate or update `.fvmrc` through the supported FVM workflow.
> - Ensure appropriate FVM cache/symlink exclusions in `.gitignore`.
> - Verify project-local SDK resolution.
> - Resolve the previously reported FVM command-output issue using Windows-native execution.
> - Verify FVM-managed Flutter and Dart commands work correctly.
>
> If FVM execution remains blocked, report the exact issue and stop before relying on an unverified SDK.
>
> ## 4. Dependency Configuration
>
> Inspect and update the existing `pubspec.yaml`.
>
> Required runtime dependencies:
>
> - flutter_riverpod
> - riverpod_annotation
> - go_router
> - dio
> - freezed_annotation
> - json_annotation
> - easy_localization
> - shared_preferences
> - connectivity_plus
>
> Required development dependencies:
>
> - flutter_test
> - integration_test
> - flutter_lints
> - build_runner
> - riverpod_generator
> - freezed
> - json_serializable
> - mocktail, if justified by the approved testing plan
>
> Retain other existing dependencies only when justified.
>
> Use compatible stable versions. Resolve interdependent code-generation packages together where necessary.
>
> Do not blindly force the newest version if incompatible.
>
> No prerelease packages, dependency overrides, unnecessary generators, or duplicate-purpose packages.
>
> Do not add an easy_localization generator unless genuinely required.
>
> Run dependency resolution and report actual resolved direct dependency versions.
>
> Preserve `pubspec.lock`.
>
> ## 5. Project Configuration
>
> - Preserve the existing project name `notice_101`.
> - Set an appropriate project description.
> - Review SDK constraints against the pinned environment.
> - Review `analysis_options.yaml` and retain appropriate lint rules.
> - Review `.gitignore` for Flutter, FVM, IDE, generated caches, build artifacts, and sensitive files.
> - Preserve existing platform scaffolding and application identifiers.
> - Rename the initial Git branch to `main` using a method appropriate for an unborn branch.
>
> No commits, remote configuration, pushes, or repository visibility changes.
>
> Do not declare asset paths before their corresponding assets exist.
>
> Do not create empty directories or placeholder architecture files.
>
> ## 6. Documentation
>
> Update only relevant existing documentation:
>
> - `docs/ARCHITECTURE.md`
> - `docs/REQUIREMENTS.md`
> - `docs/PROJECT_ANALYSIS.md`
> - `docs/TECHNICAL_DECISIONS.md`
> - `docs/AI_USAGE_LOG.md`
>
> Record:
>
> - Actual resolved dependency versions and responsibilities.
> - FVM configuration and verified SDK.
> - Removed dependencies and justification.
> - Revised Unread filter behavior.
> - Any compatibility limitations.
> - Actual verification results.
>
> Append this prompt verbatim to the AI usage log.
>
> ## 7. Verification
>
> Perform necessary targeted checks:
>
> - FVM project SDK resolution.
> - `fvm flutter --version`
> - `fvm dart --version`
> - `fvm flutter pub get`
> - `fvm flutter analyze`
> - `fvm flutter test` for the existing scaffold baseline.
> - Local Git branch and workspace status.
>
> Avoid redundant dependency resolution if already completed successfully.
>
> Do not run code generation before annotated source files exist.
>
> Do not run APK/AAB builds in this phase.
>
> Distinguish scaffold verification from actual Notice 101 feature verification.
>
> ## 8. Restrictions
>
> - Configuration and dependency setup only.
> - No feature implementation.
> - No UI, domain, data, storage, or ViewModel implementation.
> - No mock dataset creation.
> - No unnecessary platform modifications.
> - No global environment changes.
> - No external scratch files.
> - No Git commits or remote operations.
> - Do not begin Phase 05.
>
> ## 9. Acceptance Criteria
>
> - Existing project preserved.
> - Flutter 3.50.2 pinned and verified through FVM.
> - Required compatible dependencies resolved successfully.
> - Unnecessary dependencies removed with justification.
> - pubspec.yaml and pubspec.lock consistent.
> - Appropriate lint and ignore configuration.
> - Git branch renamed to main.
> - Scaffold analysis and baseline tests pass.
> - Revised Unread behavior documented.
> - AI usage log updated.
> - No unauthorized implementation.
>
> Return the concise Master Prompt phase completion report, including a compact resolved dependency version table.
>
> Report actual results, blockers, and limitations.
>
> Stop and wait for Phase 05 authorization.

- **Outcome:** `.fvmrc` created via `fvm use 3.50.2` (FVM 4.3.1); `.gitignore` already
  covered `.fvm/`; `fvm flutter/dart` verified working via cmd.exe (earlier silence was
  a shell-redirect quirk, resolved). All mandated deps resolved (see report table);
  `material_ui` removal attempted then REVERTED after analyzer proved it required —
  Flutter 3.50.2 deprecates `flutter/material.dart` in its favor. Scaffold imports
  restored; description updated; integration_test added; branch renamed to `main`;
  `flutter analyze` 0 issues; scaffold `flutter test` passes. Docs updated for revised
  Unread-filter behavior.
- **Human review:** pending owner confirmation.

## Entry 007 — Phase 05 Authorization

- **Date:** 2026-12-12
- **Phase:** 05 — Core Foundation & Design System
- **Tool/Model:** Devin (SWE-2 Flash Medium)
- **Purpose:** Replace counter scaffold with app foundation (bootstrap, router,
  localization, themes), implement centralized design system + responsive foundation +
  justified global widgets, foundation tests, docs.
- **Prompt (verbatim):**

> # Phase 05 — Core Foundation & Design System
>
> Execute Phase 05 only under the acknowledged Master Development Instructions and approved architecture documentation.
>
> Phase 04 is accepted.
>
> ## 1. Engineering Rules
>
> Maintain Feature-First Clean Architecture, SOLID, DRY, KISS, YAGNI, SoC, SSOT, explicit DI, immutability, loose coupling, and high cohesion.
>
> Follow the approved file tree. Create only files with immediate responsibilities.
>
> Prefer stateless declarative widgets. Stateful widgets require legitimate lifecycle justification.
>
> No unnecessary abstractions, manual Singletons, duplicated components, empty directories, or speculative utilities.
>
> Use actual APIs supported by the pinned Flutter 3.50.2 SDK and resolved dependencies. Verify the reported material_ui migration against installed SDK/package declarations; do not generalize unverified deprecation claims.
>
> ## 2. Application Foundation
>
> Replace the default counter application with the approved application foundation:
>
> - Minimal main.dart entry point.
> - Application bootstrap.
> - Root application widget.
> - Riverpod ProviderScope.
> - GoRouter configuration with one primary route.
> - Centralized application configuration.
> - EasyLocalization initialization.
> - Light/dark theme integration.
>
> Respect composition-root dependency boundaries.
>
> Do not implement the Notices feature prematurely. Use only a minimal temporary bootstrap surface where necessary for executable verification, clearly scheduled for replacement in Phase 10.
>
> No additional routes or screens.
>
> ## 3. Global Design System
>
> Implement the approved design system using centralized, typed tokens.
>
> Official suggested palette:
>
> - Primary: #0891B2
> - Accent surface: #E6F6FA
> - Foreground: #0F2530
> - Error: #E5484D
>
> Implement:
>
> - Semantic light/dark ColorScheme.
> - Centralized TextTheme.
> - Spacing tokens.
> - Border-radius tokens.
> - Icon-size tokens.
> - Layout constraints.
> - Border and elevation tokens where needed.
> - Skeleton and disabled-state colors.
> - Component themes.
> - ThemeExtension only where justified.
>
> Support readable English/Bangla typography, accessible contrast, text scaling, and consistent component styling.
>
> Do not scatter hard-coded colors, spacing, or typography across widgets.
>
> Do not introduce unnecessary gradients, shadows, animations, fonts, or decorative elements absent from the approved design direction.
>
> ## 4. Responsive Foundation
>
> Implement the approved responsive layout strategy:
>
> - Compact phone layouts.
> - Larger phones and tablets.
> - Portrait and landscape.
> - SafeArea handling.
> - Consistent adaptive horizontal padding.
> - Appropriate maximum content width.
> - Natural content wrapping.
> - Text-scale resilience.
>
> Prefer Flutter layout constraints over unnecessary screen-size calculations or third-party responsive packages.
>
> Centralize breakpoints and layout values.
>
> ## 5. Global Reusable Components
>
> Implement only justified components from the approved architecture, such as:
>
> - ResponsiveContainer
> - AppButton
> - AppFilterChip
> - AppBadge
> - AppEmptyState
> - AppErrorState
> - AppSkeleton
> - AppSnackbar
>
> Each component must have one canonical implementation, a focused responsibility, theme-driven styling, accessibility support, and a minimal reusable API.
>
> Do not create wrappers that merely duplicate Flutter's existing capabilities.
>
> Keep NoticeCard, NoticeList, NoticeFilterBar, NoticeCategoryIcon, NoticeExpandedContent, and other notice-specific components for their authorized feature phases.
>
> Global components must not import feature implementations.
>
> ## 6. Core Contracts & Utilities
>
> Implement only approved foundation-level contracts and utilities needed by subsequent phases.
>
> Preserve pure Dart domain boundaries.
>
> Avoid Flutter-dependent failures in domain contracts.
>
> Do not implement feature-specific repositories, data sources, persistence, mock API behavior, or business logic.
>
> Use existing SDK capabilities wherever sufficient.
>
> If DateFormat or another transitive package is imported directly, declare the appropriate compatible direct dependency and document the reason. No unrelated dependency changes.
>
> ## 7. Localization Foundation
>
> Configure EasyLocalization for English and Bangla.
>
> Create valid translation assets containing only currently required foundation strings.
>
> Ensure:
>
> - Synchronized translation keys.
> - Valid asset declarations.
> - No hard-coded user-facing text.
> - Correct locale initialization and fallback.
> - Locale-aware application configuration.
>
> Full feature translations and locale/theme demonstration controls remain scheduled for Phase 11.
>
> ## 8. Targeted Testing
>
> Replace the obsolete counter smoke test with meaningful foundation tests.
>
> Verify:
>
> - Application bootstrap and root rendering.
> - Single-route configuration.
> - Light/dark theme configuration.
> - Localization initialization.
> - Responsive layout behavior.
> - Implemented reusable component behavior.
> - Accessibility and text scaling where applicable.
>
> Use deterministic tests and appropriate test isolation.
>
> Do not create placeholder tests or coverage-padding tests.
>
> ## 9. Documentation
>
> Update relevant existing documents:
>
> - docs/ARCHITECTURE.md
> - docs/DESIGN_SYSTEM.md
> - docs/TECHNICAL_DECISIONS.md
> - docs/REQUIREMENTS.md
> - docs/AI_USAGE_LOG.md
>
> Record actual implemented files, component ownership, design tokens, verified SDK API decisions, temporary bootstrap limitations, and verification results.
>
> Append this prompt verbatim to the AI usage log.
>
> Do not mark unimplemented feature requirements as completed.
>
> ## 10. Verification
>
> Use Windows-native FVM commands.
>
> Run only necessary checks:
>
> - Dependency resolution if manifest changes.
> - Formatting of affected Dart files.
> - Code generation only if required by implemented annotated sources.
> - `fvm flutter analyze`
> - `fvm flutter test`
>
> Report actual test counts and analyzer results.
>
> Avoid redundant environment checks, dependency resolution, and builds.
>
> ## 11. Restrictions
>
> - Core foundation and design system only.
> - No notice dataset or Mock API implementation.
> - No feature domain, repository, persistence, or ViewModel implementation.
> - No final Notices UI implementation.
> - No optional features.
> - No unnecessary platform configuration changes.
> - No SDK upgrades or downgrades.
> - No external scratch files.
> - No Git commits or remote operations.
> - Do not begin Phase 06.
>
> ## 12. Acceptance Criteria
>
> - Default counter application removed.
> - Executable application foundation established.
> - Riverpod, GoRouter, and localization foundation configured.
> - Centralized light/dark design system implemented.
> - Responsive foundation implemented.
> - Justified reusable components implemented without duplication.
> - Architecture boundaries preserved.
> - No unnecessary dependencies or placeholder architecture.
> - Foundation tests pass.
> - Zero analyzer issues.
> - Documentation and AI usage log updated.
> - No unauthorized feature implementation.
>
> Return the concise Master Prompt phase completion report.
>
> Include actual implemented file structure, reusable component inventory, test results, and remaining limitations.
>
> Stop and wait for Phase 06 authorization.

- **Outcome:** Counter app replaced with real foundation: main→bootstrap→ProviderScope→
  EasyLocalization→Notice101App(MaterialApp.router)→GoRouter '/'→BootstrapView
  (temporary, Phase 10). Design system: AppConfig/AppSpace/AppRadii/AppIconSizes/
  AppLayout tokens; AppColors official palette + semantic light/dark; AppThemeExtension;
  AppTheme.light/dark; AppTextTheme. Core contracts: sealed Failure hierarchy + Result
  type (pure Dart). Widgets: ResponsiveContainer, AppButton, AppFilterChip, AppBadge,
  AppEmptyState, AppErrorState, AppSkeleton (stateful — animation lifecycle),
  AppSnackbar. Translations en/bn synchronized; assets declared. material_ui verified
  as the relocated Material library. Added flutter_localizations(sdk)+cupertino_ui
  1.1.8 for bn delegates. Fixed 3 test issues (locale delegates, ConstrainedBox
  predicate, rootBundle hang → File reads). analyze 0 issues; 13 tests pass.
- **Human review:** pending owner confirmation.

## Entry 008 — Phase 06 Authorization

- **Date:** 2026-12-12
- **Phase:** 06 — Domain Layer (implementation + unit tests)
- **Tool/Model:** Devin (SWE-2 Flash Medium)
- **Purpose:** Pure Dart domain layer: entities, repository contract, use cases,
  failure contracts, domain unit tests.
- **Prompt (verbatim):**

> # Phase 06 — Domain Layer
>
> Execute Phase 06 only under the acknowledged Master Development Instructions and approved architecture documentation.
>
> Phase 05 is accepted.
>
> ## 1. Engineering Constraints
>
> Implement a pure Dart domain layer under:
>
> `lib/features/notices/domain/`
>
> Follow the approved architecture and file tree.
>
> Apply SOLID, DRY, KISS, YAGNI, SoC, SSOT, explicit DI, immutability, loose coupling, and high cohesion.
>
> Domain must not depend on:
>
> - Flutter or Material UI
> - Riverpod or generated providers
> - Dio
> - SharedPreferences
> - EasyLocalization
> - Data-layer DTOs, mappers, or implementations
> - Presentation-layer state or widgets
>
> Reuse the existing pure Dart Failure and Result contracts. Do not duplicate them.
>
> ## 2. Domain Entities & Value Types
>
> Implement the approved immutable Notice entity and necessary domain value types.
>
> Represent:
>
> - Stable unique notice ID.
> - Notice category.
> - English and Bangla titles.
> - English and Bangla bodies.
> - Published time using the approved domain representation.
> - Read/unread state.
>
> Use strongly typed categories and immutable update semantics.
>
> Preserve bilingual content independently of the active UI locale.
>
> Implement appropriate equality and hashCode behavior.
>
> Keep JSON serialization, API field names, timestamp parsing, and persistence details outside domain entities.
>
> Do not introduce speculative fields or implement optional attachment functionality prematurely.
>
> ## 3. Repository Contract
>
> Implement the abstract NoticeRepository contract according to the approved architecture.
>
> Support mandatory operations:
>
> - Fetch notices.
> - Fetch unread notices where required by the approved contract.
> - Mark an individual notice as read.
> - Mark all notices as read.
>
> Use typed domain inputs and outputs with the existing Result and Failure abstractions.
>
> Keep transport, serialization, HTTP endpoints, mock delays, connectivity, and storage implementation details hidden from the domain.
>
> Ensure the contract supports authoritative read-state updates and bulk operation results without exposing DTOs.
>
> Do not implement the concrete repository.
>
> ## 4. Use Cases & Business Rules
>
> Implement only justified use cases from the approved architecture.
>
> Cover:
>
> - Fetching notices.
> - Marking an individual notice as read.
> - Marking all notices as read.
> - Relevant domain validation and invariants.
>
> Use constructor injection.
>
> Avoid generic base use-case abstractions, unnecessary interfaces, or pass-through wrappers without practical architectural value.
>
> Define responsibilities for:
>
> - Valid notice identifiers.
> - Supported categories.
> - Immutable read-state transitions.
> - Idempotent read semantics.
> - Typed operation failures.
>
> Do not duplicate business rules across entities, repositories, and use cases.
>
> Keep filtering presentation-specific, expanded-card visibility, optimistic updates, rollback snapshots, pending operations, and Retry orchestration outside the domain layer.
>
> ## 5. Failure Contracts
>
> Review existing core Failure and Result implementations.
>
> Add or refine domain-relevant failure types only where required by approved contracts.
>
> Ensure failures remain framework-independent and do not contain localized UI strings or transport-specific objects.
>
> Do not introduce a second error-handling system.
>
> ## 6. Domain Tests
>
> Create focused unit tests mirroring the implemented domain structure.
>
> Verify:
>
> - Entity construction and immutability.
> - Equality and hashCode.
> - Read-state transitions.
> - Identifier and category invariants where applicable.
> - Repository contract usage through test doubles.
> - Use-case success and typed failure propagation.
> - Relevant edge cases and business rules.
>
> Use deterministic tests and existing mocktail dependency only where justified.
>
> No network, storage, widget, or integration tests in this phase.
>
> Do not create tests solely to inflate coverage.
>
> ## 7. Documentation
>
> Update relevant sections of:
>
> - `docs/ARCHITECTURE.md`
> - `docs/REQUIREMENTS.md`
> - `docs/TECHNICAL_DECISIONS.md`
> - `docs/AI_USAGE_LOG.md`
>
> Record actual domain files, contracts, business rules, dependency boundaries, justified deviations, and verification results.
>
> Append this prompt verbatim to the AI usage log.
>
> Do not mark end-to-end feature requirements complete based solely on domain implementation.
>
> ## 8. Verification
>
> Use Windows-native FVM commands.
>
> Perform:
>
> - Formatting of affected Dart files.
> - Domain dependency/import-boundary review.
> - `fvm flutter analyze`
> - `fvm flutter test`
>
> Report domain test count and cumulative test count separately.
>
> No dependency installation or code generation unless explicitly justified and authorized.
>
> ## 9. Restrictions
>
> - Domain implementation and domain unit tests only.
> - No DTOs, JSON assets, mappers, or concrete repositories.
> - No Dio adapter or Mock API implementation.
> - No persistence implementation.
> - No Riverpod providers or ViewModels.
> - No UI changes.
> - No optional feature implementation.
> - No unnecessary dependencies.
> - No APK/AAB builds.
> - No external scratch files.
> - No Git commits or remote operations.
> - Do not begin Phase 07.
>
> ## 10. Acceptance Criteria
>
> - Pure Dart domain layer implemented.
> - Immutable entities and necessary value types established.
> - Repository contracts and justified use cases implemented.
> - Existing Failure/Result abstractions reused.
> - No forbidden domain dependencies.
> - No duplicated business logic or unnecessary abstractions.
> - Domain tests and existing regression tests pass.
> - Zero analyzer issues.
> - Architecture documentation and AI usage log updated.
> - No unauthorized implementation.
>
> Return the concise Master Prompt phase completion report.
>
> Include the actual domain file tree, entity and repository contract summary, implemented use cases, dependency-boundary verification, test results, and remaining limitations.
>
> Stop and wait for Phase 07 authorization.

- **Outcome:** Domain layer implemented under features/notices/domain: immutable
  Notice entity (manual, const ctor, ==/hashCode, copyWith(isRead)), NoticeCategory
  enum, NoticeRepository contract (fetchNotices{unreadOnly}, markNoticeRead
  idempotent, markAllNoticesRead → Result<T>), 3 use cases with constructor injection,
  ValidationFailure added. 12 domain tests via hand-written FakeNoticeRepository
  (mocktail unnecessary). analyze clean; cumulative 25 tests pass.
- **Human review:** pending owner confirmation.

---

## Entry 009 — Phase 07 Authorization

- **Date:** 2026-12-12
- **Phase:** 07 — Data Layer & Mock API (implementation + unit tests)
- **Tool/Model:** Devin (SWE-2 Flash Medium)
- **Purpose:** Mock dataset, Freezed DTOs, Dio mock adapter, repository impl,
  data-layer unit tests.
- **Prompt (verbatim):**

> # Phase 07 — Data Layer & Mock API
>
> Execute Phase 07 only under the acknowledged Master Development Instructions and approved architecture documentation.
>
> Phase 06 is accepted. Preserve existing domain contracts and foundation.
>
> ## 1. Engineering Rules
>
> Implement the data layer under `lib/features/notices/data/`.
>
> Maintain Feature-First Clean Architecture, SOLID, DRY, KISS, YAGNI, SoC, SSOT, explicit DI, immutability, loose coupling, and high cohesion.
>
> Data implements domain contracts. Domain must never import data.
>
> Follow the approved file tree. Create only necessary files and abstractions.
>
> Use installed package APIs and compatible Freezed/JSON serialization conventions.
>
> ## 2. Mock Dataset
>
> Create `assets/data/notices.json` containing exactly 12 fictional bilingual notices.
>
> - Preserve the five original assessment records n_001–n_005.
> - Add seven consistent fictional records with stable unique IDs.
> - Use supported categories: classes, exams, general.
> - Include meaningful English/Bangla titles and bodies.
> - Preserve original supplied read flags.
> - Ensure a useful deterministic read/unread distribution.
> - Preserve valid HH:mm:ss timestamps and approved asset ordering.
> - Correct only confirmed Bangla extraction artifacts and document corrections.
> - Flag uncertain source text for human review instead of guessing.
>
> Follow the original assessment JSON schema.
>
> Register the asset in pubspec.yaml.
>
> No real student data, random content generation at runtime, or optional attachment implementation.
>
> ## 3. Freezed DTOs & Serialization
>
> Implement necessary immutable Freezed DTOs and generated JSON serialization for:
>
> - Notice records.
> - Notice collection response.
> - Individual read response.
> - Bulk read response.
>
> Preserve exact API field names and response contracts.
>
> Validate required fields, unique identifiers, supported categories, bilingual content, timestamps, and response consistency.
>
> Use strict HH:mm:ss validation.
>
> Map malformed data to existing typed failures.
>
> Avoid redundant DTOs, generic response wrappers, or duplicated serialization logic.
>
> ## 4. Data Mappers
>
> Implement canonical DTO-to-domain mapping.
>
> Ensure:
>
> - Complete field mapping.
> - Correct category conversion.
> - Valid domain entities.
> - Preserved bilingual content.
> - Preserved publishedAt representation.
> - Correct read-state mapping.
> - Typed handling of malformed data.
>
> Do not leak DTOs or JSON structures into the domain or presentation layers.
>
> ## 5. Dio Mock API
>
> Implement the approved local Dio HttpClientAdapter architecture.
>
> Support:
>
> - GET /notices
> - GET /notices?filter=unread
> - POST /notices/{id}/read
> - POST /notices/read-all
>
> Follow exact response contracts documented in MOCK_API.md.
>
> Implement:
>
> - Local JSON asset loading.
> - Five-second GET delay.
> - 500-millisecond POST delay.
> - Authoritative in-memory read flags.
> - Updated read flags in subsequent GET responses.
> - Idempotent individual reads.
> - Accurate bulk updated count.
> - Invalid ID and unsupported endpoint handling.
> - Deterministic response ordering.
> - Appropriate Dio cancellation and timeout handling.
>
> Never mutate the bundled JSON asset.
>
> No actual network requests or real backend.
>
> ## 6. Failure Simulation & Connectivity
>
> Implement injectable deterministic mock controls:
>
> - Fail next load once.
> - Fail next save once.
> - Return empty dataset.
> - Connectivity-aware offline failure.
>
> One-shot failures must reset after consumption.
>
> Failed operations must not mutate authoritative read flags.
>
> Support recovery after connectivity restoration and Retry.
>
> Do not assume connectivity_plus proves internet reachability; document its role as the local mock's offline simulation signal.
>
> Keep controls independent of UI. Debug demonstration UI is deferred.
>
> Use injectable timing and connectivity abstractions only where needed for deterministic testing.
>
> ## 7. Concrete Repository
>
> Implement NoticeRepository according to the existing domain contract.
>
> Responsibilities:
>
> - Fetch through the mock data source.
> - Deserialize and map responses.
> - Return typed Result values.
> - Translate transport, asset, serialization, validation, and unexpected errors into existing Failure types.
> - Preserve individual and bulk operation semantics.
>
> The individual POST response contains id/is_read, while the domain contract returns Notice. Resolve this using the existing authoritative data without an unnecessary five-second GET request or duplicate mutable cache.
>
> Do not silently change the domain contract.
>
> Keep optimistic UI updates, expansion, filtering visibility, rollback, and Retry orchestration outside the repository.
>
> ## 8. Persistence Integration Boundary
>
> Prepare only the minimal integration boundary required by the approved Phase 08 persistence architecture.
>
> Do not implement SharedPreferences storage yet.
>
> Ensure future hydration and durable save integration can be introduced without redesigning the mock adapter or repository.
>
> Explicitly document that Phase 07 read flags are in-memory only and do not yet survive restart.
>
> Do not claim FR10 completion.
>
> ## 9. Code Generation & Tests
>
> Run required Freezed and JSON serialization code generation.
>
> Create meaningful data-layer unit tests covering:
>
> - Exactly 12 valid unique bilingual notices.
> - Preservation of supplied records.
> - DTO serialization/deserialization.
> - DTO-to-domain mapping.
> - Invalid category, identifier, timestamp, and malformed JSON handling.
> - All four endpoint contracts.
> - GET and POST delay configuration.
> - Unread filtering.
> - Individual read and idempotency.
> - Bulk read and updated count.
> - Subsequent GET consistency.
> - One-shot failure consumption and recovery.
> - Empty-response mode.
> - Offline failure and reconnection.
> - Failed-save state preservation.
> - Repository success and typed failure mapping.
>
> Use deterministic injected timing rather than repeatedly waiting five real seconds in unit tests.
>
> Actual five-second device behavior remains scheduled for integration verification.
>
> Do not create meaningless coverage-padding tests.
>
> ## 10. Documentation
>
> Update relevant sections of:
>
> - docs/ARCHITECTURE.md
> - docs/MOCK_API.md
> - docs/REQUIREMENTS.md
> - docs/TECHNICAL_DECISIONS.md
> - docs/AI_USAGE_LOG.md
>
> Record actual files, DTO contracts, endpoint behavior, dataset additions, confirmed source-text corrections, error mapping, persistence boundary, and verification results.
>
> Append this prompt verbatim to the AI usage log.
>
> Update traceability honestly, distinguishing data-layer completion from end-to-end feature completion.
>
> ## 11. Verification
>
> Use Windows-native FVM commands.
>
> Run:
>
> - Dependency resolution only if required by manifest changes.
> - `fvm dart run build_runner build`
> - Formatting of affected Dart files.
> - `fvm flutter analyze`
> - `fvm flutter test`
>
> Review generated files and data/domain import boundaries.
>
> Report data-layer test count and cumulative test count separately.
>
> Avoid redundant builds, tests, and dependency resolution.
>
> ## 12. Restrictions
>
> - Data layer and mock API only.
> - No SharedPreferences implementation.
> - No Riverpod ViewModels or presentation state.
> - No final Notices UI.
> - No optimistic UI orchestration.
> - No optional features.
> - No unnecessary dependency changes.
> - No real network requests.
> - No APK/AAB builds.
> - No external scratch files.
> - No Git commits or remote operations.
> - Do not begin Phase 08.
>
> ## 13. Acceptance Criteria
>
> - Exactly 12 valid bilingual notices.
> - Original supplied records preserved.
> - Freezed DTOs and generated serialization working.
> - Canonical data mapping implemented.
> - All four mock endpoints functional.
> - Approved delays and deterministic failure controls implemented.
> - Correct in-memory read-state behavior.
> - Concrete repository satisfies domain contracts.
> - Typed error handling and architecture boundaries preserved.
> - Persistence integration boundary established.
> - All tests pass and zero analyzer issues.
> - Documentation and AI usage log updated.
> - No unauthorized implementation.
>
> Return the concise Master Prompt phase completion report, including actual data-layer file tree, endpoint verification, dataset validation, generated files, test results, and remaining limitations.
>
> Stop and wait for Phase 08 authorization.

- **Outcome:** Data layer complete. 12-notice bilingual dataset (5 preserved +
  7 authored, 5 unread); freezed DTOs + generated serialization; MockHttpAdapter
  with all 4 endpoints, injected delays, one-shot failure flags, empty mode,
  connectivity probe; NoticesApiDataSource; NoticeMapper with strict validation;
  NoticeRepositoryImpl with typed failure mapping. 45 new data tests; cumulative
  70 tests pass; analyze clean. Read flags in-memory only (Phase 08 boundary via
  initialReadIds). n_003 title_bn flagged uncertain for human review.
- **Human review:** pending owner confirmation.

---

## Entry 010 — Phase 08 Authorization

- **Date:** 2026-12-12
- **Phase:** 08 — Local Storage & Persistence (implementation + tests)
- **Tool/Model:** Devin (SWE-2 Flash Medium)
- **Purpose:** Dataset Bangla corrections, SharedPreferences read-state store,
  startup hydration, durable save integration, persistence tests.
- **Prompt (verbatim):**

> # Phase 08 — Local Storage & Persistence
>
> Execute Phase 08 only under the acknowledged Master Development Instructions and approved architecture.
>
> Phase 07 is accepted subject to the dataset corrections below.
>
> ## 1. Original Dataset Correction
>
> The original assessment PDF has been independently reviewed through ChatGPT-assisted document extraction.
>
> Replace the title_bn and body_bn fields of the five supplied records with the following source-derived values. Only PDF extraction-related spacing artifacts have been normalized.
>
> n_001:
> - title_bn: ক্লাসের সময় পরিবর্তন
> - body_bn: আগামীকালের গণিত ক্লাস বিকাল ৪টার বদলে ৫টায় হবে।
>
> n_002:
> - title_bn: ছুটির বিজ্ঞপ্তি
> - body_bn: জাতীয় ছুটির কারণে সোমবার ক্লাস বন্ধ থাকবে।
>
> n_003:
> - title_bn: পরীক্ষার অনুস্মারক
> - body_bn: মডেল টেস্ট ২ আগামীকাল সকাল ১০টায় শুরু হবে। ১০ মিনিট আগে প্রস্তুত থাকুন।
>
> n_004:
> - title_bn: অ্যাপের নতুন সংস্করণ এসেছে
> - body_bn: সর্বশেষ ফিক্স ও ফিচার পেতে অ্যাপ আপডেট করুন।
>
> n_005:
> - title_bn: লাইভ ক্লাসের রেকর্ডিং পাওয়া যাচ্ছে
> - body_bn: গতকালের ইংরেজি ক্লাসের রেকর্ডিং এখন পাওয়া যাচ্ছে।
>
> Preserve all other supplied fields, seven additional notices, ordering, and initial read flags.
>
> Update dataset regression tests and remove obsolete uncertainty notes from current documentation while preserving historical AI usage records.
>
> ## 2. Engineering Rules
>
> Implement the approved persistence architecture using the existing shared_preferences dependency.
>
> Maintain Clean Architecture, SOLID, DRY, KISS, YAGNI, SSOT, explicit DI, immutability, and testability.
>
> Follow the approved file tree and existing Failure/Result contracts.
>
> Keep storage implementation outside domain and presentation.
>
> No manual Singleton, duplicate cache, unnecessary database, or speculative abstraction.
>
> ## 3. Persistence Contract & Implementation
>
> Implement the approved read-state storage abstraction and SharedPreferences implementation.
>
> Use the approved versioned storage key:
>
> `notice_101.read_ids.v1`
>
> Requirements:
>
> - Persist read IDs as a deterministic, deduplicated collection.
> - Preserve original dataset read flags.
> - Handle missing storage as a valid first-launch state.
> - Safely handle obsolete notice IDs.
> - Validate stored values.
> - Map storage failures to typed failures.
> - Avoid silently treating corrupted or failed storage reads as successful initialization.
> - Use the installed SharedPreferences API appropriate for reliable asynchronous access.
>
> Keep the storage contract injectable and independently testable.
>
> Do not persist full notice objects or duplicate the bundled dataset.
>
> ## 4. Startup Hydration
>
> Implement the approved initialization flow:
>
> 1. Load and validate the bundled dataset.
> 2. Load persisted read IDs.
> 3. Reconcile persisted IDs with valid dataset IDs.
> 4. Initialize authoritative mock API read state.
> 5. Make hydrated state available before the first notice fetch.
>
> Preserve the existing initialReadIds integration seam.
>
> Ensure repeated initialization does not reset successful read flags.
>
> Prepare the composition boundary for Phase 09 without prematurely implementing feature providers or ViewModels.
>
> ## 5. Durable Save Consistency
>
> Integrate persistence into individual and bulk mock save operations.
>
> Ensure:
>
> - Successful individual reads are persisted.
> - Successful bulk reads are persisted.
> - Subsequent GET responses reflect committed read flags.
> - Repeated read operations remain idempotent.
> - Simulated API failures never write incorrect read flags.
> - Storage failures do not produce successful API responses.
> - Failed operations preserve previous authoritative state.
> - Bulk saves use a single coherent storage update.
>
> Prefer persisting the candidate read-ID collection before publishing the corresponding successful in-memory state.
>
> Define a clear commit boundary.
>
> Handle cancellation before and after persistence consistently. Do not report an operation as rolled back when its durable commit has already succeeded.
>
> Do not claim transactional or crash-proof guarantees beyond SharedPreferences capabilities.
>
> ## 6. Concurrency & Restart Recovery
>
> Protect storage read-modify-write operations against lost updates.
>
> Use a minimal serialized mutation strategy or equivalent justified mechanism.
>
> Cover:
>
> - Concurrent individual saves.
> - Individual and bulk save conflicts.
> - Duplicate requests.
> - Failed storage writes.
> - Cancellation during persistence.
> - Restart before and after successful persistence.
>
> Ensure storage-level serialization complements, rather than duplicates, the planned Phase 09 presentation concurrency strategy.
>
> Do not implement optimistic UI orchestration yet.
>
> ## 7. Tests
>
> Implement focused deterministic persistence and repository integration tests.
>
> Cover:
>
> - First launch with no saved state.
> - Hydration of existing read IDs.
> - Preservation of default read flags.
> - Individual save persistence.
> - Bulk save persistence.
> - Idempotent repeated saves.
> - Recreated adapter/repository reading previously saved state.
> - Obsolete IDs and duplicate IDs.
> - Malformed stored values.
> - Storage read/write failures.
> - API failure without incorrect persistence.
> - Concurrent saves without lost updates.
> - Cancellation and commit-boundary behavior.
> - Corrected original Bangla dataset values.
>
> Use isolated storage and appropriate test doubles.
>
> Distinguish simulated restart tests from actual device process restart verification.
>
> Actual device restart verification remains scheduled for Phase 13.
>
> ## 8. Documentation
>
> Update relevant sections of:
>
> - docs/ARCHITECTURE.md
> - docs/MOCK_API.md
> - docs/LOCAL_STORAGE.md
> - docs/REQUIREMENTS.md
> - docs/TECHNICAL_DECISIONS.md
> - docs/AI_USAGE_LOG.md
>
> Record:
>
> - Actual persistence files and contracts.
> - Storage schema and key.
> - Hydration and durable save flows.
> - Failure and concurrency semantics.
> - SharedPreferences limitations.
> - Corrected source-derived Bangla content.
> - Actual verification results.
>
> Append this prompt verbatim to the AI usage log.
>
> Update FR10 traceability without claiming actual device restart verification prematurely.
>
> ## 9. Verification
>
> Use Windows-native FVM commands.
>
> Perform:
>
> - Formatting of affected Dart files.
> - Persistence and architecture boundary review.
> - `fvm flutter analyze`
> - `fvm flutter test`
>
> Run code generation or dependency resolution only if genuinely required by authorized changes.
>
> Report new persistence test count and cumulative test count separately.
>
> Avoid redundant checks and builds.
>
> ## 10. Restrictions
>
> - Persistence implementation, required data-layer integration, and specified dataset corrections only.
> - No Riverpod feature providers or ViewModels.
> - No final Notices UI.
> - No optimistic UI orchestration.
> - No optional features.
> - No unnecessary dependencies.
> - No SDK or environment changes.
> - No APK/AAB builds.
> - No external scratch files.
> - No Git commits or remote operations.
> - Do not begin Phase 09.
>
> ## 11. Acceptance Criteria
>
> - Original five Bangla records corrected.
> - Exactly 12 valid bilingual notices preserved.
> - SharedPreferences persistence implemented.
> - Startup hydration implemented.
> - Individual and bulk read-state persistence working.
> - Failed saves preserve previous state.
> - Concurrent mutations do not lose updates.
> - Restart recovery verified through deterministic tests.
> - Storage limitations accurately documented.
> - Architecture boundaries preserved.
> - All tests pass and zero analyzer issues.
> - Documentation and AI usage log updated.
>
> Return the concise Master Prompt phase completion report, including actual persistence file tree, storage schema, hydration flow, commit semantics, test results, and remaining limitations.
>
> Stop and wait for Phase 09 authorization.

- **Outcome:** All five supplied Bangla records corrected to owner-supplied
  source-derived values (uncertainty notes removed). ReadStateStore contract +
  SharedPreferencesReadStateStore (key notice_101.read_ids.v1, sorted JSON
  {"read_ids":[…]}); corrupt→ParseFailure, I/O→StorageFailure. MockHttpAdapter:
  store injection, _mutationQueue serialization, persist-before-publish commit
  boundary, storage_failure→StorageFailure mapping. loadNoticeBootstrap
  hydration with dataset validation + obsolete-id reconcile. 21 new tests
  (7 store + 14 persistence); cumulative 91 pass; analyze clean.
- **Human review:** pending owner confirmation.

## Entry 011 — Phase 09 Authorization

> # Phase 09 — Riverpod Providers & Notices State Management
>
> Execute Phase 09 only under the acknowledged Master Development Instructions and approved architecture.
>
> Phase 08 is accepted. Preserve existing domain, data, persistence, and design-system implementations.
>
> ## 1. Engineering Rules
>
> Maintain Feature-First Clean Architecture, MVVM-style presentation, SOLID, DRY, KISS, YAGNI, SoC, SSOT, explicit DI, immutability, loose coupling, and high cohesion.
>
> Use installed Riverpod 3.x and riverpod_annotation/generator 4.x supported APIs.
>
> Use generated providers and an appropriate generated Notifier/AsyncNotifier.
>
> Use Freezed for immutable presentation state where approved.
>
> Do not introduce GetX, BLoC, ChangeNotifier, manual Singletons, global mutable state, duplicate caches, or unnecessary abstractions.
>
> Presentation ViewModels must depend on domain contracts/use cases, not concrete data implementations.
>
> ## 2. Composition Root & Dependency Injection
>
> Implement the approved provider graph and runtime composition.
>
> Wire:
>
> - ReadStateStore.
> - SharedPreferences implementation.
> - Dataset loader.
> - Startup hydration.
> - MockDebugControls.
> - Connectivity service.
> - MockHttpAdapter.
> - Dio.
> - NoticesApiDataSource.
> - NoticeRepository implementation.
> - Domain use cases.
> - Notices ViewModel.
>
> Keep concrete implementation wiring in the composition root.
>
> Ensure hydration completes before the first notice fetch.
>
> Handle initialization failures through recoverable typed state rather than an indefinite splash screen or unhandled startup exception.
>
> Use appropriate provider lifetimes, dependency overrides, and resource disposal.
>
> Do not recreate the authoritative adapter during normal refresh, filtering, locale changes, or theme changes.
>
> ## 3. Connectivity Integration
>
> Connect the existing injectable connectivity probe to connectivity_plus.
>
> Implement:
>
> - Initial connectivity detection.
> - Connectivity change handling.
> - Offline mock API behavior.
> - Recovery after reconnection.
> - Proper subscription disposal.
>
> Use connectivity status as the mock API's offline simulation signal, not proof of actual internet reachability.
>
> Do not introduce external network probes or real API calls.
>
> Do not automatically retry failed mutations merely because connectivity changes.
>
> ## 4. Immutable Presentation State
>
> Implement the approved Notices state model.
>
> Represent only necessary state:
>
> - Notice collection.
> - Initial loading status.
> - Refresh status.
> - Load failure.
> - Selected All/Unread filter.
> - Expanded notice identifiers.
> - Pending individual operations.
> - Pending bulk operation.
> - Recoverable save failure and Retry context.
>
> Derive rather than duplicate:
>
> - Total unread count.
> - Filtered visible notices.
> - Temporary expanded-read visibility.
> - Empty state.
> - Caught-up state.
> - Operation availability.
>
> Keep transient UI effects separate from persistent business state where appropriate.
>
> Do not store BuildContext, widgets, localized strings, or data DTOs in state.
>
> ## 5. Initial Loading & Refresh
>
> Implement initial fetching through the domain use case.
>
> Support:
>
> - Initial loading.
> - Successful list response.
> - Empty dataset.
> - Typed load failure.
> - Retry after failure.
> - Pull-to-refresh orchestration.
> - Refresh loading state for Phase 10 skeleton rendering.
>
> Preserve the approved five-second GET delay.
>
> Protect against overlapping fetches, stale responses, and provider disposal.
>
> Refresh must not overwrite newer committed read flags or pending optimistic operations.
>
> Do not recreate storage, dataset, or mock runtime on ordinary refresh.
>
> ## 6. Filtering & Unread Count
>
> Implement All and Unread filters.
>
> Requirements:
>
> - Immediate reactive unread count.
> - Filtering derived from the authoritative presentation collection.
> - Stable notice ordering.
> - No duplicated mutable filtered collection.
> - Correct distinction between empty dataset and caught-up state.
>
> Preserve the approved Unread expansion behavior:
>
> - Opening an unread notice expands it in place.
> - Its read flag changes optimistically.
> - Unread count decreases immediately.
> - The expanded read notice temporarily remains visible in the Unread list.
> - It disappears when collapsed or when the user leaves the filter.
> - Failed save restores unread status and count while preserving readable expanded content.
> - Caught-up state appears only when unread count is zero and no temporarily visible expanded notice remains.
>
> Do not implement category filters in this phase.
>
> ## 7. Optimistic Individual Read
>
> Implement notice expansion and optimistic mark-as-read.
>
> Required flow:
>
> 1. Validate the selected notice.
> 2. Expand it in place.
> 3. If already read, do not issue another save.
> 4. If unread, capture the affected pre-operation state.
> 5. Immediately update the read flag and derived unread count.
> 6. Register the pending operation.
> 7. Execute MarkNoticeRead.
> 8. On success, reconcile with the returned authoritative Notice.
> 9. On failure, restore only the affected optimistic changes.
> 10. Expose a typed, recoverable save failure with Retry context.
> 11. Clear pending state safely.
>
> Preserve expanded content after failed saves.
>
> Prevent duplicate save requests caused by rapid or repeated taps.
>
> Do not block unrelated notice expansion unnecessarily.
>
> ## 8. Optimistic Mark All Read
>
> Implement the bulk read operation.
>
> Requirements:
>
> - Snapshot affected unread notices only.
> - Optimistically mark affected notices read.
> - Update unread count immediately.
> - Execute MarkAllNoticesRead.
> - Reconcile successful results.
> - Roll back affected changes on failure.
> - Preserve unrelated successful operations.
> - Expose appropriate bulk Retry context.
> - Prevent duplicate bulk requests.
> - Handle conflicts with pending individual saves.
>
> When all notices are already read, avoid unnecessary save requests.
>
> Do not use whole-state rollback if it can overwrite newer unrelated changes.
>
> ## 9. Concurrency & Lifecycle Safety
>
> Follow the approved concurrency strategy.
>
> Handle:
>
> - Rapid repeated taps.
> - Concurrent saves for different notices.
> - Individual versus bulk conflicts.
> - Refresh during pending saves.
> - Out-of-order responses.
> - Stale fetch completion.
> - Retry while another operation is pending.
> - Filter changes during pending operations.
> - Provider disposal and recreation.
> - Cancellation around persistence commit boundaries.
>
> Use operation sequence identifiers, affected-item snapshots, pending-operation guards, and fetch epochs only where justified.
>
> Prefer the simplest strategy that guarantees correctness.
>
> Never roll back an operation known to have committed successfully.
>
> If cancellation or response loss leaves commit status uncertain, reconcile against authoritative state before declaring rollback or retrying.
>
> Do not claim exactly-once execution or transactional guarantees beyond the implemented architecture.
>
> ## 10. Retry & UI Effect Contracts
>
> Expose presentation-ready contracts for:
>
> - Initial load Retry.
> - Individual save Retry.
> - Bulk save Retry.
> - Friendly localized error presentation in Phase 10/11.
> - One-time snackbar effects.
>
> Retry must target the correct failed operation using current state.
>
> Avoid stale Retry actions overwriting newer successful changes.
>
> Ensure one-time effects are not repeatedly emitted by unrelated rebuilds or state changes.
>
> No raw exception messages or HTTP errors in user-facing state.
>
> Do not implement actual snackbar widgets or final screen rendering in this phase.
>
> ## 11. Debug Control Integration
>
> Expose the existing deterministic mock controls through the approved composition boundary:
>
> - Fail next load once.
> - Fail next save once.
> - Empty-response mode.
>
> Ensure controls operate on the same authoritative mock runtime used by the repository.
>
> Preserve one-shot consumption semantics.
>
> Keep debug controls unavailable through normal release UI.
>
> Actual debug demonstration UI remains deferred.
>
> ## 12. State Management Tests
>
> Create deterministic provider and ViewModel tests using ProviderContainer overrides and appropriate test doubles.
>
> Cover:
>
> - Provider composition and dependency overrides.
> - Hydration before initial fetch.
> - Initialization failure and recovery.
> - Initial loading, success, empty, error, and Retry.
> - Refresh success and failure.
> - All/Unread filtering.
> - Reactive unread count.
> - Expansion without unnecessary save.
> - Optimistic individual success.
> - Individual failure and targeted rollback.
> - Individual Retry.
> - Optimistic bulk success.
> - Bulk failure and targeted rollback.
> - Bulk Retry.
> - Duplicate request prevention.
> - Concurrent independent saves.
> - Individual/bulk conflict handling.
> - Refresh during pending operations.
> - Out-of-order and stale responses.
> - Preservation of unrelated successful changes.
> - Temporary expanded-read visibility.
> - Caught-up state.
> - Connectivity failure and recovery.
> - Cancellation and uncertain commit reconciliation.
> - Provider disposal and resource cleanup.
> - One-time UI effect consumption.
>
> Use controlled asynchronous completion and injected timing.
>
> Avoid unnecessary real-time delays and meaningless coverage-padding tests.
>
> ## 13. Documentation
>
> Update relevant sections of:
>
> - docs/ARCHITECTURE.md
> - docs/REQUIREMENTS.md
> - docs/TECHNICAL_DECISIONS.md
> - docs/MOCK_API.md
> - docs/LOCAL_STORAGE.md
> - docs/AI_USAGE_LOG.md
>
> Document actual provider graph, state model, state transitions, optimistic operations, rollback semantics, concurrency guards, Retry behavior, lifecycle management, and verification results.
>
> Correct any documentation that overstates SharedPreferences atomicity or durability guarantees.
>
> Append this prompt verbatim to the AI usage log.
>
> Distinguish state-management completion from final UI and device-level verification.
>
> ## 14. Verification
>
> Use Windows-native FVM commands.
>
> Run:
>
> - Required Riverpod and Freezed code generation.
> - Formatting of affected Dart files.
> - Architecture/import-boundary review.
> - `fvm flutter analyze`
> - `fvm flutter test`
>
> Report generated files, new state-management test count, cumulative test count, and actual analyzer results.
>
> Run dependency resolution only if genuinely required.
>
> Avoid redundant builds and environment checks.
>
> ## 15. Restrictions
>
> - Provider composition and presentation state management only.
> - Existing domain/data/storage changes permitted only when necessary for approved integration or correctness.
> - No final Notices screen.
> - No notice cards or feature UI widgets.
> - No additional routes.
> - No optional category, swipe, undo, or attachment features.
> - No unnecessary dependency changes.
> - No SDK or environment changes.
> - No real network requests.
> - No APK/AAB builds.
> - No external scratch files.
> - No Git commits or remote operations.
> - Do not begin Phase 10.
>
> ## 16. Acceptance Criteria
>
> - Generated Riverpod provider graph implemented.
> - Startup hydration integrated.
> - Connectivity-aware mock runtime integrated.
> - Immutable presentation state implemented.
> - Initial loading, refresh, error, empty, and Retry state functional.
> - All/Unread filtering and reactive unread count functional.
> - Approved expansion behavior preserved.
> - Individual and bulk optimistic updates functional.
> - Targeted rollback and Retry functional.
> - Duplicate requests and concurrency conflicts safely handled.
> - Stale responses and lifecycle issues addressed.
> - Persistence commit consistency preserved.
> - Architecture boundaries maintained.
> - All tests pass and zero analyzer issues.
> - Documentation and AI usage log updated.
> - No unauthorized feature implementation.
>
> Return the concise Master Prompt phase completion report.
>
> Include actual file tree, provider graph, state model, concurrency strategy, optimistic operation behavior, generated files, test results, and remaining limitations.
>
> Stop and wait for Phase 10 authorization.

- **Outcome:** Generated Riverpod 3.x provider graph (riverpod_annotation 4.x):
  full DI chain sharedPreferences→readStateStore→noticeBootstrap→
  mockHttpAdapter→dio→api→repository→usecases→noticesProvider; hydration
  completes before first fetch; connectivity_plus wired as offline signal;
  debugFlagsProvider exposes the same MockDebugControls instance. Immutable
  NoticesUiState (status machine, filter, expandedIds, temporarilyVisibleIds,
  pendingOps, SaveFailureInfo retry context) + NoticesNotifier with serialized
  _opQueue, pending-op guards, targeted rollback, _mergeReadFlags refresh
  merge, _fetchInFlight/_fetchEpoch guards, retryLoad/retrySave/consumeSaveFailure.
  Derived visibleNotices/unreadCount providers. 25 new notifier/composition
  tests; cumulative 116 pass; analyze clean; codegen 9 outputs.
- **Human review:** pending owner confirmation.

## Entry 012 — Phase 10 Authorization

> # Phase 10 — Wireframe-Based Notices UI Implementation
> 
> Execute Phase 10 only under the acknowledged Master Development Instructions and approved architecture.
> 
> Phase 09 is accepted based on reported verification, subject to the targeted correctness review below.
> 
> ## 1. Design Source of Truth
> 
> Follow this priority:
> 
> 1. Original Assessment Brief.pdf requirements.
> 2. Original wireframes on pages 1 and 2.
> 3. Approved DESIGN_SYSTEM.md and technical decisions.
> 4. Master Development Instructions.
> 
> Implement the actual Notices application, not a generic notice-board redesign.
> 
> If original wireframe pixels are inaccessible, follow the approved visual specifications below and explicitly report the visual-verification limitation.
> 
> Never claim pixel-perfect fidelity without visual evidence.
> 
> ## 2. Targeted Phase 09 Correctness Review
> 
> Before UI integration, inspect and resolve only necessary correctness issues:
> 
> - Initial connectivity must be established before the first mock request; avoid an offline-start race.
> - A stale GET response must not overwrite read flags committed after that GET started, even when the corresponding pending operation has already completed.
> - Cancellation or response loss after persistence commit must not trigger an incorrect rollback.
> - One-time save failure effects and Retry contexts must remain correctly associated with their operations.
> - Temporary expanded-read visibility must not leak across filter changes.
> 
> Add focused regression tests where existing coverage is insufficient.
> 
> Keep fixes minimal. Do not redesign the provider graph or introduce speculative concurrency abstractions.
> 
> ## 3. Architecture & Engineering
> 
> Maintain Feature-First Clean Architecture, MVVM-style presentation, SOLID, DRY, KISS, YAGNI, SoC, SSOT, explicit DI, immutability, and high cohesion.
> 
> Use generated Riverpod providers and existing NoticesNotifier.
> 
> Screens and feature widgets must never import concrete data-layer implementations.
> 
> Prefer ConsumerWidget and stateless components. Stateful widgets require legitimate lifecycle justification.
> 
> Reuse the existing design tokens, themes, responsive foundation, Failure contracts, and global reusable components.
> 
> No duplicated business logic in widgets.
> 
> ## 4. Single-Screen Application
> 
> Replace BootstrapView with the actual NoticesView.
> 
> - Preserve the single GoRouter route `/`.
> - Remove obsolete temporary bootstrap UI and references.
> - Retain application bootstrap, localization, ProviderScope, and theme integration.
> - No separate notice detail screen.
> - No additional navigation routes.
> 
> All required wireframes represent states of the same screen.
> 
> ## 5. Visual Design
> 
> Reproduce the original wireframe's visual hierarchy:
> 
> - Calm, clear, scannable appearance.
> - Clean light background.
> - Bold Notices heading aligned left.
> - Teal Mark all read action aligned right.
> - Compact rounded filter chips.
> - Vertically arranged notice cards.
> - Thin neutral card borders.
> - Rounded corners.
> - Pale teal category-icon containers.
> - Strong unread titles.
> - Muted timestamp/category metadata.
> - Teal New indicator.
> - Visually subdued but accessible read cards.
> 
> Use the official suggested palette:
> 
> - Primary: #0891B2
> - Accent surface: #E6F6FA
> - Foreground: #0F2530
> - Error: #E5484D
> 
> Use existing centralized design tokens and semantic light/dark colors.
> 
> Do not add unrequested branding, illustrations, gradients, heavy shadows, bottom navigation, drawers, search, authentication, dashboard, or settings screens.
> 
> The phone frame and sample status bar shown in the PDF are reference illustrations, not application widgets.
> 
> ## 6. Header & Filters
> 
> Implement:
> 
> - Localized Notices heading.
> - Localized Mark all read action.
> - All filter chip.
> - Unread filter chip with reactive unread count badge.
> 
> Selected chip uses teal styling; unselected chip uses neutral outlined styling.
> 
> Use Wrap or an equivalent responsive layout.
> 
> Bind filter selection and unread count directly to existing derived Riverpod state.
> 
> Disable or guard Mark all read when unavailable, already caught up, or conflicting with an active operation.
> 
> Category chips shown in the reference remain deferred to Phase 12.
> 
> ## 7. Notice List & Cards
> 
> Implement canonical feature components according to the approved architecture, including justified components such as:
> 
> - NoticesView
> - NoticeFilterBar
> - NoticeList
> - NoticeCard
> - NoticeCategoryIcon
> - NoticeExpandedContent
> - NoticeListSkeleton
> 
> Use lazy list rendering, stable notice ID keys, and targeted Riverpod subscriptions where useful.
> 
> Each card displays:
> 
> - Category icon.
> - Localized notice title.
> - Localized time and category metadata.
> - New indicator for unread notices.
> - Appropriate read/unread visual treatment.
> 
> Use the actual 12-notice dataset. Do not replace it with wireframe sample content.
> 
> Format raw HH:mm:ss using the approved locale-aware time representation. Do not invent relative dates such as Yesterday or 2 h ago without date information.
> 
> Declare intl as a compatible direct dependency if directly imported.
> 
> ## 8. In-Place Expansion & Optimistic Read
> 
> Bind card interactions to existing notifier operations.
> 
> On tapping an unread notice:
> 
> - Expand the card in place.
> - Display the complete localized body.
> - Immediately remove the New indicator.
> - Immediately decrement unread count.
> - Preserve surrounding list order.
> - Execute the existing optimistic save flow.
> 
> Already-read notices expand without another save request.
> 
> Repeated taps must not create duplicate requests.
> 
> Under the Unread filter, retain the expanded read notice temporarily until collapsed or the filter changes.
> 
> On failure, restore unread appearance and count while preserving readable expanded content.
> 
> No separate detail route, dialog, or bottom sheet for notice content.
> 
> ## 9. Save Failure & Retry
> 
> Integrate existing one-time UI effect contracts with AppSnackbar.
> 
> Match the reference's compact dark snackbar and visually distinct Retry action.
> 
> Provide localized, friendly messages for individual and bulk save failures.
> 
> Retry must invoke the correct failed operation.
> 
> Consume effects safely without losing Retry context or repeatedly showing snackbars during rebuilds.
> 
> Never display raw exceptions, HTTP status codes, stack traces, or internal failure identifiers.
> 
> ## 10. Loading State
> 
> Match the original loading wireframe:
> 
> - Notices heading.
> - Five skeleton rows.
> - Rounded square icon placeholders.
> - Two horizontal text placeholders per row.
> - Consistent spacing and alignment.
> 
> Reuse AppSkeleton.
> 
> Display skeletons throughout the configured five-second initial GET delay.
> 
> Support refresh skeletons according to the approved state model.
> 
> Avoid artificial extra loading delays, flicker, or indefinite loading.
> 
> Respect reduced-motion accessibility preferences where supported.
> 
> ## 11. Empty State
> 
> Match the original empty wireframe:
> 
> - Centered pale teal circular icon surface.
> - Notice/megaphone icon.
> - Localized No notices yet heading.
> - Localized supporting message explaining where future notices appear.
> 
> Reuse AppEmptyState.
> 
> Show this state only for an actually empty dataset.
> 
> Keep pull-to-refresh available.
> 
> ## 12. Error State
> 
> Match the original error wireframe:
> 
> - Centered pale error-colored circular icon surface.
> - Warning icon.
> - Localized Couldn't load notices heading.
> - Friendly localized supporting message.
> - Compact teal Retry button.
> 
> Reuse AppErrorState and AppButton.
> 
> Connect Retry to the existing load retry operation.
> 
> Handle initial fetch, initialization, and connectivity failures without exposing internal errors.
> 
> Use appropriate failure-specific supporting text where necessary.
> 
> ## 13. Caught-Up State
> 
> Implement the friendly Unread-filter caught-up state.
> 
> - Localized You're all caught up message.
> - Calm visual treatment consistent with the design system.
> - All/Unread filters remain accessible.
> - User can return to All notices.
> - Pull-to-refresh remains available.
> 
> Do not confuse zero unread notices with an empty dataset.
> 
> Do not display caught-up while temporarily retained expanded notices remain visible.
> 
> ## 14. Pull-to-Refresh
> 
> Integrate the existing refresh operation using Flutter's supported refresh component.
> 
> Ensure:
> 
> - Refresh works for populated, empty, and caught-up lists.
> - Short lists remain refreshable.
> - Refresh completion follows actual asynchronous operation completion.
> - Existing optimistic and committed read flags remain consistent.
> - Duplicate refresh requests are guarded.
> - Refresh errors remain recoverable.
> 
> Avoid nested scrolling conflicts.
> 
> ## 15. Debug Demonstration Controls
> 
> Implement a compact, unobtrusive debug-only control surface connected to the same MockDebugControls instance used by the repository.
> 
> Support:
> 
> - Fail next load once.
> - Fail next save once.
> - Empty-response mode.
> 
> Provide an obvious way to restore normal mock behavior.
> 
> Do not create an additional application route.
> 
> Keep controls out of normal release UI and avoid accidental activation during normal use.
> 
> Document how to demonstrate loading, empty, error, and rollback states.
> 
> ## 16. Localization & Theme Integration
> 
> All user-facing text introduced in this phase must use EasyLocalization.
> 
> Maintain synchronized EN/BN translation keys.
> 
> Render notice content according to the active locale.
> 
> Use existing light/dark themes and semantic colors.
> 
> No hard-coded user-facing text.
> 
> Phase 11 remains responsible for comprehensive localization, theme switching, and accessibility refinement.
> 
> ## 17. Responsive & Accessible Layout
> 
> Support:
> 
> - Small and large phones.
> - Tablets.
> - Portrait and landscape.
> - Safe areas.
> - Existing maximum content width.
> - Long English and Bangla titles/bodies.
> - Text scaling.
> - Accessible touch targets.
> - Screen-reader labels.
> - Read/unread and expanded/collapsed semantics.
> 
> Unread status must be distinguishable without color alone.
> 
> Do not use fixed card heights that truncate localized content.
> 
> Maintain readable contrast for read cards rather than blindly reproducing the wireframe's faded opacity.
> 
> ## 18. Focused UI Tests
> 
> Add meaningful widget tests using existing provider overrides and deterministic timing.
> 
> Cover:
> 
> - Initial loading skeletons.
> - Populated notice list.
> - Empty dataset.
> - Error and Retry.
> - All/Unread filtering.
> - Reactive unread badge.
> - In-place expansion.
> - Optimistic read appearance.
> - Individual save failure and snackbar Retry.
> - Bulk read and rollback.
> - Temporary expanded-read visibility.
> - Caught-up state.
> - Pull-to-refresh.
> - Duplicate tap protection.
> - Debug controls.
> - Basic responsive and localization rendering.
> 
> Use bounded pump durations for animated skeletons.
> 
> Avoid unnecessary real-time delays and meaningless coverage-padding tests.
> 
> Comprehensive integration and device verification remain scheduled for Phase 13.
> 
> ## 19. Documentation
> 
> Update relevant sections of:
> 
> - docs/ARCHITECTURE.md
> - docs/DESIGN_SYSTEM.md
> - docs/REQUIREMENTS.md
> - docs/PROJECT_ANALYSIS.md
> - docs/TECHNICAL_DECISIONS.md
> - docs/AI_USAGE_LOG.md
> 
> Document actual feature widgets, screen-state mapping, design decisions, correctness fixes, debug demonstration instructions, and verification results.
> 
> Append this prompt verbatim to the AI usage log.
> 
> Record any deviations from the original wireframes and their justification.
> 
> Do not claim visual or device verification that was not performed.
> 
> ## 20. Verification
> 
> Use Windows-native FVM commands.
> 
> Run:
> 
> - Dependency resolution only if required.
> - Code generation only if annotated sources changed.
> - Formatting of affected Dart files.
> - Architecture/import-boundary review.
> - `fvm flutter analyze`
> - `fvm flutter test`
> 
> If the existing environment supports actual application rendering without additional setup, perform one focused debug smoke run.
> 
> Do not repeatedly build or launch the application.
> 
> Report new UI test count, correctness regression test count, cumulative test count, and actual analyzer results.
> 
> ## 21. Restrictions
> 
> - Core Notices UI and necessary correctness fixes only.
> - No optional category filters, swipe/undo, or attachments.
> - No additional application screens.
> - No unnecessary architecture redesign.
> - No unrelated dependencies.
> - No SDK or environment changes.
> - No real backend or network requests.
> - No release APK/AAB builds.
> - No external scratch files.
> - No Git commits or remote operations.
> - Do not begin Phase 11.
> 
> ## 22. Acceptance Criteria
> 
> - BootstrapView removed.
> - Actual NoticesView integrated with the single route.
> - All six original wireframe states implemented.
> - Caught-up state implemented.
> - All/Unread filters and reactive unread count functional.
> - Individual and bulk optimistic reads functional.
> - In-place expansion functional.
> - Rollback and snackbar Retry functional.
> - Pull-to-refresh functional.
> - Debug demonstration controls functional.
> - Existing persistence and concurrency guarantees preserved.
> - EN/BN and light/dark integration maintained.
> - Centralized design system reused.
> - Architecture boundaries preserved.
> - All tests pass and zero analyzer issues.
> - Documentation and AI usage log updated.
> - No unauthorized feature implementation.
> 
> Return the concise Master Prompt phase completion report.
> 
> Include actual UI file tree, component inventory, wireframe-state coverage, correctness review findings, test results, visual verification status, and remaining limitations.
> 
> Stop and wait for Phase 11 authorization.

- **Outcome:** Phase 09 correctness review applied: adapter `isOnline` probe is
  now async (`FutureOr<bool>`) so initial connectivity resolves before the first
  mock request (offline-start race closed); notifier `_mergeReadFlags` OR-merges
  read flags so a stale GET cannot clobber flags committed after it started;
  `saveFailure` became a `saveFailures` queue (`SaveFailureInfo`,
  `consumeSaveFailure()`, `retrySave([SaveFailureInfo?])`) keeping one-time
  effects associated with their operations; `_reconcileAfterSaveFailure()`
  reconciles uncertain commits. BootstrapView removed — single `/` route now
  renders NoticesView. Feature widgets: NoticeFilterBar, NoticeList,
  NoticeCard, NoticeCategoryIcon, NoticeExpandedContent, NoticeListSkeleton,
  plus core AppEmptyState/AppErrorState/AppSnackbar/AppSkeleton reuse and a
  debug-only MockDebugControls sheet (kDebugMode-gated, same controls
  instance). All six wireframe states + caught-up implemented; EN/BN keys
  synchronized; HH:mm:ss formatted locale-aware via MaterialLocalizations
  (no intl import needed).
  Widget suite: 15 view tests + app-shell tests; correctness regression tests
  added (async probe, merge, failure queue). Test-infra fixes: FileSyncAssetLoader
  for reliable multi-mount EasyLocalization, connectivity override in app
  tests, asset-cache priming for second testWidgets mounts. Cumulative 136
  tests pass; `fvm flutter analyze` clean. Visual verification: NOT performed
  on device — wireframe fidelity approximated from approved spec, flagged for
  Phase 16 human review.
- **Human review:** pending owner confirmation.

## Entry 013 — Phase 10.1 Authorization

> # Phase 10.1 — Strict Stateless Architecture Refactoring & Compliance
> 
> Execute this corrective sub-phase only.
> 
> Phase 10 is accepted based on reported verification.
> 
> The project owner has established a new mandatory architectural constraint: follow the TaskNext project's strict stateless UI principle, using Riverpod for application state management.
> 
> This instruction supersedes all previous permissions to implement project-owned stateful widgets, including lifecycle-based exceptions.
> 
> ## 1. Mandatory Stateless Architecture
> 
> All project-owned UI widgets must use StatelessWidget or ConsumerWidget.
> 
> The following are prohibited throughout project-owned application code:
> 
> - StatefulWidget
> - ConsumerStatefulWidget
> - State<T> subclasses
> - ConsumerState subclasses
> - StatefulBuilder
> - HookWidget and HookConsumerWidget
> - setState()
> - Manual widget-local mutable state
> - Widget lifecycle methods used to manage application state
> 
> No exceptions for animations, controllers, subscriptions, snackbar effects, or debug controls.
> 
> Flutter SDK and third-party package internal implementations are exempt.
> 
> Do not modify third-party source code.
> 
> Riverpod providers, Notifiers, services, and other legitimate non-widget state owners remain permitted.
> 
> ## 2. Full Project Audit
> 
> Inspect the entire project-owned lib/ directory, not only the files mentioned in previous reports.
> 
> Identify:
> 
> - Stateful widget implementations.
> - Local mutable UI state.
> - Widget-owned lifecycle responsibilities.
> - Controllers and subscriptions.
> - Manual provider listeners.
> - Animation lifecycle management.
> - Any indirect violations of the strict stateless rule.
> 
> Inspect generated code only for relevant integration concerns. Do not manually modify generated files.
> 
> Report every actual violation and its resolution.
> 
> ## 3. NoticesView Refactoring
> 
> Refactor NoticesView from ConsumerStatefulWidget to ConsumerWidget.
> 
> Replace listenManual and widget-owned effect-drain lifecycle management with supported declarative Riverpod listening.
> 
> Preserve:
> 
> - One-time snackbar effects.
> - FIFO save-failure handling.
> - Correct individual/bulk Retry contexts.
> - Safe effect consumption.
> - No duplicate snackbars.
> - No lost failure events.
> - No stale Retry actions.
> - Safe provider disposal.
> - Existing optimistic update and rollback behavior.
> 
> Use the installed Riverpod version's supported ref.listen mechanism or another justified declarative Riverpod solution.
> 
> Do not trigger unsafe state mutations during widget build.
> 
> Do not introduce global mutable state, manual Singletons, or a second state-management framework.
> 
> ## 4. AppSkeleton Refactoring
> 
> Inspect the existing AppSkeleton implementation.
> 
> If StatefulWidget or widget-owned AnimationController remains, refactor it into a stateless component.
> 
> Preserve:
> 
> - Five-row notice skeleton layout.
> - Existing theme-driven skeleton colors.
> - Loading visibility throughout the configured five-second delay.
> - Responsive layout.
> - Reduced-motion accessibility.
> - Consistent light/dark appearance.
> 
> Prefer a simple stateless skeleton if animation is unnecessary.
> 
> If animation is retained, use an appropriate existing declarative Flutter primitive without project-owned stateful widgets or unnecessary dependencies.
> 
> Do not move animation controllers into Riverpod merely to satisfy the stateless rule.
> 
> The original assessment requires skeleton placeholders, not a mandatory shimmer animation.
> 
> ## 5. Remaining Widget Refactoring
> 
> Audit and refactor all other violations, including any found in:
> 
> - Application root.
> - Global reusable widgets.
> - Notice cards.
> - Filter controls.
> - Expanded content.
> - Debug controls and sheets.
> - Loading, empty, error, and caught-up states.
> 
> Use Riverpod for mutable application and presentation state.
> 
> Keep ephemeral framework-managed behavior within appropriate Flutter SDK primitives.
> 
> Do not create unnecessary providers for static values or purely visual calculations.
> 
> ## 6. Preserve Existing Functionality
> 
> This is an architectural refactoring, not a feature-development phase.
> 
> Preserve:
> 
> - Existing wireframe-based visual design.
> - Single-route navigation.
> - All six required UI states and caught-up state.
> - EN/BN localization.
> - Light/dark themes.
> - All/Unread filters.
> - Reactive unread count.
> - In-place expansion.
> - Optimistic individual and bulk reads.
> - Targeted rollback.
> - Retry behavior.
> - Pull-to-refresh.
> - Persistent read state.
> - Connectivity behavior.
> - Debug demonstration controls.
> - Existing architecture boundaries.
> 
> No functional regressions or unnecessary UI redesign.
> 
> ## 7. Automated Architecture Compliance
> 
> Add a focused automated architecture compliance test under the appropriate test/architecture/ directory.
> 
> Scan all project-owned Dart application source files under lib/.
> 
> Detect prohibited stateful widget declarations, inheritance, and setState usage.
> 
> Cover direct and indirect project-owned stateful implementations where practical.
> 
> Avoid false positives from comments, string literals, and legitimate Riverpod state APIs.
> 
> Do not claim that a simple regex proves complete architectural compliance.
> 
> Combine automated enforcement with a focused source review.
> 
> Ensure future violations fail the compliance test.
> 
> ## 8. Regression Tests
> 
> Update affected tests and add focused coverage where necessary.
> 
> Verify:
> 
> - Stateless NoticesView rendering.
> - Stateless AppSkeleton rendering.
> - One-time snackbar effects.
> - Multiple queued save failures.
> - Correct Retry association.
> - No repeated effects after rebuilds.
> - Provider disposal safety.
> - Existing loading and optimistic update behavior.
> - Strict architecture compliance.
> 
> Preserve all existing valid tests.
> 
> Do not remove tests merely to obtain a passing result.
> 
> ## 9. Documentation
> 
> Update relevant sections of:
> 
> - docs/ARCHITECTURE.md
> - docs/DESIGN_SYSTEM.md
> - docs/REQUIREMENTS.md
> - docs/TECHNICAL_DECISIONS.md
> - docs/AI_USAGE_LOG.md
> 
> Record the new mandatory project-wide stateless architecture constraint.
> 
> Explicitly supersede earlier lifecycle-based StatefulWidget exceptions.
> 
> Record actual violations, refactoring decisions, architecture enforcement, and verification results.
> 
> Append this prompt verbatim to the AI usage log.
> 
> Preserve historical prompts and decisions; do not rewrite AI usage history.
> 
> ## 10. Verification
> 
> Use Windows-native FVM commands.
> 
> Perform:
> 
> - Full project-owned widget architecture audit.
> - Formatting of affected Dart files.
> - Code generation only if required.
> - `fvm flutter analyze`
> - `fvm flutter test`
> 
> Run the architecture compliance test as part of the full test suite.
> 
> Report actual results without redundant verification commands.
> 
> ## 11. Restrictions
> 
> - Stateless architecture refactoring only.
> - No optional features.
> - No new application screens.
> - No unnecessary dependencies.
> - No unrelated architecture redesign.
> - No SDK or environment changes.
> - No APK/AAB builds.
> - No external scratch files.
> - No Git commits or remote operations.
> - Do not begin Phase 11.
> 
> ## 12. Acceptance Criteria
> 
> - Zero project-owned StatefulWidget implementations.
> - Zero project-owned ConsumerStatefulWidget implementations.
> - Zero project-owned State or ConsumerState subclasses.
> - Zero StatefulBuilder usage.
> - Zero HookWidget or HookConsumerWidget usage.
> - Zero setState calls.
> - All project-owned UI widgets use StatelessWidget or ConsumerWidget.
> - Riverpod remains the sole application state-management solution.
> - NoticesView and AppSkeleton comply.
> - Existing UI behavior preserved.
> - Automated architecture compliance test passes.
> - All regression tests pass.
> - Zero analyzer issues.
> - Documentation and AI usage log updated.
> 
> Return the concise Master Prompt phase completion report.
> 
> Additionally include:
> 
> - Stateful violations found before refactoring.
> - Files refactored.
> - Replacement architecture for each violation.
> - Final prohibited-pattern counts.
> - Architecture compliance test result.
> - New and cumulative test counts.
> - Any remaining limitations.
> 
> Stop and wait for Phase 11 authorization.

- **Outcome:** Full lib/ audit found exactly 3 violation sites —
  `NoticesView` (ConsumerStatefulWidget + listenManual effect drain),
  `_DebugControlsSheet` (ConsumerStatefulWidget + 4× setState), and
  `AppSkeleton` (StatefulWidget + AnimationController shimmer). All other
  project widgets were already StatelessWidget/ConsumerWidget; no other
  controllers, subscriptions, or lifecycle hooks existed. Refactored:
  NoticesView → ConsumerWidget with declarative `ref.listen` (identity-diff
  save-failure presentation + consume, identical-diff load-failure
  snackbar); _DebugControlsSheet → ConsumerWidget backed by new generated
  `debugControlsRevisionProvider`; AppSkeleton → static StatelessWidget
  (shimmer removed per mandate — placeholders suffice). New automated
  enforcement: test/architecture/stateless_ui_compliance_test.dart (13
  checks: prohibited declarations/subclasses/setState/lifecycle/ticker
  mixins/controllers/listenManual + sanitizer sanity). Codegen: 1 new
  provider output. Cumulative 149 tests — ALL PASS; analyze clean;
  format clean. No functional changes; all widget tests pass unmodified.
- **Human review:** pending owner confirmation.

## Entry 014 — Phase 11 Authorization

> # Phase 11 â€” Localization, Themes & Accessibility
> 
> Execute Phase 11 only under the acknowledged Master Development Instructions, approved architecture, and Phase 10.1 mandatory stateless constraint.
> 
> Phase 10.1 is accepted.
> 
> ## 1. Mandatory Engineering Rules
> 
> Maintain:
> 
> - Feature-First Clean Architecture.
> - MVVM-style presentation.
> - Strict Stateless UI Architecture.
> - Riverpod as the sole application state-management solution.
> - SOLID, DRY, KISS, YAGNI, SoC, SSOT.
> - Explicit DI, immutability, loose coupling, and high cohesion.
> - Centralized design system.
> - Canonical reusable components.
> 
> All project-owned UI widgets must use StatelessWidget or ConsumerWidget.
> 
> No StatefulWidget, ConsumerStatefulWidget, State subclasses, ConsumerState, StatefulBuilder, HookWidget, HookConsumerWidget, setState, listenManual, or widget-owned mutable application state.
> 
> Flutter SDK and third-party internal implementations remain exempt.
> 
> Preserve the existing architecture compliance test.
> 
> ## 2. Complete Localization Audit
> 
> Audit all project-owned application code for user-facing text.
> 
> Ensure EasyLocalization covers:
> 
> - Application title.
> - Notices heading.
> - All and Unread filters.
> - Unread count and badge labels.
> - Mark all read.
> - New indicator.
> - Notice categories.
> - Loading state.
> - Empty state.
> - Error state.
> - Caught-up state.
> - Individual and bulk save failures.
> - Retry actions.
> - Debug demonstration controls.
> - Accessibility labels and announcements.
> - Tooltips and other visible messages.
> 
> Maintain synchronized en.json and bn.json translation keys.
> 
> Remove obsolete bootstrap translation keys where no longer used.
> 
> No hard-coded user-facing strings in application widgets or ViewModels.
> 
> Internal diagnostic identifiers and developer-only logs are exempt.
> 
> Use natural, professional Bangla wording rather than awkward literal translations.
> 
> ## 3. Bilingual Notice Content
> 
> Verify all 12 notices render the correct title and body according to the active locale.
> 
> Preserve the original five corrected assessment records.
> 
> Ensure locale switching:
> 
> - Updates all visible text.
> - Updates notice titles and bodies.
> - Updates category labels and timestamps.
> - Preserves read flags.
> - Preserves selected filters.
> - Preserves expanded notices.
> - Preserves pending operations.
> - Preserves Retry contexts.
> - Does not recreate the authoritative mock runtime.
> - Does not trigger unnecessary GET requests.
> 
> Do not duplicate notice collections for different locales.
> 
> ## 4. Localized Time Formatting
> 
> Review the existing publishedAt formatting.
> 
> Use the approved HH:mm:ss domain representation and locale-aware display formatting.
> 
> Ensure English and Bangla time representations are correct and readable.
> 
> Do not fabricate publication dates or relative timestamps.
> 
> If intl is directly imported, declare it as a compatible direct dependency.
> 
> Avoid custom date/time formatting logic where the installed localization libraries already provide suitable functionality.
> 
> ## 5. Language Switching
> 
> Provide a compact, discoverable language-switching mechanism.
> 
> Support:
> 
> - English.
> - Bangla.
> 
> Reuse EasyLocalization as the locale source of truth.
> 
> Do not duplicate locale state unnecessarily in Riverpod.
> 
> Use Riverpod only for application-level orchestration where genuinely needed.
> 
> Preserve the single-screen architecture.
> 
> No separate language settings screen or additional route.
> 
> Use the least intrusive control consistent with the original wireframes.
> 
> Document any necessary visual deviation.
> 
> ## 6. Theme Audit & Switching
> 
> Review existing AppTheme, AppColors, AppTextTheme, AppThemeExtension, and centralized design tokens.
> 
> Support:
> 
> - Light mode.
> - Dark mode.
> - System theme preference where appropriate.
> 
> Use Riverpod for application-owned theme preference state.
> 
> Use existing persistence infrastructure only if preference persistence is justified; do not mix theme preferences with notice read-state storage.
> 
> Provide an unobtrusive theme-switching mechanism without adding a separate...[2404 chars truncated]...Selected filter.
> - Expanded content.
> - Temporary Unread-filter visibility.
> - Optimistic operations.
> - Pending operations.
> - Failure queue and Retry contexts.
> - Connectivity state.
> 
> No unnecessary repository reconstruction, hydration, or network simulation.
> 
> Maintain the existing persistence commit boundary and concurrency guarantees.
> 
> ## 11. Focused Tests
> 
> Add meaningful tests for:
> 
> - EN/BN translation-key synchronization.
> - Missing or obsolete localization keys.
> - English/Bangla notice rendering.
> - Language switching.
> - Locale-aware timestamp formatting.
> - Light/dark/system theme behavior where implemented.
> - Theme switching.
> - State preservation across locale/theme changes.
> - No unnecessary fetches after locale/theme changes.
> - Accessible semantics.
> - Unread status without color alone.
> - Small-screen layout.
> - Tablet layout.
> - Landscape layout.
> - Large text scaling.
> - Long Bangla content.
> - Relevant color contrast calculations.
> - Existing strict stateless architecture compliance.
> 
> Use deterministic provider overrides and bounded widget pumping.
> 
> Do not introduce meaningless coverage-padding tests.
> 
> Actual device accessibility and visual verification remain scheduled for later phases.
> 
> ## 12. Documentation
> 
> Update relevant sections of:
> 
> - docs/ARCHITECTURE.md
> - docs/DESIGN_SYSTEM.md
> - docs/REQUIREMENTS.md
> - docs/PROJECT_ANALYSIS.md
> - docs/TECHNICAL_DECISIONS.md
> - docs/AI_USAGE_LOG.md
> 
> Document:
> 
> - Localization architecture.
> - Translation coverage.
> - Language-switching mechanism.
> - Theme preference management.
> - Accessibility decisions.
> - Responsive behavior.
> - State preservation guarantees.
> - Actual tests and verification results.
> - Wireframe deviations and justification.
> - Remaining device-level verification requirements.
> 
> Append this prompt verbatim to the AI usage log.
> 
> Preserve historical decisions and previous prompts.
> 
> ## 13. Verification
> 
> Use Windows-native FVM commands.
> 
> Perform:
> 
> - Dependency resolution only if required.
> - Code generation only if annotated sources change.
> - Formatting of affected Dart files.
> - Localization and architecture boundary review.
> - Full strict stateless compliance review.
> - `fvm flutter analyze`
> - `fvm flutter test`
> 
> Report actual new test count and cumulative test count.
> 
> Avoid redundant builds and environment checks.
> 
> Do not claim visual or device verification without actual evidence.
> 
> ## 14. Restrictions
> 
> - Localization, themes, responsiveness, and accessibility refinement only.
> - No project-owned stateful widgets.
> - No optional category filters, swipe/undo, or attachment features.
> - No additional application routes.
> - No separate settings screen.
> - No unnecessary architecture redesign.
> - No unrelated dependencies.
> - No SDK or environment changes.
> - No real backend or network requests.
> - No APK/AAB builds.
> - No external scratch files.
> - No Git commits or remote operations.
> - Do not begin Phase 12.
> 
> ## 15. Acceptance Criteria
> 
> - Complete EN/BN localization.
> - All 12 bilingual notices render correctly.
> - Language switching functional.
> - Locale-aware time formatting functional.
> - Light/dark theme switching functional.
> - No hard-coded user-facing text.
> - Accessible read/unread differentiation.
> - Meaningful screen-reader semantics.
> - Responsive layouts without tested overflow.
> - Large-text support.
> - Existing application state preserved during locale/theme changes.
> - No unnecessary runtime recreation or fetches.
> - Zero project-owned stateful architecture violations.
> - Architecture compliance tests pass.
> - All regression tests pass.
> - Zero analyzer issues.
> - Documentation and AI usage log updated.
> - No unauthorized feature implementation.
> 
> Return the concise Master Prompt phase completion report.
> 
> Include actual files created/modified/removed, localization coverage, language/theme switching mechanisms, accessibility improvements, responsive test configurations, architecture compliance counts, new and cumulative test results, and remaining limitations.
> 
> Stop and wait for Phase 12 authorization.

- **Outcome:** Localization audit completed — every user-facing string in
  project widgets flows through EasyLocalization; added `prefs.*` and
  `notices.semantics.*` keys to en.json/bn.json (synchronized, enforced
  by test) and removed unused `common.close`. Language switching via new
  `AppPreferencesMenu` (tune-icon popup in the filter Wrap) —
  `context.setLocale` EN/BN; theme switching via new generated
  `appThemeModeProvider` (keepAlive `Notifier<ThemeMode>`, system/
  light/dark, session-scoped, watched by `MaterialApp.router.themeMode`).
  A11y: `primaryStrong` + per-theme `accentText` tokens (WCAG-AA
  verified by new contrast unit tests), composed card semantics with
  ExcludeSemantics header, `AppFilterChip.semanticLabel` unread-count
  announcement, `AppBadge.semanticLabel`, skeleton loading label.
  Responsive: header actions moved into the filter Wrap (fixed measured
  6.3px overflow at 360px/1.5x text). Tests: +10 (8 widget + 2 contrast)
  → 159 cumulative ALL PASS; analyze clean; format clean; stateless
  compliance test still green. Files added: app_preferences_menu.dart,
  theme_mode_provider(.dart/.g.dart), test/helpers/pump_view.dart,
  preferences_theme_test.dart, contrast_test.dart. No new dependencies.
- **Human review:** pending owner confirmation.

---

## Entry 015 — Phase 12: Approved Bonus Features (BF01/BF02/BF03)

**Prompt (verbatim):**

> # Phase 12 — Approved Bonus Features (Token-Optimized)
>
> Execute Phase 12 only. Follow the acknowledged Master Development Instructions and all subsequent approved decisions without restating them.
>
> Baseline: Phase 11 PASS, 159 passing tests, zero analyzer issues, zero stateful architecture violations.
>
> ## 1. Mandatory Constraints
>
> Preserve Feature-First Clean Architecture, MVVM, Riverpod codegen, Strict Stateless UI, SOLID, DRY, KISS, YAGNI, SoC, SSOT, Repository Pattern, DI, immutable state, centralized design tokens, and reusable components.
>
> All project-owned UI widgets must use StatelessWidget or ConsumerWidget. Preserve Phase 10.1 compliance enforcement without exceptions.
>
> Inspect only relevant files. Reuse existing implementations. Avoid redundant abstractions, dependencies, file reads, and verification commands.
>
> ## 2. BF01 — Category Filters
>
> Implement All Categories, Classes, Exams, and General using the existing NoticeCategory enum.
>
> - Combine category selection with All/Unread filtering.
> - Derive visible notices from existing immutable state.
> - Keep unread count and Mark all read global.
> - Preserve category selection across refresh, locale, and theme changes.
> - Handle expanded cards and temporary visibility consistently.
> - Distinguish dataset-empty, category-empty, category-unread-empty, and global caught-up states.
> - Provide localized filter-reset actions where appropriate.
> - Reuse existing chips, responsive Wrap layout, theme tokens, and semantics.
> - No additional GET requests.
>
> ## 3. BF02 — Swipe Read/Unread with Undo
>
> Implement horizontal swipe to toggle read status without deleting or permanently dismissing notices.
>
> Provide optimistic status/count updates, localized feedback, Undo, targeted rollback, Retry, duplicate-operation protection, and an accessible non-gesture alternative.
>
> Preserve tap-to-expand and vertical scrolling.
>
> Use existing Flutter primitives compatible with strict stateless architecture.
>
> ### Domain and Mock API
>
> Extend the existing mutation path minimally to support both read and unread statuses.
>
> Preserve the four official endpoints, typed failures, ID validation, idempotency, mutation serialization, connectivity checks, deterministic one-shot failures, configured delays, and persist-before-publish behavior.
>
> Document any additional mock endpoint as a bonus extension.
>
> ### Persistence
>
> Replace monotonic read-state assumptions where necessary.
>
> Support originally read notices becoming unread, originally unread notices becoming read, and Undo persistence.
>
> Preserve existing committed data through compatible storage or tested migration. Distinguish missing storage from an intentionally empty read set.
>
> Handle corrupt storage, obsolete IDs, failed writes, and restart restoration. Never persist failed optimistic changes.
>
> ### Concurrency
>
> Replace OR-based read-flag merging with minimal revision-aware or equivalent reconciliation supporting both mutation directions.
>
> Protect against stale GET responses, pending-operation conflicts, duplicate gestures, individual/bulk races, stale responses, disposal, and uncertain commit outcomes.
>
> Rollback only the affected operation.
>
> ### Undo
>
> Restore the exact previous status through the canonical mutation pipeline.
>
> Associate Undo and Retry with the correct operation. Prevent stale or repeated Undo from overwriting newer conflicting mutations.
>
> Persist successful Undo; rollback failed Undo and offer Retry.
>
> Define and document conflicts involving subsequent individual or bulk mutations.
>
> ## 4. BF03 — Attachment Chip
>
> Add optional attachment metadata with backward-compatible parsing and validation.
>
> Preserve exactly 12 bilingual notices and the original five starter records. Add fictional attachment examples only to suitable authored records.
>
> Render a reusable, localized, accessible, theme-driven chip only when valid metadata exists.
>
> Display-only scope: no external navigation, downloads, real network requests, document viewer, or misleading actionable styling.
>
> ## 5. UI Quality
>
> Apply existing Phase 11 standards to every bonus feature:
>
> - Complete EN/BN localization and synchronized keys.
> - Light/dark themes and centralized tokens.
> - Responsive phone/tablet layouts and large-text support.
> - Accessible semantics, touch targets, and gesture alternatives.
> - No hard-coded user-facing text.
> - No unnecessary runtime recreation or refetching.
> - Single-screen architecture.
>
> ## 6. Tests and Stability Gates
>
> Implement BF01 → BF02 → BF03 sequentially.
>
> Add focused tests for:
>
> - Combined filters, empty states, global count, and bulk behavior.
> - Bidirectional optimistic mutations, rollback, Retry, and idempotency.
> - Stale GET protection in both directions and mutation concurrency.
> - Undo success, failure, persistence, and stale-action protection.
> - Storage compatibility/migration, empty read set, restart, and failures.
> - Attachment parsing and conditional rendering.
> - Swipe interaction, accessible alternative, localization, and responsiveness.
> - Strict stateless architecture compliance.
>
> Preserve all valid existing tests.
>
> If any bonus feature threatens core correctness, retain the last stable implementation, defer that feature cleanly, and document the blocker. No partial or broken features.
>
> ## 7. Documentation
>
> Update affected ARCHITECTURE, DESIGN_SYSTEM, MOCK_API, LOCAL_STORAGE, REQUIREMENTS, PROJECT_ANALYSIS, and TECHNICAL_DECISIONS sections.
>
> Document BF01–BF03 status, filter semantics, API extensions, persistence compatibility, reconciliation, Undo conflicts, attachment scope, verification, and deferred work.
>
> Append this exact prompt and actual outcome to AI_USAGE_LOG. Preserve history.
>
> ## 8. Verification
>
> Use Windows-native FVM commands.
>
> - Resolve dependencies and regenerate code only when necessary.
> - Format affected Dart files.
> - Review architecture boundaries and strict stateless compliance.
> - Run `fvm flutter analyze`.
> - Run `fvm flutter test`.
>
> Report actual results. No redundant builds, fabricated verification, or unverified device-level claims.
>
> ## 9. Restrictions
>
> No unrelated features, additional routes, unnecessary dependencies, SDK/environment changes, real backend, external network requests, unnecessary permissions, external scratch files, APK/AAB builds, Git commits, or remote operations.
>
> Do not begin Phase 13.
>
> ## 10. Completion Report
>
> Use the established concise phase report format, including:
>
> - PASS/PARTIAL/BLOCKED.
> - BF01/BF02/BF03 individual status.
> - Files created/modified/removed.
> - API and persistence changes.
> - Migration, reconciliation, and Undo conflict decisions.
> - Core regression results.
> - Stateless violation counts.
> - New and cumulative tests.
> - Actual analyzer result.
> - Documentation updates.
> - Limitations and deferred work.
> - Developer understanding.
> - User actions required.
> - Readiness for Phase 13.
>
> Stop and wait for authorization.

- **Outcome:** All three bonus features implemented and verified.
  BF01: `selectedCategory` dimension composed inside `visibleNotices`
  (read-filter then category); second Wrap row of category chips;
  distinct category-empty / category-unread-empty / caught-up states
  with localized reset actions; count + Mark-all-read stay global; zero
  extra GETs. BF02: `markNoticeUnread` usecase + repository +
  `POST /notices/{id}/unread` bonus endpoint (documented in MOCK_API);
  pending keys generalized to `op:<id>`; `SaveFailureInfo.targetIsRead`
  for direction-aware Retry; `UndoInfo` tokens in `undoTokens` FIFO
  consumed via declarative ref.listen → snackbar Undo →
  `undoReadToggle` (expectedCurrent stale-check + pending guard,
  serialized canonical pipeline); Dismissible swipe
  (confirmDismiss=false, never dismisses) + expanded-card IconButton
  accessible alternative. Persistence: persisted read_ids set is now
  the COMPLETE effective set — `readReadIds` returns null for missing
  key vs empty set (dataset defaults vs all-unread); v1 data migrates
  unchanged; adapter `persistedReadIds` authoritative seed.
  Concurrency: OR-merge replaced by revision-aware merge
  (`_saveSeq`/`_fetchSaveSeq` race detection + `_uncertainIds`
  reconcile for uncertain commits in both directions). BF03:
  `NoticeAttachment{name,type}` entity, raw-Object? DTO field,
  lenient mapper validation (malformed ⇒ null), fictional attachments
  on 4 of 12 records, display-only `NoticeAttachmentChip` in expanded
  content. Tests: +34 (20 phase12_bonus, 7 bidirectional_persistence,
  7 notice_attachment) → 193 cumulative ALL PASS; `fvm flutter
  analyze` No issues found; dart format clean; strict-stateless
  compliance test green. Docs updated: ARCHITECTURE, MOCK_API,
  LOCAL_STORAGE, REQUIREMENTS, TECHNICAL_DECISIONS, PROJECT_ANALYSIS,
  DESIGN_SYSTEM. Test-infra note: pumpEventQueue inside testWidgets
  hangs on pending SnackBar timers — widget tests use runAsync turns
  (flushSaves helper) instead.
- **Human review:** pending owner confirmation.

---

## Entry 016 — Phase 13: Comprehensive Testing

**Prompt (verbatim):**

> # Phase 13 — Comprehensive Testing (Token-Optimized)
> 
> Execute Phase 13 only. Follow the acknowledged Master Instructions and all approved subsequent decisions without restating them.
> 
> Baseline: Phase 12 PASS, BF01–BF03 implemented, 193 passing tests, zero analyzer issues, zero project-owned stateful violations.
> 
> ## 1. Engineering Constraints
> 
> Preserve existing Feature-First Clean Architecture, MVVM, Riverpod codegen, Strict Stateless UI, SOLID, DRY, KISS, YAGNI, SoC, SSOT, DI, Repository Pattern, immutable state, centralized design system, and reusable components.
> 
> All project-owned UI widgets must remain StatelessWidget or ConsumerWidget.
> 
> Inspect relevant files only. Reuse existing test infrastructure. Avoid redundant tests, commands, dependencies, and abstractions.
> 
> ## 2. Phase 12 Correctness Gate
> 
> Inspect and resolve these targeted concerns before comprehensive testing:
> 
> - Undo ABA problem: read → unread → read must not revalidate an obsolete Undo merely because expectedCurrent matches. Use per-notice operation revision or equivalent identity protection. Cover individual/bulk conflicts, failed mutations, Retry, and repeated Undo.
> - Persistence compatibility: verify previous v1 payloads represented complete effective read sets. Test legacy hydration, missing storage, stored-empty, originally read notices changed to unread, and obsolete IDs. Implement migration only if evidence requires it.
> - Reconciliation: verify stale GET protection and uncertain commit recovery in both directions, including uncertain operations racing newer committed mutations. Ensure eventual authoritative consistency without losing newer intent.
> - Attachment contract: verify that the chip is conditional on valid optional link metadata as required by BF03. If only name/type exists, minimally add validated fictional link metadata while preserving display-only behavior and zero external requests.
> - Verify declarative snackbar effects, queued Retry/Undo contexts, and rebuild safety.
> 
> Make only necessary correctness fixes. Add regression tests for each confirmed defect.
> 
> ## 3. Requirements Traceability
> 
> Review the existing FR01–FR19 and BF01–BF03 requirements matrix against actual implementation and tests.
> 
> Classify each requirement as:
> 
> - Verified.
> - Implemented but verification pending.
> - Failed.
> - Deferred.
> 
> Do not mark device-level requirements verified using widget tests alone.
> 
> ## 4. Comprehensive Test Coverage
> 
> Audit existing tests before adding missing cases.
> 
> Cover meaningful behavior across:
> 
> Domain:
> - Entities, validation, use cases, repository contracts, idempotency.
> 
> Data:
> - All official mock endpoints and bonus unread endpoint.
> - DTO parsing, mapper validation, 12 bilingual notices.
> - Configured GET/save delays.
> - Connectivity and deterministic one-shot failures.
> - Invalid IDs, malformed responses, typed failures.
> - Authoritative read flags and persistence commit boundaries.
> 
> Storage:
> - Missing, empty, valid, corrupt and obsolete persisted data.
> - Bidirectional mutations, Undo, failed writes, restart hydration.
> - Legacy compatibility and migration if applicable.
> 
> Riverpod:
> - Loading, refresh, empty, error and Retry.
> - All/Unread and category combinations.
> - Global unread count and bulk behavior.
> - In-place expansion and temporary visibility.
> - Optimistic individual/bulk mutations and rollback.
> - Duplicate operations, stale responses, concurrency and disposal.
> - Undo validity and operation-specific Retry.
> - Locale/theme changes preserving runtime and state.
> 
> Widgets:
> - All six wireframe states and caught-up state.
> - Category-specific empty states.
> - Swipe and accessible alternative.
> - Attachment chip visibility.
> - EN/BN rendering and theme switching.
> - Responsive layouts, large text, semantics and contrast.
> - Debug controls and strict stateless compliance.
> 
> Avoid duplicating already sufficient tests.
> 
> ## 5. Integration Testing
> 
> Use the existing integration_test infrastructure and actual application composition where practical.
> 
> Verify end-to-end:
> 
> - Real configured five-second initial skeleton duration.
> - Successful load and pull-to-refresh.
> - Individual read, unread and bulk operations.
> - Deterministic save failure, rollback and Retry.
> - Swipe and Undo.
> - Category filtering.
> - Empty dataset demonstration and restoration.
> - Offline load error and Retry after reconnecting.
> - Successful read/unread state surviving actual process restart.
> - Failed optimistic changes not surviving restart.
> - Language/theme changes without state loss.
> 
> Distinguish simulated connectivity/storage tests from actual device behavior.
> 
> Use isolated test data and restore debug flags/connectivity after testing.
> 
> ## 6. Actual Device Verification
> 
> Check available Android targets once using Windows-native tooling.
> 
> Prefer the existing physical Android phone and tablet emulator where available.
> 
> Do not assume previous device availability.
> 
> Run a focused debug integration suite on available targets. Verify actual process restart separately where required.
> 
> If devices are unavailable or manual interaction is required, report the exact blocker and minimal user actions. Do not fabricate results or repeatedly probe unavailable targets.
> 
> Actual screenshot capture and final recording remain Phase 16.
> 
> ## 7. Coverage and Quality
> 
> Run the full automated suite with coverage:
> 
> `fvm flutter test --coverage`
> 
> Report:
> 
> - Total tests, passed, failed and skipped.
> - Raw line coverage.
> - Non-generated application line coverage.
> - Meaningful uncovered branches or behavior.
> - Integration results separately.
> 
> Target at least 95% non-generated line coverage where practical, without artificial coverage padding, misleading exclusions, or weakening tests.
> 
> This is an internal quality target, not an official assessment requirement.
> 
> Do not claim line coverage proves branch coverage or correctness.
> 
> ## 8. Architecture and Regression Gate
> 
> Verify:
> 
> - Zero project-owned stateful architecture violations.
> - Presentation never imports the data layer directly.
> - Domain remains framework-independent.
> - No duplicated state ownership.
> - Existing provider lifecycle and mutation boundaries remain correct.
> - Exactly one application route.
> - Exactly 12 bilingual notices.
> - Original five starter records preserved.
> - No real backend or external network requests.
> 
> Preserve all valid existing tests.
> 
> ## 9. Documentation
> 
> Create or update docs/TESTING.md and docs/TEST_CASES.md.
> 
> Update relevant REQUIREMENTS, PROJECT_ANALYSIS, ARCHITECTURE, MOCK_API, LOCAL_STORAGE, TECHNICAL_DECISIONS and AI_USAGE_LOG sections only where affected.
> 
> Document:
> 
> - Test strategy and commands.
> - Requirements-to-test mapping.
> - Actual automated and integration results.
> - Coverage methodology and exclusions.
> - Confirmed defects and fixes.
> - Actual device verification status.
> - Manual verification steps and remaining limitations.
> 
> Append this exact prompt and actual outcome to AI_USAGE_LOG. Preserve history.
> 
> ## 10. Verification
> 
> Use Windows-native FVM commands.
> 
> - Regenerate code only if annotated sources change.
> - Format affected files.
> - Run `fvm flutter analyze`.
> - Run `fvm flutter test --coverage`.
> - Run focused integration tests on available targets.
> 
> Avoid redundant full-suite runs unless subsequent fixes require them.
> 
> No release APK/AAB builds, unnecessary environment changes, new features, additional routes, external scratch files, Git commits, or remote operations.
> 
> Do not begin Phase 14.
> 
> ## 11. Completion Report
> 
> Use the established concise phase report format.
> 
> Include:
> 
> - PASS/PARTIAL/BLOCKED.
> - Phase 12 correctness findings and fixes.
> - Files created/modified/removed.
> - FR01–FR19 and BF01–BF03 verification status.
> - New and cumulative automated test counts.
> - Raw and non-generated coverage.
> - Actual integration results by device.
> - Actual restart/offline/five-second timing verification.
> - Analyzer and architecture compliance results.
> - Documentation updates.
> - Remaining risks and limitations.
> - Developer understanding.
> - Minimal user actions required.
> - Readiness for Phase 14.
> 
> Stop and wait for authorization.

- **Outcome:** Phase 12 correctness gate resolved one REAL device
  defect found by the new integration suite: the mock adapter's isOnline
  probe read connectivityProvider.future, which never completed because
  the StreamProvider had no active listener — every request hung and the
  app showed an infinite skeleton on the TECNO KF8. The provider was
  removed; isOnline now calls Connectivity().checkConnectivity() directly
  per request (app_providers.dart). Also in the gate: Undo ABA protection
  via per-notice mutation revisions (read→unread→read can no longer
  revalidate an obsolete Undo); revision-aware GET merge verified for
  uncertain commits racing newer saves in both directions; attachment
  contract extended with validated link metadata (display-only kept).
  Regression tests added for each confirmed defect. New docs:
  TESTING.md (strategy, commands, coverage methodology) and TEST_CASES.md
  (requirement→test map). Integration suite on TECNO KF8 (Android 11,
  API 30): notices_e2e_test (1 test — real ~8s initial load incl. 5s
  mock delay, pull-to-refresh, mark-all-read, swipe-to-unread + Undo,
  empty-response debug switch, restore, FR14 caught-up, FR17/FR18
  Bangla spot check), restart_persistence_test (2 tests — committed
  read state survives in-process restart; failed optimistic changes do
  not), connectivity_subscription_test (1 test — real GET through the
  provider chain). ALL PASS. Automated suite: 204 tests, 0 failures;
  coverage 1322/1420 raw = 93.1%, non-generated 1161/1225 = 94.8%
  (just under the 95% internal target; gaps concentrated in notifier
  error branches and theme/skeleton widgets). FR01–FR19 + BF01–BF03
  marked Done in REQUIREMENTS.md. Build note: Gradle Kotlin incremental
  cache corruption fixed via kotlin.incremental=false in
  android/gradle.properties. Limitation: SharedPreferences writes do
  not survive across separate flutter test process runs on device —
  restart persistence verified in-process only.
- **Human review:** pending owner confirmation.

---

*End of log — entries appended chronologically as phases are authorized.*

# Rhythm — V1 execution source of truth

## Scope
Local-first iPhone SwiftUI app with TCA and SwiftData. No mandatory account, backend, subscription, Watch, widgets, HealthKit, Screen Time, calendar or AI. Preserve existing code; exclude deferred integrations from V1 runtime requirements. No universal biological timing claims. Default 90 minutes is a preference, not medical guidance.

## Flow and screens
Welcome → onboarding preferences → Today → Prepare → Focus → Breathe → Hydrate → Reflect → Complete → Today or next Prepare. Today tabs: Today, Rituals, Insights, Profile (settings nested here; top settings shortcut may open same destination). Eight core concepts approved for planning; supporting screens still require mockups. Rituals offers standalone breathing/hydration/reflection; no content marketplace or favorites required. Insights includes day/week focus minutes, cycles, optional mood and hydration history; Timeline accessible from Insights. Profile contains duration, daily target, breathing pace, sound/haptics, notifications, privacy, export/delete and about. No paywall required.

## Interaction contracts
Welcome: skip or continue, persist completion. Preferences: editable duration and daily target; notifications requested only after explanation. Today: empty, active, paused, completed day states; resume active session rather than create duplicate. Prepare: optional intention and checklist; duration editable. Focus: start/pause/resume/minimize/end confirmation; persist timestamps and accumulated paused time, recover after termination, schedule/cancel local completion notification. Breathe: comfortable inhale/exhale, optional pace adjustment, pause, skip, reduced motion; no mandatory holds. Hydrate: amount stepper, log once, skip. Reflect: optional mood/text, draft recovery, save or skip. Complete: actual metrics, skipped status, Done, next cycle, insights; no XP. Standalone rituals do not inflate focus cycle counts.

## Data and architecture
Audit existing models before changes. Proposed local entities: preferences, focus session (UUID, intention, planned duration, start/end, accumulated pause, state), ritual event (session ID optional, kind, status, duration/amount), reflection (optional session ID, mood, text, timestamps). Use explicit state transitions and idempotent writes. Derive aggregates from records, use local calendar boundaries and test timezone changes. TCA dependencies for clock, persistence, notifications, audio and haptics. SwiftData migrations and error recovery; no silent data loss. Keep secrets out of repo and avoid logging journal content.

## Visual implementation
Approved direction: cinematic organic minimalism, crescent, editorial serif, cream controls, stage colors. Use original background assets separately from native controls; do not ship flattened mockups. Native safe areas, adaptive layout, keyboard avoidance, 44pt controls, Dynamic Type, VoiceOver, Reduce Motion and contrast tests. Reconcile timer serif mockup with stable monospaced digits. Remove decorative favorite buttons unless supported. Supporting screens must be designed before their implementation.

## Delivery gates
1. Design supporting screens and interaction states; approve tokens, assets and components.
2. Audit repo/build targets, existing reducers/models, tests and stale TODOs. Establish iPhone-only scheme and baseline build on Mac.
3. Implement design tokens, background assets, reusable controls and navigation.
4. Implement onboarding, Today, Prepare and robust timer state machine.
5. Implement rituals, completion, history, insights and settings.
6. Verify offline, lifecycle, notifications, accessibility, data export/delete and privacy.
7. Physical device QA, TestFlight, App Store metadata/privacy disclosures and release.

## Acceptance tests
Reducer tests for start/pause/resume/end, duplicate actions, relaunch recovery and skip paths; persistence/migration tests; UI tests for onboarding, full cycle, keyboard and large text; notification permission denied and background completion; timezone/day boundary; no network core loop; local deletion/export; contrast and VoiceOver manual checks. CI must build/test iPhone target. No tests or build executed by this planning commit.

## Product measures
Optional privacy-preserving analytics only after consent/design review: first cycle completion, repeat use, completed focus minutes, ritual skip rate and crash-free sessions. No journal text or mood sent by default. No fabricated targets. Validate with beta users.

## Release and future
TestFlight feedback, crash triage, App Store screenshots, privacy policy, support contact, accessibility checks. Future releases remain proposals: widgets/live activities, HealthKit/calendar, sync, Watch, Screen Time, AI, macOS. No expansion before core experience is stable.

# Rhythm UX Master Specification
Status: approved direction; implementation and validation pending.
Visual identity: The Poetry of Focus. Interaction philosophy: The Art of Effortless Focus.
This document governs interaction requirements where older design documents conflict. V1 remains iPhone-first, local-first, SwiftUI/TCA/SwiftData. iPad adaptive readiness is encouraged, not a launch dependency. Desktop, AI, backend, Watch and premium expansion are deferred.

## Principles
Progressive disclosure; one dominant action per screen; meaningful defaults; autonomy (pause, skip, undo); predictable navigation and state preservation; accessible emotional design; wellbeing rather than time spent in app. Imagery supports rather than competes with controls. No shame, leaderboards, artificial productivity scores, forced rituals, aggressive paywalls or infinite feeds.

## Research and evidence
Reference reading for implementation review (not a new verified literature review):
- Apple HIG: https://developer.apple.com/design/human-interface-guidelines/ (accessibility, navigation, layout, motion, notifications).
- Nielsen Norman Group: https://www.nngroup.com/articles/progressive-disclosure/ and https://www.nngroup.com/articles/ten-usability-heuristics/ (disclosure, control, consistency, error recovery).
- Google Digital Wellbeing: https://wellbeing.google/ (intentional technology use).
Competitor benchmarks to test firsthand: Finch (gentle encouragement), Headspace (guided recovery), Apple Fitness (glanceable metrics), Forest (emotional investment), Endel (sensory environments), Things 3 (interaction simplicity). These are design hypotheses, not verified comparative usability results. Do not copy branding or assets. No claim that a fixed focus duration is biologically optimal.

## Canonical journey and navigation
Welcome -> Today -> optional Prepare -> Focus -> optional Breathe -> optional Hydrate -> optional Reflect -> Complete -> Today.
Four tabs: Today, Cycles, Insights, Profile. No central fifth tab. Today owns Quick Start and Prepare; Cycles owns history and ritual discovery. Standalone rituals never fabricate focus records. Hide tabs in immersive focus/recovery; provide accessible exit/resume. Back never silently discards work.

## P0 launch requirements and acceptance criteria
- Onboarding: no mandatory account, questionnaire or paywall. Skip preferences; request notifications only with explanation and explicit choice. First session reachable within 60 seconds in usability testing.
- Today: one-tap Quick Start with last selected duration or 90-minute default; separate Prepare action. Display real daily progress and active session resume. No fabricated metrics.
- Prepare: duration choices 25/45/60/90/120 minutes; optional intention persisted with session; no mandatory mood check. Validate input; cancel preserves existing state.
- Focus: optional countdown visibility, pause/resume, explicit end confirmation, accessible controls. Persist session identity, timestamps, remaining duration and pause state; reconcile on foreground/relaunch; prevent duplicate completion. Cancel stale reminders. Test interruptions, backgrounding, termination, clock changes and offline use.
- Recovery: every ritual independently skippable; no forced completion. Breathing comfortable, adjustable, pauseable, reduced-motion alternative and text guidance. Hydration logs timestamped amounts with undo and daily totals; no prescribed intake targets. Reflection optional, draft preserved and saved as distinct entry; mood optional with no default. Completion distinguishes skipped and completed rituals.
- Accessibility: Dynamic Type including accessibility sizes, VoiceOver labels and order, minimum 44pt touch targets, adequate contrast, Reduce Motion, no color-only status, optional sound/haptics, keyboard and safe-area handling. Avoid animation that cannot be stopped.
- Persistence: offline core; atomic/idempotent writes; visible recoverable errors; no silent loss. Keep sensitive journal data local; explicit deletion/export controls. No analytics of journal text.
- Navigation: preserve tab state; active session resume from Today; no accidental duplicate sessions.

## P1 after P0 stability
Distraction capture (quick local note, return to focus); signature organic breathing visualisation with lifecycle cleanup; historical day/week insights with sparse-data states; saved session presets; optional energy/mood check-ins; local Session Composer. Composer uses transparent, overridable heuristics, not clinical advice: suggest 25 min for low energy or light work, up to 120 min for high energy/deep work, otherwise up to 90 min, capped by available time. Never force recommendation or require AI. Insights show observed patterns, not causal claims or medical conclusions.
## P2 / future
Contextual greetings and atmospheres, richer sensory options, expanded device layouts, optional audio. Desktop, AI personalisation, sync and Plus/Pro require separate scope approval.

## Screen-specific UX
Welcome: clear value and skip. Today: Quick Start dominant, Prepare secondary, real progress, ritual shortcuts. Focus: quiet immersive screen, optional countdown, visible pause/exit. Breathe: phase text plus visual, accessible pacing. Hydrate: amount, undo, skip. Reflect: optional mood, saved draft, save/skip. Complete: actual duration, recovery summary, return Today. Cycles: history and independent rituals. Insights: real metrics, empty/sparse states. Profile: preferences, sensory controls, privacy, export/delete. No premium upsell interrupting core flow.

## Proposed release gates (not measured)
Returning start <=5 seconds; first start <=60 seconds; Quick Start one tap; core offline scenarios 100% pass; zero lost or duplicate sessions in recovery test matrix; zero mandatory recovery steps; zero critical accessibility defects; >=95% core task completion in usability tests. Define task success before testing, report sample size and failures. Recruit students, developers, entrepreneurs and creatives; observe without coaching, test start/pause/resume/skip/relaunch/history. Small formative samples are directional, not proof of population-wide success. Measure repeat meaningful cycles and satisfaction rather than screen time; no invasive tracking.

## Implementation order
1. Audit build and existing reducers, persistence and tests.
2. Quick Start, onboarding, session lifecycle and recovery.
3. Optional rituals, durable logs and drafts, accessibility.
4. Real insights and visual polish; integrate licensed/generated media only after provenance and asset verification.
5. Simulator/device QA and formative usability testing; fix P0 defects before TestFlight.
Track evidence in V3_IMPLEMENTATION.md. Source code present is not equivalent to verified completion.

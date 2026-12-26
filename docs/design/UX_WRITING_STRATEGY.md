# Rhythm UX writing strategy

Source: Torrey Podmajersky, Strategic Writing for UX, chapters 1–8. Applied guidance, not reproduced book content.

## Voice
Clarity before poetry. Calm before urgency. Progress before perfection.

| Dimension | Calm | Intentional | Encouraging |
|---|---|---|---|
| Concepts | Rest, balance | Attention, purpose | Progress, renewal |
| Vocabulary | Breathe, pause | Focus, begin | Return, continue |
| Verbosity | Minimal | Precise | Warm and brief |
| Grammar | Invitations | Active instructions | Supportive statements |
| Punctuation | Restrained | Functional | No hype |
| Capitalization | Sentence case | Sentence case | Sentence case |

## Terminology
Focus session = timed work; reset = recovery; cycle = focus and recovery; reflection = optional personal note. Use verb-first action labels. Preserve poetic headings only where they do not obscure the task.

## Content patterns
Welcome: Find your rhythm. Make time for deep focus and meaningful rest.
Prepare: What will you focus on? / Start focus.
Focus: One thing at a time. / End focus.
Recovery: Breathe in / Breathe out / Log water / Skip where supported.
Reflection: How did that feel? / Finish cycle (requires matching navigation behavior).
Completion: A moment well spent. / Return to today (requires matching navigation behavior).
Empty insights: No insights yet. Complete a focus cycle to see your progress.
Errors: explain what happened, what was preserved (only if verified), and a supported next action. No blame or fabricated recovery guarantees.
Notifications: opt-in, factual, no guilt. Verify actual frequency before promising it.
Paywall: disclose actual benefits, price, billing interval, renewal and cancellation; no artificial scarcity. Free core remains accessible. Audit entitlements separately.

## Review gates
Review every screen in context for accessibility, purpose, brevity, conversational flow, clarity and voice consistency. Check VoiceOver, Dynamic Type, localization expansion, empty states, permission denial, offline and purchase failure. Score applicable criteria 0–10, document evidence, exclude N/A; proposed release threshold 90% and no critical failures. No score claimed until tested.

## Measurement plan (proposed, not instrumented)
Activation: first focus start / new users. First cycle completion: completed first cycles / first starts. Recovery completion: completed resets / eligible resets. D7 retention: new users returning on day 7 / eligible cohort. Paid conversion: purchasers / eligible paywall viewers. Guardrails: early exits, notification opt-outs, refund requests. Collect aggregate opt-in data only; never collect intention or reflection text. Establish baseline before setting growth targets.

## Implementation status
First copy pass across eight existing SwiftUI views. No behavior changes intended. Pending: full string inventory, localization, action semantics, notification promise audit, date-filter accuracy, accessibility, purchase disclosures, website alignment, and simulator/CI verification.

# Rhythm adaptive layout contract
iPhone remains first release; iPad and larger windows are planned, not promised launch platforms. Use available window width, not device name. Native compact <600pt, medium 600–999pt, expanded >=1000pt are proposed layout thresholds, not Apple size classes. Respect safe areas, keyboard, Dynamic Type and split view. Compact single column, medium centered content or two columns, expanded sidebar + content + optional detail. Focus and breathing remain centered with max 480pt controls; never stretch timers. Preserve active session on resize and rotation.
| Screen | Compact | Medium | Expanded |
|---|---|---|---|
| Welcome/onboarding | stacked | art beside setup | centered two-pane |
| Today | cards stacked | two-column cards | sidebar + daily dashboard |
| Prepare | form | form + preview | centered form + context |
| Focus | centered timer | centered timer | timer + optional intention panel |
| Breathe | centered orb | centered orb | centered orb, quiet margins |
| Hydrate | stacked | amount + progress | centered two-pane |
| Reflect | journal | prompt + editor | editor max 680pt |
| Complete | stacked summary | metrics grid | summary + next actions |
| Cycles | list | list/detail | sidebar/list/detail |
| Rituals | list | 2-column cards | adaptive grid |
| Insights | stacked charts | 2-column metrics | dashboard + detail |
| Profile/settings | grouped form | list/detail | sidebar/detail |
| Plus/Pro | stacked tiers | comparison | comparison max 1120pt |
| Calendar | agenda | agenda + gaps | calendar/detail |
Use scrollable content, 44pt controls, no hover-only actions, keyboard focus, VoiceOver reading order, reduced motion. Test 320/375/430pt phones, 600/768/1024pt windows, landscape, iPad split view, accessibility text sizes. Larger desktop native app is deferred; website supports 320–1920 CSS px. Website breakpoints 600/1024 CSS px, max content 1200px, responsive images, no horizontal overflow. Test Safari, keyboard and zoom 200%. No claim of device support until Xcode targets and QA pass.

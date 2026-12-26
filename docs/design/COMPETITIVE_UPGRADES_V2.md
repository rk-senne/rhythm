# Competitive upgrades — V2
Implementation source, not verified iOS release. No Figma or paid library dependency.
- Original Ember and Stillwater additive-synthesis instrumental pads, 32-second offline PCM loops, off-main generation; no third-party recordings. Device audio quality, safe volume, seamless loops and interruptions require QA.
- Breathing Bloom: native Canvas artwork, opt-in start, selectable breath counts, pause, foreground lifecycle and reduced motion.
- Rhythm Intelligence: 7/30-day historical chart, median duration after five sessions, optional heuristic duration suggestion capped by available time. No quality prediction.
- Rhythm Moments: previewable PNG via native ShareLink, stats off by default, no journal text. Device export validation pending.
- Recovery drafts: protected atomic local file, session-linked, no backup; restore after relaunch, clear after successful save. Pending failure/device tests.
- Photography: optional native asset-catalog lookup with existing Canvas fallback; installer accepts existing rhythm-media.zip. Six JPEGs must still be committed from the archive. Mobile assets are resized generated images, not native high-res captures.
- Security: previous CI reported seven vulnerabilities in chi, pgx, x/text, jwt and redis; removed untrusted RealIP middleware. Dependency upgrades and go.sum regeneration remain required. Keep scanner enabled, no backend deployment until green.
- Full iOS build, VoiceOver, battery, background audio and beta comparison remain pending. 

## Asset installation
From the checkout: `python3 scripts/install_rhythm_photography.py /path/to/rhythm-media.zip`, then `cd ios/Rhythm && xcodegen generate`. Archive source mapping: ember-portrait -> ember, ember-architecture -> solstice; remaining four folder names match their stages. Alternatively extract the prepared rhythm-ios-photography.zip at repository root. Commit generated imagesets. Original archive images are upscaled, not native 1080x1920 captures.

## Security remediation (required before server deployment)
Run the Go dependency upgrade from a networked development environment, using the minimum fixed versions reported by CI run 52005688988: chi/v5 >=5.3.0, pgx/v5 >=5.9.2, golang.org/x/text >=0.41.0, jwt/v5 >=5.2.2, redis/v9 >=9.7.3. Resolve compatible Go toolchain and transitive dependencies with go get and go mod tidy; commit go.mod and go.sum; rerun build, vet, race, integration and govulncheck. Versions reflect the CI report, not independent confirmation. Do not disable the scanner.

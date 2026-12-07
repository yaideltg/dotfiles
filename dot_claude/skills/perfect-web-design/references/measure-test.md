# Measuring and testing

Evidence from other sites tells you what to try. Only your visitors tell you what works.

## Set up
- One primary metric tied to money (purchases, qualified leads, bookings) and guardrails (refunds, lead quality, average order value, speed, unsubscribes).
- Track funnel steps: view → key section → CTA click → form start → submit → confirmed. Track field errors.
- Privacy-respecting analytics, consent where required.
- Record a baseline before changing anything.

Benchmarks (e.g. Unbounce's median landing page 6.6%) vary enormously by sector, traffic source and definition. Compare with yourself.

## Low traffic (most small sites): do not A/B test yet
- **5-user usability tests**, repeated after fixes. Finds many problems, but one set of 5 can miss a lot: resampling found a worst case of 55% of problems with 5 users, 80% with 10. Test each distinct audience.
- **5-second test** for clarity; ask what, for whom, next step.
- **Ask buyers and non-buyers**: "What nearly stopped you?" "What were you looking for?"
- Session recordings and heatmaps (with consent).
- Fix obvious problems directly; compare periods cautiously (season, campaigns, traffic mix confound it).

## A/B testing
Sample size per variant, 80% power, 5% significance, roughly: `n ≈ 16 · p(1−p) / δ²` (p baseline rate, δ absolute difference to detect).

| Baseline 3% | visitors per variant |
|---|---|
| +50% relative (to 4.5%) | ~2,100 |
| +20% relative (to 3.6%) | ~13,000 |
| +10% relative (to 3.3%) | ~52,000 |

- Fix sample size and duration beforehand; run whole weeks. Stopping when it first looks significant can push false positives from 5% to about 26%.
- One hypothesis per test: "Because [observation], changing [X] will raise [metric]."
- Expect to be wrong: reported win rates are about 10-33% even at Microsoft, Bing, Google, Netflix.
- Twyman's law: a surprisingly large result is probably a bug or a fluke. Check tracking and sample ratio; replicate.
- Test big differences (offer, headline, page structure, friction) before button shades.

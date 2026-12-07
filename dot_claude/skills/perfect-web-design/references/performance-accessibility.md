# Performance, mobile and accessibility

## Why speed
- Vodafone Italy A/B test: 31% better LCP, 8% more sales. Controlled test, one company. (B)
- Deloitte/Google 2020 (30M+ mobile sessions): 0.1 s improvement in four speed metrics across the journey went with +8.4% retail and +10.1% travel conversion. Commissioned and observational. (C)

## Targets (field data, 75th percentile)
LCP ≤ 2.5 s (poor > 4 s) · INP ≤ 200 ms (poor > 500 ms) · CLS ≤ 0.1

## Build budget (D, sensible starting point)
- Critical path HTML+CSS small; JavaScript only where it earns its place; static or server-rendered content.
- Hero image sized and compressed (AVIF/WebP), `fetchpriority="high"`, not lazy.
- Everything below the fold lazy; `width`/`height` or `aspect-ratio` on all media; reserve space for banners and embeds.
- Fonts: ≤2 families, subset, self-hosted, preload the one above fold.
- Audit third-party scripts; each tag costs speed and often consent. Load chat and video on demand.
- Measure with PageSpeed Insights/CrUX (field) and Lighthouse (lab).

## Mobile
- Design the narrow screen first; check 320px with no horizontal scroll.
- Primary action reachable by thumb; touch targets 44-48px comfortable.
- No hover-only content; body text ≥16px (avoids iOS zoom on inputs); never disable zoom.
- `tel:` and map links for local business.

## Popups
Google: avoid interstitials that obscure the page; use small banners; legally required ones (age, consent) are exempt. Intrusive ones can hurt search ranking. If a signup offer is wanted, trigger after engagement, make closing easy, never block mobile content, do not repeat for people who declined. (A for the guidance)

## Accessibility (WCAG 2.2 AA)
Good for all buyers, and legally required in many cases: the European Accessibility Act has applied to e-commerce since 28 June 2025 (microenterprises providing services are exempt: under 10 staff and ≤€2M turnover or balance sheet). Check national rules.

Checklist:
- Contrast 4.5:1 text, 3:1 large text and UI parts
- Targets ≥24×24 CSS px or adequately spaced
- Everything works by keyboard, visible focus not covered by sticky bars
- `lang` set; one `h1`; heading order; landmarks
- Alt text (empty `alt=""` for decoration)
- Labels on all inputs; errors announced in text
- Links and buttons have accessible names
- Captions for video; no autoplaying sound
- 200% zoom and reflow at 320px
- `prefers-reduced-motion` respected; no flashing
- Accessible authentication (allow paste and password managers)

The six commonest failures (96% of detected errors, WebAIM 2026): low contrast, missing alt, missing form labels, empty links, empty buttons, missing document language. 95.9% of top-million home pages had detectable failures. Automated tools find only part of the problems; do a manual keyboard and screen-reader pass.

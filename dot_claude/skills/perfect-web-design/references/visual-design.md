# Visual design

Grades as in SKILL.md.

## Contents
First impression · Layout and space · Hierarchy · Color · Typography · Imagery · Motion · Looking distinctive

## First impression
- Visual appeal is judged within 50 ms (Lindgaard 2006), and effects of complexity and familiarity show at 17-50 ms (Tuch 2012). (B)
- **Low visual complexity + high prototypicality** is rated most appealing. A shop should look like a shop. (B)
- Taste varies with age, education and country (2.4M ratings, Reinecke & Gajos 2014): higher education correlated with liking less colorful, less complex sites. Design for *your* buyer, not yourself. (B)
- Attractive interfaces are perceived as more usable (aesthetic-usability effect). It forgives small problems, not serious ones, and can hide problems in testing. (B)
- "Design look" was the most frequent theme in 46% of credibility comments (Stanford, 2002; old but consistent). (B)

## Layout and space
- Use one spacing scale (e.g. 4, 8, 12, 16, 24, 32, 48, 64, 96) and equal padding for equal-level sections. (D)
- Proximity: space *inside* a group clearly smaller than space *between* groups. Headings sit nearer their own content than the previous block. (B, Gestalt)
- Align to a grid with few distinct left edges. (D)
- Generous space can read as premium, but its meaning is cultural and contextual, not universal (Pracejus et al.). Dense catalogues and expert tools may need density. (B/D)
- Attention: about 57% of viewing time above the fold, 74% in the first two screenfuls (NN/g, 120 people, desktop 1920×1080, 2018). People do scroll; give a reason to, and avoid full-height sections that look like the end of the page ("false floor"). (B)

## Hierarchy
- Decide the 1st, 2nd and 3rd thing to be seen on each screen, then use size, weight, contrast, space and position to produce that order.
- Isolation effect: the element that differs is noticed and remembered. It only works if the rest is calm. (B)
- Fitts's law: make primary targets large and near where the hand or pointer already is. On mobile, a sticky bottom action bar often helps on long product pages (test it). (A for the law, D for the bar)
- Layer-cake scanning (headings, then jump into relevant text) is the efficient pattern. Enable it with descriptive subheads. (B)

## Color
- No color has a universal selling effect. Associations depend on context, culture and brand fit. Choose for fit and legibility. (B/C)
- Start: mostly neutrals, one brand/structural color, one accent used only for actions and key states. The "60-30-10" split is a decorating heuristic. (D)
- The accent must contrast with its surroundings; that, not its hue, is why a button gets seen. (B)
- Derive tints and shades of few hues (OKLCH works well) instead of adding hues.
- Text 4.5:1, large text 3:1, UI components and focus indicators 3:1. Low-contrast text is the most common accessibility failure on the web (83.9% of home pages, WebAIM 2026). Check dark mode separately. (A)
- Never convey meaning by color alone.

## Typography
- Legibility first. Hard-to-read type does not make people think harder in any dependable way (a pooled analysis of 17 experiments found no effect). (A)
- Body ≥ 16px, line height about 1.4-1.6, measure about 45-75 characters. (D, widely used convention)
- One or two families with a clear type scale; variety through weight and size. (D)
- Avoid long all-caps, centered paragraphs over ~3 lines, text over busy images without a scrim, and thin gray body text.
- Self-host fonts, subset, `font-display: swap`, and match fallback metrics to avoid layout shift.

## Imagery
- Show the real thing: product in use, scale, details, the actual team, premises, results. Decorative generic photos tend to be ignored in eye-tracking. (B/C)
- Products: several angles, zoom, in-context shot, scale reference, short demo video where motion or fit matters. (C)
- Faces draw the eye. A face **looking toward** the product or headline directs attention there; a face staring at the camera can keep attention on the face. Lab evidence; effect on real sales unknown. (B for attention, C for sales)
- AI-generated images: in small 2026 studies they scored about as well as stock when people did not know, but pages were rated lower when people *suspected* AI, and trust moved toward photographs after disclosure. Never use generated images to depict your product, team, customers or results. (C)
- Always set `width`/`height`, use AVIF/WebP with `srcset`, do not lazy-load the largest above-fold image (use `fetchpriority="high"`).

## Motion
- Good uses: feedback to an action, showing where something went, demonstrating the product.
- Bad uses: scroll-jacking, text that fades in late, parallax that costs frames, anything looping beside copy people must read. Motion captures attention whether you want it or not. (B)
- Animate only `transform` and `opacity`; respect `prefers-reduced-motion`; give pause controls to motion over 5 s (WCAG 2.2.2). (A)
- Carousels: users often move past before a rotation completes and may treat slides as ads. Never put anything essential only in a later slide. (B/C)

## Looking distinctive without losing familiarity
Keep structure and behaviour conventional; spend originality on: the headline's voice, one signature visual idea tied to what the business does, photography/illustration style, typography character, and a single well-made demonstration of the product. If the logo could be swapped for a competitor's and nothing would change, it is not distinctive. Avoid the generic template look (gradient hero, three identical icon cards, vague slogan) because it signals nothing about this business. (D)

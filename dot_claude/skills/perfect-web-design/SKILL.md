---
name: perfect-web-design
description: Evidence-based design of websites that sell - first impression, visual hierarchy, copy, page structure, trust and social proof, pricing, forms and checkout, speed, accessibility, persuasion ethics and A/B testing, each graded by how strong the behavioural research really is. Use this whenever creating a new website, landing page, homepage, product, service or pricing page, online store or checkout, and whenever improving, redesigning, auditing or reviewing an existing one - including requests like "make it more attractive/professional/premium", "it looks cheap", "nobody buys/contacts me", "improve conversions", "why isn't my site selling", "hazme una web que venda", "mejora mi web", "write my hero section", or choosing colors, fonts, layout or CTA for a site meant to win customers, even if the user never says "conversion" or "psychology".
---

# Perfect web design

Build or fix websites so that the right visitor understands the offer, believes it, wants it and can act on it without effort. Persuasion advice online is full of misquoted statistics, so every recommendation here carries a strength grade. Use the strong ones confidently and treat the weak ones as hypotheses to test.

**No design makes a weak offer sell.** If the product, price or audience is wrong, say so plainly. That is more useful than polishing the page.

## Evidence grades

| Grade | Meaning | How to use it |
|---|---|---|
| **A** | Law/standard, meta-analysis, or large controlled experiment | Apply by default |
| **B** | Solid single study, eye-tracking, or large observational data | Apply unless context argues against |
| **C** | Survey, vendor data, correlation, company case study | Hypothesis; test |
| **D** | Practitioner heuristic | Fine as a starting point; never call it science |

Never quote a number to the user without having checked its entry in `references/evidence-ledger.md`, including its caveat. Never promise a lift percentage for their site: published effects do not transfer.

## The order of priorities

A visitor passes these gates in sequence. Fix the earliest broken one first, because later improvements are invisible to someone who already left.

1. **It loads and works** - fast, on a phone, no errors, readable by everyone.
2. **It looks legitimate** (decided in well under a second) - simple, familiar layout for the category, consistent, real.
3. **It is clear** - what is offered, for whom, why it is better, what to do next, understood in about 5 seconds.
4. **It is believable** - specific claims, proof next to the claim, a real business behind it.
5. **It is wanted** - the visitor's problem and outcome in their words, objections answered.
6. **Acting is easy and safe** - one obvious next step, short form, total price known, risk reversed.

## Workflow

### 0. Find out the facts first

Do not design from guesses. Read the repository or live site, then ask only for what you cannot find:

- What is sold, price level, and the one action that makes money (buy, book, call, subscribe, request quote)
- Who buys, what problem they have, how they decide, what stops them; real customer wording (reviews, emails, support tickets, search queries)
- Where visitors come from (search, ads, social, referrals, AI assistants) and what they already know on arrival
- What real proof exists: reviews, numbers, clients, guarantees, credentials, photos
- Which country the buyers are in (this decides the legal rules)
- Existing analytics and monthly volume of visitors and conversions

**Never invent proof.** No made-up testimonials, ratings, client logos, user counts, scarcity or "as seen in". Use clearly marked placeholders such as `[TESTIMONIAL: real customer, name, result]` and tell the user what to collect. Fake reviews are illegal (see `references/ethics-law.md`) and destroy the trust the page is meant to build.

Then pick a mode.

### Mode A: new website

1. **Message before pixels.** Write: audience, their problem, the offer, the outcome, why you instead of the alternative, top 5 objections with answers, the proof for each. See `references/copy-structure.md`.
2. **Page plan.** Give every page one job and one primary action. Use the blueprints in `references/copy-structure.md`.
3. **Copy** for each page, in plain language, headings that make sense read on their own.
4. **Visual system**: type scale, spacing scale, neutral palette plus one accent reserved for actions, components. See `references/visual-design.md`.
5. **Build** mobile-first with semantic HTML, within the budgets in `references/performance-accessibility.md`. For checkout, booking, forms or pricing read `references/forms-pricing-checkout.md`.
6. **Add proof and risk reversal** where doubt arises. See `references/trust-persuasion.md`.
7. **Verify** (below), then set up measurement. See `references/measure-test.md`.

### Mode B: improve an existing website

1. **Look at it as a visitor**: screenshot at about 390px and 1440px wide. Do the 5-second check: from the first screen alone, can you say what it is, for whom, and what to do?
2. **Run the automated audit** (below) and, if available, Lighthouse or PageSpeed Insights field data.
3. **Walk the money path** end to end: landing, interest, action, confirmation. Note every point of confusion, doubt or effort. Do not submit real orders or send real enquiries without the user's permission.
4. **Check analytics** for where people actually drop, if the user has them.
5. **Report findings** in the format below, ordered by the gates, then by expected impact against effort.
6. **Fix** what the user approves. Preserve what already works (URLs, SEO content, brand recognition); prefer targeted changes to a redesign, since returning visitors lose familiarity in a redesign.
7. **Verify** and measure before and after.

### Findings format

```
## Verdict
Two or three sentences: the biggest thing stopping sales, and what to do first.

## Findings
| # | Page / element | Problem (what a visitor experiences) | Fix | Grade | Effort |

## Needs from you
Real proof, facts or decisions that block a fix.

## To test, not assume
Grade C/D changes, each with the metric that would settle it.
```

Report only real problems found on this site. A generic checklist recited back is worthless.

## Core rules

These apply to nearly every site. Details and exceptions are in the references.

**First screen**
- Headline says what it is or what the visitor gets, concretely. Subhead says for whom and why believe it. One primary button with a verb and outcome ("Book a free 20-min call", not "Submit"). One piece of proof. (D for the recipe, B for first-screen attention: about 57% of viewing time is above the fold.)
- Simple and conventional beats novel for first impressions: logo top left, navigation where expected, familiar layout for the category (B).
- No auto-rotating carousel for anything important; no autoplaying sound; no popup that covers content on arrival (B/C).

**Reading and hierarchy**
- People scan. Put the point first, use informative headings, short paragraphs, lists, bold key phrases (B). The F-pattern is what happens when a page fails to do this; do not design for it.
- Plain words. Aim at about a 6th to 8th grade reading level for consumer pages (C). Cut hype; objective wording tested better than promotional (B).
- One visually dominant action per screen. Secondary actions look secondary. Landing pages drop navigation that does not serve the goal (C).
- Group related things closely, separate unrelated things with space, use a consistent spacing scale (B).

**Trust**
- Put proof beside the claim and beside the button, not on a separate page (C/D).
- Show real reviews, including imperfect ones. Purchase likelihood tends to peak at 4.0-4.7 stars, not 5.0 (C). Date them: recency matters (C).
- Show a real business: names, faces, address, contact, clear returns/refund and privacy terms (B).

**Friction**
- Show the total cost early. Unexpected extra costs are the top stated reason for abandoning a cart (C).
- Offer guest checkout. Ask for the fewest fields that still let you deliver. Visible labels, correct input types, autofill, errors next to the field (B/C).
- Defaults are powerful (d = 0.68, A). Preselect what is genuinely best for most buyers; never preselect extra charges or consent.

**Technical floor**
- Core Web Vitals at the 75th percentile: LCP ≤ 2.5s, INP ≤ 200ms, CLS ≤ 0.1 (A as a standard).
- WCAG 2.2 AA: text contrast 4.5:1 (3:1 large), targets ≥ 24×24 CSS px (aim for 44-48 on touch), labels, alt text, keyboard use, focus visible, reduced motion respected (A).

**Attractive and captivating**
- Beauty matters: it raises perceived usability and credibility (B). Captivate with a distinctive, *real* subject - the product in use, real people, real results, a clear voice, one memorable visual idea - inside a familiar structure. Novel look, conventional behaviour.
- Motion should explain or confirm, never delay reading or hide content.

## Popular claims to correct

If the user (or a source they cite) repeats these, correct them briefly.

- "More choice always kills sales" - meta-analyses find an average effect near zero; overload appears when options are hard to compare and the buyer is unsure. Organise, filter and recommend rather than only cutting.
- "Decision fatigue explains it" - choice overload is a different idea, and the related ego-depletion research replicated poorly.
- "Design for the F/Z pattern" - F is a failure signature.
- "Social proof lifts B2B conversion 270%" - it was *retail*: five reviews vs none.
- "This color converts best" - no universal winning color. Contrast and consistency matter.
- "60-30-10" and "two fonts max" - useful discipline, not research (D).
- "Always use decoy pricing / countdown timers" - decoy effects are fragile; fake timers are deceptive and often unlawful.

## Verify before saying it is done

1. Run `scripts/audit.js` in the rendered page, at mobile and desktop widths. With a browser tool, evaluate the file's contents as one expression; it returns a JSON report. It is a screening heuristic: confirm each flag by looking, and note it cannot judge persuasion, truthfulness or most accessibility issues.
2. Screenshot and actually look. Squint or blur: do the headline and primary action still stand out?
3. Check keyboard navigation, 200% zoom and a 320px width.
4. Do the primary action end to end in a test environment.
5. Run Lighthouse if available. Lab numbers are not field numbers.
6. Suggest a 5-person usability test and a 5-second test with people who match the buyer. Your own review is no substitute for them.

State what you checked and what you could not.

## References

| File | Read when |
|---|---|
| `references/visual-design.md` | Choosing look, color, type, layout, imagery, motion |
| `references/copy-structure.md` | Writing copy or planning pages |
| `references/trust-persuasion.md` | Proof, reviews, urgency, persuasion principles, B2B |
| `references/forms-pricing-checkout.md` | Forms, booking, pricing pages, cart, checkout, subscriptions |
| `references/performance-accessibility.md` | Building or auditing technically |
| `references/ethics-law.md` | Reviews, discounts, urgency, fees, consent, subscriptions, EU/US |
| `references/measure-test.md` | Analytics, user testing, A/B tests |
| `references/evidence-ledger.md` | Before quoting any figure; to cite sources |

Pair with `css-in-depth` for CSS engineering, `hugo` for Hugo sites, and a frontend design skill for visual identity if present.

Research current to December 2026. Laws and benchmarks change: re-check anything legal or numeric that the decision depends on.

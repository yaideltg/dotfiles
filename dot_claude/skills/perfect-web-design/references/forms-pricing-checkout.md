# Forms, pricing and checkout

## Cart abandonment (Baymard, updated Oct 2026)
Average documented rate 70.22% (50 studies, range 55-84%). 42% of US shoppers who abandoned were just browsing. Among the rest, stated reasons: extra costs 40%, slow delivery 20%, did not trust site with card 19%, forced account 18%, too long/complex 17%, errors/crashes 17%, returns policy 13%, total not visible up front 12%, card declined 10%, too few payment methods 9%. Self-reported. (C)

Use that list as the checkout audit order.

## Checkout
- Guest checkout prominent; offer account creation *after* purchase. (C)
- Total cost (tax, shipping, fees) visible as early as possible; delivery **date** rather than "3-5 business days". (C)
- Count fields, not steps. Large sites averaged 11.3 fields in 2024 (Baymard); many flows need fewer. (C)
- Local payment methods and wallets for the market (e.g. in Spain, Bizum alongside cards).
- Hide or de-emphasise coupon box so non-holders do not leave to hunt for codes. (D)
- Remove distracting navigation, keep a way back to the cart.
- Never lose entered data on error. Handle declines with a clear next step.

## Forms
- Ask only what you need now; say why for sensitive fields (phone).
- Visible labels above fields; placeholders are not labels.
- Single column; group logically.
- Correct `type`, `inputmode`, `autocomplete`; accept spaces and formats people actually type.
- Inline validation after the user leaves a field, not while typing; error text beside the field saying how to fix it; also summarise on submit.
- Mark optional (or required) fields explicitly.
- No CAPTCHA unless abuse requires it; prefer invisible protections.
- Shorter is not automatically better: for lead generation, a qualifying question can lower volume and raise quality. Measure quality too.
- Multi-step: easy questions first, honest progress indicator.

## Pricing
- Make plans comparable: same attributes in the same order, differences highlighted, a recommended plan with a *reason*. About three is a convenient start, not a law. (D)
- Choice overload is conditional: it is likelier with complex sets, hard decisions, unsure preferences. Add filters, a "help me choose", or a recommendation. (A, effect average near zero)
- Charm pricing: $9 endings raised demand in three field experiments, more for new items, less alongside "sale" cues (Anderson & Simester 2003). Left-digit effect applies when the leftmost digit changes. One large online experiment found neither left-digit nor fluency effects. Round prices may suit premium or emotional purchases. (B, contested)
- Anchoring: showing the higher tier or a genuine reference first shifts judgement. (B)
- Per-period reframing ("about X a day") must show the real charge just as clearly.
- **Do not drip fees.** Hiding fees until late raised StubHub revenue about 21% in an experiment, which is exactly why it is regulated; it damages trust and is illegal in many contexts. Show all-in prices.
- Free shipping threshold, bundles: compute margin before recommending.

## Risk reversal
State return window, who pays return shipping, refund timing, warranty, cancellation - next to the button, in one plain line with a link. Money and effort leniency raise purchases; other kinds affect returns differently (Janakiraman et al. 2016). (A)

## Subscriptions
Say price, billing period, renewal and how to cancel before payment, beside the button. Cancelling should be as easy as subscribing. Send a reminder before a trial converts. See ethics-law.md.

## Booking and lead generation (service businesses)
- Show availability and let people book directly.
- Offer the channel they prefer: phone (tap-to-call), messaging app, form.
- Say who will reply and by when, then do it; slow follow-up wastes every design gain.

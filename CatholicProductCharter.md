# Catholic Product Charter — Project Via

Status: working draft · Established 2026-10-14

This charter defines the non-negotiable product rules for Project Via. It is not a
design mood board. Every principle below has a named enforcement point in code, and
a test that fails if the enforcement is removed.

> **Review status.** Nothing in this document substitutes for review by a priest or
> qualified theologian, nor for canonical, fundraising, privacy, payment, and legal
> review. Doctrinally sensitive features must not ship before that review.

---

## Principle 1 — Grace is not a score

Virtue Points represent logged practices only. They cannot be bought, sold,
transferred, or interpreted as evidence of holiness or God's favor.

**Enforcement.** `VirtuePointPolicy` in `Domain/VirtuePointPolicy.swift` is the only
place in the codebase permitted to convert an event into points. It accepts a
`PracticeEventKind`, not a free-form string, so the set of point-bearing events is
closed at the type level. Sacramental participation, Mass attendance, and donations
are rejected by the policy, not by a view.

**Required disclosure.** `VirtuePointPolicy.disclosure` must be displayed wherever a
point total appears:

> Virtue Points record practices you choose to track. They do not measure holiness,
> grace, or God's favor.

**Tests.** `VirtuePointPolicyTests` asserts that every sacrament case, Mass
attendance, and donations yield zero points and are ineligible.

---

## Principle 2 — Sacraments are protected experiences

Sacramental education, preparation, and parish discovery are permitted. Receiving a
sacrament is never represented as an achievement, collectible, or app-generated
status.

**Enforcement.**

- `PracticeEventKind.sacramentalParticipation` and `.massAttendance` are ineligible
  for points.
- Sacramental content lives in its own feature area, not as a habit category.
  `PracticeCategory` deliberately has no `sacrament` case.
- A personal log entry is modelled as a *journal entry* and never as a verified
  record. The app does not infer or store whether a person was properly disposed to
  receive Communion.

---

## Principle 3 — Charity is not a competition

Giving histories are private by default. No public donor rankings, no public
suffering narratives, no rewards proportional to donation amounts.

**Enforcement.**

- `VirtuePointPolicy` rejects `.donation`.
- `FundingRequest` carries a `publicBeneficiaryDescription` and has no donor list,
  no donor name field, and no ranking field. The type cannot express a leaderboard.
- `FundingRequest.raisedCents` is a `let` decoded from the server. The client has no
  code path that increments it. Campaign balance is recalculated server-side from the
  ledger only.

---

## Principle 4 — Catholic teaching is reviewed

Catechetical content is sourced, versioned, reviewed by qualified people, and
accompanied by references. Generated or user-submitted material cannot silently
become official teaching.

**Enforcement.** Every `FormationItem` carries a `ReviewState`, a reviewer, a review
date, a content version, and source references. Only `.published` items may be
presented as Catholic teaching. The daily invitation is drawn from a reviewed,
cached library — never generated at runtime.

**Primary sources.** Catechism of the Catholic Church; Code of Canon Law; the
liturgical calendar and guidance from the competent ecclesiastical authority; and
official diocesan policy. Start from <https://www.vatican.va>.

---

## Principle 5 — Personal spiritual information is sensitive

Prayer notes, examination-of-conscience entries, giving histories, and personal
intentions are private, minimally collected, and protected.

**Enforcement.**

- Private reflections are stored in a separate model from public parish content and
  are never included in a payload addressed to a parish administrator.
- No reflection text, prayer text, or donation detail may appear in an analytics
  event.
- Private spiritual reflections are not sent to an AI service. If an AI-assisted
  reflection feature is ever added it must be opt-in, must disclose its data
  handling, and must not present generated material as Church teaching.

---

## Virtue Points policy (resolved)

Virtue Points are an **optional reflection mechanism**.

| Rule | Status |
| --- | --- |
| Ordinary user-selected practices may record completion | Permitted |
| A user can turn points off entirely | Required |
| Points unlock sacraments, absolution, Communion, or spiritual status | Forbidden |
| Donations increase Virtue Points | Forbidden |
| Mass attendance recorded privately without reward | Permitted |
| Missed practices incur a spiritual penalty | Forbidden |
| Streaks offered, and disableable | Optional |
| Public leaderboard of holiness, prayer, fasting, or charity | Forbidden |

**Fasting.** Church-prescribed obligations must be distinguished from voluntary
practice. The app makes no medical or dietary assumptions and does not instruct
every user to fast.

---

## Parish context

A user has a **home parish**, may hold one **temporary visit**, and may **explore**
any parish or diocese without changing either. Changing the active context is a
browsing change, never a claim of formal parish membership. Visits expire at a
stored instant; expiry is computed, never a background job that might not run.

---

## Money

- Money is stored and computed in integer minor units. Never floating point.
- The server is authoritative for payment confirmation, fee policy, and balances.
- `makeDonationQuote` is an illustration and validation helper. It is not payment
  authorization or settlement.
- "Verified by Diocese" may not be displayed unless a diocese actually performed the
  verification. `VerificationLevel` distinguishes platform review from parish
  confirmation from diocesan confirmation, and the UI renders the level it is given.
- Before any real donation is enabled: legal entity, payment provider arrangement,
  fee disposition, refunds, chargebacks, surplus funds, tax receipts, jurisdictions,
  and App Store Review eligibility must all be resolved with qualified counsel.

---

## Mass intentions

Treated as a parish-administered process. Via may transmit a request, show the
parish's own instructions, and report status. Via does not sell Masses and does not
guarantee that an intention will be fulfilled at a particular time. Requires review
by the relevant ecclesiastical authority.

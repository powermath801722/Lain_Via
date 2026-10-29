# Project Via — Design Process

**Course:** COP 2664 · App Design Project · Jacob Lain
**Status:** Prototype ready for testing and validation · Updated 2026-10-15
**Companion documents:** `CatholicProductCharter.md` (the non-negotiable product rules)

This document records how Via was designed using the app design cycle from Apple's
*Develop in Swift* tutorials, and explains how the prototype in this repository
will be tested, validated, and iterated. Each phase points to the code, data, and
tests where that phase is visible in the project, so a reviewer can check the claim
against the running app.

> **Review status.** As the Charter states, nothing here substitutes for review by
> a priest or qualified theologian, nor for fundraising, privacy, payment, and legal
> review. All parish, event, and funding data in the prototype is illustrative.

---

## 0. The cycle, and how this project uses it

Apple's *Explore the app design cycle* describes four processes that refine an idea
until it is ready for development: **Discovery**, **Prototypes**, **Validation**, and
**Iteration**. This project uses five named steps. They correspond like this:

| Project step | Apple's phase | Apple tutorials it draws on | Where it lives in this project |
| --- | --- | --- | --- |
| **Define** | Discovery | *Welcome to app design*, *Organize your features* | §1 below; `CatholicProductCharter.md`; `Via/Domain/` |
| **Prototype** | Prototypes | *Design an interface*, *Build an interactive prototype* | §2; the SwiftUI app in `Via/` |
| **Test** | Validation (testing) | *Test your app* | §3; Settings › Prototype testing; `…Tests/`, `…UITests/` |
| **Validate** | Validation (insight) | *Validate your app* | §4; `Via/Domain/PrototypeFeedback.swift` |
| **Iterate** | Iteration | *Iterate on your design* | §5; the iteration log |

The cycle is a loop. Every finding from Validate goes back to a specific earlier
phase — Discovery or Prototyping — and then through Test again (§4.5).

Sources: <https://developer.apple.com/tutorials/develop-in-swift/welcome-to-app-design>,
<https://developer.apple.com/tutorials/develop-in-swift/explore-the-app-design-cycle>,
and the articles linked in each section.

---

## 1. Define (Discovery)

### 1.1 The problem

Catholics who want to live their faith day to day often keep it in pieces: one app
for prayers, a paper bulletin for the parish, a website for Mass times, a calendar
that doesn't know it's Lent, and nothing that connects them to what the parish
actually needs. Most "faith" apps also turn practice into a game, with streaks,
points, and leaderboards that sit uneasily with the idea that grace is not earned.

### 1.2 Who it is for

| Person | Need | What would get in the way |
| --- | --- | --- |
| A parishioner building a daily rule of life | A few chosen practices, kept without guilt; prayer and study in one place | Gamification, nagging, streak anxiety |
| A Catholic who travels | Mass and Confession times for a parish they are visiting, without changing their home parish | Having to "join" a parish to see it |
| Someone who wants to give or serve | Trustworthy, verified parish needs and volunteer roles | Unverified appeals; public donor rankings |
| Someone learning the faith | Reviewed teaching on virtues, sacraments, Scripture, saints, prayer | Unsourced or generated content passed off as teaching |
| Anyone at Mass or at prayer | An app that gets out of the way | Notifications, promotions, points |

### 1.3 Goal and focus

> **Via is a quiet doorway into Catholic life: today's place in the liturgical
> year, a personal rule of life, your parish, and its real needs — without turning
> faith into a score.**

Apple's advice that "a great design focuses on solving one problem" shaped the
scope: Via helps a person **live today well as a Catholic in a parish**. Everything
that doesn't serve today was set aside or moved behind Learn and Settings.

### 1.4 Principles that constrain every design decision

Defined in `CatholicProductCharter.md`, each with an enforcement point in code and a
test that fails if the enforcement is removed:

1. **Grace is not a score.** `VirtuePointPolicy` is the only path to points;
   sacraments, Mass, and donations are rejected. Tested by `Virtue point policy`.
2. **Sacraments are protected experiences.** No sacrament is a habit or achievement.
3. **Charity is not a competition.** `FundingRequest` cannot express a donor list or
   ranking. Tested by `Funding request rules` and `Donation quotes`.
4. **Catholic teaching is reviewed.** Only `.published` items with a reviewer, date,
   and sources are shown as teaching. Tested by `Content review pipeline`.
5. **Personal spiritual information is sensitive.** Reflections, intentions, and
   giving stay on the device and are never sent to a parish, analytics, or AI.

### 1.5 Essential features, organized

Following *Organize your features*, every candidate feature was listed, the
essential ones kept, and related ones grouped into five spaces. These became the
five tabs; everything configurable sits behind a gear on every tab.

| Tab | Essential features | Key screens (`Via/Features/…`) |
| --- | --- | --- |
| **Home** | Today in the Church, the daily invitation, a witness for today, quick prayer, today's practices | `Home/HomeView.swift`, `Calendar/LiturgicalCalendarView.swift`, `Saints/SaintViews.swift` |
| **Practice** | Rule of life, recording and undoing a practice, journal, intentions, Impact | `Practice/PracticeView.swift`, `Practice/JournalViews.swift`, `Impact/ImpactView.swift` |
| **Parish** | Home parish and temporary visits, Mass/Confession/Adoration times, events, volunteering, ministries, parish requests, find a parish anywhere | `Parish/ParishView.swift`, `Parish/ParishLifeViews.swift`, `Parish/ParishContextSheet.swift` |
| **Give** | Verified funding requests, honest fee breakdowns, filters by scope and deadline | `Giving/GivingView.swift` |
| **Learn** | Prayer, Scripture, virtues, sacraments, charity, mission, Catholic organizations | `Formation/*.swift` |
| *Settings* | Account, practice and reflection, Mass Mode and Quiet Mode, calendar, parish, privacy, about, **prototype testing** | `Settings/*.swift` |

### 1.6 The liturgical year as a design requirement

Via's appearance follows the Church's year, so its color must match **today's date**:

* **Seasons set the theme.** Advent and Lent are violet; **Christmas Time and Easter
  Time are seasons, not single holidays**, and are white for their whole length
  (the Nativity to the Baptism of the Lord; the fifty days from Easter Sunday to
  Pentecost); Ordinary Time is green.
* **Principal days take their own color**, over the whole app: the Sacred Paschal
  Triduum (Holy Thursday white, Good Friday red, Holy Saturday violet), Palm Sunday
  and Pentecost (red), Gaudete and Laetare Sundays (rose), All Souls (violet), the
  Nativity and Easter Sunday (white), and every other solemnity or Feast of the
  Lord in its own color (e.g. red for Saints Peter and Paul).
* **Memorials and feasts inside a season keep the season's theme**, but the
  components about the day — the Today card, a feast marker on Home, the Settings
  status card — wear the day's own color (e.g. white for St. Teresa of Jesus in
  green Ordinary Time).
* **The background tints, it does not repaint.** Body text stays on limestone so
  every season is equally legible.

This is defined in code by `Via/Domain/LiturgicalOccasion.swift` (which occasion a
day is, and which color themes the app) on top of the calendar in
`Via/Domain/LiturgicalCalendar.swift` and `Via/Domain/SanctoralCalendar.swift`.

---

## 2. Prototype

### 2.1 What the prototype is

Apple's *Build an interactive prototype* describes a prototype that "looks and feels
like a fully developed iOS app" so that testing reflects real behavior. Via's
prototype goes one step further: it is a **working SwiftUI app** built with system
components (tab bar, navigation stacks, sheets, lists, Liquid Glass bars), SF
symbols, Dynamic Type text styles, and colors that adapt to light and dark mode. It
runs in the iOS Simulator and on device.

What is real and what is illustrative:

| Real (works end to end, stored on device) | Illustrative (sample data, clearly labelled in the app) |
| --- | --- |
| Rule of life, recording and undoing practices, journal, intentions | Parish events, volunteer roles, ministries |
| Parish context: home parish, timed visits that expire on their own | Funding requests and their balances |
| The full liturgical calendar, seasons, principal days, saints | Account plans and memberships |
| Quiet Mode, Mass Mode, privacy export and delete | Payments — no real money moves |
| Seasonal theme and Home Screen icon | |
| Prototype testing tools and feedback export | |

Data stays on the device: SwiftData for the reader's own records
(`Via/Data/ViaModels.swift`), `UserDefaults` for small preferences and prototype
feedback. Nothing is uploaded.

### 2.2 Navigation flow

```
Launch ─► Home ─┬─► Today card ─► Liturgical calendar ─► Day detail
                ├─► Daily invitation ─► Guided prayer (Lectio Divina)
                ├─► Witness for today ─► Saint ─► Add a practice
                └─► Quick tiles: Rosary · Examen · Prayers · Intentions · Journal · Mass Mode
Practice ─► Rule of life ─► Record / undo · New practice · Journal · Impact
Parish ──► Context (home / visiting) ─► Change context sheet
          ├─► Find a parish anywhere ─► Listing ─► Map, contact, directions
          └─► Events · Volunteer · Ministries · Requests ─► Funding details
Give ────► Filter by scope / category ─► Request ─► Funding breakdown
Learn ───► Prayer · Scripture · Virtues · Sacraments · Charity · Mission · Organizations
⚙︎ (every tab) ─► Settings ─► … ─► Prototype testing
```

### 2.3 Visual design: the seasonal system

| Element | Follows | Code |
| --- | --- | --- |
| Tab bar tint, buttons, toggles, progress, links | Today's theme color | `ViaColors.accent` → `SeasonalColor` (`DesignSystem/LiturgicalTheme.swift`) |
| Daily invitation and other emphasis blocks | Today's theme color | `ViaColors.emphasisSurface` |
| Page background | A soft wash of the theme color fading into limestone, running under the navigation bar | `ViaScreenBackground` (`DesignSystem/ViaComponents.swift`) |
| In-app Via mark | Today's theme color | `ViaIcon(variant: .seasonal)` (`DesignSystem/ViaIcon.swift`) |
| **Home Screen icon** | Today's theme color (primary green in Ordinary Time; violet, white, red, rose alternates) | `Data/SeasonalAppIcon.swift`, `Assets.xcassets/AppIcon-*.appiconset` |
| Today card, feast marker, Settings status dot and cross | **The day's own color** | `LiturgicalDayHero`, `FeastMarker`, `ViaColors.feastAccent` |
| Calendar cells, Mass Mode | The day's own color | `LiturgicalCalendarView.swift`, `MassModeView.swift` |
| Body text, cards, hairlines | Fixed, for legibility | `ViaColors.background`, `.surface`, `.hairline` |

The root view computes today's liturgical day, refreshes it when the app returns to
the foreground and at midnight (`UIApplication.significantTimeChangeNotification`),
and publishes it to the whole view tree (`App/ViaRootView.swift`).

#### Seasonal Home Screen icon — one setup step in Xcode

The alternate icons are in the asset catalog, but iOS only offers icons that the
build registers. In Xcode: select the **Via** target › **General** › **App Icons
and Launch Screen**, and turn on **Include all app icon assets** (or, in Build
Settings, set **Alternate App Icon Sets** to
`AppIcon-Violet AppIcon-White AppIcon-Red AppIcon-Rose`). Until then the app keeps
the green icon and does nothing else — `SeasonalAppIconUpdater` checks the built
app's `CFBundleAlternateIcons` before changing anything. iOS shows a short notice
each time an app changes its icon; readers can turn matching off in Settings ›
Liturgical calendar › Appearance.

### 2.4 Previewing the prototype

* **Xcode canvas:** `App/ViaRootView.swift` has previews for *today*, *Lent*, and
  *Pentecost*; `DesignSystem/ViaIcon.swift` shows the mark in every liturgical
  color; `Features/Settings/PrototypeTestingView.swift` previews the testing pane.
* **In the app:** Settings › Prototype testing › **Preview** shows the app as on any
  season, Triduum day, or principal day. It is never saved — relaunching always
  returns to today — and it never changes the Home Screen icon, which always matches
  the real date.

---

## 3. Test

Following *Test your app*: test one essential task at a time, plan short sessions,
use a script, observe without helping, and pay attention to hesitation.

### 3.1 What is tested — one task per area

Each task is built into the app (`PrototypeArea.testTask` in
`Via/Domain/PrototypeFeedback.swift`) and shown in Settings › Prototype testing.

| Area | Task | Steps that should happen |
| --- | --- | --- |
| Home | Find today's liturgical day and open the daily invitation | Home → read Today card → swipe → tap invitation → guided prayer opens |
| Practice | Record one practice for today, then undo it | Practice → tap a practice (shows *Recorded*) → tap again (record removed) |
| Parish | Start a three-day visit to another parish, then return home | Parish → Change → choose parish → 3 days → banner shows visit → Return home |
| Give | Find how much of a gift reaches the parish | Give → open a request → *View funding breakdown* → read fee and net amount |
| Learn | Open a saint or virtue and add a suggested practice | Learn → a virtue or saint → *Add to my rule* → it appears in Practice |
| Settings | Turn Quiet Mode on, confirm Home has no appeals, turn it off | ⚙︎ → Mass Mode and Quiet Mode → toggle → Home → ⚙︎ → toggle off |
| Seasonal color | Preview Lent, Good Friday, Easter Time, and Pentecost; is each clear and still readable? | ⚙︎ → Prototype testing → Preview → each occasion → browse two tabs |

### 3.2 Session plan

| Question | Plan |
| --- | --- |
| Who | 5 or more testers per area (the validation bar, §4.4): parishioners, a traveller, a catechist, and at least one person who uses VoiceOver or large text |
| Where | In person on an iPhone, or virtually with a screen share of the Simulator |
| How long | 10 minutes or less per session, one or two tasks |
| Capture | Screen recording with the tester's permission; a second person takes notes |
| Device state | Fresh install or Settings › Privacy › *Delete all my data*; Season preview set to *Today* unless testing the seasonal task |

### 3.3 Script

**Before.** "Thank you for helping. There are no wrong answers — we are testing the
app, not you. Please think out loud. I won't be able to help during the task."
Show Home. Ask: *"Looking at this screen, what do you think this app is for?"*

**During.** Read the task from the app exactly as written. Ask open questions only:
*"What do you think this will do?"*, *"How would you do that?"* Do not point or
explain. Note every pause, wrong tap, or backtrack.

**After.** *"How did you feel about that?"*, *"Was anything confusing?"*, *"Was
anything surprising?"* For the seasonal task: *"Which season did the app look like
it was in? Was any text hard to read?"*

**Record it** in Settings › Prototype testing › the task: *Finished without help*,
*Hesitated or tapped the wrong thing*, *Ease* (1–5), the *Main problem* theme (§4.3),
and a note of what happened and what they said.

### 3.4 Accessibility passes

Run each task again with: **Dark Mode**; **Dynamic Type** at AX3; **VoiceOver**;
**Increase Contrast**; **Reduce Motion**. Xcode previews expose each of these as
variants. The seasonal theme is designed so that only accents change, while body
text stays on limestone or ink.

### 3.5 Automated tests

Automated tests check that the *rules* hold, while people test whether the design
*works*. Both live in the project:

| Suite (Swift Testing) | What it guarantees |
| --- | --- |
| `Virtue point policy` | Sacraments, Mass, and donations never earn points (Charter 1–3) |
| `Donation quotes`, `Funding request rules`, `Give filters` | Integer money, honest fees, verification levels, no hidden requests |
| `Content review pipeline` | Only reviewed, sourced teaching is shown (Charter 4) |
| `Parish visits`, `Parish context resolution`, `ParishContextStoreTests` | Visits expire exactly when they should and never change the home parish |
| `PracticeEngineTests`, `Practice day keys` | One record per practice per day, undo, persistence across relaunch |
| `ImpactTests`, `Saint library`, `Settings` | Impact never scores gifts or service; every saint and link resolves |
| **`Liturgical occasions`** | Today's theme color for every season and principal day; Christmas and Easter Time are white throughout; memorials keep the season; the Home Screen icon has a set for every color |
| **`Prototype feedback`** | Feedback validation, the validation bar, issue ranking, CSV export, persistence and deletion |

The UI test (`…UITests`) launches the app once, opens all five tabs, and confirms
testers can reach Settings › Prototype testing.

**To run them quickly,** in Xcode's Test navigator run **ViaTests** (unit tests only;
seconds). The UI test launches the Simulator and takes longer.

---

## 4. Validate

Following *Validate your app*: turn raw feedback into insights, find root causes,
organize them by theme, then decide which phase to revisit.

### 4.1 Break feedback into simple notes

Export responses from Settings › Prototype testing › *Export feedback as CSV*
(`recorded_at, area, completed_task, hesitated, ease, issue, color_shown, note`).
Turn every problem into one note, one idea per note, describing **what happened and
what was said** — not the fix.

### 4.2 Form key insights

Group similar notes. Ask **"Why?"** of each pattern until you reach a root cause. For
example: *Testers weren't sure their practice was saved → Why? → The row changed
only subtly → Why? → The "Recorded" label is small and only the symbol changes.*

### 4.3 Organize conclusions by theme

Each response can carry one of Apple's four themes (`PrototypeIssueCategory`):

| Theme | Means | Return to |
| --- | --- | --- |
| **Interface** | A control or symbol meant something else to the tester | Prototyping, then testing |
| **Flow** | Too many steps, or steps in an unexpected order | Discovery, then testing |
| **Navigation** | They ended up somewhere they didn't expect | Prototyping, then testing |
| **Usability** | Hard to read, hard to reach, or covered up | Prototyping, then testing |

The testing pane's **Insights by theme** section ranks the themes by frequency and
shows the phase to revisit for each.

### 4.4 The validation bar

An area is **validated** when it has **at least 5 responses**, **at least 80% finished
without help**, and an **average ease of 4 out of 5 or better**
(`PrototypeAreaSummary.meetsValidationBar`, covered by the `Prototype feedback`
tests). The testing pane shows *Validated* or *Not yet* for every area, including
areas with no responses, so gaps in coverage are visible.

Beyond usability, three kinds of validation must also pass before anything ships:

1. **Liturgical correctness.** The calendar's output for the principal days of the
   year is checked by the `Liturgical occasions` tests against known dates:

   | Date | Occasion | App theme |
   | --- | --- | --- |
   | 2026-10-15 | St. Teresa of Jesus (memorial, white) in Ordinary Time | Green, with a white feast marker |
   | 2026-11-02 | All Souls | Violet |
   | 2026-12-13 | Gaudete Sunday | Rose |
   | 2026-12-25 → 2027-01-10 | The Nativity of the Lord → Christmas Time → the Baptism of the Lord | White throughout |
   | 2026-12-28 | Holy Innocents (red feast) in Christmas Time | White, with a red feast marker |
   | 2027-02-10 | Ash Wednesday | Violet |
   | 2027-03-07 | Laetare Sunday | Rose |
   | 2027-03-21 | Palm Sunday | Red |
   | 2027-03-25 / 26 / 27 | Holy Thursday / Good Friday / Holy Saturday | White / Red / Violet |
   | 2027-03-28 → 2027-05-16 | Easter Sunday → Easter Time | White throughout |
   | 2027-05-16 | Pentecost | Red |
   | 2027-06-29 | Saints Peter and Paul | Red |

2. **Doctrinal review.** Every formation item's `ReviewState` must be `.published` by
   a qualified reviewer (Charter 4). Prototype content is marked as not yet reviewed.
3. **Charter compliance.** The automated suites in §3.5 must all pass.

### 4.5 Decide what to revisit

Each conclusion becomes an action linked to a phase, then a re-test of the **same
task**. For example: *"Recorded" is hard to notice (Interface) → make the completed
state more prominent (Prototype) → re-test the Practice task (Test).*

---

## 5. Iterate

Following *Iterate on your design*: repeat the cycle as often as needed, anchor each
change to a design principle or a finding, use system fonts, symbols, and adaptive
colors, and add custom elements with care.

### 5.1 How iterations are recorded

Each iteration gets an entry below: the finding, its theme, the phase revisited, the
change, and the re-test result. Commit messages reference the iteration number.

### 5.2 Iteration log

**Iteration 1 — design review of the seasonal theme (2026-10-15)**

| Finding | Theme | Phase revisited | Change |
| --- | --- | --- | --- |
| A seasonal palette existed but was never applied; the app was green all year | Interface | Prototype | Applied the theme app-wide through `SeasonalColor`, at the root |
| A single memorial would repaint the whole app for a day | Flow | Discovery | Defined the theme by **season**, with the day's color on day-specific components (`FeastMarker`, `feastAccent`) |
| Christmas, Easter, Pentecost, Palm Sunday, the Triduum, All Souls were not represented | Flow | Discovery | Added `LiturgicalOccasion`: principal days take their own color |
| Christmas and Easter were treated as holidays rather than seasons | Flow | Discovery | Grouped occasions into Seasons / Triduum / Principal days; Christmas Time and Easter Time are white throughout |
| The Home Screen icon didn't match the date | Interface | Prototype | Seasonal alternate icons that always follow today, never the preview |
| A visible seam where the page wash met the navigation bar | Usability | Prototype | Moved the wash behind the scroll view (`viaScreenBackground()`) |
| "VIA" wordmark nearly invisible in Dark Mode on About | Usability | Prototype | Wordmark uses `.primary` instead of fixed ink |
| Tests seemed to hang | Usability (process) | Test | Replaced the template launch-performance test with a single-launch smoke test |

**Iteration 2 — first usability round:** *to be completed after testing (§3), using
the insights in §4.*

### 5.3 Candidates for the next iteration

* Show which season is being *previewed* with a persistent banner, so testers never
  mistake the preview for today.
* Onboarding that asks for the home parish and bishops' conference instead of
  assuming an illustrative parish.
* A recovery path if the local store cannot open (currently a crash; see
  `Lain_Via_Catholic_App_Design_2026App.swift`).
* Real parish data through an authenticated parish API, and reviewed formation
  content, both subject to the Charter.

### 5.4 Principles every iteration keeps

* System font (SF Pro, plus serif text styles for the editorial voice), SF Symbols,
  and system components, so the app feels familiar.
* Dynamic Type everywhere; meaning never carried by color alone (every color
  carries a label: *Recorded*, *Validated*, "Memorial · White").
* Adaptive colors for light and dark; the season tints accents only.
* The Charter. No iteration may trade a principle for an engagement metric.

---

## Appendix — Traceability

| Requirement | Defined in | Built in | Verified by |
| --- | --- | --- | --- |
| Theme matches today's season or principal day | §1.6 | `Domain/LiturgicalOccasion.swift`, `App/ViaRootView.swift` | `Liturgical occasions` tests; previews |
| Day-specific components keep the feast color | §1.6 | `FeastMarker`, `ViaColors.feastAccent`, `LiturgicalDayHero` | Visual review; seasonal task |
| Home Screen icon matches today | §2.3 | `Data/SeasonalAppIcon.swift`, `AppIcon-*` sets | `homeScreenIconCoversEveryColor` test; device check |
| Testers can preview any season without affecting today | §2.4 | `AppEnvironment.seasonPreview` (not persisted) | Seasonal task; UI test reaches the pane |
| Feedback captured, summarized, exported | §3–4 | `Domain/PrototypeFeedback.swift`, `Data/PrototypeFeedbackStore.swift`, `Settings/PrototypeTestingView.swift` | `Prototype feedback` tests |
| Grace is not a score | Charter 1 | `Domain/VirtuePointPolicy.swift` | `Virtue point policy` tests |
| Charity is not a competition | Charter 3 | `Domain/Funding.swift`, `Domain/DonationRules.swift` | `Funding request rules`, `Donation quotes` |
| Teaching is reviewed | Charter 4 | `Domain/FormationContent.swift` | `Content review pipeline` |
| Spiritual data stays private | Charter 5 | `Data/AccountStore.swift`, Privacy settings | `PracticeEngineTests.reflectionIsStoredPrivately` |

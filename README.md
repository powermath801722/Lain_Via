# Via

Via is a quiet doorway into everyday Catholic life. It shows where you are in the
Church's year, helps you keep a small rule of life you choose for yourself, connects
you with your parish and its real needs, and gives you a place to keep learning the
faith. It is for parishioners building a daily habit of prayer, Catholics who travel
and need Mass or Confession times somewhere new, people who want to give or serve,
and anyone learning the faith. Via does not turn faith into a score: there are no
leaderboards, no streak penalties, and nothing you do in the app is treated as a
measure of holiness. Prayer is always free, and your reflections, intentions, and
giving stay on your device.

Via is a student project by Jacob Lain for COP 2664 (App Design) at Miami Dade
College. It is a working SwiftUI prototype; parish, event, and funding data are
illustrative, and no real money moves.

## Features

**Home**
- Today in the Church: the liturgical day, season, week, and the color the priest wears
- Today's invitation: a short Scripture-based prompt that opens a guided prayer
- A witness for today: the saint of the day, with a one-minute story, a practice, and a prayer
- Pray today: Lectio Divina and a link to today's Mass readings (USCCB)

**Practice**
- A personal rule of life: record or undo a practice for today; a missed day costs nothing
- This week and Impact: what you chose to do, never a score of holiness
- Prayers: the Rosary (with today's mysteries), the Daily Examen, Lectio Divina, the Sacred Heart novena, and a prayer library
- Journal and prayer intentions, kept on the device
- Optional Virtue Points that can be turned off, and that never count sacraments, Mass, or donations

**Parish**
- A home parish plus timed visits to another parish that expire on their own
- Find a parish on a map or by area
- Mass and Confession times, events, volunteer roles, and ministries (sample data)

**Give**
- Parish and mission funding requests with filters, deadlines, and an honest fee breakdown
- Giving stays private: no donor lists, rankings, or rewards (prototype only; no payments)

**Learn**
- Prayer, Scripture, Virtue, Sacramental life, Charity, and Mission
- The Cloud of Witnesses: saint pages and an A to Z index of saints
- Liturgical colors, the Doctors of the Church, councils and other primary sources
- Courses, retreats, and reading plans

**More**
- Liturgical calendar: every day of the year in its color, with the celebration and its saint
- National calendars for many bishops' conferences, and "remember someone's feast day"
- Quiet Mode (hides appeals and offers) and Mass Mode (keeps the screen still during Mass)
- Settings: language; display, text, and haptics (light/dark, text size, bold text, ink); practice reminders; calendar options; privacy export and delete; prototype testing tools; theological review tools

**Beyond the app**
- Widgets (Today, Practices), a Rosary Live Activity, an Apple Watch Rosary companion, and App Shortcuts (for example, Today in the Church and Confession times)
- A seasonal Home Screen icon that follows the liturgical color

## Screenshots

| Home | Practice: the Rosary | Liturgical calendar |
| --- | --- | --- |
| <img src="docs/screenshots/01-home.png" width="240" alt="Home tab"> | <img src="docs/screenshots/02-practice-rosary.png" width="240" alt="The Rosary"> | <img src="docs/screenshots/03-calendar.png" width="240" alt="Liturgical calendar"> |
| Today's liturgical day, the daily invitation, and the saint of the day. | The Rosary, opened from Practice, with today's mysteries. | December in Advent violet, with today's saint below. |

| Saint page | Learn | Parish |
| --- | --- | --- |
| <img src="docs/screenshots/04-saint.png" width="240" alt="Saint Francis Xavier"> | <img src="docs/screenshots/05-learn.png" width="240" alt="Learn tab"> | <img src="docs/screenshots/06-parish.png" width="240" alt="Parish tab"> |
| Saint Francis Xavier in the Cloud of Witnesses: witness, virtue, practice, reflect. | Explore prayer, Scripture, virtue, the sacraments, charity, and mission. | Your parish, with a home parish and optional visits. |

| Display, text, and haptics | Onboarding | Give |
| --- | --- | --- |
| <img src="docs/screenshots/07-display-settings.png" width="240" alt="Display settings"> | <img src="docs/screenshots/08-onboarding.png" width="240" alt="Onboarding welcome"> | <img src="docs/screenshots/09-give.png" width="240" alt="Give tab"> |
| Appearance (automatic, light, dark), text size, and bold text. | The welcome screen on first launch. | Funding requests with filters; gifts stay private. |

## Demo

A 76-second walkthrough: onboarding, Home, Practice and the Rosary, Parish, Give,
Learn, the liturgical calendar and a saint page, and the Display settings switched
to Dark and back.

- [Watch the demo (docs/demo/Via-demo.mp4)](docs/demo/Via-demo.mp4)
- On GitHub: <https://github.com/powermath801722/Lain_Via/blob/main/docs/demo/Via-demo.mp4>

## Setup

### Requirements

- macOS with **Xcode 27** or later (the project was created with Xcode 27)
- iOS deployment target **iOS 27.0** (watchOS 27.0 for the Watch app)
- An iPhone simulator, or an iPhone running iOS 27 or later

### Build and run

1. Clone the repository:
   ```sh
   git clone https://github.com/powermath801722/Lain_Via.git
   cd Lain_Via
   ```
2. Open `Via.xcodeproj` in Xcode.
3. Choose the **Via** scheme and an iPhone simulator.
4. Press **Run** (Cmd-R).

To run on a physical device, select your own team under Signing & Capabilities.
StoreKit plans are tested locally with `Via.storekit`.

### Running tests

- In Xcode, press **Cmd-U** to run all tests, or run a single target from the Test navigator.
- **ViaTests** — unit tests (Swift Testing) for the Charter's rules, the liturgical calendar (checked day by day against the USCCB calendar), parish visits, giving, practices, national calendars, saints, and more.
- **ViaUITests** — UI tests that open every tab, walk through onboarding, and create an account.

### Launch arguments

Set these in the scheme (Run › Arguments) if needed:

| Argument | Effect |
| --- | --- |
| `-ViaUITesting` | Skips onboarding and turns off animations (used by the UI tests). |
| `-ViaUITestingOnboarding` | Always starts at the welcome screen. |
| `-ViaUITestingFreshStore` | Uses an empty in-memory store for that launch. |
| `-ViaPreviewOccasion <occasion>` | Debug builds only: themes the app as on another occasion, e.g. `-ViaPreviewOccasion goodFriday`. Never saved. |

## Project structure

| Folder | Contents |
| --- | --- |
| `Via/` | The iOS app |
| `Via/App/` | App entry, root view, environment, tab bar |
| `Via/Data/` | SwiftData models and stores: practices, parish context, accounts, membership, reminders, widgets publishing |
| `Via/DesignSystem/` | Colors, typography, liturgical theme, seasonal artwork, shared components |
| `Via/Domain/` | Rules and content: liturgical and national calendars, saints, Virtue Point policy, giving rules, formation content |
| `Via/Features/` | Screens, one folder per area: Home, Practice, Parish, Giving, Formation (Learn), Calendar, Saints, More, Settings, Onboarding, Account, Impact, QuietMode |
| `Via/Intents/` | App Intents and App Shortcuts |
| `Shared/` | Code shared by the app, widgets, and Watch app |
| `ViaWidgets/` | Widgets and the Rosary Live Activity |
| `ViaWatch Watch App/` | Apple Watch companion |
| `Lain_Via_Catholic_App_Design_2026Tests/` | Unit tests (ViaTests target) |
| `Lain_Via_Catholic_App_Design_2026UITests/` | UI tests (ViaUITests target) |
| `Tools/` | Python and Swift scripts that generate or check data |
| `docs/` | Screenshots and the demo video |

## Sources and data honesty

- **Liturgical calendar.** Via computes every day from Easter and the Church's norms rather than storing a table. The United States calendar is checked day by day in the unit tests against the USCCB's published calendars for 2026 to 2028 (`Tools/usccb`).
- **National calendars.** Calendars for other bishops' conferences are generated from GCatholic.org by `Tools/gcatholic`. Only the United States calendar is checked against an official publication; `Tools/gcatholic/REPORT.md` lists what the generator left out.
- **Saints index.** The A to Z saints list is built by `Tools/saints` from Wikipedia's list of Catholic saints, cross-checked against vatican.va, the Catholic Encyclopedia, and other sources; saints without a reputable source are left out (`Tools/saints/REPORT.md`).
- **Catholic Online cross-check.** `Tools/catholiconline` compares feast days with Catholic Online; disagreements are listed for a person to check, not linked (`Tools/catholiconline/REPORT.md`).
- **Review status.** Content is awaiting review by a priest or qualified theologian. Nothing in the app substitutes for that review, or for legal, payment, privacy, and fundraising review. Parish, event, and funding data are sample data.

## Design process

- [DesignProcess.md](DesignProcess.md) — how Via was designed with Apple's app design cycle (Define, Prototype, Test, Validate, Iterate), with the test plan and iteration log.
- [CatholicProductCharter.md](CatholicProductCharter.md) — the product rules (grace is not a score; sacraments are protected; charity is not a competition; teaching is reviewed; personal spiritual information is sensitive), each enforced in code and tested.

## Credits

Designed and built by **Jacob Lain** for COP 2664, Miami Dade College.
Calendar and saint data come from the sources listed above.

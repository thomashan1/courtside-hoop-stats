# App Store Listing — Courtside Hoop Stats

Copy-paste-ready metadata for App Store Connect. Everything here reflects the
app **as it actually ships today** (iPhone and iPad, tap-to-score, no foul tracking,
no undo button). Edit tone to taste before submitting.

> **Live on the App Store:**
> <https://apps.apple.com/us/app/courtside-hoop-stats/id6791865094>
>
> Only **promotional text** can be edited without a review. App name, subtitle,
> **description, keywords, screenshots**, "What's New", and the support/privacy
> URLs all require a **new version with a build attached** — so bundle metadata
> changes with the next upload rather than treating them as a separate errand.

---

## 1. Names & identity

| Field | Value |
|---|---|
| **App Name** (30 char max) | `Courtside Hoop Stats` (20) |
| **Subtitle** (30 char max) | `Fast courtside stat tracking` (28) |
| **Bundle ID** | `com.thomashan.CourtsideHoopStats` |
| **SKU** (your internal ref) | `courtside-hoop-stats-01` |
| **Primary category** | Sports |
| **Secondary category** | (optional — leave blank, or *Utilities*) |
| **Version** | `MARKETING_VERSION` in `project.pbxproj` (Apple closes a version's train once approved, so each release needs a *new* version, not just a build) |
| **Build** | `CURRENT_PROJECT_VERSION` — bump each upload |
| **Age rating** | **4+** (see §7) |
| **Price** | Free |
| **Availability** | All countries, or just your region |

Device support: **iPhone and iPad** (`TARGETED_DEVICE_FAMILY = "1,2"`, #232) →
the listing needs a **13" iPad screenshot set** as well (`docs/img/ipad/`).

---

## 2. Promotional text (170 char max — editable anytime, no review)

**Left empty, deliberately.** It renders *above* the description on the product
page, in the same block and the same type, so it reads as the app's opening
line — and a feature list in that slot buried the actual opening ("The fast and
easy way to keep your team's basketball stats"). Thomas removed it 2026-09-18
after seeing it live.

An earlier rule here was to keep the three most recent features in this field,
rotating them each release. That's retired with the field.

**What this costs:** the **iCloud backup** and the **full play-by-play in the
box score PDF** are now named nowhere in the listing — the description (§4)
covers scoring, the story, sharing and privacy, and nothing else does. If
either should be visible to a reader before install, it belongs in the
description at the next version, not here.

If it's ever re-enabled, one short line, and never a list: whatever is newest,
in the app's own voice.

## 3. Keywords (100 char max, comma-separated, NO spaces)

```
basketball,stats,scorekeeper,box score,youth,coach,team,scoring,tracker,hoops,tally,sideline
```

(96 chars. Don't repeat the app name or category — Apple already indexes those.)

---

## 4. Description

**Paste-ready — one line per paragraph, no hard wraps.** App Store Connect
preserves newlines literally, so a paragraph wrapped at 76 characters arrives
on the product page broken mid-sentence.

> The fast and easy way to keep your team’s basketball stats — right from the sideline. Tap a player, tap what they did. The team score adds itself. Built for the one parent or coach tracking a youth game alone, with buttons big enough to hit without looking away from the court.
>
> I built this for my wife — an upgrade on her previous text-to-herself-during-the-game scoring “system”.
>
> Share a team and family can follow along from their own iPhone, view-only. No sign-up, no ads, no tracking: your games stay on your device and in your own iCloud.

_(546 characters, against a 4000 limit. Curly quotes and apostrophes on
purpose — they sit beside em dashes, where straight ones read as a different
font.)_

**Short on purpose.** The description is **not indexed for App Store search** —
only the app name, subtitle and keywords (§1, §3) are — so a feature list buys
no discoverability, and the screenshots carry what the app does. The earlier
version was a five-section bullet list covering scoring, assists, rebounds,
game management, the PDF, sharing and the iCloud backup; it read like a spec
sheet and went stale every release, which is a cost with no matching benefit.

The third paragraph earns its place by covering the two things a reader can't
get anywhere else on the page: that **family can follow along** (otherwise only
screenshot 4 says so) and the **privacy stance** before they install. Adding a
fourth would be the spec sheet coming back.

Two things are deliberately *not* in the description: the **iCloud backup** and
the **box score PDF**. Promotional text (§2) carries one of them, and carries
more weight now that it's the only other prose on the page — it can be swapped
any time without a review, including while a version is in review.

## 5. What's New

Write what the user *sees* — "player totals when someone is benched" says
nothing to them. **NEW** first, then **FIXES**, a couple of numbered lines each.
Nobody reads a twenty-line changelog on a phone, so leave out anything they
wouldn't have noticed.

One block per submitted version, newest first, with the date it went to App
Store Connect — the *copy* for each release. The build number, approval date
and review turnaround live in [`RELEASE_HISTORY.md`](RELEASE_HISTORY.md);
keep dates consistent between the two.

Between them they're the only per-version record the project keeps: what
shipped when is the question App Review, a bug report, or a "when did this
change?" all start from, and it can't be recovered from the current state of
the code.

### v1.17 — submitted 2026-12-05, 7:46 PM (build 262)

> NEW
> - Live score on your Lock Screen and in the Dynamic Island while you keep score.
> - Tournament names stand out in your games list.
>
> FIXES
> - iPad: a roomier box score, with full player names.
> - iPad: Season Averages no longer leaves a game highlighted.

All ten iPhone and ten iPad screenshots and both banners re-uploaded by API.

### v1.14 — not yet submitted (draft)

**Paste-ready — one line per item, no hard wraps.**

> NEW
> - Made for iPad: games beside the list, box scores in two columns.
> - Guest players: a borrowed jersey only shows in games they played.
> - Welcome screen: keep score, or follow a team with invite help.
> - Export Everything: every team and game saved to a file you keep.
> - iCloud keeps deleted teams and games for 30 days, ready to restore.
> - Tournaments: games and season stats grouped by league, same team.
>
> FIXES
> - An invite link opened with the app closed now follows the team.
> - Followers now see each game's league and location.

First iPad release: upload the ten `docs/img/ipad/` screenshots to the 13"
iPad slot as well as the iPhone set.

### v1.13 — submitted 2026-10-13, 11:39 AM (build 219)

**Paste-ready — one line per item, no hard wraps.**

> NEW
> - Teams you manage now sync across your iPhone, iPad and Mac.
> - Recently Deleted: recover a deleted game for 30 days.
>
> FIXES
> - Deleted games now disappear for followers.
> - A new device can't overwrite your iCloud backup.

### v1.12 — submitted 2026-10-12 (resubmitted after withdrawing build 193)

Build 193 was pulled from the queue the same day so the season PDF wouldn't
ship with surnames. The resubmission carries everything through #228, and the
notes are written as one release: first names on the season PDF are just how
the new PDF works, not a fix. Season averages lead: it's the first thing in a
while that gives a reader a reason to open the app between games.

**Paste-ready — one line per item, no hard wraps.** App Store Connect's
*What's New* field preserves newlines literally, so a wrapped paragraph arrives
broken mid-sentence on the product page. Everything else in these docs wraps at
76 characters; these blocks deliberately don't.

> NEW
> 1. Season averages and team record (chart icon on the Roster). Followers see it too.
> 2. Share the season as a PDF.
> 3. Add overtime to a finished game.
> 4. The app reopens on the tab you last used.
>
> FIXES
> 1. Reordered plays stay where you put them.
> 2. Edits to finished games save properly.
> 3. Fix a quarter's opponent score later in the game.
> 4. Stats tables never cut off numbers.
> 5. The score log reads like the PDF, oldest play first.

### v1.11 — submitted 2026-09-27, approved 2026-10-05

No NEW section: nothing user-facing was added, and inventing a headline for a
fix release is how release notes stop being read. Item 2 is a regression that
shipped in v1.10 — it's the reason not to sit on this one.

**Paste-ready — one line per item, no hard wraps.** App Store Connect's
*What's New* field preserves newlines literally, so a wrapped paragraph arrives
broken mid-sentence on the product page. Everything else in these docs wraps at
76 characters; these blocks deliberately don't.

> FIXES
> 1. Finished a tied game and they played overtime anyway? Tap the "Tied" line at the end of the score log to play it out — it's no longer stuck as a final score.
> 2. A finished game no longer shows "OT" above the score when it never went to overtime.
> 3. If someone shares a team with you, a finished game now shows the day it was played.

### v1.10 — submitted 2026-09-20, build 167, approved 2026-09-21

Overtime leads because it's the only thing here a reader can act on: the app
could not follow a tied game past the buzzer, and now it can. The rest is
polish, and reads as polish rather than being inflated. The label
capitalisation pass isn't mentioned at all — nobody noticed it was
inconsistent, so saying it out loud only advertises that it was.

**Paste-ready — one line per item, no hard wraps.** App Store Connect's
*What's New* field preserves newlines literally, so a wrapped paragraph arrives
broken mid-sentence on the product page. Everything else in these docs wraps at
76 characters; these blocks deliberately don't.

> NEW
> 1. Tied at the buzzer? The app now offers overtime — tap Start Overtime when you enter the final score, or Finish to let the tie stand. OT gets its own line in the box score.
>
> FIXES
> 1. The Home Game switch now says which team is at home, so a mix-up can't put the team in the wrong jersey.
> 2. On a scheduled game, Delete no longer sits flush against Start Game, and asks before it deletes.

**All ten were uploaded with v1.11 (2026-09-27)**, clearing a backlog that had
ridden along unuploaded since v1.8. The listing's images now match the app.

**Screenshots: re-upload all ten, every submission.** Not the changed ones —
all of them. Working out which slots differ is guesswork against clock churn
(`cmp` is useless), it was got wrong twice in a row, and the cost of being
wrong is a listing that shows the wrong app. Ten uploads take about two
minutes. Thomas's call, 2026-09-22.

So the routine is: re-capture (`scripts/screenshots.sh "iPhone 14 Plus"`),
promote all ten per the mapping table in
[`SCREENSHOTS.md`](SCREENSHOTS.md), upload all ten.

### v1.9 — submitted 2026-09-18, build 155

A polish release with no headline feature, and the copy says so rather than
inflating one: the tab move leads because it's the only thing that changes
where a finger goes, and the rest is the app fitting more on screen. The
dropped gym name is called out on purpose — a removal a user notices reads as
a bug unless the notes own it.

**Paste-ready — one line per item, no hard wraps.** App Store Connect's
*What's New* field preserves newlines literally, so a wrapped paragraph arrives
broken mid-sentence on the product page. Everything else in these docs wraps at
76 characters; these blocks deliberately don't.

> NEW
> 1. Following is now the first tab, so the team you're watching is where your thumb lands.
>
> FIXES
> 1. Games, Roster and Following fit more on screen — tighter rows, and less empty space between sections.
> 2. Game rows no longer show a gym name cut off mid-word; the location is still there in full on the game itself and in the box score.
> 3. A short play-by-play is now centred on its page in the box score PDF, instead of sitting against the left edge.

### v1.8 — submitted 2026-09-17, build 147

The backup leads: it's the one thing a reader would act on, and it's the
answer to "what happens if I lose my phone" — a question the app previously
had no answer to. The PDF change is second because it's what gets sent round
after a game.

**Paste-ready — one line per item, no hard wraps.** App Store Connect's
*What's New* field preserves newlines literally, so a wrapped paragraph arrives
broken mid-sentence on the product page. Everything else in these docs wraps at
76 characters; these blocks deliberately don't.

> NEW
> 1. Your games and teams are now backed up automatically to your own iCloud, and you can restore them on a new phone. Settings shows when the last backup ran.
> 2. The box score PDF now includes the full play-by-play, with each quarter's score where it ends.
>
> FIXES
> 1. The Score Log shows the running score at the end of each quarter, not just the points scored in it.
> 2. Rebounds are hidden from the stats table for games where none were recorded, instead of a column of zeros.
> 3. Long notes are no longer cut off in the PDF.
> 4. A single damaged game can no longer stop your other games loading.

### v1.7 — submitted 2026-09-16, build 137, approved 2026-09-17

Rebounds lead: it's the one thing a reader can act on, and the request came
from the person who actually tracks the games. The Score Log changes are real
but small, so they ride as fixes rather than taking a numbered slot.

> NEW
> 1. Track rebounds — tap a player, then REB. One tap, no offensive/defensive
>    split to slow you down, and they show up in the box score and the PDF.
>
> FIXES
> 1. Threes now stand out in the Score Log, so you can tell a 2 from a 3 at a
>    glance mid-game.
> 2. The Score Log fits more of the game on screen.
> 3. Notes you write on a game are now shown to your followers, so everyone
>    sees the same picture.

### v1.6 — submitted 2026-09-13

Assists lead rather than sitting in the list: it's the release's headline, and
a numbered item beside "5-minute steps" undersold it. The lead says what a
reader wants to know — that skipping costs nothing, and where the assists turn
up.

> Assist tracking is here.
>
> Tap a teammate right after a made basket to credit the pass — or skip it if
> you didn't catch who assisted. The basket is already recorded either way, so
> it never slows you down. Assists appear in the score log, the player stats
> table, and the box score PDF.
>
> ALSO NEW
>
> • Tap Sync Now to push the latest games to your followers immediately,
>   instead of waiting for the app to sync on its own.
> • Players who didn't record a stat now fade back, so the scorers stand out.
>
> FIXES
> • The invite link screen now explains that a person has to be added before
>   the link will work for them.
> • Games you delete now sync to followers more reliably, even if you close the
>   app right after.
> • Game start times can be set in 5-minute steps, so a 2:45 tip-off works.
> • Followers can see which day an upcoming game is, not just the tip-off time.
> • Free throws now fit on screen for every roster — the percentage moved to
>   the box score PDF.

### v1.5 — submitted 2026-09-05

> NEW
> 1. Started a game by mistake? Move it back to Scheduled — as long as
>    nothing's been scored yet.
>
> FIXES
> 1. The scheduled game screen's title is now properly centered.
> 2. The Start Game button's icon is back, sitting next to a centered label.
> 3. The box score PDF's quarter-by-quarter table now lines up correctly
>    with the scores underneath it.

### v1.4 — submitted 2026-09-02

> NEW
> 1. See who shared a team with you — "Shared by Jean."
> 2. Follow more than one team and switch between them right from the
>    Following tab.
> 3. Unfollow a team you no longer want to follow.

### v1.3 — submitted 2026-09-02

> NEW
> 1. Following a team now looks simpler — just Following and Settings, no
>    unused Games/Roster tabs cluttering things up.
>
> FIXES
> 1. Tapping a shared team invite now shows it's working instead of looking
>    stuck, and takes you straight to the game.
> 2. Scoring a three no longer pauses for a celebration animation — faster,
>    uninterrupted scoring.

### v1.2 — submitted 2026-08-17, approved and released 2026-08-18

> NEW
> 1. Share a team so family can follow the live score and player stats from
>    their own iPhone — with optional alerts each quarter and at the final.
> 2. Choose your team's colour.
>
> FIXES
> 1. Stays readable and usable at the largest text sizes.
> 2. Buttons in Settings and on the scoring screen no longer miss taps.
> 3. Deleting a team now asks first.
>
> UPDATED PRIVACY
>
> 1. Nothing leaves your device unless you share a team. If you do, that team's
>    roster and games are copied to your own iCloud so the people you invite can
>    see them — and nowhere else.
> 2. Only people you invite by Apple Account can view it. There's no public
>    link, and they can't change anything.
> 3. Still no account, no ads, and no tracking. We receive no copy of your data.

The privacy block exists because earlier versions promised data *"never leaves
your device"*, and sharing makes that no longer true for a team you choose to
share. Saying so in the release notes is the honest version of a changed
promise, and it pre-empts the obvious review question on the submission that
adds iCloud and push entitlements.

Keep it while the sharing feature is still new to users; it can drop out of a
later release's notes once it isn't news.

### v1.1 — submitted 2026-08-04, approved 2026-08-17

> NEW
> 1. Share a one-page PDF box score after the game.
>
> FIXES
> 1. The "+" button on the Games tab no longer misses taps.
> 2. Player totals now match the final score when someone is benched.

---

## 6. App Privacy (the "nutrition label" questionnaire)

The app collects **nothing** and has no backend of ours, so answer the App Store
Connect privacy questions as:

- **Do you or your third-party partners collect data from this app?** → **No**

That yields a "**Data Not Collected**" label. No account, no analytics SDK, no
ads.

**Neither sharing nor iCloud backup changes that answer.** A shared team's
roster and games — and, since v1.8, every team and game as an automatic backup —
are written to **the user's own iCloud** (CloudKit private/shared database),
where the developer has no access and receives no copy. Apple's questionnaire
asks what *we* collect, and data that stays inside a user's own iCloud isn't
developer collection.

What it *does* change is the risk profile: **new iCloud and push entitlements
alongside an unchanged privacy answer draws more scrutiny than a routine
update**. Two things to have ready rather than improvise:

- `docs/PRIVACY_POLICY.md` is rewritten for sharing **and** for the automatic
  backup (v1.8): the pre-sharing text claimed data is *"stored only on your
  device"*, and the pre-backup text said nothing leaves the device *"unless you
  choose to share a team"* — backup made that false too, since it happens
  without the user starting it. Make sure the **hosted** copy at the listing's
  privacy URL is the current one.
- The review notes (§10) should say plainly that sharing is invite-only via
  CKShare, read-only for invitees, and that a shared roster can contain minors'
  first names and jersey numbers.

**Export compliance / encryption:** already declared in the target —
`ITSAppUsesNonExemptEncryption = NO`. App Store Connect will not ask again.

---

## 7. Age rating questionnaire → 4+

Answer **None / No** to every content question (no violence, no mature/suggestive
themes, no user-generated content, no web access, no gambling, no contests). Result: **4+**.

---

## 8. URLs

Both are **required by Apple** and already set in App Store Connect, where they
persist across releases — you don't re-enter them each submission.

| Field | What it is |
|---|---|
| **Privacy Policy URL** | The "Privacy Policy" link on the App Store page. Serves `docs/PRIVACY_POLICY.md`. |
| **Support URL** | The "App Support" link on the App Store page — the repo. |
| **Marketing URL** | Optional; unused. |

Only change them if the repo moves. They can't be edited without a new version.

## 9. Screenshots

**iPad: `docs/img/ipad/`, 13" (`2064 × 2752`)**, ten portrait shots in the
same order as the iPhone set, captured on the iPad Pro 13-inch (M5)
simulator. Upload them to the 13" iPad slot; App Store Connect scales them for
smaller iPads.

**iPhone:** this listing uses the **6.5" bucket: `1284 × 2778`** — that's
what App Store Connect asks for here, because the slot was created at the 1.0
submission. Capture on an iPhone 14 Plus-class simulator; see
[`SCREENSHOTS.md`](SCREENSHOTS.md) for the exact command (drive it by simulator
**ID**, the name alone can fail to resolve).

- **1284 × 2778 (6.5")** — what this listing takes.
- 1320 × 2868 (6.9") is what a *new* listing would want, but don't upload it into
  a 6.5" slot; it's rejected on dimensions.

The committed `docs/img/*.png` **are** this upload set, captured at the store
size and **numbered in display order** — see [`SCREENSHOTS.md`](SCREENSHOTS.md).
Don't regenerate a second, smaller README-only set; that drift is what caused an
upload to be rejected.

### Which ten, and in what order

App Store Connect takes **ten**, and `docs/img/` holds exactly ten, **numbered
in upload order**. Work down the directory listing and the sequence is right —
there's nothing to reorder by hand, which is the step that goes wrong.

The first three matter most: they're what shows in search results, before anyone
taps through to the listing.

| # | File | Why it's here |
|---|---|---|
| 1 | `01-welcome` | The app's two uses on one screen — keep score, or follow a team — with the icon people just tapped. |
| 2 | `02-game-live-scoring` | Scoring mid-game, bench strip open. The one screen the app exists for. |
| 3 | `03-game-score-pad` | Makes the two-tap promise concrete — tap a player, tap a number. |
| 4 | `04-game-assist` | The optional assist step, one tap after a make. Follows #3 because it's the same flow a beat later. |
| 5 | `05-following-game` | Family watching a live score from their own phone. |
| 6 | `06-game-summary` | The payoff: final score, linescore, per-player stats. |
| 7 | `07-game-summary-share-pdf` | The box score people actually send around. |
| 8 | `08-season` | Season averages and the team's record — the payoff of keeping every game, after the single-game payoff in #6–7. |
| 9 | `09-games` | Season shape: past, live and scheduled together. |
| 10 | `10-roster` | Answers "how much setup is this?" |

**Header and Search Results banners** (Product Page Information → Header and
Search Results): `docs/img/store-header-3840x1646.png` and
`docs/img/store-search-results-3840x2560.png`. Supported sizes are 3840 × 1646
or 5244 × 2950 for the header, and 5244 × 2950, 3840 × 2560 or 1920 × 1280 for
search results. They're built from the promoted screenshots by
`swift scripts/store-banners.swift` (run from the repo root), so re-run it
after re-promoting screenshots and upload both again.

**Keep text inside the safe area.** Each device crops these differently; only
a centred box is always shown — header x 1097–2743, y 493–1154; search results
x 836–3004, y 765–1795 (from Apple's templates). The v1.14 header had its
headline at the left edge and the iPhone product page cut it to "very basket".
Phones and court lines outside the box are decoration and may be cut.

Upload them by API onto the **draft** version (a live version is locked):
`swift scripts/asc.swift banner <localizationID> PRODUCT_PAGE_HEADER_ASSET
docs/img/store-header-3840x1646.png`, and the same with
`APP_STORE_SEARCH_RESULTS_ASSET` for the other.

**Cut in v1.14 to make room for the welcome screen:** `10-team-jerseys`. The
team's colour and home kit were the smallest idea of the ten; the welcome
screen says what the app is for, which the first slot is worth spending on.

**Cut in v1.12 to make room for the season screen:** `09-new-game`. A form
whose selling point — every field is optional — doesn't show in a picture;
every other slot shows the app doing something. The README keeps the sentence
about it.

**Cut in v1.6 to make room for the assist step:** `06-following`, the
follower's team *list*. Following was already carried by
`05-following-game` — the live score being watched, which is the far stronger
image of the same feature — so the list was the softest of the ten, and two
slots on one feature was the least defensible spend once assists needed one.

**Two screens were dropped to reach ten**, and it's worth recording why so they
don't get added back: the score-log **reorder editor** (a dozen near-identical
rows — a maintenance screen, not a reason to download) and the **Settings teams
list** (#3 and #6 sell sharing far better than a "Shared" pill does).

Since the cap is hard, adding a screen means choosing one of these ten to lose.

App preview video: optional, still skipped.

---

## 10. Review notes (App Review Information field)

> App for tracking a youth basketball team's stats. No account or login.
>
> To try it: on the Roster tab add a player or two, tap "+" on the Games tab to
> open the New Game form (every field is optional) and tap "Start Game", then tap
> a player and a +2/+3/FT button to score, and tap the period boundary at the top
> of the score log to "End Period".
>
> Data is stored locally on device. The optional sharing feature (Settings ▸
> Teams ▸ a team ▸ Share Team) uses CloudKit CKShare to copy that team's roster
> and games into the *user's own* iCloud so people they invite can view them.
> Invitations go to specific Apple Accounts through the system share sheet;
> there is no public link, invitees are read-only, and we operate no server and
> receive no copy of any data. Push is a silent content-available notification
> used only to refresh a follower's copy; the alert text is generated on device.
>
> A shared roster may contain minors' first names and jersey numbers, entered by
> the user and visible only to the specific Apple Accounts they invite.
>
> Sharing needs two different Apple Accounts to exercise end-to-end. If that
> isn't practical, everything else in the app works without it — the sharing UI
> only appears once a team is shared.

No demo account needed (there is no login).

---

## 11. Pre-submission checklist

- [x] Paid Apple Developer Program membership active
- [x] Bundle ID registered (`com.thomashan.CourtsideHoopStats`)
- [x] iPhone and iPad (`TARGETED_DEVICE_FAMILY = "1,2"`)
- [x] Encryption declaration set (`ITSAppUsesNonExemptEncryption = NO`)
- [x] App icon present (1024×1024, no alpha) — real art shipped, not a placeholder
- [x] Privacy policy written (`docs/PRIVACY_POLICY.md`, contact thomashan@icloud.com)
- [x] ~~Blocker: build on a release Xcode~~ — resolved; v1.0 was submitted and approved
- [x] Signing **Team** set to the paid team + Distribution profile
- [x] Host the Privacy Policy at a public HTTPS URL
- [x] App Privacy = *Data Not Collected*; Age rating = 4+
- [x] v1.0 approved and live; v1.1 approved and live
- [x] **CloudKit schema deployed to Production** — a one-time promotion in the
  CloudKit Console, because Development auto-creates record types and Production
  doesn't. Verified rather than assumed: two TestFlight builds (which run against
  Production) shared a team and followed each other's games end to end. Only
  needs redoing when the schema changes — a new record type or field is
  Development-only until it's promoted again.

### TestFlight (beta, before a public release)

**Xcode Cloud builds every push to `main` and sends it to TestFlight.** There is
no Archive step — merging *is* the release action for beta. Worth knowing before
you merge: a push produces a build testers can install.

Worth doing for anything touching sharing, because **a TestFlight build runs
against Production CloudKit** and a development-signed build never does. The
environment is chosen by the signature, so everything tested from Xcode has only
ever exercised the Development schema.

1. **Merge to `main`.** The build starts on its own.
2. Watch it under the app's **Xcode Cloud** tab, or **TestFlight ▸ iOS Builds**.
   Expect processing to take a few minutes after the build succeeds.
3. **Add it to the Thomas group:** `swift scripts/asc.swift testflight <build>`
   (the newest build if none is named; it waits for processing). Xcode Cloud
   puts a build in no group, so without this TestFlight keeps offering the
   last build added. Internal testers need no Beta App Review; external
   testers do (about a day).
4. Testers install through the **TestFlight app**.

**Xcode Cloud assigns its own build numbers** — they run in their own sequence
(150s at the time of writing) rather than following `CURRENT_PROJECT_VERSION`.
So there's normally no need to bump that by hand for a TestFlight build;
`MARKETING_VERSION` still has to change for a new App Store version.

`CURRENT_PROJECT_VERSION` used to mirror the marketing version with the dot
removed (1.9 → 19). That convention **breaks at a two-digit minor**: 1.10 → 110
would make a later 2.0 → 20 a *decrease*, which Apple rejects on a manual
upload. It's now simply incremented (1.10 ships as 20), since the only thing
that reads it is the manual-archive fallback.

⚠️ **Production CloudKit is a different store**, and switching between them
splits cleanly along that line. Verified by installing a TestFlight build over a
development one:

- **Local data survives.** Teams, rosters and games live in `UserDefaults`, and
  the TestFlight build installs over the development one as an update rather
  than requiring a delete. Exporting a backup first is still cheap insurance,
  but it isn't the prerequisite it looks like.
- **The Following tab empties.** Followed teams are a cache of what CloudKit
  returns, and Production has none of the shares made from a development build.
  That's correct behaviour, not data loss — the owner's copy is untouched.

**Both devices have to be on the same environment for sharing to work at all.**
A TestFlight build and a development build cannot see each other's shares, so
testing this with a second person means moving *both* to TestFlight, then
re-sharing and re-accepting there.

**Manual upload**, only if Xcode Cloud is unavailable: set the run destination to
**Any iOS Device (arm64)** (Archive is greyed out on a simulator), then
**Product ▸ Archive ▸ Distribute App ▸ App Store Connect ▸ Upload**. Bump
`CURRENT_PROJECT_VERSION` first, since a manual upload does follow it and a
duplicate build number is rejected.

### Per-release checklist

**Getting a build up:** there's nothing to upload. Xcode Cloud already built
every push to `main`, so the release build is one of the ones sitting in
TestFlight — pick it in App Store Connect rather than archiving a new one. That
also means the build you ship is the build that was beta-tested, which is the
point. `Product ▸ Archive` is the fallback above, for when Xcode Cloud isn't
available.

- [ ] Bump **`MARKETING_VERSION`** (not just the build) — a closed train rejects
  uploads with `ITMS-90186` / `ITMS-90062`. Every target's, the
  `CourtsideLiveActivity` extension included: an extension whose version
  differs from the app's fails validation
- [ ] Select the **newest** build App Store Connect offers, not the one these
  docs happen to name — every push to `main` produces one, so a build from an
  hour ago has already been superseded by any docs commit since. The app code
  is identical across a run of docs-only builds, but take the latest anyway;
  it's free before submission and there's no reason to ship an older binary
- [ ] Confirm that build reached TestFlight
- [ ] Re-capture store screenshots if the UI changed
  (`scripts/screenshots.sh "iPhone 14 Plus"`, then refresh `docs/img/` per the
  mapping table in `SCREENSHOTS.md`)
- [ ] Update **What's New** from the milestone's closed issues, and date the
  section
- [ ] Close out the milestone: every shipped issue actually *on* it, anything
  deferred moved to the next one. It's the release-notes source, so an
  unmilestoned issue is invisible here.
- [ ] One real game of use (validate with the actual courtside user) before release
- [ ] **After approval, bump `MARKETING_VERSION` again — to the *next* version —
  before the next push to `main`.** Approval closes that train, and Xcode Cloud
  builds every push, so the first commit after approval bounces with
  `ITMS-90186` / `ITMS-90062` even if it only touched Markdown. TestFlight
  delivery stays broken until the version moves. (Hit for real on v1.2: a
  docs-only commit produced a failed build 84.)

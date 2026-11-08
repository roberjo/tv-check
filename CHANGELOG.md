# Changelog

All notable changes to Daybreak. The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and versions follow [Semantic Versioning](https://semver.org/). Work is tracked on the [Daybreak roadmap](https://github.com/users/roberjo/projects/2) project.

## [Unreleased]

### Added
- **LaGrange College logo** on Game day cards, the Briefing's Game watch and the Recap. It replaces the "LC" text chip. College teams aren't on ESPN, so the logo comes from the college's athletics site: `place.college.logo`, an HTTPS PNG. Without it the chip stays.

- **Game day matchup** (#94): before the game, each panel shows "Falcons 3–4 at Buccaneers 5–2" with both logos (the opponent's faint) in place of the "at Buccaneers" line, and the last meeting if it's in this season's schedule ("Last met Sep 20: won 24–20"). Records come from the team's schedule. ESPN's schedules rarely give the opponent's record before a game, so it shows only when they do. A long pairing drops the logos, then the records, to fit. The rivalry split is unchanged.
- **Late-night dimming** (#99): from 10 PM to 6 AM, every screen in the app and the screensaver gets a dark scrim (35%), and its wallpaper gets darker. The clock stays at full brightness, and a weather warning keeps every screen bright. Set the hours and strength with `"night": {"from": "22:00", "to": "06:00", "dim": 0.35}` in family.json (`"dim": 0` turns it off). The design audit now darkens text under the scrim before checking contrast. A new `latenight` preview checks three screens at 11 PM.

### Changed
- **Tonight on a quiet night** (#95): the card shows tomorrow's first plan, sunrise and sunset, the morning low ("50° at the bus stop. Jacket weather.", or a frost hint), and the next tracked game, instead of one line in an empty card.
- **No more "Your evening apps" row** (#96): Daybreak doesn't launch apps, so the six tiles looked like buttons that did nothing. In their place is an **Overnight** card: six hours, two apart, with any rain, and the night's lowest temperature over every hour.
  - The `apps` list in family.json is no longer used.
- Tonight's "Coming up" fits the titles by measuring the day name, and lists up to 4 items when there's room.

### Fixed
- **No data at all when family.json has no `"night"` block** (found on the TV after #99): the missing `dim` passed the number check (`invalid` has `ifToStr`), and every refresh then failed in `derive()`. `nightRule()` now checks for a number with `isNumber()`, and the tests cover the empty block the TV gets.
- The Briefing's family calendar steps a long title down to 24 px instead of cutting it ("Education Committee Meeti…").
- **Tonight with no forecast** (for example, after more than 3 hours without weather) no longer fails to build. It shows "No forecast right now".
- **Truncated names and titles** (#97):
  - Game listings show one network: the national one, else the way to watch in your team's market, preferring TV over streaming over a subscription package. ESPN's type and market fields decide; their order breaks ties.
  - Game watch drops the network from a line that wouldn't fit. Game day and Tonight still show it.
  - Week titles wrap to 3 lines on days with 3 items or fewer.
  - A college name that doesn't fit uses the short form ("LC women's volleyball").
  - The preview renderer's `--truncation` lists every label the TV would cut short.

## [1.15.0] - 2026-10-31

### Fixed
- **An update refetches everything at once** (#88): the saved data now carries a schema version. After an update, data saved by the older version still shows at launch, but every source is fetched on the first refresh, so new kinds of data (like game weather in 1.12) appear within a minute instead of after each source's own interval. Diagnostics show "saved data from an older version, refetching" until that's done.

### Added
- **Feed canary** (#87): a daily GitHub Action fetches every live source with the TV's own URLs and parses it with the TV's own parsers. On a failure it opens or updates one issue, and it closes the issue when the source recovers.
- **On-TV smoke test** (#89): `scripts/tv_smoke.py` installs the build when nobody is watching, steps through every screen and diagnostics with screenshots, checks the console log for errors, returns to Home, and logs the run.
- **Visual regression** (#91): CI compares every screen's render with saved reference images, and uploads a diff image when a layout changes.
- **News rules tested off-device** (#90): every news filter rule has a test against an RSS fixture.
- **Per-component scope check** (#86): the build and CI fail when a function is called from a component that doesn't load it, which is the 1.13.0 `isText` mistake.
- **Privacy scan** (#85): `scripts/pii_scan.py`, an opt-in pre-commit hook (`scripts/install_hooks.sh`), and a CI step with public patterns.

### Changed
- `DataTask.brs` and `screens.brs` are split into `components/data/` and `components/screens/`, with no behavior change (#93).
- The refresh limits live in one place, `sourceLimits()` in `rules.brs` (#92).

## [1.14.1] - 2026-10-30

### Fixed
- **Livestream-scam headlines are dropped** (#83):
  - **What showed:** a Google News item from an unrelated site advertised a Troup County football livestream. It was written in styled Unicode letters, which the TV drew as boxes, and it got through because it names Troup County.
  - **The rule:** `newsSpam()` drops headlines with characters above U+2BFF (styled letters, full-width forms, emoji), and headlines with the scam's wording ("live stream", "watch live", "on TV channel", "[STream]").
  - **Checked on real feeds:** on that day's feeds it dropped only the scam and one stream listing. All 15 real headlines stayed.
  - **Saved headlines:** checked again when read, so a scam saved by an older version disappears at once. Verified on the TV.

## [1.14.0] - 2026-10-30

### Added
- **Team logos on Briefing and Tonight** (#81):
  - **Briefing:** the game watch shows each team's logo at full strength on a dark tile edged in the team color, in place of the short-name chip. LaGrange College, and the TV in low-memory mode, keep the chip.
  - **Tonight:** the game card gets the team's watermark, plus the forecast at game time for outdoor games.

## [1.13.0] - 2026-10-30

### Added
- **Team logos on the sports screens** (#79):
  - **Where:** each tracked team's logo is a faint watermark behind its Game day panel (on the side away from the text), on its "coming up" cards, and on the Recap hero card. A house-divided final shows the winner's logo.
  - **Where they come from:** the logo URL comes from ESPN's schedule, which Daybreak already reads. The TV loads the logo from ESPN's CDN, using the dark-background variant. Only that CDN is accepted.
  - **Not stored here:** the logos belong to their teams, and none are committed to this repo.
  - **When none show:** low-memory mode skips logos, and LaGrange College games have none.

### Fixed
- **`isText` was only in the data task's scope**, so scene code couldn't call it. Nothing in the scene used it before this release. It's now in `rules.brs`, which both load, and a scan found no other function missing from either side.

## [1.12.0] - 2026-10-30

### Added
- **Weather at outdoor games** (#76):
  - **Where it shows:** Game day shows the stadium's forecast at game time ("Game time: 53°, light rain, 70% chance of rain"). Weekend adds the temperature and rain chance to the game's row. A heads-up tip warns of a 60% or higher chance of rain at game time within 2 days.
  - **How:** ESPN's schedule gives the venue and its ZIP code. Each new ZIP is geocoded once with Open-Meteo, and each outdoor venue with a game in the next 7 days gets an hourly forecast.
  - **Which games:** football, baseball and soccer only. Stadiums with a roof, such as Mercedes-Benz Stadium, get no forecast.
  - **Diagnostics:** a new "Game weather" row, which says "no outdoor games this week" when nothing needs a forecast.

### Fixed
- **`fmt1` with negative numbers** (#77): -87.65 became "-88.3", because `Int` rounds down. Nothing on screen used negative values yet, but the venue coordinates are negative.

## [1.11.1] - 2026-10-26

### Fixed
- **The Settings menu could lose its focus.** "Show hidden photos" removes itself from the page when chosen, which left the focus one past the last entry, and pressing OK again there could end the app. The focus now moves to the last entry. Found while testing 1.11.0 on the TV (#74).

## [1.11.0] - 2026-10-26

### Added
- **Weekend outlook** (#71): on Fridays and Saturdays, Saturday and Sunday side by side, each with the forecast, sunrise and sunset, and the day's calendar and games. The better day to be outside is marked, scored on rain chance, distance from 72° and wind over 15 mph. When the days are close it says so, and it calls a wet weekend when rain is 60% or more both days. West Point Lake's level is shown against full summer pool. All 36 wallpapers passed the contrast audit behind it.
- **Hide this photo** (#72): on a screen with a wallpaper, the OK menu offers "Hide this photo". The photo leaves the screen at once and is never picked again, and the next refresh downloads a replacement. Settings → "Show hidden photos" brings them all back. Hidden photos are kept in the registry with the other settings.

### Fixed
- **The playlist now follows the clock when no data changes.** Which screens rotate depends on the hour and the weekday, but the playlist was only re-picked when a feed brought new data. Now the scene re-picks it when the hour turns, so the morning, midday and evening sets, and the Weekend screen, start and stop on time (found by the Codex review of #73).

## [1.10.0] - 2026-10-25

### Added
- **Seasonal, time-aware wallpapers** (#68):
  - **Seasons:** photos are tagged with the seasons they suit, such as dogwoods in spring and autumn color in fall, and are preferred then.
  - **Night:** night skylines appear only behind Tonight.
  - **No repeats:** a screen never shows the same photo two days running. A year's simulation with the real catalog had one repeat, at a season change, and used all 36 photos.
- **`scripts/tv_monitor.py`** (#69): live terminal graphs of Daybreak's real CPU and memory and the TV's free memory, from the read-only debug-console commands `chanperf` and `free`, with optional CSV. Roku gives apps no CPU reading, so this is where the true numbers are.

### Fixed
- **A crash at start-up could leave the loading screen up for good.**
  - **Cause:** the warm-start publish was the one data-task call outside try/catch, and saved data from an older version (a wallpaper catalog without `seasons`) crashed it.
  - **Fix:** it's now guarded, and the pickers accept catalogs without `seasons`. Found while testing this release on the TV; it never shipped.
- **Wallpaper crops:** Bellevue, LaGrange City Hall and the Coweta County Courthouse are re-cropped with the crop focus set in 1.8.0, so their tops aren't clipped, and they pass the audit again.

## [1.9.0] - 2026-10-25

### Added
- **Clocks-change heads-up** (#61): "Clocks fall back 1 hour Sunday at 2 AM. Sunset moves to 5:44 PM."
  - **When:** from three days before a daylight saving change, plus a reminder on the day to check the oven and car clocks.
  - **Where not:** time zones without daylight saving.
- **Rain timing** (#62): rain tips now say when, from the hourly forecast.
  - "Rain likely from about 3 PM (70%)"
  - "Rain likely until about 8 PM (85%)" when it's already raining
  - "Rain likely Tuesday from about noon (65%)"
  - Today is now included too.
- **Live graphs in diagnostics** (#60): press Right in diagnostics for the last 6 minutes of:
  - the app's free memory and memory-limit use
  - Daybreak's network traffic, with the last speed test (or Roku's own once-a-minute measure, which arrives only while video plays)
  - how late the app's timer fires, as a stand-in for CPU load (Roku gives apps no CPU reading)

### Fixed
- **Feed robustness** (#63): a new test feeds every parser malformed, partial and wrongly typed responses. It found 19 ways to crash, including the weather parser failing when a forecast came without its hourly or current part.
  - **The fix:** parsers now read through type-checked accessors and return "unreadable" instead of throwing.
  - **Rejected up front:** cut-off JSON, and forecasts with less than a week.

## [1.8.0] - 2026-10-25

### Added
- **Local wallpapers, loaded live** (#64): 36 free-licensed Wikimedia Commons photos from around LaGrange, Troup County, West Point Lake, Newnan, Columbus, Pine Mountain and Callaway Gardens, Peachtree City and Atlanta.
  - **On screen:** nine screens use them (Ambient, Briefing, Season, Tonight, Week, Recap, Lake, School and Board), a different photo on each, changing daily. Each photo is dimmed in the screen's own color and credited bottom right.
  - **Delivery:** the TV reads a catalog from this repo and downloads photos into its cache in the background. New photos need no reinstall, and the packaged photos remain the fallback.
  - **Readability:** `daybreak/wallpapers/build.py --audit` renders every photo behind every screen with the TV's own code and allows a photo only where every label passes the contrast audit.
- **Diagnostics:** a Wallpapers row.

### Fixed
- **Sky screen** said "The moon is full moon". It now says "The moon is full" (or "It's a new moon", "…a waxing crescent"), with a viewing tip.
- **Diagnostics** shows wallpaper downloads ("17 of 17 photos") and the last download error.
- **`place.radar`** in `family.json` was documented but rejected by the build.

## [1.7.2] - 2026-10-25

Daybreak's first install since 1.0 (#44), with fixes found on the TV. Start-up and memory were measured on the TV for the first time (see `docs/ARCHITECTURE.md`).

### Added
- **Launch beacon and start-up time.** Daybreak signals Roku's `AppLaunchComplete` on its first real screen, logs the time on the dev console, and diagnostics shows it ("Up · ready in 0 min · 0.2 s").
- **`scripts/screenshot.py`** saves Daybreak's screen through the dev installer, for checking the real TV. Images go to the gitignored `captures/`.

### Fixed
- **`deploy.py` couldn't install.** The dev installer drops an unauthorized 2 MB upload mid-body, so the digest handshake now happens before the upload. The script also accepts Roku OS 16's Home screen ("Roku Dynamic Menu", `type="home"`) as idle.
- **Diagnostics after a warm start** listed every saved source as "not yet / waiting". Rows now show "saved data" and when it was fetched.
- **Diagnostics' display row** said "1080p · UI FHD" on a 4K TV. It now shows the TV's output mode and the app's drawing size ("2160p60 · app 1080p").
- **Week screen:** the curbside, deadline and marching band chips cut off their second line on the TV (the TV's lines are about 39 px, taller than the off-device estimate). Chips now size to their text, and the off-device height estimate matches the TV.
- **First launch** logged a `ReadAsciiFile` error when there was no saved data yet.

## [1.7.1] - 2026-10-25

### Changed
- **Tool versions live only in the lockfiles** (#57). The `npx` fallbacks in `brs.sh` and `build_channel.py` read their versions from `package.json`, and the CI audit job installs pip-audit from `requirements-dev.txt`, so Dependabot updates take full effect.
- **Dependabot's first updates:**
  - GitHub Actions to their latest majors: checkout v7, setup-node v7, setup-python v7, upload-artifact v7, CodeQL v4, gitleaks v3, attest-build-provenance v4 (#56)
  - brighterscript 0.73.7 (#55)
  - pip-audit 2.10.1 (#54)

  All are pinned to commit SHAs.

## [1.7.0] - 2026-10-25

Engineering: vulnerability scanning, reproducible tooling, a release pipeline and versioning.

### Added
- **Vulnerability scanning** (#47):
  - CodeQL (Python and GitHub Actions) on PRs, `main` and weekly
  - a gitleaks secret scan of the full history on every push and PR
  - `npm audit` and `pip-audit` of the dev tools in CI
  - Dependabot alerts, security updates and weekly grouped updates for Actions, npm and pip
  - private vulnerability reporting, with `SECURITY.md`
- **Reproducible tooling** (#48): `requirements-dev.txt`, plus `package.json` and `package-lock.json` for the BrightScript emulator and BrighterScript. CI installs from them with caching, and the test runners and the build use the locked local tools.
- **Release pipeline** (#49): pushing a `v*` tag runs all of CI, checks the tag against the manifest and changelog, builds the public demo package (`--demo`: fictional family, never reads `.env`) with SHA-256 checksums and a build-provenance attestation, and publishes the release with the changelog section as notes.
- **Versioning** (#50): `scripts/bump_version.py X.Y.Z` turns Unreleased into a release and updates the manifest. `--check` (run in CI) makes sure they agree.
- **School closings by calendar** (#43): an event like "No school", "Early release" or "Delayed opening" becomes the top heads-up tip on the day and the day before. Troup County Schools publishes closings by SchoolStatus messages, media and Facebook, with no feed the TV could read.
- `CONTRIBUTING.md`.

### Changed
- Every GitHub Action is pinned to a commit SHA. Workflows default to read-only permissions and have timeouts and concurrency limits.
- `main` is protected: CI checks must pass, and force pushes and deletion are blocked (#51).

### Security
- A transitive dev dependency (`decode-uri-component` via `brighterscript`, GHSA-vcc3-ghjq-m6fr) is overridden to 0.5.1. It's a build tool only and isn't part of the TV package.

## [1.6.0] - 2026-10-25

### Added
- **Severe-weather takeover** (#39):
  - **When:** a tornado, severe thunderstorm, flash flood, extreme wind or hurricane warning, or a tornado or flash-flood emergency.
  - **What it does:** the app and the screensaver (even at night) show only the new alert screen and radar until the warning expires.
  - **The alert screen:** the event, its expiry, the NWS headline and what to do.
  - **Expired alerts** now drop out at derive time.
  - **Radar wording:** while a warning is in effect, radar never says "No rain nearby".
- **Radar follows home** (#40): the radar window, base map and labels are computed from `home` in `family.json`, and town and water labels come from `place.radar` as coordinates. Labels that would sit under a card are skipped. The base map is cached per location.
- **Chores** (#41): `chores` in `family.json` rotate daily or weekly, and the Board shows whose turn it is and who's next.
- **Season notes for every month** (#42): the Season screen no longer disappears from January to September.

## [1.5.1] - 2026-10-25

### Changed
- **Radar says whether it's working** (#37). With no rain in the forecast, the card reads "No rain nearby · Radar is live · latest scan 1:08 PM". If no frames loaded, it says "Radar unavailable" instead of looking clear. (Checked against NOAA: the frames do contain echoes when there's rain, and LaGrange had none.)
- **The radar legend explains very light echoes** (#37). The blue to purple colors for drizzle and very light rain are the most common ones on the map, and the legend skipped them.
- **Previews measure text with the real fonts** (#38). `preview.sh` writes the bundled fonts' character widths, and off-device layout uses them. On the TV nothing changes.

## [1.5.0] - 2026-10-25

Configurable town and household, and new data features.

### Added
- **`place` in `config/family.json`:** town, region, alert area, season region, timezone, tracked teams, the rivalry pair, the lake gauge, the college feed, news queries and curbside, with LaGrange as the default. `lake`, `college` and `curbside` can be turned off. The build URL-encodes news queries and rejects unknown keys. See `docs/CONFIGURATION.md` (#26).
- **Live scores:** during a tracked game, Game Day shows the score and period. Tonight, Ambient and Briefing show it too, and team schedules refresh every 2 minutes (#27).
- **Air quality:** the US AQI from Open-Meteo on the weather card, and a heads-up tip when the next 24 hours reach "unhealthy for sensitive groups". Pollen isn't available for the US from this free source (#28).
- **Countdowns:** `Countdown: Beach trip` calendar events show on the Board as days to go, up to a year out, with a heads-up tip in the last two weeks (#29).
- **Tropics:** from June to November, active Atlantic storms from the National Hurricane Center, with distance from home, in Heads up (priority 3 within 500 miles) and on Radar (#30).
- Diagnostics lists the air-quality and tropics sources.

### Changed
- `curbside.weekday` in `family.json` is now honored. The build had always used Monday.
- Recap's "house divided" card uses the winning team's colors.
- The shelved voice concierge moved to `attic/concierge/` and is marked unmaintained (#31).

## [1.4.0] - 2026-10-25

Remote navigation, settings and the diagnostics screen.

### Added
- **Page dots and a progress line** (app only): dots for the playlist with the current screen's name, and a line along the bottom edge that fills until the next screen (#21).
- **First-run remote hint** on the first three launches (#22).
- **OK menu:** pause or resume, go to a screen, settings, diagnostics. The menu and diagnostics hold the rotation while open (#23).
- **Settings saved on the TV:** gentle news, rotation speed (Normal, Slow, Fast) and per-screen on or off. The gentle-news default comes from `GENTLE_NEWS` (#24).
- **Diagnostics screen** (the * key, or from the menu) (#25):
  - per-source status, age, latency, size and errors, colored by freshness
  - app memory, % of its limit, memory level, low-memory mode, screen element count
  - device, display and network
  - the warm-start cache
  - an on-demand speed test
- `isTrue`/`isFalse` helpers for values that may be missing.

### Changed
- Violent-crime headlines are kept at ingest with a flag and hidden in `derive()` when gentle news is on, so the setting applies without refetching.
- The offline status line moved to the bottom right, clear of the page dots.

## [1.3.0] - 2026-10-25

Design system, screen refresh and previews from the TV code.

### Added
- **Previews from the TV's own code** (`daybreak/preview/`): the screen builders run off-device and dump their SceneGraph tree, and `render.py` draws it with the package's fonts and 9-patch images. `--audit` flags any label under 24 px or below WCAG contrast against what's behind it. CI runs the audit and uploads the renders (#15).
- **Design tokens** in `ui.brs`: a 12-column grid (`gx`, `gw`), a type scale with a 24 px minimum, and named colors (#16).
- **Loading skeleton:** the real date and clock with placeholder cards until data arrives. An offline note says when the saved data is from (#18).
- **Night mode:** from 11 PM to 5 AM the screensaver is a dim, drifting clock with the coming day's forecast and first event (#19).

### Changed
- **Every screen** now sits on the grid, with nothing below 24 px (it used to go down to 15 px) (#16).
- **Briefing** (#17):
  - Game Watch shows the next game of each tracked team plus at most one small-college game, with compact times ("Wed 7:30 PM").
  - Two wider headlines instead of three narrow ones.
  - The bottom row aligns with the cards above it.
  - Heads up is marked by an amber rule.
- **Radar:** the legend, timeline and map labels are 24 px, and a map label that sat under the legend card was removed.
- `docs/images` are rendered from the TV code with synthetic data (#20).

### Removed
- `daybreak/service/` (the Python re-implementation of every screen), `scripts/render_demo.py` and `scripts/contrast_check.py`. The asset sources moved to `daybreak/art/` (#15).

## [1.2.0] - 2026-10-25

Performance, memory and reliability.

### Changed
- **Screens rebuild only when they rotate in or their data changes.** Before, the current screen was rebuilt and crossfaded every minute. The data task now publishes only when the content changes, and relative times are stamped when a screen is built (#7).
- **Radar uses about 17 MB instead of about 100 MB.** It loads 8 frames at 960×540 (scaled up) instead of 12 at 1920×1080. The frames are built once per set of times and reused, so rotating back to radar doesn't download them again (#8).
- **Feeds are reduced to compact forms when they arrive.** Raw ESPN schedules (up to ~360 KB each) and calendar descriptions are no longer held in memory (#10).
- **All due feeds are fetched in parallel** with one 25-second deadline, instead of one after another with 25 seconds each (#11).

### Added
- **Warm start:** the last good data is saved to `cachefs:` and shown immediately on the next launch (#9).
- **Freshness:** each source has a maximum age. Screens show "as of" on older data, and expired alerts show as "Unavailable" instead of "None in effect" (#12).
- **Per-source health** (last success, status, latency, size, failures, last error), published for the diagnostics screen (#13).
- **Low-memory mode:** on a low or critical memory level, or past 80% of the app's limit, radar keeps 4 frames and photo screens use a plain fill (#14).
- `docs/ARCHITECTURE.md`: data flow, source limits, publishing rules and the memory budget.

### Fixed
- Empty or error-page responses no longer reach the JSON parser.
- Calendar and member-name regexes are built once per refresh instead of once per event.

## [1.1.0] - 2026-10-25

Foundations: CI, deterministic tests, quick fixes and a safe deploy script.

### Added
- **CI** (`.github/workflows/ci.yml`): every push and PR runs the library, data and screen tests, the BrighterScript check and pyflakes. It needs no secrets or private files (#1).
- **Synthetic feed fixtures** (`daybreak/tests/fixtures/feeds/`, made by `make_fixtures.py`): every feed Daybreak fetches, built around a fixed time (Sunday 2026-10-18, 10:00 AM). The tests now check results instead of printing them, and the runners exit non-zero on any failure (#2).
- **`scripts/deploy.py`**: installs the package through the dev installer only when nobody is watching. `--check` runs just the checks. It asks before installing, never prints credentials, and appends an entry to the local activity log (#6).
- **Provisional 2027 curbside holidays**, plus "confirm with the city" notes for weekend shifts and for years the city hasn't published yet (#3).
- **`build_channel.py --check`**: writes an example config and runs BrighterScript, with no `.env` or images needed. Packages now carry `build_version` = the git commit count.

### Fixed
- The Briefing calendar listed the curbside row before earlier events. Rows are now in time order (#4).
- Briefing's Heads up repeated items already shown in its calendar card (#5).
- Multi-day all-day events, including `TV:` board notes, ended after their first day.
- `test_data.brs` crashed when no meteor shower was within 14 days. It's now `test_live.brs`, an optional smoke run on live feeds.

## [1.0.0] - 2026-10-17

The first standalone release: 12 native screens, every feed fetched on the TV, rule-based heads-up insights, the family board through calendar events, and app and screensaver modes.

[Unreleased]: https://github.com/roberjo/tv-check/compare/v1.15.0...HEAD
[1.15.0]: https://github.com/roberjo/tv-check/compare/v1.14.1...v1.15.0
[1.14.1]: https://github.com/roberjo/tv-check/compare/v1.14.0...v1.14.1
[1.14.0]: https://github.com/roberjo/tv-check/compare/v1.13.0...v1.14.0
[1.13.0]: https://github.com/roberjo/tv-check/compare/v1.12.0...v1.13.0
[1.12.0]: https://github.com/roberjo/tv-check/compare/v1.11.1...v1.12.0
[1.11.1]: https://github.com/roberjo/tv-check/compare/v1.11.0...v1.11.1
[1.11.0]: https://github.com/roberjo/tv-check/compare/v1.10.0...v1.11.0
[1.10.0]: https://github.com/roberjo/tv-check/compare/v1.9.0...v1.10.0
[1.9.0]: https://github.com/roberjo/tv-check/compare/v1.8.0...v1.9.0
[1.8.0]: https://github.com/roberjo/tv-check/compare/v1.7.2...v1.8.0
[1.7.2]: https://github.com/roberjo/tv-check/compare/v1.7.1...v1.7.2
[1.7.1]: https://github.com/roberjo/tv-check/compare/v1.7.0...v1.7.1
[1.7.0]: https://github.com/roberjo/tv-check/compare/v1.6.0...v1.7.0
[1.6.0]: https://github.com/roberjo/tv-check/compare/v1.5.1...v1.6.0
[1.5.1]: https://github.com/roberjo/tv-check/compare/v1.5.0...v1.5.1
[1.5.0]: https://github.com/roberjo/tv-check/compare/v1.4.0...v1.5.0
[1.4.0]: https://github.com/roberjo/tv-check/compare/v1.3.0...v1.4.0
[1.3.0]: https://github.com/roberjo/tv-check/compare/v1.2.0...v1.3.0
[1.2.0]: https://github.com/roberjo/tv-check/compare/v1.1.0...v1.2.0
[1.1.0]: https://github.com/roberjo/tv-check/compare/v1.0.0...v1.1.0
[1.0.0]: https://github.com/roberjo/tv-check/releases/tag/v1.0.0

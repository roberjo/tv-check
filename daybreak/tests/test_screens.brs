' Builds every screen off-device from the synthetic feeds (clock pinned to
' Sunday 2026-10-18 10:00 AM) and checks the playlists and key content.
sub Main()
    cfg = fixtureConfig()
    d = derive(cfg)
    check("app playlist", chooseScreens(d, "app").Join(", "), "gameday, briefing, recap, board, week, radar, lake, sky, season, ambient")
    check("screensaver playlist", chooseScreens(d, "screensaver").Join(", "), "ambient, gameday, briefing, recap")
    for each id in ["ambient", "briefing", "tonight", "week", "weekend", "lake", "sky", "recap", "gameday", "school", "board", "season", "radar", "night"]
        g = buildScreen(id, d)
        check("builds " + id, g.getChildCount() > 4, true)
        check(id + ": no text under 24 px", smallest(g, 999) >= 24, true)
    end for
    ' Game watch: next game per tracked team, at most one college game, in time order
    names = []
    for each gm in briefingGames(d)
        names.Push(gm.name)
    end for
    check("game watch picks", names.Join(", "), "Falcons, Panthers women's volleyball, Hawks, Auburn, Georgia")
    ' night mode: the screensaver is just the clock from 11 PM to 5 AM
    late = {}
    late.Append(d)
    late.now = d.today + 23 * 3600 + 30 * 60
    check("late-night screensaver", chooseScreens(late, "screensaver").Join(","), "night")
    check("late-night app is unchanged", chooseScreens(late, "app")[0] <> "night", true)
    late.now = d.today + 86400 + 2 * 3600
    late.today = d.today + 86400
    texts = labelTexts(buildScreen("night", late))
    check("after midnight, the coming day's forecast", texts.DoesExist("Today 70° / 48°, partly cloudy"), true)
    ' the weekend outlook: Fridays and Saturdays, the better day outside highlighted
    check("weekend start (Sunday, Friday, Saturday)", tShortDate(weekendStart(d.today)) + ", " + tShortDate(weekendStart(d.today + 5 * 86400)) + ", " + tShortDate(weekendStart(d.today + 6 * 86400)), "Oct 24, Oct 24, Oct 24")
    check("no weekend screen on Sunday", availableScreens(d).DoesExist("weekend"), false)
    texts = labelTexts(buildScreen("weekend", d))
    check("weekend verdict", texts.DoesExist("Sunday is the better day to be outside: 71°, partly cloudy.") and texts.DoesExist("Best day outside"), true)
    check("weekend lake line", texts.DoesExist("West Point Lake is at 625.5 ft, 9.5 ft below full summer pool."), true)
    wet = {rain: 70, hi: 60, wind: 5, code: 61}
    rules = []
    for each v in [bestOutdoorDay(wet, wet), bestOutdoorDay({rain: 10, hi: 70, wind: 5}, {rain: 15, hi: 72, wind: 8}), bestOutdoorDay(invalid, wet), bestOutdoorDay({rain: 10, hi: 70, wind: 30}, {rain: 20, hi: 70, wind: 5})]
        rules.Push(v.ToStr())
    end for
    check("best day: wet, same, no forecast, windy Saturday", rules.Join(" "), "-2 -1 -3 1")
    fri = {}
    fri.Append(d)
    fri.now = d.today + 5 * 86400 + 12 * 3600
    fri.today = d.today + 5 * 86400
    check("friday midday playlist", chooseScreens(fri, "app").Join(", "), "gameday, recap, weekend, ambient, lake, season, board, week, radar, sky, briefing")
    fri.now = fri.today + 19 * 3600
    check("friday evening: the weekend after tonight", chooseScreens(fri, "app").Join(", "), "gameday, tonight, weekend, sky, board, week, radar, lake, recap, season, ambient, briefing")
    fri.now = fri.today + 86400 + 19 * 3600
    fri.today = fri.today + 86400
    check("saturday evening: the week instead", chooseScreens(fri, "app").Join(",").Instr("weekend") < 0, true)
    ' team logos: faint watermarks behind the Game day panels and cards and the Recap hero
    logos = posterUris(buildScreen("gameday", d))
    check("game day logos", logos.DoesExist("https://a.espncdn.com/i/teamlogos/nfl/500-dark/atl.png") and logos.DoesExist("https://a.espncdn.com/i/teamlogos/nba/500-dark/atl.png"), true)
    check("recap logo", posterUris(buildScreen("recap", d)).Count() > 0, true)
    g = buildScreen("briefing", d)
    check("briefing game watch: logos at full strength", posterUris(g, true).DoesExist("https://a.espncdn.com/i/teamlogos/nfl/500-dark/atl.png") and posterUris(g).Count() = 0, true)
    lcLogoUri = currentPlace().college.logo
    check("briefing: college game shows the college's logo", posterUris(g, true).DoesExist(lcLogoUri) and not labelTexts(g).DoesExist("LC"), true)
    check("game day: college card has its logo", posterUris(buildScreen("gameday", d)).DoesExist(lcLogoUri), true)
    saved = m.place
    m.place = currentPlace()
    m.place.college.Delete("logo")
    check("briefing: no college logo configured, the text chip", labelTexts(buildScreen("briefing", derive(cfg))).DoesExist("LC"), true)
    m.place = saved
    m.place.college.logo = lcLogoUri
    eve = {}
    eve.Append(d)
    eve.now = d.today + 19 * 3600
    texts = labelTexts(buildScreen("tonight", eve))
    check("tonight: logo and game-time weather", posterUris(buildScreen("tonight", eve)).Count().ToStr() + " " + texts.DoesExist("Game time: 53°, light rain, 70% chance of rain").ToStr(), "1 true")
    m.lowMemory = true
    check("low memory: no logos", posterUris(buildScreen("gameday", d)).Count(), 0)
    check("low memory: text chips", posterUris(buildScreen("briefing", d), true).Count(), 0)
    m.lowMemory = false
    ' weather at outdoor games
    check("game day: weather at game time", labelTexts(buildScreen("gameday", d)).DoesExist("Game time: 53°, light rain, 70% chance of rain"), true)
    ' the matchup: records, both logos (the opponent's faint), the last meeting
    gd = buildScreen("gameday", d)
    texts = labelTexts(gd)
    check("matchup: records", texts.DoesExist("Falcons 1–1").ToStr() + " " + texts.DoesExist("at").ToStr() + " " + texts.DoesExist("Bears 4–2").ToStr(), "true true true")
    check("matchup: last meeting", texts.DoesExist("Last met Sep 20: won 24–20"), true)
    o = posterOpacity(gd, "https://a.espncdn.com/i/teamlogos/nfl/500-dark/chi.png")
    check("matchup: opponent logo, faint", o > 0.3 and o < 0.7, true)
    check("matchup: our logo at full strength", posterUris(gd, true).DoesExist("https://a.espncdn.com/i/teamlogos/nfl/500-dark/atl.png"), true)
    bare = {}
    bare.Append(d.games[0])
    bare.rec = ""
    bare.oppRec = ""
    bare.last = invalid
    bare.oppLogo = ""
    one = {}
    one.Append(d)
    one.games = [bare]
    texts = labelTexts(buildScreen("gameday", one))
    check("matchup: no records, no last meeting", texts.DoesExist("Falcons").ToStr() + " " + texts.DoesExist("Bears").ToStr() + " " + texts.DoesExist("Last met").ToStr(), "true true false")
    long = {}
    long.Append(d.games[0])
    long.name = "Mississippi State Bulldogs"
    long.opp = "Louisiana-Monroe Warhawks"
    other = {}
    other.Append(d.games[0])
    other.name = "Georgia"
    one.games = [long, other] ' two panels at once: half the width each
    gd = buildScreen("gameday", one)
    check("matchup: a long pairing drops the records to fit", labelTexts(gd).DoesExist("Louisiana-Monroe Warhawks 4–2"), false)
    texts = labelTexts(buildScreen("weekend", d))
    check("weekend: no forecast under a roof", texts.DoesExist("Falcons vs Seahawks"), true)
    ' loading skeleton
    check("loading screen", labelTexts(buildLoading(d.now, "Getting ready...")).DoesExist("Getting ready..."), true)
    ' Briefing: calendar rows in time order, heads-up skips what the calendar shows
    rows = briefingRows(d)
    whens = []
    for i = 0 to 3
        whens.Push(rows[i].when + " " + rows[i].title)
    end for
    check("briefing rows in time order", whens.Join(" | "), "Today 6 PM Family photo with Grandma | Tomorrow Garbage + yard waste | Tuesday 4 PM Casey band rehearsal | Friday Science fair registration deadline")
    texts = labelTexts(buildScreen("briefing", d))
    check("briefing heads-up has no repeats", texts.DoesExist("Rain likely Tuesday from about noon (65%).") and not texts.DoesExist("Tomorrow: garbage plus yard waste (no grass clippings). Curb by 7 AM."), true)
    ' a long calendar title steps down in size instead of being cut
    longCal = {}
    longCal.Append(d)
    longCal.calendar = []
    for each e in d.calendar
        longCal.calendar.Push(e)
    end for
    first = {}
    first.Append(longCal.calendar[0])
    first.title = "Parent Teacher Organization Committee Meeting"
    first.start = d.now + 3600
    first.allDay = false
    longCal.calendar[0] = first
    sz = labelSize(buildScreen("briefing", longCal), first.title)
    check("briefing: a long calendar title shrinks to fit", sz >= 24 and sz < 28, true)
    check("briefing: a short title keeps 28 px", labelSize(buildScreen("briefing", d), "Family photo with Grandma"), 28)
    ' late night: a dark scrim over the screen, the clock above it
    late = {}
    late.Append(d)
    late.now = d.today + 23 * 3600
    g = buildScreen("briefing", late)
    scrim = g.findNode("nightScrim")
    check("late night: the scrim", scrim <> invalid and Abs(scrim.opacity - 0.35) < 0.01, true)
    order = {}
    for i = 0 to g.getChildCount() - 1
        k = g.getChild(i)
        if k.isSameNode(scrim) then order.scrim = i
        if k.isSameNode(m.clockNodes.clock) then order.clock = i
        if k.isSameNode(m.clockNodes.ampm) then order.ampm = i
    end for
    check("late night: the clock is above the scrim", order.clock > order.scrim and order.ampm > order.scrim, true)
    check("late night: no scrim at 10 AM", buildScreen("briefing", d).findNode("nightScrim") = invalid, true)
    m.lateNight = true
    nightCover = wallpaperDim("briefing")
    m.lateNight = false
    check("late night: wallpapers dim more", nightCover > wallpaperDim("briefing"), true)
    late.alerts = [{level: "warning", event: "Severe Thunderstorm Warning"}]
    check("late night: a warning keeps the screen bright", buildScreen("briefing", late).findNode("nightScrim") = invalid, true)
    late.alerts = []
    late.night = {from: 1320, to: 360, dim: 0}
    check("late night: dim 0 turns it off", buildScreen("briefing", late).findNode("nightScrim") = invalid, true)
    ' warning + rain reorders the app playlist
    feed("alerts", ["alerts_warning.json"])
    d = derive(cfg)
    ' a tornado warning takes over the app and the screensaver (even at night) until it expires
    check("takeover in the app", chooseScreens(d, "app").Join(","), "alert,radar")
    check("takeover in the screensaver", chooseScreens(d, "screensaver").Join(","), "alert,radar")
    texts = labelTexts(buildScreen("alert", d))
    check("alert screen", texts.DoesExist("Tornado Warning") and texts.DoesExist("Until 10:45 AM"), true)
    check("alert instructions", texts.DoesExist("TAKE COVER NOW! Move to a basement or an interior room on the lowest floor of a sturdy building. Avoid windows."), true)
    check("alert text >= 24 px", smallest(buildScreen("alert", d), 999) >= 24, true)
    m.testNowUtc = m.testNowUtc + 50 * 60
    m.testNowWall = m.testNowWall + 50 * 60
    feed("alerts", ["alerts_warning.json"]) ' the TV re-fetches alerts every 2 minutes
    after = derive(cfg)
    check("takeover ends at expiry", after.takeover = invalid and chooseScreens(after, "app")[0] <> "alert", true)
    check("expired alerts drop out", after.alerts.Count().ToStr() + " " + after.alerts[0].event, "1 Flood Watch")
    m.testNowUtc = m.testNowUtc - 50 * 60
    m.testNowWall = m.testNowWall - 50 * 60
    ' radar geometry: the same window and label pixels as scripts/radar_map.py
    v = radarView(33.0393, -85.0313)
    want = [-9644575, 3799871, -9286707, 4001172]
    got = v.bbox.Split(",")
    close = true
    for i = 0 to 3
        if Abs(Val(got[i]) - want[i]) > 10 then close = false ' within 10 m (0.06 px): single-precision math
    end for
    check("radar bbox matches radar_map.py", close, true)
    wp = radarPx(v, 32.878, -85.183)
    check("West Point label pixel", wp[0].ToStr() + "," + wp[1].ToStr(), "869,655")
    at = radarPx(v, 33.749, -84.388)
    check("Atlanta label pixel", at[0].ToStr() + "," + at[1].ToStr(), "1344,32")
    texts = labelTexts(buildScreen("radar", d))
    check("radar lists the warning", texts.DoesExist("Tornado Warning"), true)
    check("a warning outranks no-rain wording", texts.DoesExist("Warning in effect") and not texts.DoesExist("No rain nearby"), true)
    check("legend explains very light echoes", texts.DoesExist("Very light"), true)
    d.radarTimes = []
    d.alerts = []
    texts = labelTexts(buildScreen("radar", d))
    check("no frames says unavailable", texts.DoesExist("Radar unavailable") and not texts.DoesExist("No rain nearby"), true)
    ' stale and missing data
    m.fetched.weather = m.testNowUtc - 30 * 60
    m.fetched.alerts = m.testNowUtc - 2 * 3600
    d = derive(cfg)
    texts = labelTexts(buildScreen("briefing", d))
    check("weather card says as of", texts.DoesExist("as of 9:30 AM"), true)
    texts = labelTexts(buildScreen("radar", d))
    check("expired alerts say unavailable", texts.DoesExist("Unavailable") and not texts.DoesExist("None in effect"), true)
    ' radar frames are reused between builds and trimmed on low memory
    a = buildScreen("radar", d)
    framesA = m.radarFrames[0].poster
    b = buildScreen("radar", d)
    check("radar frames reused", framesA.isSameNode(m.radarFrames[0].poster) and m.radarFrames.Count() = 8, true)
    check("frames moved to the new screen", a.getChildCount() < b.getChildCount(), true)
    m.lowMemory = true
    m.radarCache = invalid
    g = buildScreen("radar", d)
    check("low memory: 4 frames, no photos", m.radarFrames.Count().ToStr() + " " + buildScreen("ambient", d).getChild(0).subtype(), "4 Rectangle")
    m.lowMemory = false
    ' settings: hidden screens leave the playlist (never all of them), speed scales time
    d = derive(cfg)
    check("hidden screens", chooseScreens(d, "app", {gameday: true, recap: true}).Join(", "), "briefing, board, week, radar, lake, sky, season, ambient")
    everything = {}
    for each k in availableScreens(d)
        everything[k] = true
    end for
    check("hiding everything keeps the defaults", chooseScreens(d, "app", everything).Count() > 3, true)
    check("rotation speed", rotationSeconds("briefing", "normal").ToStr() + " " + rotationSeconds("briefing", "slow").ToStr() + " " + rotationSeconds("briefing", "fast").ToStr(), "30 60 18")
    ' gentle news: violent headlines are kept at ingest and hidden by the setting
    store("news", [{headline: "Council approves park", source: "Local", violent: false}, {headline: "Two charged with assault", source: "Local", violent: true}, {headline: "Old cache item", source: "Local"}])
    check("gentle news on", derive(cfg).news.Count(), 2)
    m.testSettings = {gentleNews: false}
    check("gentle news off", derive(cfg).news.Count(), 3)
    m.testSettings = invalid
    ' overlays
    nav = buildNav(["briefing", "radar", "week"], 1, false)
    check("nav names the screen", labelTexts(nav).DoesExist("Radar"), true)
    check("nav dots", nav.getChildCount(), 6)
    menu = {page: "main", index: 0, settings: defaultSettings(cfg), paused: false, items: ["briefing", "radar"], all: ["briefing", "radar", "week"]}
    labels = []
    for each e in menuEntries(menu)
        labels.Push(e.label)
    end for
    check("main menu", labels.Join(", "), "Pause rotation, Go to screen, Settings, Diagnostics, Close")
    menu.photo = {id: "park-one", place: "Test Park"}
    check("hide this photo", menuEntries(menu)[2].label + " " + menuEntries(menu)[2].action, "Hide this photo hidephoto")
    menu.photo = invalid
    menu.page = "settings"
    menu.settings.hidden = {week: true}
    vals = []
    for each e in menuEntries(menu)
        vals.Push(e.label + "=" + e.value)
    end for
    check("settings page", vals.Join(", "), "Gentle news=On, Rotation speed=Normal, Briefing=On, Radar=On, Week ahead=Off")
    menu.settings.hiddenPhotos = {"park-one": true, "lake-two": true}
    last = menuEntries(menu).Peek()
    check("show hidden photos", last.label + "=" + last.value + " " + last.action, "Show hidden photos=2 hidden unhidephotos")
    menu.settings.hiddenPhotos = {}
    check("menu text >= 24 px", smallest(buildMenu(menu), 999) >= 24, true)
    info = sampleDiagnostics()
    g = buildDiagnostics(info)
    texts = labelTexts(g)
    check("diagnostics: source rows", texts.DoesExist("Family calendar") and texts.DoesExist("timed out (3x)"), true)
    check("diagnostics: game weather row", texts.DoesExist("Game weather") and texts.DoesExist("no outdoor games this week"), true)
    check("diagnostics: memory", texts.DoesExist("142 MB") and texts.DoesExist("38%"), true)
    check("diagnostics: speed", texts.DoesExist("87.4 Mbps down · 23 ms"), true)
    check("diagnostics: wallpaper downloads", texts.DoesExist("12 of 16 photos · HTTP 404"), true)
    check("diagnostics: start-up time", texts.DoesExist("2 h 15 min · 2.4 s"), true)
    check("up text before the first screen", upText(3, 0) + " / " + upText(invalid, 900), "3 min / —")
    check("diagnostics: no text under 24 px", smallest(g, 999) >= 24, true)
    check("source colors", sourceColor(info.health.sources.weather, info.limits, "weather", info.nowUtc) + " " + sourceColor(info.health.sources.lake, info.limits, "lake", info.nowUtc) + " " + sourceColor(info.health.sources.news, info.limits, "news", info.nowUtc), "#9EC79B #E5484D #F4A259")
    live = {samples: {mem: [148000, 146000, 145400], limit: [37, 38, 38], lag: [4, 12, 230], traffic: [0, 51200, 2048]}, bandwidthKbps: 87400}
    g = buildLiveGraphs(live)
    texts = labelTexts(g)
    check("live graphs: latest values", texts.DoesExist("142 MB") and texts.DoesExist("38%") and texts.DoesExist("230 ms") and texts.DoesExist("52 KB/min"), true)
    check("live graphs: TV speed", texts.DoesExist("TV network speed (Roku, last minute): 87.4 Mbps"), true)
    check("live graphs: text >= 24 px", smallest(g, 999) >= 24, true)
    check("live graphs: speed test without Roku's measure", labelTexts(buildLiveGraphs({samples: live.samples, speed: {state: "done", mbps: 86.62, latencyMs: 65}})).DoesExist("Speed test: 86.6 Mbps down · 65 ms"), true)
    check("live graphs before any samples", labelTexts(buildLiveGraphs({})).DoesExist("Collecting: the first sample arrives within 10 seconds"), true)
    check("diagnostics with nothing known", buildDiagnostics({nowUtc: 0}).getChildCount() > 10, true)
    check("hint", labelTexts(buildHint()).DoesExist("diagnostics"), true)
    ' season notes exist for every month, and each fits its card (3 notes, body under 140 characters)
    full = true
    for mo = 1 to 12
        items = seasonItems(mo)
        if items = invalid or items.Count() <> 3 then full = false
        if items <> invalid
            for each it in items
                if Len(it[2]) > 140 or Len(it[1]) > 28 then full = false
            end for
        end if
    end for
    check("season notes for all 12 months", full, true)
    ' 1.5: countdowns on the board, air on the weather card, storms on radar, live scores
    d = derive(cfg)
    texts = labelTexts(buildScreen("board", d))
    check("board countdown", texts.DoesExist("Beach trip") and texts.DoesExist("12"), true)
    check("board chores", texts.DoesExist("Whose turn") and texts.DoesExist("Feed the dog") and texts.DoesExist("Next week: Riley"), true)
    check("weather card air", labelTexts(buildScreen("briefing", d)).DoesExist("Air moderate · 58"), true)
    check("radar tropics line", labelTexts(buildScreen("radar", d)).DoesExist("Tropics: Hurricane Nadine, " + d.storms[0].miles.ToStr() + " mi away"), true)
    store("sports", ingest("sports", ["", "", "", "", ReadAsciiFile("pkg:/feeds/espn_live.json")]))
    d = derive(cfg)
    texts = labelTexts(buildScreen("gameday", d))
    check("game day live score", texts.DoesExist("4–2") and texts.DoesExist("Bot 6th") and texts.DoesExist("ON NOW"), true)
    check("tonight live", labelTexts(buildScreen("tonight", d)).DoesExist("vs Mets · Live · 4–2 · Bot 6th on TBS"), true)
    ' every screen still builds for a town with no lake, college or curbside
    m.place = placeOf({place: {town: "Athens", lake: "none", college: "none", curbside: "none"}})
    d = derive(cfg)
    for each id in ["ambient", "briefing", "tonight", "week", "sky", "recap", "school", "board", "season", "radar", "night"]
        check("Athens builds " + id, buildScreen(id, d).getChildCount() > 4, true)
    end for
    check("no lake screen", availableScreens(d).DoesExist("lake"), false)
    m.place = invalid
    check("moon sentences", moonWords("Full moon").line + " / " + moonWords("New moon").line + " / " + moonWords("First quarter").line + " / " + moonWords("Waxing crescent").line, "The moon is full / It's a new moon / The moon is at first quarter / The moon is a waxing crescent")
    ' wallpapers: the photo, a dimming fill in the screen's color, and the credit
    d = derive(cfg)
    d.wallpapers = {week: {uri: "cachefs:/wp-park-one.jpg", place: "Test Park", credit: "Test Photographer · CC0"}}
    g = buildScreen("week", d)
    credit = g.findNode("photoCredit")
    check("week wallpaper", g.getChild(0).uri + " " + g.getChild(1).subtype() + " " + fmt1(g.getChild(1).opacity), "cachefs:/wp-park-one.jpg Rectangle 0.8")
    check("photo credit", labelTexts(credit).DoesExist("Photo: Test Park · Test Photographer · CC0"), true)
    d.wallpapers.week.place = "Dowdell's Knob at dawn"
    check("label drops before the place", labelTexts(buildScreen("week", d).findNode("photoCredit")).DoesExist("Dowdell's Knob at dawn · Test Photographer · CC0"), true)
    d.wallpapers.week.place = "Test Park"
    d.wallpapers.week.place = "A Very Long Place Name, Somewhere Far Away In Georgia"
    check("long place drops first, license stays", labelTexts(buildScreen("week", d).findNode("photoCredit")).DoesExist("Photo: Test Photographer · CC0"), true)
    d.wallpapers = {ambient: {uri: "cachefs:/wp-park-one.jpg", place: "Test Park", credit: "Test Photographer · CC0"}}
    texts = labelTexts(buildScreen("ambient", d))
    check("ambient caption names the photo", texts.DoesExist("Test Park") and texts.DoesExist("Photo: Test Photographer · CC0"), true)
    d.wallpapers = {week: {uri: "cachefs:/wp-park-one.jpg", place: "Test Park", credit: "Test Photographer · CC0"}}
    check("no photo, no credit", buildScreen("board", d).findNode("photoCredit") = invalid and buildScreen("ambient", d).getChild(0).uri = "pkg:/images/bg_ambient.jpg", true)
    m.lowMemory = true
    g = buildScreen("week", d)
    check("low memory: no wallpaper", g.getChild(0).subtype() + " " + (g.findNode("photoCredit") = invalid).ToStr(), "Rectangle true")
    m.lowMemory = false
    ' long names (#97): the first network only, short college names when they don't fit, 3-line Week titles
    cfg = fixtureConfig()
    d = derive(cfg)
    check("first network only", aaOf(arrAt(m.cache.sports, 0)).events.Count() > 0 and Instr(1, FormatJson(m.cache.sports), "Paramount+") = 0, true)
    hawksNet = ""
    for each gm in d.games
        if gm.name = "Hawks" then hawksNet = gm.network
    end for
    check("national network kept", hawksNet, "FDSSE")
    gt = CreateObject("roSGNode", "Group")
    check("a name that fits stays", fitName(gt, "Hawks", "HWK", 26, 600, 400), "Hawks")
    check("a long name gets the short form", fitName(gt, "Panthers women's volleyball and more", "LC women's volleyball", 26, 600, 300), "LC women's volleyball")
    check("no short form: the full name", fitName(gt, "Panthers women's volleyball and more", invalid, 26, 600, 300), "Panthers women's volleyball and more")
    recapTexts = labelTexts(buildScreen("recap", d))
    check("long college final shortened", recapTexts.DoesExist("LC women's soccer vs Agnes Scott"), true)
    check("short college final kept", recapTexts.DoesExist("Panthers men's soccer vs Covenant"), true)
    ' broadcasts: national, then our market, then TV > streaming > subscription
    bc = ParseJson("[{'media':{'shortName':'Pelicans.com'},'type':{'shortName':'Streaming'},'market':{'type':'Home'}},{'media':{'shortName':'NBA League Pass'},'type':{'shortName':'Subscription Package'},'market':{'type':'Away'}}]".Replace("'", Chr(34)))
    check("our market over the other team's stream", bestBroadcast(bc, "away"), "NBA League Pass")
    bc.Push(ParseJson("{'media':{'shortName':'NBA TV'},'type':{'shortName':'TV'},'market':{'type':'National'}}".Replace("'", Chr(34))))
    check("national first", bestBroadcast(bc, "away"), "NBA TV")
    check("no types: ESPN's order", bestBroadcast([{media: {shortName: "CBS"}}, {media: {shortName: "Paramount+"}}], "home"), "CBS")
    check("game watch drops the network when it won't fit", fitFirst(gt, ["Today 12:45 PM · at Ole Miss · SEC Network", "Today 12:45 PM · at Ole Miss"], 24, 400, 380), "Today 12:45 PM · at Ole Miss")
    check("week titles wrap to 3 lines on a quiet day", maxLinesOf(buildScreen("week", d), "Science fair registration deadline"), 3)
    ' Tonight (#95, #96): a quiet evening fills its card; no app tiles that look like buttons
    cfg = fixtureConfig()
    m.testNowUtc = m.testNowUtc + 9 * 3600
    m.testNowWall = m.testNowWall + 9 * 3600
    for each k in m.fetched
        m.fetched[k] = m.testNowUtc ' as if just refreshed
    end for
    eve = derive(cfg)
    tt = labelTexts(buildScreen("tonight", eve))
    check("quiet night: the four facts", tt.DoesExist("TOMORROW") and tt.DoesExist("SUNRISE") and tt.DoesExist("MORNING") and tt.DoesExist("NEXT GAME"), true)
    check("no app tiles", tt.DoesExist("YOUR EVENING APPS") or tt.DoesExist("Netflix"), false)
    check("overnight row", tt.DoesExist("OVERNIGHT"), true)
    slots = overnightHours(eve)
    check("overnight: 6 hours, 2 apart", slots.Count().ToStr() + " " + ((slots[5].t - slots[0].t) \ 3600).ToStr(), "6 10")
    check("morning hints", morningHint(30) + "|" + morningHint(35) + "|" + morningHint(45) + "|" + morningHint(60), ". Frost likely: cover plants.|. Frost possible.|. Jacket weather.|")
    facts = quietFacts(eve)
    check("next game named", Left(facts[facts.Count() - 1].value, 5), "Hawks")
    eve.weather = invalid
    check("no weather: tomorrow and the next game only", quietFacts(eve).Count(), 2)
    check("no weather: no overnight", overnightHours(eve).Count(), 0)
    check("tonight without weather still builds", labelTexts(buildScreen("tonight", eve)).DoesExist("No forecast right now"), true)
    testSummary("screens")
end sub

' The smallest label font size in a built screen.
function smallest(node as object, least as integer) as integer
    if node.subtype() = "Label" and node.text <> "" and node.font <> invalid
        if node.font.size < least then least = node.font.size
    end if
    for i = 0 to node.getChildCount() - 1
        least = smallest(node.getChild(i), least)
    end for
    return least
end function

' maxLines of the first label with this text, or -1.
function maxLinesOf(node as object, text as string) as integer
    if node.subtype() = "Label" and node.text = text then return node.maxLines
    for i = 0 to node.getChildCount() - 1
        n = maxLinesOf(node.getChild(i), text)
        if n >= 0 then return n
    end for
    return -1
end function

' The font size of the first label showing text, or 0.
function labelSize(node as object, text as string) as integer
    if node.subtype() = "Label" and node.text = text then return node.font.size
    for i = 0 to node.getChildCount() - 1
        z = labelSize(node.getChild(i), text)
        if z > 0 then return z
    end for
    return 0
end function

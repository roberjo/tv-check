' Builds every screen from the synthetic feeds for a few moments in time and
' prints each scene tree as JSON for preview/render.py. Run via preview.sh.
sub Main()
    cfg = fixtureConfig()
    m.fontMetrics = ParseJson(ReadAsciiFile("pkg:/font_metrics.json")) ' real advance widths (preview.sh)
    base = {utc: m.testNowUtc, wall: m.testNowWall}
    ' the real wallpaper catalog (preview.sh copies it), every photo as if downloaded
    store("wallpapers", normWallpapers(ParseJson(ReadAsciiFile("pkg:/wallpaper_catalog.json"))))
    m.testWallpapers = {}
    for each p in fresh("wallpapers")
        m.testWallpapers[p.id] = true
    end for
    scenarios = [
        {name: "morning", hours: 0, screens: ["briefing", "ambient", "gameday", "recap", "lake", "season", "board", "school", "weekend"]},
        {name: "evening", hours: 9, screens: ["tonight", "week", "sky"]},
        {name: "gamenight", hours: 81, screens: ["tonight"]}, ' Wednesday 7 PM: Hawks at 7:30
        {name: "night", hours: 14, screens: ["night"]},
        {name: "latenight", hours: 13, screens: ["tonight", "week", "briefing"]}, ' 11 PM in the app: dimmed, the clock bright
        {name: "warning", hours: 0, alerts: "alerts_warning.json", screens: ["alert", "radar"]}
    ]
    for each sc in scenarios
        m.testNowUtc = base.utc + sc.hours * 3600
        m.testNowWall = base.wall + sc.hours * 3600
        if sc.alerts <> invalid then feed("alerts", [sc.alerts]) else feed("alerts", ["alerts.json"])
        m.fetched = {}
        for each k in m.cache
            m.fetched[k] = m.testNowUtc
        end for
        d = previewDerive(cfg)
        if d.notes.Count() = 0 then d.notes = [{text: "Dinner at 6:30 tonight", from: "Jordan", color: "#9EC79B"}]
        for each id in sc.screens
            g = buildScreen(id, d)
            updateClock()
            print "SCENE|"; sc.name; "|"; id; "|"; FormatJson(dumpNode(g))
        end for
    end for
    ' a game in progress
    m.testNowUtc = base.utc
    m.testNowWall = base.wall
    feed("alerts", ["alerts.json"])
    store("sports", ingest("sports", ["", "", "", "", ReadAsciiFile("pkg:/feeds/espn_live.json")]))
    d = previewDerive(cfg)
    print "SCENE|live|gameday|"; FormatJson(dumpNode(buildScreen("gameday", d)))
    feed("sports", ["espn_georgia.json", "espn_auburn.json", "espn_falcons.json", "espn_hawks.json", "espn_braves.json"])
    d = previewDerive(cfg)
    ' overlays: menu, settings, diagnostics, remote hint
    menu = {page: "main", index: 1, settings: defaultSettings(cfg), paused: false, items: chooseScreens(d, "app"),
            all: ["briefing", "ambient", "tonight", "week", "weekend", "recap", "gameday", "radar", "lake", "sky", "school", "board", "season"]}
    menu.photo = d.wallpapers.briefing ' on a screen with a photo the menu offers to hide it
    print "SCENE|overlay|menu|"; FormatJson(dumpNode(buildMenu(menu)))
    menu.photo = invalid
    menu.page = "settings"
    menu.index = 1
    menu.settings.hidden = {school: true}
    print "SCENE|overlay|settings|"; FormatJson(dumpNode(buildMenu(menu)))
    print "SCENE|overlay|diagnostics|"; FormatJson(dumpNode(buildDiagnostics(sampleDiagnostics())))
    print "SCENE|overlay|hint|"; FormatJson(dumpNode(buildHint()))
    live = {samples: {mem: [], limit: [], lag: [], traffic: []}, bandwidthKbps: 87400}
    for i = 0 to 35
        live.samples.mem.Push(150000 - i * 120 - (i mod 5) * 300)
        live.samples.limit.Push(36 + (i mod 7) \ 3)
        lagMs = 6 + (i * 37) mod 40
        if i = 20 then lagMs = lagMs + 180 ' a busy moment
        live.samples.lag.Push(lagMs)
        bytes = 0
        if i mod 6 = 0 then bytes = 40000 + i * 900 ' the data task fetches once a minute
        live.samples.traffic.Push(bytes)
    end for
    print "SCENE|overlay|live|"; FormatJson(dumpNode(buildLiveGraphs(live)))
    m.testNowWall = base.wall
    loading = buildLoading(base.wall, "Getting today's weather, calendar and games...")
    updateClock()
    print "SCENE|startup|loading|"; FormatJson(dumpNode(loading))
    print "LIVE SMOKE OK"
end sub

' derive(), minus the team logos when rendering docs images (preview.sh --docs)
function previewDerive(cfg as object) as object
    d = derive(cfg)
    if ReadAsciiFile("pkg:/nologos").Trim() <> "1" then return d
    for each list in [d.games, d.finals]
        for each x in list
            x.logo = ""
        end for
    end for
    return d
end function


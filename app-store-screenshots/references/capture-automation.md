# Capturing App Screenshots Automatically (iOS)

Drive the app in a simulator with XCUITest and write raw PNGs straight into the
generator's `public/screenshots/`. No manual screenshotting, no re-shooting when
copy changes, and every locale stays in sync.

Use this when the project is an Xcode app you can build. If you only have loose
image files, skip it and drop them in `public/screenshots/` by hand.

## Step A: Read the project, don't ask

Everything below is discoverable. Find it yourself, then confirm the summary
with the user in one message instead of interrogating them.

| What you need | Where to find it |
|---|---|
| Project/workspace + scheme | `xcodebuild -list -json` (or glob `*.xcodeproj`) |
| UI test target | Target ending in `UITests`; create one if absent |
| Tab structure & screen names | The root `TabView` / `NavigationStack` source |
| Element identifiers | `grep -rn "accessibilityIdentifier" --include="*.swift"` |
| Launch-argument hooks | `grep -rn "CommandLine.arguments.contains" --include="*.swift"` |
| Supported locales | `knownRegions` in project.pbxproj, or `*.xcstrings` keys |
| Mock/seed data path | `grep -rn "seedMockData\|MockData\|SeedProfile" --include="*.swift"` |

Then pick the screens. One screen per marketing slide, chosen from the slide
plan (Step 3) — not "every screen in the app".

## Step B: Add the app-side hooks

Two launch arguments carry the whole thing. If they don't exist, add them.

```swift
// App entry point
static var isScreenshotMode: Bool {
    CommandLine.arguments.contains("-screenshotMode")
}

if CommandLine.arguments.contains("-seedMockData") {
    // Wipe + seed a deterministic, presentable dataset.
    // Seed per-locale content so ko/ja/en captures aren't full of English.
}
```

`-screenshotMode` exists to **defeat UI that ruins a marketing shot**. In
practice it disables scroll-driven chrome collapse, animations that land
mid-flight, and any "new user" nudges. Wire it wherever such behavior lives.

Give every element the test taps a stable `accessibilityIdentifier`. Namespaced
strings (`dashboard.seeAll`, `more.chart.bar.fill`) survive copy changes and
localization; label-based queries do not.

## Step C: The capture test

Locale and output directory arrive via the environment, so one test serves all
locales. Terminate and relaunch with different arguments when a screen needs a
different app state — three short runs beat one fragile marathon.

```swift
final class ScreenshotCaptureTests: XCTestCase {
    private var outDir = "/tmp/captures"

    func testCaptureMarketingScreens() throws {
        let env = ProcessInfo.processInfo.environment
        let locale = env["CAPTURE_LOCALE"] ?? "en"
        outDir = env["CAPTURE_OUT"] ?? "/tmp/captures/\(locale)"
        let appleLocale = ["en": "en_US", "ko": "ko_KR", "ja": "ja_JP"][locale] ?? "en_US"
        let localeArgs = ["-AppleLanguages", "(\(locale))", "-AppleLocale", appleLocale]

        let app = XCUIApplication()
        app.launchArguments = ["-screenshotMode", "-seedMockData"] + localeArgs
        app.launch()
        settle(3)                      // let first paint + async loads finish

        shoot(app, "01_home")
        scrollTo(app, "home.seeAll").tap()
        settle(1.5)
        shoot(app, "02_list")
        goBack(app)
        // …one hop per slide
    }
}
```

### Helpers that matter

These four exist because the naive version breaks. Copy them as-is.

```swift
/// Type-scoped lookup. `descendants(matching: .any)` snapshots the entire
/// tree and times out on iPad-sized hierarchies.
private func element(_ app: XCUIApplication, _ id: String) -> XCUIElement {
    let candidates = [app.buttons[id].firstMatch,
                      app.otherElements[id].firstMatch,
                      app.staticTexts[id].firstMatch]
    for el in candidates where el.waitForExistence(timeout: 4) { return el }
    XCTFail("element not found: \(id)")
    return candidates[0]
}

/// Lazy SwiftUI rows are absent from the accessibility tree while off-screen,
/// so existence must be RE-QUERIED between swipes. A plain `element()` call
/// fails before the first swipe ever happens.
private func scrollTo(_ app: XCUIApplication, _ id: String, maxSwipes: Int = 6) -> XCUIElement {
    for swipes in 0...maxSwipes {
        let candidates = [app.buttons[id].firstMatch,
                          app.otherElements[id].firstMatch,
                          app.staticTexts[id].firstMatch]
        for el in candidates where el.waitForExistence(timeout: 1.5) && el.isHittable { return el }
        if swipes < maxSwipes { app.swipeUp() }
    }
    XCTFail("not found after scrolling: \(id)")
    return app.buttons[id].firstMatch
}

/// iPad renders tabs as a top bar whose items aren't in `tabBars`.
private func tab(_ app: XCUIApplication, _ index: Int) -> XCUIElement {
    let bar = app.tabBars.firstMatch
    if bar.waitForExistence(timeout: 5) { return bar.buttons.element(boundBy: index) }
    return app.buttons.element(boundBy: index)
}

/// Edge-swipe fallback works in NavigationStack even with a hidden nav bar.
private func goBack(_ app: XCUIApplication) {
    let back = app.navigationBars.buttons.element(boundBy: 0)
    if back.exists && back.isHittable { back.tap() } else {
        app.coordinate(withNormalizedOffset: CGVector(dx: 0.01, dy: 0.5))
           .press(forDuration: 0.05,
                  thenDragTo: app.coordinate(withNormalizedOffset: CGVector(dx: 0.95, dy: 0.5)))
    }
    settle(1.0)
}

private func settle(_ s: TimeInterval) { RunLoop.current.run(until: Date(timeIntervalSinceNow: s)) }

private func shoot(_ app: XCUIApplication, _ name: String) {
    let dir = URL(fileURLWithPath: outDir, isDirectory: true)
    try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
    try? XCUIScreen.main.screenshot().pngRepresentation
        .write(to: dir.appendingPathComponent("\(name).png"))
}
```

Write PNGs directly rather than using `XCTAttachment` — attachments land inside
the `.xcresult` bundle and have to be dug back out.

## Step D: The runner

```bash
#!/usr/bin/env bash
set -euo pipefail
# ./run-capture.sh [iphone|ipad|both] [locale|all]

for device in "${DEVICES[@]}"; do
  UDID="$(booted_udid "$device")"   # parse `xcrun simctl list devices booted -j`

  # Marketing status bar + force light: slides are designed around light-mode
  # screens, and a dark simulator leaks through the phone frame.
  xcrun simctl status_bar "$UDID" override --time "9:41" \
    --batteryState charged --batteryLevel 100 --wifiBars 3 --cellularBars 4
  xcrun simctl ui "$UDID" appearance light

  xcodebuild build-for-testing -project … -scheme … -destination "id=$UDID" -quiet

  for locale in "${LOCALES[@]}"; do
    # TEST_RUNNER_-prefixed vars are the only ones that reach the test process.
    TEST_RUNNER_CAPTURE_LOCALE="$locale" \
    TEST_RUNNER_CAPTURE_OUT="$OUT/$locale" \
    xcodebuild test-without-building -project … -destination "id=$UDID" \
      -only-testing:<UITarget>/ScreenshotCaptureTests/testCaptureMarketingScreens -quiet
  done

  xcrun simctl status_bar "$UDID" clear
done
```

Build once per device, then loop locales with `test-without-building` — a full
rebuild per locale wastes minutes.

## Step E: Sync into the generator

Copy `previews/<locale>/*.png` into `public/screenshots/<AppStoreLocale>/`,
mapping capture codes to App Store codes (`en` → `en-US`). Keep filenames
identical across locales so the page can index slides by name.

iPad captures need their status bar cropped (`magick … -crop` of the top ~60px
@2x): the simulator's system locale leaks a foreign-language date into it
regardless of the app's language override.

## Traps that break capture silently

Each of these produced a valid-looking PNG of the wrong thing.

- **Chrome that collapses on scroll** (iOS 26 tab bar) — half the captures lose
  the tab bar. Force it visible under `-screenshotMode`.
- **Off-screen lazy rows** — element queries fail before scrolling. Use
  `scrollTo`, never `element` + `swipeUp`.
- **Cards collapsed by default** — the shot shows an empty screen. Tap to expand
  before shooting.
- **Sheets that need dismissing** — prefer the close button by identifier, fall
  back to `swipeDown()`; a stuck sheet contaminates every later shot.
- **System permission alerts** — install a `UIInterruptionMonitor` with the
  accept-button label in *every* captured language, not just English.
- **Animations mid-flight** — `settle()` generously (3s+) after launching or
  after a screen with an intro animation.

## Re-verify after any UI change

Capture breaks silently: it exits 0 and writes the wrong screen. After UI work,
re-run and actually look at the PNGs before exporting.

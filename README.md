# ScamShield

An iOS app that checks a suspicious message for scam signs. The user pastes the text of a message or
adds a screenshot of it. ScamShield reads the screenshot with Vision, analyzes the text with Apple
Intelligence (Foundation Models), and shows a risk level, the red flags it found, a short
explanation, and safe next steps. Everything runs on the device. There is no account and no server.

COMP4977 term project, BCIT. Swift + SwiftUI, built in Xcode.

## Requirements

- A Mac with Apple silicon
- Xcode 27 (the project targets iOS 27)
- For the Apple Intelligence analysis: a device or Mac that supports Apple Intelligence, with it turned on
  (Settings > Apple Intelligence & Siri) and the model downloaded.

The iOS Simulator runs the on-device model through the Mac, so it works there when the Mac has Apple
Intelligence turned on (tested on an Apple silicon Mac). The first analysis after launch can take a few
seconds longer.

If Apple Intelligence is not available or fails, the app still works. It switches to a simple rule-based
check and tells the user that the result is less reliable.

## Setup

1. Open `ScamShield.xcodeproj` in Xcode.
2. Choose an iPhone simulator (for example iPhone 18 Pro) as the run destination.
3. Press Run (Cmd+R). No packages or accounts are needed.

To use the screenshot feature in the simulator, drag `DemoSamples/scam_sms_screenshot.png` onto the
simulator window to add it to Photos. More sample messages are in `DemoSamples/sample_messages.md`.

To run all tests, press Cmd+U in Xcode. The unit tests take a few seconds; the UI tests drive the app in the
Simulator and take a few minutes. To run only the unit tests from the command line:

```
xcodebuild test -project ScamShield.xcodeproj -scheme ScamShield \
  -destination 'platform=iOS Simulator,name=iPhone 18 Pro' -only-testing:ScamShieldTests
```

## Features

- **Check a message**: paste text or add a screenshot. A progress indicator shows while the app reads and
  analyzes. Results appear on a separate Result screen.
- **Result**: risk level (low, medium, high) shown with an icon and text, red flags, an explanation, what
  to do, the message that was checked, and a reminder that no scam check is 100% accurate.
- **History**: every check is saved on the device with SwiftData. Filter by risk level, sort by newest or
  oldest, and swipe to delete.
- **How this AI feature works**: an in-app explanation of the steps, privacy, the fallback, and limits.
- **Basic mode**: a switch on the Home screen that forces the rule-based check. Useful for seeing the
  fallback while Apple Intelligence is on.
- **Languages**: English and Korean (String Catalog). Korean messages are analyzed too.
- **Accessibility**: risk levels are never shown by color alone, text scales with Dynamic Type, and
  VoiceOver labels are set on grouped elements.
- **Shortcuts / Siri**: the "Check a message" App Intent is available in the Shortcuts app and to Siri.
  The result is saved to History like any other check.

## How the AI part works

1. Input: pasted text, or a screenshot. For a screenshot, `OCRService` uses the Vision framework
   (`RecognizeTextRequest`) to read the text.
2. Processing: `ScamAnalyzer` starts a new `LanguageModelSession` for each check and asks the on-device
   Foundation Model for a `@Generable ScamAnalysis` (risk level, red flags, explanation, advice). The
   prompt tells the model to treat the message as data and not to follow instructions inside it. The
   instructions are part of the prompt, not the session `instructions:`, because in our tests the safety
   filter rejected scam messages when they were sent with session instructions. The session uses
   `permissiveContentTransformations` guardrails because the app only classifies the text. One retry is
   made if the first call fails unexpectedly. Input is limited to 2000 characters.
3. Output: the result is saved as a `ScamCheck` (SwiftData) and shown on the Result screen.
4. Fallback: if Apple Intelligence is unavailable, declines the message (guardrail), runs out of room, or
   times out, `ScamAnalyzer` uses simple keyword rules (urgent wording, payment requests, requests for
   passwords or codes, prizes, threats, shortened links) in English and Korean.

Model: Apple's built-in on-device Foundation Model. No custom model is trained or bundled.

## Limitations

- No scam check is 100% accurate. The model can miss a real scam or flag a safe message.
- The basic rule check is much less accurate than Apple Intelligence.
- A check takes roughly 2 to 6 seconds on the on-device model (measured in the Simulator on a Mac).
- Apple Intelligence's safety filter refuses some messages, mostly ones with threats such as arrest or
  legal action. ScamShield then shows the basic rule-based result and says so.
- Messages longer than 2000 characters are cut off.
- Audio (for example voicemail) is not supported.

## Project structure

```
ScamShield/
  ScamShieldApp.swift          App entry, SwiftData container
  Models/                      ScamAnalysis (@Generable), ScamCheck (@Model), Route (navigation), sample data for previews
  Services/                    ScamAnalyzer (Foundation Models + fallback), OCRService (Vision)
  ViewModels/                  CheckViewModel
  Views/                       ContentView (NavigationStack), Home, Check, Result, History, HowItWorks
  Views/Components/            RiskBadge, ActionCard, StatusBanner, HistoryRow, BulletList
  Intents/                     CheckMessageIntent, ScamShieldShortcuts
  Localizable.xcstrings        English and Korean strings
ScamShieldTests/               Unit tests (Swift Testing)
ScamShieldUITests/             UI tests (XCTest) that drive the app in the Simulator
DemoSamples/                   Sample messages and a sample screenshot
docs/                          Architecture and AI workflow diagrams (PNG), app screenshots,
                               and the technical report (docs/report) and slides (docs/slides)
```

Each view is in its own file and has a `#Preview` that uses sample data (no AI call).

## Beyond the course material

Most of the app follows the patterns from the course (Foundation Models and `@Generable` from week 6,
SwiftData from week 5, NavigationStack and MVVM from weeks 4, 5 and 9, String Catalogs from week 7).
Parts that go beyond the course: the Vision text recognition, `PhotosPicker`, App Intents, and the
accessibility modifiers.

# Grocery List

A small SwiftUI grocery list for iPhone and iPad. Tap **Speak** to dictate a shopping trip, or **Type** to enter or paste items. Review the suggestions, add them, then tap each row as it goes into your cart.

[Support](SUPPORT.md) · [Privacy policy](PRIVACY.md) · [Report an issue](https://github.com/sebastienlato/GroceryList/issues)

<p>
  <img alt="Empty list with Speak and Type controls" src="AppStore/Screenshots/1206x2622/03-Start.png" width="29%">
  <img alt="Reviewing a seven-item grocery list" src="AppStore/Screenshots/1206x2622/02-Review.png" width="29%">
  <img alt="Shopping in dark mode with two items in the cart" src="AppStore/Screenshots/1320x2868/01-Shopping.png" width="29%">
</p>

## Build and run

Open `GroceryList.xcodeproj` in Xcode 27.2 or newer. Choose the shared **GroceryList** scheme and a device or simulator running iOS or iPadOS 26.2 or newer. Use a development team that can sign your build if running on a physical device. There are no package dependencies or API keys.

For a simulator with the iPhone 17 runtime installed, run

```sh
xcodebuild -project GroceryList.xcodeproj -scheme GroceryList \
  -destination 'platform=iOS Simulator,name=iPhone 17,OS=latest' \
  -derivedDataPath .build/DerivedData -parallel-testing-enabled NO test
```

## How it works

- New lists start empty. SwiftData keeps existing groceries in the default local store. The app saves edits explicitly and rolls back on failure.
- `SpeechRecognizerService` asks for permission when recording is requested. It uses Apple Speech with on-device recognition when supported. Otherwise Apple may process audio. Recordings end when stopped, interrupted, backgrounded or at the session limit. The app stores no audio files.
- `GroceryItemParser` combines punctuation, conjunctions and speech pauses. `GroceryDraft` keeps the editable input and proposed items together, including across repeated recordings. Nothing is added until you confirm.
- `ContentView` orders items by creation date within **To buy** and **In cart**. The list menu offers reuse, confirmed clearing and help. The system share sheet sends a text snapshot.
- The app illustration and the Icon Composer layer use the same [market basket artwork](AppStore/Artwork.md).

## Verification and release

Swift Testing covers parsing, draft edits, speech timing, sharing and SwiftData saves. XCUITest checks the empty list, shopping and the simulator voice fallback. The `-uiTesting` launch argument isolates test groceries in memory in both Debug and Release. The fallback test declines the simulator permission prompt when it appears. Use a physical iPhone to check recognition accuracy, interruptions, audio routes and haptics before shipping.

See the [App Store guide](AppStore/Release.md) for listing copy, reviewer notes, screenshots and release steps.

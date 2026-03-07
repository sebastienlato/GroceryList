# GroceryList

GroceryList is a small iPhone-first grocery list app built with SwiftUI and SwiftData. It keeps the core flow fast and local: add items, check them off while shopping, and clear the list when you're done.

## What The App Does

- Stores your grocery list locally on device with SwiftData
- Lets you add items manually or with Apple-native voice input
- Supports editing, deleting, and marking items complete
- Helps split spoken or typed multi-item phrases into separate grocery items
- Normalizes saved item names so the list stays clean and readable

## Key Features

- Manual add flow with a reusable add/edit sheet
- Voice-first add sheet using `Speech` and microphone access
- Multi-item parsing for:
  - commas
  - `and`
  - `&`
  - line breaks
  - live voice chunking during speech recognition
- Inline detected-items preview before saving multiple items
- Edit and delete with native swipe actions
- Completion toggle with active/completed ordering
- Clear List action with confirmation
- Lightweight accessibility and haptic feedback polish

## Tech Stack

- Swift
- SwiftUI
- SwiftData
- Speech
- AVFoundation

## Running The App

1. Open [GroceryList.xcodeproj](/Users/sebastienlato/XcodeProjects/GroceryList/GroceryList.xcodeproj) in Xcode.
2. Select the `GroceryList` scheme.
3. Choose an iPhone simulator or a real iPhone.
4. Build and run.

For command-line verification:

```sh
xcodebuild -project GroceryList.xcodeproj -scheme GroceryList -destination 'generic/platform=iOS' -derivedDataPath /tmp/GroceryListDerivedData CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO build
```

## Permissions

Voice input uses Apple's speech recognition and microphone APIs.

- The app requests speech recognition permission only when the user taps the voice card.
- The app requests microphone permission only when the user starts voice input.
- If either permission is denied, manual entry still works normally.

If you are testing voice input, a real device is recommended. Speech behavior in Simulator can be limited or inconsistent.

## Voice And Parsing Notes

Voice input is designed to stay user-controlled:

- recognized text fills the add field
- the user can edit the text before saving
- the app does not auto-insert raw speech directly into the list

When the app detects multiple likely items, it shows a preview before save. If the user taps `Add`, each detected item is saved as a separate grocery item.

## Accessibility

The current v1 includes:

- VoiceOver labels and hints for major actions
- accessible completion state for grocery items
- Dynamic Type-friendly SwiftUI layouts
- large tap targets for completion and voice capture

## Release Checklist

### Real-device QA

- Verify manual add, edit, delete, toggle complete, and clear list.
- Verify voice entry on a real iPhone.
- Verify multi-item detection for both typed and spoken input.
- Verify item normalization for manual and voice-created items.
- Verify haptics feel subtle and not repetitive.

### Permissions

- Test first-run speech permission prompt.
- Test first-run microphone permission prompt.
- Test denied speech permission fallback.
- Test denied microphone permission fallback.

### Accessibility

- Run through the main flow with VoiceOver enabled.
- Check Dynamic Type at larger sizes.
- Confirm swipe actions and completion status are announced clearly.

### TestFlight Prep

- Confirm app name, bundle identifier, and signing settings in Xcode.
- Verify permission copy is user-friendly.
- Capture App Store / TestFlight screenshots on a real device or simulator.
- Do one clean install test before upload.

## Project Structure

- [GroceryListApp.swift](/Users/sebastienlato/XcodeProjects/GroceryList/GroceryList/GroceryListApp.swift): app entry point and SwiftData container
- [GroceryItem.swift](/Users/sebastienlato/XcodeProjects/GroceryList/GroceryList/GroceryItem.swift): SwiftData grocery item model
- [ContentView.swift](/Users/sebastienlato/XcodeProjects/GroceryList/GroceryList/ContentView.swift): main list UI and add/edit sheet
- [SpeechRecognizerService.swift](/Users/sebastienlato/XcodeProjects/GroceryList/GroceryList/SpeechRecognizerService.swift): speech permissions and live voice chunking
- [GroceryItemParser.swift](/Users/sebastienlato/XcodeProjects/GroceryList/GroceryList/GroceryItemParser.swift): text and voice multi-item parsing
- [GroceryItemNormalizer.swift](/Users/sebastienlato/XcodeProjects/GroceryList/GroceryList/GroceryItemNormalizer.swift): item-name cleanup before save
- [HapticFeedback.swift](/Users/sebastienlato/XcodeProjects/GroceryList/GroceryList/HapticFeedback.swift): lightweight native haptics

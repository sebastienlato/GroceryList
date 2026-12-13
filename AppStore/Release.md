# Grocery List release guide

## Links for App Store Connect

- [Support URL](https://github.com/sebastienlato/GroceryList/blob/main/SUPPORT.md)
- [Privacy Policy URL](https://github.com/sebastienlato/GroceryList/blob/main/PRIVACY.md)
- [GitHub Issues](https://github.com/sebastienlato/GroceryList/issues)

## Version 1.0, build 2

The shared scheme passed 27 cases per simulator on an iPhone 17, an iPhone 18 Pro Max and a 13-inch iPad Pro running 27.2, with zero failures or skips. A fresh Release install opened with zero saved items. Live dictation and immediate restart were confirmed on a physical iPhone.

**Distribution signing is pending.** The development-signed Release archive passed local signature verification. The App Store export found no matching distribution profile for `com.lato.GroceryList`. Configure signing manually, validate the build in Xcode Organizer and complete the checklist below before submitting.

The support and privacy pages and GitHub Issues were accessible without signing in. GitHub Issues is the only support channel. Review [Apple’s Support URL requirements](https://developer.apple.com/help/app-store-connect/reference/app-information/platform-version-information/) for direct contact details before submission.

The screenshots below are opaque PNGs captured from the app with sample data. Upload the shopping screen first, followed by review and the starting screen.

| Device | Appearance | Files |
| --- | --- | --- |
| iPhone 17 / 18 Pro | Light | [1206 × 2622](Screenshots/1206x2622) |
| iPhone 18 Pro Max | Dark | [1320 × 2868](Screenshots/1320x2868) |
| iPad Pro 13-inch | Light | [2064 × 2752](Screenshots/2064x2752) |

## English listing draft

| Field | Copy |
| --- | --- |
| Name | Grocery List |
| Subtitle | Add groceries by voice |
| Primary category | Shopping |
| Keywords | checklist,shopping,dictation,pantry,supermarket,cart,market,errands,food,ingredients |
| Promotional text | Say “oat milk and coffee” in one go. Review both items, add them together and check them off as you shop. |

### Description

Open the fridge, tap the microphone and say what you’re running low on. Grocery List turns a spoken list into individual items you can check off at the store.

Review the items before adding them. Prefer to type? Enter one item or separate several with commas.

As you shop, check off what’s in your cart to see what’s left. Share a copy of the list with someone picking up groceries. When you get home, clear just the items you bought or reuse the whole list for your next trip.

Your list is saved on your device. No account is required. Voice input uses Apple speech recognition and may need an internet connection. You can always type and check off items offline.

### What’s New for an update

Start talking with one tap from your list. Check off groceries as you shop, clear only what you bought and reuse your list on the next trip.

### App Review notes

No sign-in or sample account is needed. On an English-language device, tap the microphone and allow speech recognition and microphone access. Say “oat milk and coffee” and tap Stop & review. Check the two items and add them. Check off one item and reopen the app to verify the list is saved. Sharing opens the system share sheet with a copy of the list.

Voice input uses Apple speech recognition. Availability depends on the device, language and network. To test without microphone access, enter “oat milk, coffee” manually and review the same two items.

## Before submission

- [ ] **Identify the release.** Confirm the signing team and app record for `com.lato.GroceryList`. Check [name availability and uniqueness](https://developer.apple.com/app-store/review/guidelines/#accurate-metadata) in App Store Connect before committing to the draft name. Use a matching version and a fresh build number. Omit What’s New on the first release. See [version fields](https://developer.apple.com/help/app-store-connect/reference/app-information/platform-version-information/).
- [ ] **Check support and privacy.** Test both URLs above signed out of GitHub and monitor GitHub Issues. Verify that support and the policy are easy to reach from the app, even with an empty list. Check [Apple’s review guidance](https://developer.apple.com/app-store/review/) and [guideline 5.1.1](https://developer.apple.com/app-store/review/guidelines/#privacy).
- [ ] **Verify privacy answers.** Compare the archive’s privacy report and actual data flows with [Apple’s disclosure guidance](https://developer.apple.com/app-store/app-privacy-details/). Device-only list storage and data collected solely by Apple are outside developer collection. Confirm whether the developer or any partner collects anything else before selecting Data Not Collected. Explain that [Apple speech recognition](https://developer.apple.com/documentation/speech/sfspeechrecognizer) can use Apple servers.
- [ ] **Test the release build.** On physical devices, test fresh install and upgrade with an existing list. Check both permission denials separately, Settings recovery, an interrupted recording, repeated dictation, offline typing, a large list, sharing, canceling a clear and reopening after edits. Verify the recording indicator, VoiceOver, large text, dark appearance and iPad window resizing.
- [ ] **Check screenshots against the final UI.** Show the app in use with fictional groceries. Provide opaque images for a medium Dynamic Island iPhone (e.g. 1206 × 2622) and a 13-inch iPad (e.g. 2064 × 2752). Check the large iPhone slot too (e.g. 1320 × 2868). Recheck [current screenshot sizes and deadlines](https://developer.apple.com/help/app-store-connect/reference/app-information/screenshot-specifications) when uploading.
- [ ] **Archive and validate.** Check [current SDK requirements](https://developer.apple.com/support/upcoming-requirements/), archive for iOS with distribution signing configured, validate in Xcode Organizer and [upload the build](https://developer.apple.com/help/app-store-connect/manage-builds/upload-builds/). Resolve processing warnings and test the candidate through TestFlight.
- [ ] **Finish the submission.** Complete [app and compliance details](https://developer.apple.com/help/app-store-connect/reference/app-information/app-and-compliance-information/) including age rating, rights and export answers. Check pricing, availability, agreements, copyright and App Review contacts. Select the tested build, confirm the release option and [submit for review](https://developer.apple.com/help/app-store-connect/manage-submissions-to-app-review/overview-of-submitting-for-review).

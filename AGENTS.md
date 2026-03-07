# AGENTS.md

## Project overview

This repository contains **GroceryList**, a simple and beautiful SwiftUI grocery list app for iPhone.

The app should let the user:

- add grocery items manually
- add grocery items with voice-to-text
- edit any item
- delete any item
- clear the full list at once

This project should feel:

- clean
- modern
- lightweight
- native to Apple platforms
- easy to use while shopping

## Product goals

1. Replace paper grocery lists with a simple app.
2. Make adding items extremely fast.
3. Support both manual input and voice input.
4. Keep the design polished without overcomplicating the UI.
5. Make the app reliable and easy to maintain.

## Technical direction

Unless explicitly changed, use these defaults:

- **Language:** Swift
- **UI framework:** SwiftUI
- **Architecture:** simple MVVM-style separation where useful
- **Persistence:** SwiftData for local persistence
- **Platform:** iPhone first
- **Minimum target:** use the default modern iOS target created by current Xcode unless the repo specifies otherwise
- **Testing:** add lightweight unit tests where practical
- **Style:** prefer native Apple APIs and native UI patterns

## Voice input direction

The app needs a voice-to-text flow powered by Apple-native capabilities.

Implementation guidance:

- prefer Apple-native speech recognition APIs
- keep the voice input experience simple: tap button, speak, insert recognized text into the add-item flow
- design for graceful fallback if advanced speech / intelligence features are unavailable
- do not block manual entry if voice input is unavailable
- request permissions only when needed
- handle denied permissions cleanly with user-friendly messaging

Do not invent server-side or third-party AI dependencies unless explicitly requested.

## Current feature scope

The initial version should support:

### Grocery items

Each grocery item should support:

- name
- optional note (only if it helps the UX and remains simple)
- created date or ordering metadata if needed internally
- completion state (recommended so users can mark items while shopping)

### Required actions

- add item manually
- add item by voice
- edit item
- delete single item
- delete all items with confirmation
- persist the list locally between launches

## UX principles

- keep the interface minimal and elegant
- optimize for one-handed use on iPhone
- avoid clutter
- use clear typography, spacing, and subtle color accents
- animations should be small and tasteful
- destructive actions must be confirmed when appropriate
- accessibility matters: support Dynamic Type, VoiceOver labels, and clear tap targets

## Design guidance

Prefer a UI with:

- one main grocery list screen
- a prominent add-item input area
- a visible voice input button
- swipe actions or context actions for edit/delete
- a clear “Clear List” action with confirmation
- empty state that feels friendly and polished

Avoid:

- unnecessary tabs
- feature bloat
- overly complex navigation
- too many colors or visual effects

## Repository expectations

When making changes:

- keep commits focused and small
- preserve buildability after each step
- do not rewrite large working sections without reason
- prefer incremental improvements over broad refactors
- explain major architectural decisions in the README if they affect future work

## Coding rules

- write clear, readable Swift
- prefer small reusable SwiftUI views when it improves clarity
- avoid premature abstraction
- avoid adding dependencies unless clearly justified
- keep naming simple and consistent
- use comments sparingly and only where they add real value
- remove dead code
- do not leave placeholder code unless clearly marked as TODO

## File organization

Prefer a structure similar to:

- `GroceryListApp.swift`
- `Models/`
- `Views/`
- `ViewModels/` (only if needed)
- `Services/` (for speech / permissions / persistence helpers if needed)
- `Resources/` or asset catalog updates as needed

If the generated Xcode project starts simpler, evolve it gradually rather than forcing structure too early.

## Safety and permissions

For microphone / speech usage:

- add the required Info.plist permission strings
- make all permission prompts understandable
- do not crash if permissions are denied
- provide graceful recovery paths

## Definition of done for early milestones

A task is considered complete when:

- the app builds
- the feature works in the simulator or on device as applicable
- the UI remains clean
- destructive actions are confirmed where needed
- no obviously unnecessary complexity was introduced

## How to collaborate in this repo

When asked to implement a feature:

1. inspect the current project structure
2. propose the smallest clean implementation
3. make the change
4. keep the app compiling
5. summarize what changed and any follow-up suggestions

## Near-term roadmap

1. Build the basic grocery list UI with local persistence.
2. Add manual add / edit / delete interactions.
3. Add clear-all-list action with confirmation.
4. Add voice-to-text item entry using Apple-native APIs.
5. Polish visuals, empty states, and accessibility.

## Important constraint

This app should stay intentionally small and focused.

Whenever there is a choice, prefer:

- simpler implementation
- native Apple experience
- maintainable code
- fast user flow

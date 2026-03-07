# GroceryList

A simple and beautiful SwiftUI grocery list app for iPhone.

## Why this app exists

Instead of carrying paper and a pen to the grocery store, this app makes it easy to keep a grocery list on your phone.

The goal is to make adding items fast and natural:

- type items manually
- add items with voice-to-text
- edit or delete items easily
- clear the whole list when the shopping trip is done

## Vision

GroceryList should feel like a small native Apple app:

- clean
- elegant
- fast
- distraction-free

It is intentionally focused on one core job: managing a grocery list well.

## Planned features

- Manual item entry
- Voice-to-text item entry using Apple-native speech capabilities
- Edit grocery items
- Delete individual items
- Clear the full list with confirmation
- Local persistence so the list is saved between launches
- Simple, polished SwiftUI design

## Tech stack

- **Swift**
- **SwiftUI**
- **SwiftData** for local persistence
- Apple-native speech / voice recognition APIs for voice input

## Project status

This project is being built step by step from a fresh Xcode project.

The expected workflow is:

1. Create a fresh Xcode app named **GroceryList**
2. Initialize a GitHub repository
3. Open the repo in Codex
4. Implement the app in small, clean milestones

## Initial product requirements

The app should allow the user to:

### Add items

The user can add a grocery item by:

- typing it manually
- speaking it through a voice-to-text flow

### Manage items

The user can:

- edit an existing item
- delete a single item
- optionally mark an item complete while shopping

### Clear the list

At the end of a shopping trip, the user should be able to clear the entire list at once instead of deleting items one by one.

## UX goals

- Native iPhone feel
- Minimal and beautiful layout
- Easy one-handed use
- Large, clear touch targets
- Friendly empty state
- Smooth but subtle animations
- Accessible text and controls

## Architecture direction

The project should stay small and maintainable.

Preferred approach:

- SwiftUI-first
- simple model layer
- local persistence
- lightweight separation of concerns
- avoid unnecessary dependencies

## Notes for development

- Prefer Apple-native APIs over third-party packages
- Keep the codebase easy to understand
- Build incrementally and keep the app working after each step
- Handle microphone / speech permissions gracefully
- Avoid feature creep

## Roadmap

### Milestone 1

- Basic list screen
- Add item manually
- Save items locally

### Milestone 2

- Edit item
- Delete item
- Clear all items with confirmation

### Milestone 3

- Voice-to-text input flow
- Permission handling
- Friendly fallback behavior

### Milestone 4

- UI polish
- Accessibility improvements
- Final cleanup

## Contributing

This repository is being developed with an AI-assisted workflow.  
Please keep changes focused, clean, and easy to review.

## License

Add a license if you want to make the repository public.

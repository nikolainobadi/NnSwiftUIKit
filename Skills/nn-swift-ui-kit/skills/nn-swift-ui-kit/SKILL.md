---
name: nn-swift-ui-kit
description: NnSwiftUIKit Swift API reference for reusable SwiftUI components, error handling, async actions, font customization, and view modifiers. USE WHEN implementing SwiftUI views using NnSwiftUIKit, adding error handling with NnErrorHandlingContext, using AsyncTryButton, configuring fonts with FontSizeProvider, applying NnSwiftUIKit view modifiers, using AccessibleItemInfo, SliderStepperView, or OptionalStepper.
user-invocable: true
---

# NnSwiftUIKit

Reusable SwiftUI components, view modifiers, and utilities for error handling, async operations, custom alerts, font customization, and UI utilities.

**Dependency:** `https://github.com/nikolainobadi/NnSwiftUIKit.git` from `5.1.0`
**Platforms:** iOS 17+ | macOS 27+ | watchOS 10+ | **Swift:** 6.4

This skill lives in the package repo it documents (`Skills/nn-swift-ui-kit/`), so the API and its
reference change in the same PR. Source of truth is `Sources/NnSwiftUIKit/`.

## Context Files

| File | Purpose | Load When |
|------|---------|-----------|
| `ErrorHandlingApi.md` | Error handling system, async action modifiers, alerts, accessibility types | Working with NnErrorHandlingContext, AsyncTryButton, alert modifiers, `AlertItem`, `.showingAlert(item:)`, `.showingError(error:)`, `.confirmationPrompt()`, `.alertPrompt()`, `.textFieldAlert()`, async action modifiers, AccessibleItemInfo |
| `AppearanceApi.md` | Font system, styling modifiers, gradient backgrounds, visual transforms | Configuring fonts, applying gradients, styling rows, using ToggleCheckboxStyle, unfold animations |
| `NavigationApi.md` | Navigation bar modifiers, tab item configuration, reorderable tabs (macOS), window close handling with `.onCloseButton(perform:)` (macOS), quit confirmation with `QuitController` (macOS), conditional view modifiers, gestures, custom views | Adding nav bar buttons, dismiss buttons, discard changes, configuring tabs with NnTabItem, drag-and-drop tab reordering on macOS, replacing what a window's close button or ⌘W does on macOS with `.onCloseButton(perform:)`, asking the user before a macOS app quits with `QuitController`, conditional rendering, SliderStepperView, OptionalStepper |

## Quick Reference

- **Error handling entry point**: Apply `.withNnErrorHandling()` at root, then use `AsyncTryButton` or async modifiers anywhere — errors auto-surface as alerts
- **Font system** — Use `.withFont()` on text. The default provider scales with screen size on iOS and uses fixed point sizes per text style on macOS and watchOS. Set `.fontConfiguration()` or `.fontSizeProvider()` at the root to customize appearance or sizing.
- **Async action modifiers**: `.throwingTask()`, `.tappable()`, `.delayedOnAppear()`, `.asyncOnSubmit()`, `.asyncHandleURL()`, `.asyncTapGesture()` all delegate to `NnErrorHandlingContext`
- **Alert modifiers**: `.singleFieldAlert()`, `.doubleFieldAlert()`, `.asyncAlert()` provide async alert flows with `AccessibleItemInfo` for button labels; `.showingAlert(item:)` presents a dismiss-only alert from an optional `AlertItem` and clears it on dismiss; `.confirmationPrompt()` builds a confirmation dialog from `ConfirmationChoice`/`ConfirmationCancel` values, and `.alertPrompt()` adds one text field bound to caller-owned text (so it can be filled in before presenting); both take a plain-`Bool` `isPresented` whose every dismissal runs the cancel action; `.textFieldAlert()` edits an optional item with a pre-fillable field, validation, and an optional destructive button, and clears the item on dismiss
- **Navigation**: `.withNavBarButton()`, `.withNavBarDismissButton()`, `.withDiscardChangesNavBarDismissButton()` compose a nav bar button chain
- **Custom views**: `SliderStepperView` for combined slider+stepper, `OptionalStepper` for optional Int binding (iOS only)
- **Tab bar**: Conform a model to `NnTabItem` and apply `.asTabItem(_:)`; on macOS, use `.reorderableTab(...)` + `TabEndDropZone` for drag-and-drop reordering
- **Window**: On macOS, `.onCloseButton(perform:)` runs an action instead of closing the window when the close button is clicked or ⌘W is pressed; use it once per window. `QuitController` asks the user before the app quits; return its `terminateReply()` from `applicationShouldTerminate(_:)`

## Examples

- "Add error handling to my SwiftUI view" -> Loads `ErrorHandlingApi.md`
- "Configure custom fonts for the app" -> Loads `AppearanceApi.md`
- "Add a save button to the navigation bar" -> Loads `NavigationApi.md`

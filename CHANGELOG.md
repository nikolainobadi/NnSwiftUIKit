# Changelog

All notable changes to NnSwiftUIKit will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [5.1.0] - 2026-12-23

### Added
- On macOS, `.onCloseButton(perform:)` runs an action instead of closing the window when its close button is clicked or ⌘W is pressed.
- On macOS, `QuitController` can ask the user to confirm before the app quits. The app decides when to ask and supplies the alert's text with `QuitConfirmation`, and `QuitTrigger` tells it whether the quit came from `quitFromCloseButton()`.
- Use `.confirmationPrompt(...)` for a confirmation dialog with configurable action and cancel buttons, including a default action for Return on iOS and macOS.
- Use `.alertPrompt(...)` for an alert with a prefillable text field and configurable confirm and cancel buttons.
- Use `.showingAlert(item:)` with an `AlertItem` to present a dismiss-only alert and clear the bound item on dismissal.
- Use `.textFieldAlert(...)` to edit a bound item with prefilled text, Save validation, and an optional destructive action. Dismissing the alert clears the item.

### Changed
- `.tappable(...)` now accepts an optional `tint` and uses the environment's `rowItemTint` for the chevron by default. Pass `tint: .primary` to keep the previous color.

### Fixed
- `.showingError(error:)` now uses the title and message supplied by `NnDisplayableError` and clears the bound error on dismissal.
- The loading indicator stays visible until all overlapping actions that request it finish.
- `.singleFieldAlert(...)` and `.doubleFieldAlert(...)` clear submitted text while saving and restore it after a failure if the fields are still empty. A slow save leaves new input intact.
- `.singleFieldAlert(...)` now honors `hideLoadingIndicator`.
- `ToggleCheckboxStyle` now displays the configured images for the on and off states.
- The custom `.withDiscardChangesNavBarDismissButton(...)` overload now honors an explicit toolbar placement.
- `.withSwipeDelete(skipConfirmation: true)` now deletes immediately when the swipe action is selected.
- On iOS, `.handlingVerticalPanGesture(...)` avoids registering duplicate recognizers on view updates and uses the latest swipe handler.

## [5.0.1] - 2026-12-13

### Fixed
- On macOS, text sized by `DefaultFontSizeProvider` now uses the standard macOS point sizes (for example, 13pt for `.body`) instead of rendering at less than 1pt.

## [5.0.0] - 2026-12-12

### Changed
- The package now requires Swift tools 6.4 or later. Update your Swift toolchain before upgrading. (breaking)
- The minimum macOS version increased from 13 to 27. Raise your macOS deployment target to 27 or later. (breaking)
- `NnErrorHandlingContext` now uses Swift Observation and no longer conforms to `ObservableObject`. In views that read the context directly, replace `@EnvironmentObject` with `@Environment(NnErrorHandlingContext.self)`. (breaking)

### Fixed
- Dismissing an error alert now clears it from `NnErrorHandlingContext`, restoring the default title and message.

## [4.2.4] - 2026-11-27

### Changed
- Renamed the API reference plugin and skill from `NnSwiftUIKit` to `nn-swift-ui-kit` and moved them to `Skills/nn-swift-ui-kit/`. Use `nn-swift-ui-kit` when invoking the skill.

## [4.2.3] - 2026-11-11

No user-facing changes.

## [4.2.2] - 2026-08-16
### Changed
- The API reference skill now lives in this repository at `Skills/NnSwiftUIKit/` and is published through the `nn-swift-skills` marketplace, so the public API and its documentation change in the same pull request. A CI check fails any pull request that changes the public API without updating `Skills/`

### Fixed
- README examples that no longer compiled against the current API: `disableButton(_:)` argument label and the non-existent `disabledOpacity` parameter, `NnTextLayout` cases (`multiLine(limit:)` and `singleLineAutoSize(minScale:)`), the removed `setCustomFont` modifier, toolbar placements (`.topBarLeading` / `.topBarTrailing` rather than `.leading` / `.trailing`), `withCustomNavBarButton` (which takes no action closure), `withEmptyListView`, `asyncOnChange(item:)`, `asyncOnSubmit`, and the argument order of `asyncConfirmation`
- README installation snippet pinned to `4.0.0`; now reflects the current release

## [4.2.1] - 2026-05-24
### Fixed
- Gate the `.keyboardShortcut(.defaultAction)` on alert buttons behind `#if !os(watchOS)` in AsyncAlert, ShowingAlert, and NnErrorHandlingContext modifiers, since `keyboardShortcut` is unavailable on watchOS and broke watchOS compilation after 4.2.0

## [4.2.0] - 2026-05-11
### Added
- TabItemViewModifier and NnTabItem protocol for consistent tab configuration via `.asTabItem(_:)` (applies Label, tag, and optional accessibility identifier)
- ReorderableTabViewModifier with `.reorderableTab(id:draggingTabId:reorderAnimation:onReorder:)` for drag-and-drop tab reordering on macOS, including live reorder during drag
- TabEndDropZone view providing a trailing drop target with insertion-cursor indicator for dropping tabs into the last position on macOS
- AsyncTryTapGestureViewModifier with `.asyncTapGesture(count:hideLoadingIndicator:action:)` for async, error-handled tap gestures routed through NnErrorHandlingContext

### Fixed
- Confirm/destructive buttons in AsyncAlert, ShowingAlert, and NnErrorHandlingContext alerts now use `.defaultAction` keyboard shortcut so Return triggers them

## [4.1.0] - 2026-02-05
### Added
- SliderStepperView for combining a Slider and Stepper bound to an integer value with customizable range, spacing, alignment, and labels
- SliderStepperRange configuration type for defining min/max values and step sizes

### Fixed
- Gate CustomViewNavBarButtonViewModifier to iOS only to prevent macOS compilation issues

## [4.0.1] - 2026-01-20
### Fixed
- Removed unnecessary `isActive` parameter in `CustomDiscardChangesViewModifier`.

## [4.0.0] - 2026-01-11
### Added
- watchOS 10 platform support
- NnTextLayout enum for unified text layout control (unlimited, multiline, singleLineAutoSize)
- EmptyListViewModifier for displaying empty state messages in lists
- DisableButtonViewModifier for consistent button disabled state styling
- CustomViewNavBarButtonViewModifier for adding custom views to navigation bar
- Haptic feedback support to AsyncTryButton (selection, impact, notification types)
- Legacy scaling option to DefaultFontSizeProvider for backwards compatibility
- watchOS-specific font size calculations in DefaultFontSizeProvider

### Changed
- Simplified CustomFontModifier API using NnTextLayout enum instead of separate lineLimit and minimumScaleFactor parameters
- Updated AsyncTryButton initializers to support optional haptic feedback
- Refactored UnfoldAnimationViewModifier to use NnTextLayout for layout behavior
- Enhanced DefaultFontSizeProvider with platform-specific font sizing for watchOS and macOS
- Improved DiscardChangesViewModifier implementation

### Removed
- NavStack view (deprecated in favor of SwiftUI's native NavigationStack)
- Showcase feature system (Highlight model, ShowcaseParentViewModifier, ShowcasedViewModifier, ReverseMaskViewModifier)
- Deprecated font modifier methods (setCustomFont variants with separate lineLimit parameters)

### Fixed
- Font size calculation accuracy in DefaultFontSizeProvider

## [3.1.0] - 2025-11-23
### Added
- ToggleCheckboxStyle for custom checkbox-styled toggles with configurable tint and images

## [3.0.0] - 2025-10-20
### Added
- Font customization system with FontSizeProvider protocol for dynamic font sizing
- FontConfiguration environment key for customizable font appearance defaults
- Environment keys for default colors: NavBarTextColor, RowItemTint, ShowingAlertButtonInfo
- UnfoldAnimation view modifier for animated content reveals
- ThrowingTask view modifier for async error handling
- OptionalStepper component for optional numeric value adjustments
- ActiveOnChanges navigation bar button modifier for state-driven navigation
- BindedNavigationDestination modifier for binding-based navigation
- ShowErrorAlert view modifier for displaying error messages
- AsyncConfirmationDialogue, AsyncOpenURL, and AsyncTryOnSubmit utility modifiers
- AccessibleLabelInfo helper for accessibility support

### Changed
- Refactored CustomFontModifier to use environment-based font configuration system
- Reorganized view modifiers into more logical directory structure
- Improved parameter formatting and inline documentation across all view modifiers
- Updated RowItem modifier parameter order for better consistency
- Replaced deprecated foregroundColor with foregroundStyle in navigation and row modifiers
- Moved alert-related modifiers to dedicated Alerts directory
- Moved async utility modifiers from ErrorHandling to Utility directory
- Updated DiscardChanges modifier with improved implementation
- Enhanced DeleteRow modifier with better accessibility support

### Removed
- EmptyOnDisappearField component (functionality integrated into field alert modifiers)
- NnSwiftUIKit+ViewExtensions.swift reference file
- Legacy error handling view modifiers replaced by new architecture
- Old NnAsyncTryButton and NnTryButton views (replaced by AsyncTryButton)
- Standalone error handler classes (NnLoadingHandler, NnSwiftUIErrorHandler)

### Fixed
- Accessibility identifier handling in DeleteRow modifier
- Memory leak in ShowcaseParent modifier when showcase finishes

## [2.0.1] - 2024-11-29
### Added
- Async navigation bar button modifier for error handling in navigation buttons
- Custom discard changes view modifier for form-based views
- NnAppVersionCache helper utility for displaying app version strings in applications

## [2.0.0] - 2024-10-29
### Added
- Item changed view modifier for observing item state changes
- Array extension helpers for common collection operations
- Inline documentation for all public view modifier extension methods
- Conditional optional view modifier
- Conditional view replacement modifier
- Async alert view modifier
- Showing alert view modifier (moved from Utility to Alerts)

### Changed
- Minimum iOS deployment target raised to iOS 16
- Reorganized public view modifiers for better discoverability
- Moved showing alert functionality from Utility to Alerts category

### Removed
- NnButtonRole (no longer needed)
- Custom alert view modifier (replaced by async alert modifier)
- Frame by screen percentage view modifier
- Unnecessary @available annotations after raising minimum iOS version

### Fixed
- Various typos in documentation and code comments

## [1.0.0] - 2024-08-10
### Added
- macOS 13 platform support
- AccessibleItemInfo for consistent accessibility across components
- Custom field alert view modifiers (single and double field variants)
- EmptyOnDisappearField for managing field state
- Async try on submit view modifier
- Device shake gesture view modifier
- Discard changes view modifier for unsaved changes handling
- Custom swipe action view modifier with accessibility support
- Pan gesture view modifier
- Accessibility identifier view modifier
- Gradient background view modifiers (linear and button gradients)
- Linear gradient text color view modifier
- Showing alert view modifier
- Date extension helpers
- String extension utilities
- Tint parameter to tappable and row item view modifiers
- Alignment options to row item and tappable view modifiers
- Cancel role to cancel button in custom alert
- Reference file (NnSwiftUIKit+ViewExtensions.swift) documenting all view extensions

### Changed
- Refactored custom font view modifier to support both iOS and macOS platforms
- NavStack modified to work on macOS
- Updated NavBarDismissButton and navigation bar view modifiers
- TextField behavior in EmptyOnDisappearField
- AccessibleLabelInfo renamed to AccessibleItemInfo
- DeleteRow view modifier now uses Label instead of Image for better UI testing support
- Refactored core extensions for better organization

### Removed
- AsyncTextFieldAlert view modifier (replaced by field alert modifiers)
- NnGradientType (superseded by new gradient system)

### Fixed
- Accessibility identifiers on field alerts
- Bug in custom view modifier implementation

## [0.9.4] - 2024-04-22
### Changed
- Tappable view modifier now includes tapIsActive parameter for conditional tap handling

## [0.9.3] - 2024-03-31
### Fixed
- ShowcaseParentViewModifier now properly resets currentHighlight when showcase finishes

## [0.9.2] - 2024-03-20
### Changed
- AsyncTextField view modifier now supports different keyboard types

## [0.9.1] - 2024-03-05
### Added
- isActive parameter to navigation bar button modifier for conditional button display

## [0.9.0] - 2024-02-27
### Added
- Showcase feature system for highlighting UI elements
- README documentation

## [0.8.0] - 2024-02-18
### Added
- Initial release of NnSwiftUIKit
- Core error handling system with NnErrorHandlingContext
- AsyncTryButton for async operations with error handling
- NnDisplayableError protocol for user-friendly error messages
- Loading view modifiers
- Basic navigation view modifiers
- Conditional display modifiers
- Custom font view modifier
- Row item styling
- Screen dimension extensions
- Core SwiftUI and UIKit extensions

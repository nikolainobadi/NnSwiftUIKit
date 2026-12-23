
# NnSwiftUIKit

![Swift](https://badgen.net/badge/swift/6.4%2B/purple)
![Platform](https://badgen.net/badge/platform/iOS%2017+%20%7C%20macOS%2027+%20%7C%20watchOS%2010+/blue)
![License](https://img.shields.io/badge/license-MIT-lightgrey)

NnSwiftUIKit is a comprehensive Swift package offering reusable SwiftUI components, view modifiers, and utilities for iOS (17+), macOS (27+), and watchOS (10+). The package focuses on error handling, async operations, custom alerts, font customization, and UI utilities designed to enhance your SwiftUI development experience.

## Table of Contents

- [Features](#features)
- [Installation](#installation)
- [Usage](#usage)
  - [Error Handling & Loading States](#error-handling--loading-states)
  - [Custom Alerts](#custom-alerts)
  - [Custom View Modifiers](#custom-view-modifiers)
  - [Navigation & Toolbar](#navigation--toolbar)
  - [Tab Bar Utilities](#tab-bar-utilities)
  - [Window Utilities](#window-utilities)
  - [List & Row Utilities](#list--row-utilities)
  - [Async Task Helpers](#async-task-helpers)
- [License](#license)

## Features
- **Error Handling & Loading States**:
  - **NnErrorHandlingContext**: A centralized context managing both error presentation and loading states.
  - **AsyncTryButton**: A button that seamlessly handles async throwing actions with automatic error handling, loading indicators, and optional haptic feedback.
  - **NnErrorAlert**: A simple alert structure that helps you present errors consistently.
  - **NnDisplayableError Protocol**: Conform errors to this protocol to provide custom titles and messages for alerts.
  - **Integrated Loading UI**: Automatic loading spinner with dimmed background during async operations.
  - **Custom Alerts**: Easily create custom alert dialogues with `AsyncConfirmationDialogueViewModifier`, `FieldAlertViewModifier`, and more.

- **Font Customization System**:
  - **NnTextLayout Enum**: Unified text layout control (unlimited, multiline with auto-sizing, or single-line auto-size).
  - **FontSizeProvider Protocol**: Define custom font sizing logic. `DefaultFontSizeProvider` scales with screen dimensions on iOS and uses fixed point sizes per text style on macOS and watchOS. On macOS, `.body` uses 13 points.
  - **FontConfiguration**: Set app-wide defaults for text colors and font names via environment.
  - **Flexible Font Modifiers**: Apply fonts with style-based or explicit sizing, with per-use overrides.
  - **Auto-sizing Support**: Automatic text scaling with configurable line limits and minimum scale factors via `NnTextLayout`.

- **Custom View Modifiers**:
  - **Async and Error Handling**: Handle on-appear actions, form submissions, tap gestures, and URL openings asynchronously with built-in error management.
  - **Styling Modifiers**: Modify your views with custom fonts, gradients, conditional layouts, and consistent disabled button states.
  - **List Utilities**: Empty state messages for lists, swipe-to-delete actions, and interactive row items.
  - **Navigation Enhancements**: Custom view navigation bar buttons, discard changes confirmations, and flexible toolbar button placement.

- **Tab Bar Utilities**:
  - **NnTabItem Protocol**: Conform any enum or struct to describe a tab once and apply it consistently via `.asTabItem(_:)`.
  - **Drag-and-Drop Tab Reordering (macOS)**: Use `.reorderableTab(...)` and `TabEndDropZone` together for animated, drag-driven tab reordering with a trailing drop target.

- **Window Utilities**:
  - **Custom Close Action (macOS)**: Use `.onCloseButton(perform:)` to run an action instead of closing the window when its close button is clicked or ⌘W is pressed.
  - **Quit Confirmation (macOS)**: Use `QuitController` to ask the user before the app quits, with your own rules and wording.

- **Utility Extensions**:
  - **String+Extensions**: String utilities like trimming extra whitespace and adding line breaks.
  - **Date+Extensions**: Simplified date creation.
  - **UIAlertController+Extensions**: Present an alert controller on the main thread.
  - **UIApplication+Extensions**: Find the top-most view controller from the app's root.

- **Gesture Handling**:
  - **DeviceShakeViewModifier**: Trigger actions on device shake events.
  - **PanGestureViewModifier**: Handle vertical pan gestures with custom actions.

## Installation

### Swift Packages
To integrate `NnSwiftUIKit` into your project, add it to your dependencies in your `Package.swift` file:

```swift
.package(url: "https://github.com/nikolainobadi/NnSwiftUIKit.git", from: "5.1.0")
```

## Usage
NnSwiftUIKit provides a robust toolkit for enhancing your SwiftUI apps. Below are examples of how to leverage some of its key components.


### Error Handling & Loading States
Easily handle error presentation and loading states with `AsyncTryButton` and `NnErrorHandlingContext`.

First, implement `NnDisplayableError` in your custom error types for better error messages:

```swift
struct MyError: NnDisplayableError {
    var title: String = "Error Title"
    var message: String = "Error message."
}
```

Then, add the error handling context to your view hierarchy (typically at the app or screen level):

```swift
struct YourApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .withNnErrorHandling(
                    accentColor: .white,      // Optional: loading spinner color
                    alertButtonText: "Okay"   // Optional: alert button text
                )
        }
    }
}
```

Now use `AsyncTryButton` anywhere in your view hierarchy to perform async throwing actions. Errors are automatically caught and displayed, a loading indicator appears during execution, and you can optionally trigger haptic feedback when the button is tapped:

```swift
AsyncTryButton(action: {
    try await someAsyncFunction()
}) {
    Text("Tap Me")
}

// With role and hide loading indicator option
AsyncTryButton(
    action: { try await deleteItem() },
    role: .destructive,
    hideLoadingIndicator: true  // Suppress loading spinner
) {
    Text("Delete")
}

// Trigger haptic feedback before the async action begins
AsyncTryButton(
    action: { try await archiveItem() },
    hapticFeedback: .impact(style: .medium)  // Available: .selection, .impact(style:), .notification(type:)
) {
    Text("Archive")
}

// Using notification-style haptics for success/error feedback
AsyncTryButton(
    action: { try await saveImportantData() },
    hapticFeedback: .notification(type: .success)
) {
    Text("Save")
}
```

The `NnErrorHandlingContext` is an `@Observable` class that is automatically injected via environment and manages:
- Loading state with a full-screen dimmed overlay and spinner that stays visible until all overlapping actions that show it have finished
- Error presentation via native SwiftUI alerts (dismissing the alert clears it from the context)
- Automatic error conversion from any thrown error to `NnErrorAlert`

To read the context directly, use `@Environment(NnErrorHandlingContext.self)` (it is no longer an `ObservableObject`, so `@EnvironmentObject` will not find it).

### Custom Alerts
Create alerts with fields or confirmations using provided view modifiers:

#### Double Field Alert
Set `hideLoadingIndicator: true` to suppress the loading overlay during submission. If submission throws, the alert restores the submitted values if both fields are still empty.

```swift
@State private var isAlertPresented = false

MyView()
    .doubleFieldAlert(
        "Enter your credentials",
        isPresented: $isAlertPresented,
        firstFieldInfo: .init(prompt: "Username"),
        secondFieldInfo: .init(prompt: "Password"),
        action: { username, password in
            // Handle inputs
        }
    )
```

#### Item Alert
Conform a type to `AlertItem` to show a dismiss-only alert whenever an optional value is set. Dismissing the alert sets the value back to `nil`.
```swift
struct SyncAlert: AlertItem {
    let id = UUID()
    let title: String
    let message: String
}

@State private var syncAlert: SyncAlert?

MyView()
    .showingAlert(item: $syncAlert)

// Set syncAlert = SyncAlert(title: "Sync Complete", message: "Everything is up to date.")
```

#### Confirmation Alert
```swift
@State private var isConfirmPresented = false

MyView()
    .asyncConfirmation(
        showingConfirmation: $isConfirmPresented,
        message: "Are you sure you want to delete this?",
        role: .destructive,
        buttonInfo: AccessibleItemInfo(prompt: "Delete"),
        action: {
            // Handle deletion
        }
    )
```

#### Confirmation Prompt
Pass the buttons as values, so you can build them conditionally. Compute `isPresented` from your state and clear that state in the cancel action. SwiftUI can also invoke the cancel action as it dismisses the dialog after a button press, so make it safe to call more than once. On iOS and macOS, `isDefault: true` assigns the Return shortcut to a button.
```swift
@State private var pendingFile: FileItem?

MyView()
    .confirmationPrompt(
        "Delete this file?",
        message: "This can't be undone.",
        isPresented: pendingFile != nil,
        choices: [
            ConfirmationChoice(title: "Move to Trash", role: .destructive, isDefault: true) {
                // Trash the file
                pendingFile = nil
            }
        ],
        cancel: ConfirmationCancel(title: "Keep", isDefault: false) {
            pendingFile = nil
        }
    )
```

#### Alert Prompt
An alert with one text field. You own the text binding, so you can fill the field in before the alert appears, for example a rename that opens on the current name. As with `confirmationPrompt`, compute `isPresented` from your state and use a cancel action that can safely clear that state again on dismissal.
```swift
@State private var renamingFile: FileItem?
@State private var renameText = ""

MyView()
    .alertPrompt(
        "Rename File",
        message: "Enter a new name.",
        isPresented: renamingFile != nil,
        field: AlertField(placeholder: "File name", text: $renameText),
        confirm: ConfirmationChoice(title: "Rename", role: nil, isDefault: true) {
            // Rename using renameText
            renamingFile = nil
        },
        cancel: ConfirmationCancel(title: "Cancel", isDefault: false) {
            renamingFile = nil
        }
    )

// Set renameText = file.name before setting renamingFile = file
```

#### Text Field Alert
Edit an optional item with one text field. The alert shows while the item is set and resets it to `nil` on dismissal. You own the text binding, so you can fill the field in first. Save is disabled while `isValid` returns `false`, and you can add a second, destructive button.
```swift
@State private var renamingFile: FileItem?
@State private var renameText = ""

MyView()
    .textFieldAlert(
        "Rename File",
        item: $renamingFile,
        text: $renameText,
        placeholder: { $0.name },
        isValid: { !$0.isEmpty },
        onSave: { file, newName in
            // Rename the file
        },
        secondaryInfo: .init(prompt: "Reset to Default"),
        onSecondary: { file in
            // Reset the name
        }
    )

// Set renameText = file.name before setting renamingFile = file
```

### Custom View Modifiers
#### Apply Gradient Background
```swift
MyView()
    .linearGradientBackground(
        LinearGradient(colors: [.blue, .purple], startPoint: .top, endPoint: .bottom),
        opacity: 0.8
    )
```

#### Disable Button Styling
Apply consistent disabled state styling to buttons. The modifier disables interaction and drops opacity to 50%:

```swift
Button("Submit") {
    submitForm()
}
.disableButton(!isFormValid)

Button("Continue") {
    proceed()
}
.disableButton(!canProceed)
```

#### Custom Font Application
Apply custom fonts with flexible sizing and appearance options using the unified `NnTextLayout` enum:

```swift
// Basic usage with style-based sizing (unlimited lines by default)
Text("Hello")
    .withFont(.headline, textColor: .blue)

// Specify detail vs non-detail fonts
Text("Title")
    .withFont(.title, isDetail: false)  // Uses bold font

Text("Subtitle")
    .withFont(.caption, isDetail: true)  // Uses detail font

// Multi-line text using NnTextLayout
Text("Long text that might wrap")
    .withFont(.body, layout: .multiLine(limit: 2))  // capped at 2 lines

// Single line that shrinks to fit
Text("This will shrink to fit")
    .withFont(.headline, layout: .singleLineAutoSize(minScale: 0.5))

// .autoSize is shorthand for .singleLineAutoSize(minScale: 0.5)
Text("This will shrink to fit")
    .withFont(.headline, layout: .autoSize)

// Unlimited lines (default behavior)
Text("This can be as many lines as needed")
    .withFont(.body, layout: .unlimited)

// Explicit font name, bypassing FontConfiguration's font names
Text("Custom")
    .withFont(.body, fontName: "Helvetica", layout: .multiLine(limit: 3))

// Set app-wide defaults via environment
ContentView()
    .fontConfiguration(FontConfiguration(
        textColor: .primary,
        detailFontName: "HelveticaNeue",
        nonDetailFontName: "HelveticaNeue-Bold"
    ))

// Custom font sizing logic
struct MyProvider: FontSizeProvider {
    func makeFontSize(_ style: Font.TextStyle, screenSize: CGSize) -> CGFloat {
        // Your custom logic here
        return screenSize.width * 0.05
    }
}

ContentView()
    .fontSizeProvider(MyProvider())
```

#### Device Shake Gesture
```swift
MyView()
    .onDeviceShake(
        isActive: true,
        action: {
            print("Device shaken!")
        }
    )
```

### Navigation & Toolbar
Add navigation bar buttons and handle dismissal with change detection:

```swift
// Add a navigation bar button
MyView()
    .withNavBarButton(
        placement: .topBarTrailing,
        buttonContent: .text("Save"),
        textColor: .blue,
        action: {
            try await saveChanges()
        }
    )

// Add a dismiss button with discard changes confirmation
struct EditView: View {
    @State private var item = Item()
    let originalItem: Item

    var body: some View {
        Form {
            // ... editing fields
        }
        .withDiscardChangesNavBarDismissButton(
            "Discard Changes?",
            message: "You have unsaved changes. Are you sure you want to discard them?",
            itemToModify: item,
            placement: .topBarLeading,
            dismissType: .cancel
        )
    }
}

// Using button content with images
MyView()
    .withNavBarButton(
        placement: .topBarTrailing,
        buttonContent: .image(.system("plus")),
        action: {
            try await addNewItem()
        }
    )

// Add custom views to navigation bar (e.g., complex button layouts, badges).
// The modifier places the view — supply your own button inside it if it should be tappable.
MyView()
    .withCustomNavBarButton(placement: .topBarTrailing) {
        AsyncTryButton {
            try await openNotifications()
        } label: {
            HStack {
                Image(systemName: "bell")
                if hasNotifications {
                    Circle()
                        .fill(.red)
                        .frame(width: 8, height: 8)
                }
            }
        }
    }
```

### Tab Bar Utilities
Describe tabs once with `NnTabItem`, then apply them to a `TabView` with `.asTabItem(_:)`:

```swift
enum AppTab: Int, NnTabItem {
    case home, library, settings

    var name: String {
        switch self {
        case .home: return "Home"
        case .library: return "Library"
        case .settings: return "Settings"
        }
    }

    var imageName: String {
        switch self {
        case .home: return "house"
        case .library: return "books.vertical"
        case .settings: return "gearshape"
        }
    }

    var tag: Int { rawValue }
}

struct RootView: View {
    @State private var selected: Int = 0

    var body: some View {
        TabView(selection: $selected) {
            HomeView().asTabItem(AppTab.home)
            LibraryView().asTabItem(AppTab.library)
            SettingsView().asTabItem(AppTab.settings)
        }
    }
}
```

On macOS, add drag-and-drop reordering to a custom tab bar using `.reorderableTab(...)` per row plus a `TabEndDropZone` at the trailing edge:

```swift
#if os(macOS)
struct CustomTabBar: View {
    @Binding var tabs: [TerminalTab]
    @State private var draggingTabId: UUID?

    var body: some View {
        HStack(spacing: 0) {
            ForEach(tabs) { tab in
                TabButton(tab: tab)
                    .reorderableTab(id: tab.id, draggingTabId: $draggingTabId) { draggedId, targetId in
                        reorder(draggedId: draggedId, targetId: targetId)
                    }
            }

            TabEndDropZone { draggedId in
                moveToEnd(draggedId: draggedId)
            }
        }
    }
}
#endif
```

### Window Utilities
On macOS, use `.onCloseButton(perform:)` to run an action instead of closing the window when its close button is clicked or ⌘W is pressed. For example, quit the app when its main window is closed:

```swift
#if os(macOS)
Window("My App", id: "main") {
    ContentView()
        .onCloseButton {
            NSApplication.shared.terminate(nil)
        }
}
#endif
```

Use it once per window and keep the window’s close button enabled. To close the window from the action, call `NSWindow.close()`, because `performClose(_:)` runs the action again. The modifier bypasses the window delegate’s `windowShouldClose(_:)` callback.

To ask the user before the app quits, create a `QuitController` and return its `terminateReply()` from `applicationShouldTerminate(_:)`. Its closure returns the confirmation to show, or nil to quit without asking. This app asks when its window is closed, but not on ⌘Q:

```swift
#if os(macOS)
final class AppDelegate: NSObject, NSApplicationDelegate {
    var quitController: QuitController?

    func applicationShouldTerminate(_ sender: NSApplication) -> NSApplication.TerminateReply {
        quitController?.terminateReply() ?? .terminateNow
    }
}

struct MyApp: App {
    @NSApplicationDelegateAdaptor private var appDelegate: AppDelegate

    private let quitController: QuitController

    init() {
        let quitController = QuitController { trigger in
            guard trigger == .closeButton else { return nil }

            return .init(title: "Quit My App?", message: "Closing this window quits My App.")
        }

        self.quitController = quitController
        appDelegate.quitController = quitController
    }

    var body: some Scene {
        Window("My App", id: "main") {
            ContentView()
                .onCloseButton(perform: quitController.quitFromCloseButton)
        }
    }
}
#endif
```

The `.quitCommand` trigger covers ⌘Q, the app menu, the Dock, logging out and shutting down, so a confirmation for it can hold up a logout.

### List & Row Utilities
Create interactive list rows with tappable actions, swipe-to-delete, and empty state handling:

Omit `tint` on `.tappable` to inherit the chevron color set by `.rowItemTint(_:)` on the enclosing view.

```swift
// Display empty state view when list is empty
List {
    ForEach(items) { item in
        ItemRow(item: item)
    }
}
.withEmptyListView(
    title: "No Items",
    message: "No items found",
    systemImage: "tray",   // optional, defaults to "tray"
    listEmpty: items.isEmpty
)

// Basic row item with chevron
Text("Settings")
    .asRowItem(
        withChevron: true,
        maxWidth: .infinity,
        alignment: .leading,
        tint: .blue
    )

// Tappable row with async action
Text("Account Details")
    .tappable(
        tapIsActive: true,
        withChevron: true,
        tint: .blue,
        onTapGesture: {
            try await loadAccountDetails()
        }
    )

// Swipe to delete with confirmation
ForEach(items) { item in
    ItemRow(item: item)
        .withSwipeDelete(
            message: "Delete this item?",
            swipeButtonTint: .red,
            swipeButtonRole: .destructive,
            delete: {
                try await deleteItem(item)
            }
        )
}

// Skip confirmation for immediate delete
ItemRow(item: item)
    .withSwipeDelete(
        skipConfirmation: true,
        delete: {
            try await deleteItem(item)
        }
    )
```

### Async Task Helpers
Execute async tasks on view lifecycle events:

```swift
// Run async task when view appears
MyView()
    .throwingTask {
        try await loadInitialData()
    }

// Run task only once (persists across view reappears)
MyView()
    .throwingTask(onlyPerformOnce: true) {
        try await performOneTimeSetup()
    }

// Hide loading indicator during task
MyView()
    .throwingTask(hideLoadingIndicator: true) {
        try await refreshData()
    }

// Async action when an optional value becomes non-nil (iOS only).
// The closure receives the unwrapped value; changes to nil produce no action.
MyView()
    .asyncOnChange(item: selectedCategory) { category in
        try await loadItems(for: category)
    }

// Async form submission
Form {
    // ... form fields
}
.asyncOnSubmit {
    try await submitForm()
}

// Async tap gesture with error handling — useful for whole-row taps
// where wrapping the row in a Button would conflict with nested buttons.
HStack {
    Text("Open Item")
    Spacer()
    Button("More") { /* ... */ }
}
.contentShape(.rect)
.asyncTapGesture(hideLoadingIndicator: true) {
    try await openItem()
}
```

## License
NnSwiftUIKit is available under the MIT license. See the LICENSE file for more info.

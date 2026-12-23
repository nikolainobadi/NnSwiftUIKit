# Error Handling API

The async error handling system, alert modifiers, and accessibility types. Built around `NnErrorHandlingContext` which manages loading state and error presentation for the entire view hierarchy.

---

## Protocol: NnDisplayableError

User-facing error protocol providing title and message for alert display. Errors conforming to this protocol surface their custom `title` and `message` in error alerts. Non-conforming errors fall back to `"Error"` and `localizedDescription`.

```swift
public protocol NnDisplayableError: Error {
    var title: String { get }  // Default: "Error"
    var message: String { get }
}
```

### Usage Example

```swift
enum MyError: NnDisplayableError {
    case notFound
    var message: String { "The item could not be found." }
    // title defaults to "Error" via default implementation
}
```

---

## Class: NnErrorHandlingContext

`@MainActor` `@Observable` class that manages global error and loading state. Created automatically by `.withNnErrorHandling()`. All async action modifiers and `AsyncTryButton` delegate to this context's `performAction` method.

```swift
@MainActor
@Observable
public final class NnErrorHandlingContext
```

Use `performAction` to run custom actions through the injected context. The loading and alert properties are internal to NnSwiftUIKit. The modifier presents an alert while `currentAlert` is non-nil and clears it on dismissal.

### Methods

| Method | Returns | Description |
|--------|---------|-------------|
| `performAction(hideLoadingIndicator: Bool, action: @escaping () async throws -> Void)` | `Void` | Wraps an async throwing action with loading state and error presentation |

### Internal Flow

1. Counts the action as loading (unless `hideLoadingIndicator` is true). `isLoading` is true while at least one counted action is running
2. Spawns a `Task` on `@MainActor`, awaits the action
3. On throw: creates `NnErrorAlert` from the error and stores it in `currentAlert`, which presents the alert
4. Stops counting the action after completion, regardless of success/failure. When actions overlap, the loading indicator stays visible until the last counted one finishes
5. When the user dismisses the alert, `currentAlert` is cleared

If the thrown error conforms to `NnDisplayableError`, the alert uses `error.title` and `error.message`. Otherwise falls back to `"Error"` / `error.localizedDescription`.

### Usage Example

```swift
// Applied at app/screen root — injects context into environment
ContentView()
    .withNnErrorHandling(accentColor: .blue, alertButtonText: "Okay")
```

### Migration from 4.x

`NnErrorHandlingContext` is no longer an `ObservableObject`. Code that reads it directly must switch from `@EnvironmentObject` to the Observation environment:

```swift
// Before (4.x)
@EnvironmentObject private var context: NnErrorHandlingContext

// After
@Environment(NnErrorHandlingContext.self) private var context
```

---

## Struct: AsyncTryButton\<Label: View\>

SwiftUI button that wraps async throwing actions with automatic error handling. Reads `NnErrorHandlingContext` from the environment. Requires `.withNnErrorHandling()` ancestor.

```swift
public struct AsyncTryButton<Label: View>: View
```

### Initialization

| Initializer | Description |
|-------------|-------------|
| `init(action:role:hideLoadingIndicator:hapticFeedback:label:)` | Primary initializer with ViewBuilder label |
| `init(_ titleKey:role:hideLoadingIndicator:hapticFeedback:action:)` | Convenience with `LocalizedStringKey` (where `Label == Text`) |
| `init(_ title:role:hideLoadingIndicator:hapticFeedback:action:)` | Convenience with `StringProtocol` (where `Label == Text`) |

### Nested Types

**`HapticFeedback`** — `case selection`, `case impact(style: ImpactStyle)`, `case notification(type: NotificationType)`

**`ImpactStyle`** — `case light`, `medium`, `heavy`, `soft`, `rigid`

**`NotificationType`** — `case success`, `warning`, `error`

### Behavioral Notes

- Haptics fire **before** the async action executes (even if the action will throw)
- Haptics are silently no-ops on macOS (entire implementation gated by `#if os(iOS)`)

### Usage Example

```swift
AsyncTryButton("Save", hapticFeedback: .notification(type: .success)) {
    try await saveData()
}

AsyncTryButton(action: { try await deleteItem() }, role: .destructive) {
    Label("Delete", systemImage: "trash")
}
```

---

## Struct: AccessibleItemInfo

Carries a user-facing prompt string and optional accessibility identifier. Used throughout alert and action modifiers for button labels.

```swift
public struct AccessibleItemInfo: Sendable {
    public let prompt: String
    public let accessibilityId: String?
    public init(prompt: String, accessibilityId: String? = nil)
}
```

### Usage Example

```swift
AccessibleItemInfo(prompt: "Save", accessibilityId: "saveButton")
AccessibleItemInfo(prompt: "Cancel") // no accessibility ID
```

---

## Struct: AccessibleLabelInfo

Extends `AccessibleItemInfo` with a system image name. Used for swipe action buttons that need both text and an icon.

```swift
public struct AccessibleLabelInfo {
    public let text: String
    public let systemImage: String
    public let accessibilityId: String?
    public init(text: String, systemImage: String, accessibilityId: String? = nil)
}
```

### Usage Example

```swift
AccessibleLabelInfo(text: "Delete", systemImage: "trash", accessibilityId: "deleteSwipe")
```

---

## View Modifier: `.withNnErrorHandling(accentColor:alertButtonText:)`

Root-level modifier that creates and injects `NnErrorHandlingContext` into the environment. Overlays a loading spinner (3x `ProgressView` over 50% opacity background) when loading, and presents error alerts automatically.

```swift
func withNnErrorHandling(accentColor: Color = .white, alertButtonText: String = "Okay") -> some View
```

**Must be applied before** any `AsyncTryButton` or async action modifiers in the view hierarchy.

---

## Alert Modifiers

`.asyncAlert()`, `.singleFieldAlert()`, and `.doubleFieldAlert()` require a `.withNnErrorHandling()` ancestor. They bind Return to the async action. Both `.showingAlert()` overloads, `.showingError(error:)`, and the error alert raised by `.withNnErrorHandling()` bind Return to their dismiss button. The prompts below have their own shortcut rules. All of these explicit Return shortcuts are omitted on watchOS.

### `.asyncAlert(_:isPresented:buttonInfo:cancelInfo:hideLoadingIndicator:action:cancelAction:alertView:)`

Presents an alert with an async action button and optional custom alert view content.

```swift
func asyncAlert<AlertView: View>(
    _ message: String,
    isPresented: Binding<Bool>,
    buttonInfo: AccessibleItemInfo? = nil,    // default: "Save"
    cancelInfo: AccessibleItemInfo? = nil,    // default: "Cancel"
    hideLoadingIndicator: Bool = false,
    action: @escaping () async throws -> Void,
    cancelAction: @escaping () -> Void = { },
    @ViewBuilder alertView: @escaping () -> AlertView
) -> some View
```

**Note:** The action button is always rendered with `.destructive` role (hard-coded). There is no parameter to override this.

### `.singleFieldAlert(_:isPresented:fieldInfo:buttonInfo:cancelInfo:hideLoadingIndicator:action:)`

Alert with a single text field. The action receives the field text.

```swift
func singleFieldAlert(
    _ message: String,
    isPresented: Binding<Bool>,
    fieldInfo: AccessibleItemInfo,
    buttonInfo: AccessibleItemInfo? = nil,
    cancelInfo: AccessibleItemInfo? = nil,
    hideLoadingIndicator: Bool = false,
    action: @escaping (String) async throws -> Void
) -> some View
```

The field clears when the cancel button runs and before the save awaits the action. If the action throws, the submitted text is restored only if the field is still empty at that point. Set `hideLoadingIndicator: true` to suppress the loading overlay during the save.

### `.doubleFieldAlert(_:isPresented:firstFieldInfo:secondFieldInfo:buttonInfo:cancelInfo:hideLoadingIndicator:action:)`

Alert with two text fields. Both fields clear when the cancel button runs and before the save awaits the action. If the action throws, the submitted text is restored only if both fields are empty at that point.

```swift
func doubleFieldAlert(
    _ message: String,
    isPresented: Binding<Bool>,
    firstFieldInfo: AccessibleItemInfo,
    secondFieldInfo: AccessibleItemInfo,
    buttonInfo: AccessibleItemInfo? = nil,
    cancelInfo: AccessibleItemInfo? = nil,
    hideLoadingIndicator: Bool = false,
    action: @escaping (String, String) async throws -> Void
) -> some View
```

### `.showingAlert(_:message:cancelInfo:isPresented:finished:)`

Simple non-async alert with a dismiss button. Button label resolves: explicit `cancelInfo` > `\.showingAlertButtonInfo` environment > `"Okay"`.

```swift
func showingAlert(
    _ title: String,
    message: String,
    cancelInfo: AccessibleItemInfo? = nil,
    isPresented: Binding<Bool>,
    finished: (() -> Void)? = nil
) -> some View
```

### `.showingAlert(item:cancelInfo:)`

Dismiss-only alert driven by an optional `AlertItem`. Presents while `item` is non-nil, and resets it to `nil` on dismiss. The button label resolves as in `.showingAlert(_:message:...)` above.

```swift
public protocol AlertItem: Identifiable, Sendable {
    var title: String { get }
    var message: String { get }
}

func showingAlert<Item: AlertItem>(
    item: Binding<Item?>,
    cancelInfo: AccessibleItemInfo? = nil
) -> some View
```

```swift
struct SyncAlert: AlertItem {
    let id = UUID()
    let title: String
    let message: String
}

@State private var syncAlert: SyncAlert?

MyView()
    .showingAlert(item: $syncAlert)
```

### `.showingError(error:)`

Presents a dismiss-only alert while an `Error?` binding is non-nil, and resets the binding to `nil` on dismiss. An `NnDisplayableError` supplies the alert's `title` and `message`. Any other error is titled "Error" and shows its `localizedDescription`. Doesn't need `.withNnErrorHandling()`.

```swift
func showingError(error: Binding<Error?>) -> some View
```

### `.confirmationPrompt(_:message:isPresented:choices:cancel:)`

A titled confirmation dialog (`.confirmationDialog` with `titleVisibility: .visible`) whose buttons are passed as values, so a caller can build them conditionally without repeating the dialog scaffolding. Not async, and not routed through `NnErrorHandlingContext`.

```swift
func confirmationPrompt(
    _ title: String,
    message: String,
    isPresented: Bool,
    choices: [ConfirmationChoice],
    cancel: ConfirmationCancel
) -> some View
```

- `title`: always shown. `message`: shown below the title.
- `choices`: action buttons, shown in order.
- `cancel`: the single `.cancel`-role button.

**Derive the plain `Bool` `isPresented` from the triggering state**, such as `pendingFile != nil`. The Cancel button calls `cancel.action` directly, and SwiftUI dismissal also calls it, including after a choice. Use a repeatable cleanup action such as clearing the pending item.

**Return key** — Set `isDefault: true` on at most one choice or on the cancel button to give it `.keyboardShortcut(.defaultAction)`. The shortcut is omitted on watchOS.

```swift
@State private var pendingFile: FileItem?

MyView()
    .confirmationPrompt(
        "Delete \(pendingFile?.name ?? "")?",
        message: "This can't be undone.",
        isPresented: pendingFile != nil,
        choices: [
            ConfirmationChoice(title: "Move to Trash", role: .destructive, isDefault: true) {
                trash(pendingFile); pendingFile = nil
            },
            ConfirmationChoice(title: "Delete Permanently", role: .destructive, isDefault: false) {
                delete(pendingFile); pendingFile = nil
            }
        ],
        cancel: ConfirmationCancel(title: "Keep", isDefault: false) { pendingFile = nil }
    )
```

### Struct: ConfirmationChoice

One action button in a `confirmationPrompt`, or the confirm button in an `alertPrompt`. `isDefault` binds Return to it, e.g. to preselect the choice matching a saved preference.

```swift
public struct ConfirmationChoice {
    public init(title: String, role: ButtonRole?, isDefault: Bool, action: @escaping () -> Void)
}
```

### Struct: ConfirmationCancel

The dismissing button in a `confirmationPrompt` or `alertPrompt`. The modifier gives it the `.cancel` role so SwiftUI can dismiss with Escape. Its action also handles dismissal, so keep any cleanup safe to repeat.

```swift
public struct ConfirmationCancel {
    public init(title: String, isDefault: Bool, action: @escaping () -> Void)
}
```

### `.alertPrompt(_:message:isPresented:field:confirm:cancel:)`

A titled alert with one text field, a confirm button, and a cancel button. Not async, and not routed through `NnErrorHandlingContext`.

```swift
func alertPrompt(
    _ title: String,
    message: String,
    isPresented: Bool,
    field: AlertField,
    confirm: ConfirmationChoice,
    cancel: ConfirmationCancel
) -> some View
```

**How it differs from `.singleFieldAlert`:**
- The caller owns the text binding (through `AlertField`), so the field can be filled in before the alert appears, e.g. a rename that opens on the current name. `.singleFieldAlert` keeps its own field state and opens empty, unless the last action failed, in which case the submitted text is restored.
- The confirm action is synchronous and reads the caller's binding. Nothing is passed to it.
- `confirm.role` is the caller's choice (often `nil`). It is not forced to `.destructive`.

**`isPresented` is a plain `Bool`** and follows the same dismissal contract as `.confirmationPrompt()`. Use `cancel.action` to clear the triggering state, including when the alert dismisses after confirmation.

**Return key:** same as `confirmationPrompt`. Only a button with `isDefault: true` gets `.keyboardShortcut(.defaultAction)`, and the shortcut is compiled out on watchOS.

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
            rename(renamingFile, to: renameText); renamingFile = nil
        },
        cancel: ConfirmationCancel(title: "Cancel", isDefault: false) { renamingFile = nil }
    )

// Seed the field before presenting:
func beginRename(_ file: FileItem) {
    renameText = file.name
    renamingFile = file
}
```

### Struct: AlertField

The text field in an `alertPrompt`. The binding stays with the caller, so the field can be filled in before the alert is presented and read after the user confirms.

```swift
public struct AlertField {
    public init(placeholder: String, text: Binding<String>)
}
```

### `.textFieldAlert(_:message:item:text:placeholder:disableAutocorrection:isValid:saveInfo:cancelInfo:onSave:secondaryInfo:onSecondary:)`

Alert with one text field for editing an optional item. Presents while `item` is non-nil, and resets it to `nil` on every dismissal. Not async, and not routed through `NnErrorHandlingContext`.

```swift
func textFieldAlert<Item>(
    _ title: String,
    message: String? = nil,
    item: Binding<Item?>,
    text: Binding<String>,
    placeholder: @escaping (Item) -> String,
    disableAutocorrection: Bool = false,
    isValid: @escaping (String) -> Bool = { _ in true },
    saveInfo: AccessibleItemInfo = .init(prompt: "Save"),
    cancelInfo: AccessibleItemInfo = .init(prompt: "Cancel"),
    onSave: @escaping (Item, String) -> Void,
    secondaryInfo: AccessibleItemInfo? = nil,
    onSecondary: ((Item) -> Void)? = nil
) -> some View
```

- `Item` has no protocol requirements.
- `text`: owned by the caller. Set it before setting `item` to pre-fill the field. The modifier never clears it.
- `isValid`: the save button is disabled while this returns `false`.
- `onSave` and `onSecondary`: receive the presented item, so they don't need to read or clear the `item` binding.
- `secondaryInfo` and `onSecondary`: add a destructive button. It appears only when both are non-nil.

**Return key:** no button gets `.keyboardShortcut(.defaultAction)`.

**Choosing a one-field alert:**
- `.textFieldAlert`: edits an optional item, with validation or a second action.
- `.singleFieldAlert`: runs an `async throws` action with error handling and a loading overlay by default. The modifier owns the field text.
- `.alertPrompt`: presentation is a plain `Bool`, and the caller sets the confirm button's role and Return key. It has no validation or second action.

```swift
@State private var renamingFile: FileItem?
@State private var renameText = ""

MyView()
    .textFieldAlert(
        "Rename File",
        message: "The name can't be empty.",
        item: $renamingFile,
        text: $renameText,
        placeholder: { $0.name },
        isValid: { !$0.isEmpty },
        onSave: { file, newName in rename(file, to: newName) },
        secondaryInfo: .init(prompt: "Reset to Default"),
        onSecondary: { file in resetName(of: file) }
    )

// Seed the field before presenting:
func beginRename(_ file: FileItem) {
    renameText = file.name
    renamingFile = file
}
```

---

## Async Action Modifiers

All require `.withNnErrorHandling()` ancestor. All delegate to `NnErrorHandlingContext.performAction`.

### `.throwingTask(hideLoadingIndicator:onlyPerformOnce:perform:)`

Runs an async throwing action on view appear. Default `hideLoadingIndicator` is `true` (unlike other modifiers which default to `false`).

```swift
func throwingTask(
    hideLoadingIndicator: Bool = true,
    onlyPerformOnce: Bool = false,
    perform action: @escaping () async throws -> Void
) -> some View
```

### `.delayedOnAppear(seconds:hideLoadingIndicator:perform:)`

Runs an async action after a delay. **Warning:** If the task is cancelled during sleep, the action still fires immediately (sleep cancellation is silently swallowed via `try?`).

```swift
func delayedOnAppear(
    seconds: Double,
    hideLoadingIndicator: Bool = true,
    perform action: @escaping () async throws -> Void
) -> some View
```

### `.tappable(tapIsActive:withChevron:maxWidth:tint:alignment:hideLoadingIndicator:onTapGesture:)`

Makes a view tappable with an async throwing action. Internally applies `.asRowItem()` for layout.

```swift
func tappable(
    tapIsActive: Bool = true,
    withChevron: Bool = false,
    maxWidth: CGFloat = .infinity,
    tint: Color? = nil, // falls back to \.rowItemTint environment
    alignment: Alignment = .leading,
    hideLoadingIndicator: Bool = false,
    onTapGesture: @escaping () async throws -> Void
) -> some View
```

### `.asyncOnSubmit(submitLabel:hideLoadingIndicator:action:)`

Async action on keyboard submit.

```swift
func asyncOnSubmit(
    submitLabel: SubmitLabel = .done,
    hideLoadingIndicator: Bool = false,
    action: @escaping () async throws -> Void
) -> some View
```

### `.asyncTapGesture(count:hideLoadingIndicator:action:)`

Async, error-handled tap gesture. Routes through `NnErrorHandlingContext.performAction`. Use this for whole-row taps where wrapping the row in a `Button`/`AsyncTryButton` would conflict with nested controls (e.g. a list row that contains its own close button).

```swift
func asyncTapGesture(
    count: Int = 1,
    hideLoadingIndicator: Bool = false,
    action: @escaping () async throws -> Void
) -> some View
```

**vs `.tappable()`** — `.tappable()` also styles the row (chevron, tint, alignment); `.asyncTapGesture()` is gesture-only. Reach for `.asyncTapGesture()` when you've already styled the row yourself and just need the tap behavior with error handling.

### `.asyncHandleURL(hideLoadingIndicator:asyncAction:)`

Async handler for opened URLs.

```swift
func asyncHandleURL(
    hideLoadingIndicator: Bool = false,
    asyncAction: @escaping (URL) async throws -> Void
) -> some View
```

### `.asyncOnChange(item:initial:hideLoadingIndicator:action:)` — iOS only

Fires async action when an optional value changes to non-nil. Changes to `nil` are observed but produce no action.

```swift
func asyncOnChange<Item: Equatable & Sendable>(
    item: Item?,
    initial: Bool = false,
    hideLoadingIndicator: Bool = false,
    action: @escaping (Item) async throws -> Void
) -> some View
```

### `.asyncConfirmation(showingConfirmation:isActive:message:role:buttonInfo:action:)`

Confirmation dialog with async action.

```swift
func asyncConfirmation(
    showingConfirmation: Binding<Bool>,
    isActive: Bool = true,
    message: String,
    role: ButtonRole? = nil,
    buttonInfo: AccessibleItemInfo,
    action: @escaping () async throws -> Void
) -> some View
```

### `.withSwipeDelete(message:isActive:skipConfirmation:swipeButtonTint:swipeButtonRole:swipeButtonInfo:alertButtonInfo:delete:)`

Swipe-to-delete with confirmation dialog. Uses both `AccessibleLabelInfo` (swipe button) and `AccessibleItemInfo` (alert button).

Keep the active row under `.withNnErrorHandling()` in either mode. By default, tapping the swipe button opens the confirmation dialog without showing a loading overlay. The overlay appears while the confirmed delete runs. With `skipConfirmation: true`, tapping the swipe button runs `delete` with the overlay and bypasses the dialog and its settings (`message`, `swipeButtonRole`, and `alertButtonInfo`).

```swift
func withSwipeDelete(
    message: String = "Are you sure you want to delete this item?",
    isActive: Bool = true,
    skipConfirmation: Bool = false,
    swipeButtonTint: Color = .red,
    swipeButtonRole: ButtonRole? = .destructive,
    swipeButtonInfo: AccessibleLabelInfo? = nil,
    alertButtonInfo: AccessibleItemInfo? = nil,
    delete: @escaping () async throws -> Void
) -> some View
```

### `.withSwipeAction(info:systemImage:tint:edge:isActive:action:)`

Custom swipe action with async handler.

```swift
func withSwipeAction(
    info: AccessibleItemInfo,
    systemImage: String? = nil,
    tint: Color,
    edge: HorizontalEdge? = nil,
    isActive: Bool = true,
    action: @escaping () async throws -> Void
) -> some View
```

---

## Sheet Modifiers with Error Handling

Both create an independent `NnErrorHandlingContext` scoped to the sheet. Errors inside the sheet do not propagate to the parent context.

### `.sheetWithErrorHandling(isPresented:isActive:accentColor:sheet:)`

```swift
func sheetWithErrorHandling<Sheet: View>(
    isPresented: Binding<Bool>,
    isActive: Bool = true,
    accentColor: Color = .white,
    @ViewBuilder sheet: @escaping () -> Sheet
) -> some View
```

### `.sheetWithErrorHandling(item:isActive:accentColor:sheet:)`

```swift
func sheetWithErrorHandling<Item: Identifiable, Sheet: View>(
    item: Binding<Item?>,
    isActive: Bool = true,
    accentColor: Color = .white,
    @ViewBuilder sheet: @escaping (Item) -> Sheet
) -> some View
```

---

## Async Modifier Selection Guide

| Trigger | Modifier | Default hideLoadingIndicator |
|:--------|:---------|:----|
| Button tap | `AsyncTryButton` | `false` |
| View appear | `.throwingTask()` | `true` |
| View appear with delay | `.delayedOnAppear()` | `true` |
| Value change (optional, iOS) | `.asyncOnChange()` | `false` |
| Keyboard submit | `.asyncOnSubmit()` | `false` |
| URL opened | `.asyncHandleURL()` | `false` |
| Row tap (styled) | `.tappable()` | `false` |
| Bare tap gesture | `.asyncTapGesture()` | `false` |
| Swipe action | `.withSwipeAction()` | N/A (via AsyncTryButton) |
| Confirmation dialog | `.asyncConfirmation()` | N/A (via AsyncTryButton) |
| Nav bar button | `.withNavBarButton()` | N/A (via AsyncTryButton) |

---

## Error Handling Delegation Chain

```
.withNnErrorHandling()
  +-- NnErrorHandlingContextModifier (@State context)
       +-- .environment(context)
            |-- AsyncTryButton -> context.performAction(...)
            |-- .tappable() -> context.performAction(...)
            |-- .throwingTask() -> context.performAction(...)
            |-- .delayedOnAppear() -> context.performAction(...)
            |-- .asyncOnSubmit() -> context.performAction(...)
            |-- .asyncTapGesture() -> context.performAction(...)
            |-- .asyncHandleURL() -> context.performAction(...)
            |-- .asyncOnChange() -> context.performAction(...)
            |-- .asyncAlert() -> embeds AsyncTryButton
            |-- .singleFieldAlert() -> delegates to .asyncAlert()
            |-- .doubleFieldAlert() -> delegates to .asyncAlert()
            |-- .withSwipeDelete() -> embeds AsyncTryButton
            |-- .asyncConfirmation() -> embeds AsyncTryButton
            +-- .withNavBarButton() -> embeds AsyncTryButton
```

---

## Best Practices

- **Apply `.withNnErrorHandling()` at the root** — All async modifiers and `AsyncTryButton` require this ancestor. Apply it once at the app or screen level, not per-component.
- **Conform errors to `NnDisplayableError`** — Without conformance, error alerts show generic `localizedDescription`. Custom `title` and `message` provide better UX.
- **Use `hideLoadingIndicator: true` for background work** — `.throwingTask()` and `.delayedOnAppear()` default to hiding the spinner. Explicit async actions (buttons, submits) default to showing it.
- **Sheet error handling is scoped** — `.sheetWithErrorHandling()` creates an independent error context. Errors in sheets don't affect the parent. This is intentional — use it for modal flows.
- **Haptics fire before the action** — `AsyncTryButton` haptics trigger before the async work starts, not on completion.

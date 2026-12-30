#if !os(tvOS) && !os(watchOS)
  import Foundation
  import SwiftNavigation
  import Testing

  struct AlertTextFieldTests {
    private enum Action: Hashable {
      case save
      case reset
    }

    @Test func existingInitializer() {
      let make = AlertState<Action>.init(title:actions:message:)
      let expression = ButtonStateBuilder<Action>.buildExpression
      let block = ButtonStateBuilder<Action>.buildBlock
      let buttons = block(expression(ButtonState(action: .save) { TextState("Save") }))
      let alert = make({ TextState("Hello") }, { buttons }, nil)
      #expect(alert.textField == nil)
      #expect(alert.buttons.first?.action.action == .save)
    }

    @Test func actions() {
      guard #available(iOS 16, macOS 13, *) else { return }
      let canReset = true
      let alert = AlertState<Action> {
        TextState("Rename")
      } actions: {
        TextFieldState(text: "Blob") { TextState("Name") }
        ButtonState(action: .save) { TextState("Save") }
        if canReset {
          ButtonState(action: .reset) { TextState("Reset") }
        }
        ButtonState(role: .cancel) { TextState("Cancel") }
      } message: {
        TextState("Enter a new name.")
      }
      #expect(alert.textField?.text == "Blob")
      #expect(alert.textField?.label == TextState("Name"))
      #expect(alert.buttons.map(\.action.action) == [.save, .reset, nil])
      #expect(alert.buttons.last?.role == .cancel)
      #expect(alert.message == TextState("Enter a new name."))
    }

    @Test func mapSharesDraft() {
      guard #available(iOS 16, macOS 13, *) else { return }
      func map(_ alert: AlertState<Action>, _ transform: (Action) -> Int) -> AlertState<Int> {
        alert.map { $0.map(transform) }
      }
      let alert = rename()
      var calls = 0
      let mapped = map(alert) { _ in
        calls += 1
        return 42
      }
      #expect(calls == 1)
      #expect(mapped.id == alert.id)
      #expect(mapped.buttons.map(\.id) == alert.buttons.map(\.id))
      #expect(mapped.buttons.map(\.action.action) == [42, nil])
      mapped.textField?.text = "Blob Jr."
      #expect(alert.textField?.text == "Blob Jr.")
      #expect(calls == 1)
    }

    @Test func newPresentation() {
      guard #available(iOS 16, macOS 13, *) else { return }
      let field = TextFieldState { TextState("Name") }
      let first = rename(field)
      first.textField?.text = "Discard"
      let second = rename(field)
      first.textField?.text = "Late edit"
      #expect(second.textField?.text == "")
      #expect(first.id != second.id)
    }

    @Test func hashAndEqualityDescribeConfiguration() {
      guard #available(iOS 16, macOS 13, *) else { return }
      let alert = rename()
      let alerts = Set([alert])
      alert.textField?.text = ""
      #expect(alerts.contains(alert))
      #expect(alert == rename())
      #expect(alert != rename(TextFieldState { TextState("Name") }))
      #expect(alert != rename(TextFieldState(text: "Blob") { TextState("Title") }))
    }

    @available(iOS 16, macOS 13, *)
    private func rename(
      _ field: TextFieldState = TextFieldState(text: "Blob") { TextState("Name") }
    ) -> AlertState<Action> {
      AlertState {
        TextState("Rename")
      } actions: {
        field
        ButtonState(action: .save) { TextState("Save") }
        ButtonState(role: .cancel) { TextState("Cancel") }
      }
    }
  }
#endif

#if CasePaths
  import CasePaths
  import Foundation
  import SwiftNavigation
  import Testing

  struct TextFieldAlertStateTests {
    @Test func submit() {
      let alert = rename()
      #expect(alert.textField.initialText == "Blob")
      #expect(alert.submitButton(with: "Blob Jr.").action.action == .save("Blob Jr."))
      #expect(alert.submitButton(with: "").action.action == .save(""))
      #expect(alert.textField.initialText == "Blob")
      #expect(alert.buttons.last?.role == .cancel)
      #expect(alert.buttons.last?.action.action == nil)
    }

    @Test func map() {
      let alert = rename()
      let mapped: TextFieldAlertState<Parent> = alert.map(\.rename)
      #expect(mapped.id == alert.id)
      #expect(mapped.textField == alert.textField)
      #expect(mapped.submitButton.id == alert.submitButton.id)
      #expect(mapped.submitButton(with: "New").action.action == .rename(.save("New")))
      #expect(mapped.buttons.map(\.id) == alert.buttons.map(\.id))
      #expect(mapped.buttons.first?.action.action == .rename(.reset))
      #expect(mapped.buttons.last?.action.action == nil)
    }

    @Test func equalityIgnoresPresentationIdentity() {
      let first = rename()
      let second = rename()
      #expect(first.id != second.id)
      #expect(Set([first, second]).count == 1)
      #expect(first != rename(text: "Other"))
      #expect(first != rename(action: \.duplicate))
    }

    @Test func submitOnly() {
      let alert = TextFieldAlertState<Action> {
        TextState("New")
      } actions: {
        TextFieldState { TextState("Name") }
        ButtonState(action: \.save) { TextState("Save") }
      }
      #expect(alert.textField.initialText.isEmpty)
      #expect(alert.buttons.isEmpty)
      #expect(alert.submitButton(with: "New").action.action == .save("New"))
    }

    private func rename(
      text: String = "Blob",
      action: TextFieldAlertState<Action>.Submission = \.save
    ) -> TextFieldAlertState<Action> {
      TextFieldAlertState {
        TextState("Rename")
      } actions: {
        TextFieldState(text: text) { TextState("Name") }
        ButtonState(action: action) { TextState("Save") }
        ButtonState(role: .destructive, action: .reset) { TextState("Reset") }
        ButtonState(role: .cancel) { TextState("Cancel") }
      } message: {
        TextState("Enter a new name.")
      }
    }
  }

  @CasePathable
  private enum Action: Hashable {
    case duplicate(String)
    case reset
    case save(String)
  }

  @CasePathable
  private enum Parent: Equatable {
    case rename(Action)
  }
#endif

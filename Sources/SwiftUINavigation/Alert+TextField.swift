#if canImport(SwiftUI) && CasePaths && (os(iOS) || os(macOS) || os(visionOS))
  import Foundation
  public import SwiftNavigation
  public import SwiftUI

  @available(iOS 16, macOS 13, *)
  extension View {
    /// Presents an alert that keeps edits local until the user taps the submit button.
    @MainActor
    public func alert<Action>(
      _ state: Binding<TextFieldAlertState<Action>?>,
      action handler: @escaping (Action?) -> Void
    ) -> some View {
      modifier(
        TextFieldAlertModifier(state: state) { button in
          button.withAction(handler)
        }
      )
    }

    /// Presents a text field alert with an asynchronous action handler.
    @MainActor
    public func alert<Action: Sendable>(
      _ state: Binding<TextFieldAlertState<Action>?>,
      action handler: @escaping @Sendable (Action?) async -> Void
    ) -> some View {
      modifier(
        TextFieldAlertModifier(state: state) { button in
          Task { await button.withAction(handler) }
        }
      )
    }
  }

  @available(iOS 16, macOS 13, *)
  private struct TextFieldAlertModifier<Action>: ViewModifier {
    @Binding var state: TextFieldAlertState<Action>?
    let perform: (ButtonState<Action>) -> Void
    @State private var draft = AlertDraft()

    func body(content: Content) -> some View {
      content
        .alert(item: $state) {
          Text($0.title)
        } actions: { (item: TextFieldAlertState<Action>) in
          let text = $draft[id: item.id, initialText: item.textField.initialText]
          TextField(text: text) {
            Text(item.textField.label)
          }
          Button(role: item.submitButton.role.map(ButtonRole.init)) {
            guard state?.id == item.id else { return }
            perform(item.submitButton(with: text.wrappedValue))
          } label: {
            Text(item.submitButton.label)
          }
          ForEach(item.buttons) { button in
            Button(role: button.role.map(ButtonRole.init)) {
              guard state?.id == item.id else { return }
              perform(button)
            } label: {
              Text(button.label)
            }
          }
        } message: {
          $0.message.map(Text.init)
        }
        .onChange(of: state?.id) { id in
          draft.reset(for: id)
        }
    }
  }

  struct AlertDraft {
    private(set) var id: UUID?
    private var text: String?

    mutating func reset(for id: UUID?) {
      guard self.id != id else { return }
      self.id = id
      text = nil
    }

    subscript(id id: UUID, initialText initialText: String) -> String {
      get { self.id == id ? text ?? initialText : initialText }
      set {
        guard self.id == nil || self.id == id else { return }
        self.id = id
        text = newValue
      }
    }
  }
#endif

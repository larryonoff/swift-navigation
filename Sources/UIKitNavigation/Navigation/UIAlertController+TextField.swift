#if canImport(UIKit) && CasePaths && (os(iOS) || os(visionOS))
  public import SwiftNavigation
  public import UIKit

  extension UIAlertController {
    /// Creates an alert that sends the current text when its submit button is tapped.
    public convenience init<Action>(
      state: TextFieldAlertState<Action>,
      handler: @escaping (Action?) -> Void
    ) {
      self.init(
        title: String(state: state.title),
        message: state.message.map { String(state: $0) },
        preferredStyle: .alert
      )
      addTextField {
        $0.placeholder = String(state: state.textField.label)
        $0.accessibilityLabel = state.textField.label.accessibilityLabel.map { String(state: $0) }
        $0.text = state.textField.initialText
      }
      let submit = UIAlertAction(
        title: String(state: state.submitButton.label),
        style: state.submitButton.role.map(UIAlertAction.Style.init) ?? .default
      ) { [weak self] _ in
        guard let field = self?.textFields?.first else { return }
        state.submitButton(with: field.text ?? "").withAction(handler)
      }
      submit.accessibilityLabel = state.submitButton.label.accessibilityLabel.map { String(state: $0) }
      addAction(submit)
      for button in state.buttons {
        addAction(UIAlertAction(button, action: handler))
      }
    }
  }
#endif

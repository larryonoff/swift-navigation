#if canImport(UIKit) && (os(iOS) || os(visionOS))
  import Foundation
  import SwiftNavigation
  import Testing
  import UIKit
  import UIKitNavigation

  @MainActor
  struct AlertTextFieldTests {
    @Test func edits() throws {
      guard #available(iOS 16, macOS 13, *) else { return }
      let alert = AlertState<Bool> {
        TextState("Rename")
      } actions: {
        TextFieldState(text: "Blob") { TextState("Name") }
        ButtonState(action: true) { TextState("Save") }
        ButtonState(role: .cancel) { TextState("Cancel") }
      }
      let controller = UIAlertController(state: alert)
      let field = try #require(controller.textFields?.first)
      #expect(field.text == "Blob")
      #expect(field.placeholder == "Name")
      #expect(controller.actions.map(\.title) == ["Save", "Cancel"])
      field.text = "Blob Jr."
      field.sendActions(for: .editingChanged)
      #expect(alert.textField?.text == "Blob Jr.")
    }
  }
#endif

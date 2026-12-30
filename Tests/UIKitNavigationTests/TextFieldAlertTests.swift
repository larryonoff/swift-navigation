#if canImport(UIKit) && CasePaths && (os(iOS) || os(visionOS))
  import Foundation
  import SwiftNavigation
  import Testing
  import UIKit
  import UIKitNavigation

  @MainActor
  struct TextFieldAlertTests {
    @Test func controls() {
      let alert = TextFieldAlertState<String> {
        TextState("Rename")
      } actions: {
        TextFieldState(text: "Blob") { TextState("Name") }
        ButtonState(action: \.self) { TextState("Save") }
        ButtonState(role: .cancel) { TextState("Cancel") }
      }
      let controller = UIAlertController(state: alert) { _ in }
      #expect(controller.textFields?.count == 1)
      #expect(controller.textFields?.first?.text == "Blob")
      #expect(controller.textFields?.first?.placeholder == "Name")
      #expect(controller.actions.map(\.title) == ["Save", "Cancel"])
      #expect(controller.actions.last?.style == .cancel)
    }
  }
#endif

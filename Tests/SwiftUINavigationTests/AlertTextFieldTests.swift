#if canImport(SwiftUI) && (os(iOS) || os(macOS) || os(visionOS))
  import Foundation
  import SwiftNavigation
  import SwiftUI
  import SwiftUINavigation
  import Testing

  @MainActor
  struct AlertTextFieldTests {
    @Test func presentation() {
      guard #available(iOS 16, macOS 13, *) else { return }
      let alert = AlertState<Bool> {
        TextState("Rename")
      } actions: {
        TextFieldState(text: "Blob") { TextState("Name") }
        ButtonState(action: true) { TextState("Save") }
        ButtonState(role: .cancel) { TextState("Cancel") }
      }
      let item = Binding<AlertState<Bool>?>.constant(alert)
      _ = EmptyView().alert(item) { _ in }
      _ = EmptyView().alert(item) { _ in await Task.yield() }
    }
  }
#endif

#if canImport(SwiftUI) && CasePaths && (os(iOS) || os(macOS) || os(visionOS))
  import Foundation
  import SwiftNavigation
  import SwiftUI
  import SwiftUINavigation
  import Testing

  @MainActor
  struct TextFieldAlertTests {
    @Test func presentation() {
      guard #available(iOS 16, macOS 13, *) else { return }
      let alert = TextFieldAlertState<String> {
        TextState("Rename")
      } actions: {
        TextFieldState(text: "Blob") { TextState("Name") }
        ButtonState(action: \.self) { TextState("Save") }
        ButtonState(role: .cancel) { TextState("Cancel") }
      }
      let item = Binding<TextFieldAlertState<String>?>.constant(alert)
      _ = EmptyView().alert(item) { _ in }
      _ = EmptyView().alert(item) { _ in await Task.yield() }
      _ = EmptyView().alert(Binding<AlertState<Never>?>.constant(nil))
    }
  }
#endif

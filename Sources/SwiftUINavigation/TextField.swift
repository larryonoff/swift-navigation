#if canImport(SwiftUI)
  public import SwiftNavigation
  public import SwiftUI

  extension TextField where Label == Text {
    /// Creates a text field that edits an alert's draft.
    public init(_ state: TextFieldState) {
      self.init(text: Binding(get: { state.text }, set: { state.text = $0 })) {
        Text(state.label)
      }
    }
  }
#endif

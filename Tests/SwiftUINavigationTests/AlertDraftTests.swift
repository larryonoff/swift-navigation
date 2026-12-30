#if canImport(SwiftUI) && CasePaths && (os(iOS) || os(macOS) || os(visionOS))
  import Foundation
  @testable import SwiftUINavigation
  import Testing

  struct AlertDraftTests {
    @Test func editsBelongToOnePresentation() {
      let first = UUID()
      let second = UUID()
      var draft = AlertDraft()
      #expect(draft[id: first, initialText: "Blob"] == "Blob")
      draft[id: first, initialText: "Blob"] = ""
      #expect(draft[id: first, initialText: "Blob"] == "")
      #expect(draft[id: second, initialText: "Blob"] == "Blob")
      draft.reset(for: second)
      draft[id: second, initialText: "Blob"] = "Bob"
      draft[id: first, initialText: "Blob"] = "Stale edit"
      #expect(draft[id: second, initialText: "Blob"] == "Bob")
      draft.reset(for: nil)
      #expect(draft[id: second, initialText: "Blob"] == "Blob")
    }
  }
#endif

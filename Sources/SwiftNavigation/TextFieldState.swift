/// A single line of editable text in an alert.
///
/// Copies of an alert, including those created by ``AlertState/map(_:)``, share the draft.
/// Construct a new alert for each presentation. Equality and hashing describe the initial
/// configuration so that editing the draft cannot change a hash while the alert is presented.
public struct TextFieldState: Hashable, Sendable {
  public let label: TextState
  public let initialText: String
  private let draft: LockIsolated<String>

  /// The current draft. Read this value when handling the alert's submit action.
  public var text: String {
    get { draft.withLock { $0 } }
    nonmutating set { draft.withLock { $0 = newValue } }
  }

  public init(text: String = "", label: () -> TextState) {
    self.label = label()
    self.initialText = text
    self.draft = LockIsolated(text)
  }

  public static func == (lhs: Self, rhs: Self) -> Bool {
    lhs.label == rhs.label && lhs.initialText == rhs.initialText
  }

  public func hash(into hasher: inout Hasher) {
    hasher.combine(label)
    hasher.combine(initialText)
  }
}

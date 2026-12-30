#if CasePaths
  public import CasePaths
  public import Foundation

  /// A description of a single line of text in an alert.
  public struct TextFieldState: Hashable, Sendable {
    public let initialText: String
    public let label: TextState

    public init(text: String = "", label: () -> TextState) {
      self.initialText = text
      self.label = label()
    }
  }

  /// An alert that sends the entered text only when the user taps the submit button.
  ///
  /// Start the actions with a text field and a button whose action is a case key path accepting
  /// a string. Any remaining buttons send their own actions without submitting the text.
  ///
  /// ```swift
  /// @CasePathable
  /// enum Action {
  ///   case save(String)
  /// }
  ///
  /// let alert = TextFieldAlertState<Action> {
  ///   TextState("Rename")
  /// } actions: {
  ///   TextFieldState(text: "Blob") { TextState("Name") }
  ///   ButtonState(action: \.save) { TextState("Save") }
  ///   ButtonState(role: .cancel) { TextState("Cancel") }
  /// }
  /// ```
  public struct TextFieldAlertState<Action>: Identifiable {
    public typealias Submission = any CaseKeyPath<Action, String> & Sendable

    public let id: UUID
    public var title: TextState
    public var textField: TextFieldState
    public var submitButton: ButtonState<Submission>
    /// The remaining buttons, excluding the submit button.
    public var buttons: [ButtonState<Action>]
    public var message: TextState?

    public init(
      title: () -> TextState,
      @ActionsBuilder actions: () -> ActionsBuilder.Component,
      message: (() -> TextState)? = nil
    ) {
      let (field, submit, buttons) = actions()
      self.init(
        id: UUID(),
        title: title(),
        textField: field,
        submitButton: submit,
        buttons: buttons,
        message: message?()
      )
    }

    /// Returns the submit button with the current text embedded in its action.
    public func submitButton(with text: String) -> ButtonState<Action> {
      submitButton.map { $0?(text) }
    }

    /// Embeds this alert in a parent action while preserving its presentation identity.
    public func map<Parent>(
      _ path: any CaseKeyPath<Parent, Action> & Sendable
    ) -> TextFieldAlertState<Parent> {
      TextFieldAlertState<Parent>(
        id: id,
        title: title,
        textField: textField,
        submitButton: submitButton.map { child in
          // Both paths are sendable, but appending them erases this conformance.
          child.map { path.appending(path: $0).unsafeSendable() }
        },
        buttons: buttons.map { $0.map { action in action.map { path($0) } } },
        message: message
      )
    }

    private init(
      id: UUID,
      title: TextState,
      textField: TextFieldState,
      submitButton: ButtonState<Submission>,
      buttons: [ButtonState<Action>],
      message: TextState?
    ) {
      self.id = id
      self.title = title
      self.textField = textField
      self.submitButton = submitButton
      self.buttons = buttons
      self.message = message
    }

    @resultBuilder
    public enum ActionsBuilder {
      public typealias Component = (TextFieldState, ButtonState<Submission>, [ButtonState<Action>])

      public static func buildExpression(_ field: TextFieldState) -> TextFieldState { field }

      // A button without an action, such as Cancel, is an ordinary button.
      @_disfavoredOverload
      public static func buildExpression(
        _ button: ButtonState<Submission>
      ) -> ButtonState<Submission> {
        button
      }

      public static func buildExpression(_ button: ButtonState<Action>) -> ButtonState<Action> {
        button
      }

      public static func buildBlock(
        _ field: TextFieldState,
        _ submit: ButtonState<Submission>,
        _ buttons: ButtonState<Action>...
      ) -> Component {
        (field, submit, buttons)
      }
    }
  }

  extension TextFieldAlertState: Equatable where Action: Equatable {
    public static func == (lhs: Self, rhs: Self) -> Bool {
      lhs.title == rhs.title
        && lhs.textField == rhs.textField
        && lhs.submitButton == rhs.submitButton
        && lhs.buttons == rhs.buttons
        && lhs.message == rhs.message
    }
  }

  extension TextFieldAlertState: Hashable where Action: Hashable {
    public func hash(into hasher: inout Hasher) {
      hasher.combine(title)
      hasher.combine(textField)
      hasher.combine(submitButton)
      hasher.combine(buttons)
      hasher.combine(message)
    }
  }

  extension TextFieldAlertState: Sendable where Action: Sendable {}
#endif

@resultBuilder
public enum ButtonStateBuilder<Action> {
  public static func buildArray(_ components: [[ButtonState<Action>]]) -> [ButtonState<Action>] {
    components.flatMap { $0 }
  }

  public static func buildBlock(_ components: [ButtonState<Action>]...) -> [ButtonState<Action>] {
    components.flatMap { $0 }
  }

  public static func buildLimitedAvailability(
    _ component: [ButtonState<Action>]
  ) -> [ButtonState<Action>] {
    component
  }

  public static func buildEither(first component: [ButtonState<Action>]) -> [ButtonState<Action>] {
    component
  }

  public static func buildEither(second component: [ButtonState<Action>]) -> [ButtonState<Action>] {
    component
  }

  public static func buildExpression(_ expression: ButtonState<Action>) -> [ButtonState<Action>] {
    [expression]
  }

  public static func buildOptional(_ component: [ButtonState<Action>]?) -> [ButtonState<Action>] {
    component ?? []
  }
}

extension ButtonStateBuilder {
  @_disfavoredOverload
  public static func buildExpression(_ field: TextFieldState) -> TextFieldState {
    field
  }

  @_disfavoredOverload
  public static func buildBlock(
    _ field: TextFieldState,
    _ buttons: [ButtonState<Action>]...
  ) -> (TextFieldState, [ButtonState<Action>]) {
    (field, buttons.flatMap { $0 })
  }
}

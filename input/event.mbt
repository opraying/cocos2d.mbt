///|
/// A keyboard key. Printable keys are `Char` (letters lower-cased).
#derive(Debug, Eq, Hash, Compare)
pub(all) enum Key {
  Left
  Right
  Up
  Down
  Space
  Enter
  Escape
  Tab
  Backspace
  Shift
  Control
  Alt
  Char(Char)
  /// Anything else, by its platform name (e.g. `"F1"`).
  Other(String)
}

///|
/// Input from the platform. Positions are in **world** coordinates by the
/// time listeners see them (the `Director` converts from screen pixels).
/// `id` tells simultaneous pointers (fingers, mouse) apart.
#derive(Debug, Eq)
pub(all) enum InputEvent {
  PointerDown(id~ : Int32, pos~ : @math.Vec2)
  /// A pressed pointer moved. Only its claimer (see `Outcome::Consume`)
  /// receives it.
  PointerMove(id~ : Int32, pos~ : @math.Vec2)
  PointerUp(id~ : Int32, pos~ : @math.Vec2)
  /// The gesture was interrupted (a system gesture, the window lost focus,
  /// the claiming node was hidden).
  PointerCancel(id~ : Int32)
  /// A pointer moved with no button pressed (mouse hover). Hit-tested like a
  /// press, never claimed.
  PointerHover(id~ : Int32, pos~ : @math.Vec2)
  KeyDown(Key, repeat~ : Bool)
  KeyUp(Key)
  Wheel(delta~ : @math.Vec2, pos~ : @math.Vec2)
  /// A gamepad button went down (`index` = pad slot).
  GamepadDown(index~ : Int32, button~ : GamepadButton)
  /// A gamepad button went up.
  GamepadUp(index~ : Int32, button~ : GamepadButton)
  /// A gamepad axis moved to `value` in [-1, 1] (raw, pre-deadzone).
  GamepadAxis(index~ : Int32, axis~ : GamepadAxis, value~ : Double)
}

///|
/// Gamepad buttons in W3C standard-mapping order (indices 0–15), the
/// same numbering caps `GamepadSnapshot.buttons` uses.
#derive(Debug, Eq, Hash, Compare)
pub(all) enum GamepadButton {
  A
  B
  X
  Y
  LeftShoulder
  RightShoulder
  LeftTrigger
  RightTrigger
  Back
  Start
  LeftStick
  RightStick
  DpadUp
  DpadDown
  DpadLeft
  DpadRight
}

///|
/// The W3C standard-mapping button index (0–15).
pub fn GamepadButton::index(self : GamepadButton) -> Int32 {
  match self {
    A => 0
    B => 1
    X => 2
    Y => 3
    LeftShoulder => 4
    RightShoulder => 5
    LeftTrigger => 6
    RightTrigger => 7
    Back => 8
    Start => 9
    LeftStick => 10
    RightStick => 11
    DpadUp => 12
    DpadDown => 13
    DpadLeft => 14
    DpadRight => 15
  }
}

///|
/// The button for a W3C standard-mapping index, if in range.
pub fn GamepadButton::from_index(i : Int32) -> GamepadButton? {
  match i {
    0 => Some(A)
    1 => Some(B)
    2 => Some(X)
    3 => Some(Y)
    4 => Some(LeftShoulder)
    5 => Some(RightShoulder)
    6 => Some(LeftTrigger)
    7 => Some(RightTrigger)
    8 => Some(Back)
    9 => Some(Start)
    10 => Some(LeftStick)
    11 => Some(RightStick)
    12 => Some(DpadUp)
    13 => Some(DpadDown)
    14 => Some(DpadLeft)
    15 => Some(DpadRight)
    _ => None
  }
}

///|
/// Gamepad axes in W3C standard-mapping order.
#derive(Debug, Eq, Hash, Compare)
pub(all) enum GamepadAxis {
  LeftX
  LeftY
  RightX
  RightY
}

///|
/// The W3C standard-mapping axis index (0–3).
pub fn GamepadAxis::index(self : GamepadAxis) -> Int32 {
  match self {
    LeftX => 0
    LeftY => 1
    RightX => 2
    RightY => 3
  }
}

///|
/// The axis for a W3C standard-mapping index, if in range.
pub fn GamepadAxis::from_index(i : Int32) -> GamepadAxis? {
  match i {
    0 => Some(LeftX)
    1 => Some(LeftY)
    2 => Some(RightX)
    3 => Some(RightY)
    _ => None
  }
}

///|
/// The event's position, if it has one.
pub fn InputEvent::pos(self : InputEvent) -> @math.Vec2? {
  match self {
    PointerDown(pos~, ..)
    | PointerMove(pos~, ..)
    | PointerUp(pos~, ..)
    | PointerHover(pos~, ..)
    | Wheel(pos~, ..) => Some(pos)
    PointerCancel(_)
    | KeyDown(_)
    | KeyUp(_)
    | GamepadDown(..)
    | GamepadUp(..)
    | GamepadAxis(..) => None
  }
}

///|
/// The same event with its position transformed by `f` (e.g. screen → world).
pub fn InputEvent::map_pos(
  self : InputEvent,
  f : (@math.Vec2) -> @math.Vec2,
) -> InputEvent {
  match self {
    PointerDown(id~, pos~) => PointerDown(id~, pos=f(pos))
    PointerMove(id~, pos~) => PointerMove(id~, pos=f(pos))
    PointerUp(id~, pos~) => PointerUp(id~, pos=f(pos))
    PointerHover(id~, pos~) => PointerHover(id~, pos=f(pos))
    Wheel(delta~, pos~) => Wheel(delta~, pos=f(pos))
    PointerCancel(_)
    | KeyDown(_)
    | KeyUp(_)
    | GamepadDown(..)
    | GamepadUp(..)
    | GamepadAxis(..) => self
  }
}

///|
/// What a listener did with an event.
#derive(Debug, Eq)
pub(all) enum Outcome {
  /// Not interested: lower-priority listeners get it too.
  Pass
  /// Handled: nobody else gets it. On `PointerDown` this also **claims** the
  /// pointer: its moves and its final up or cancel go only to this listener,
  /// wherever the pointer goes (dragging off a button still releases it).
  /// Moves and ups of unclaimed pointers go to nobody, as in cocos2d-x.
  Consume
}

///|
/// Who hears an event first.
#derive(Debug, Eq)
pub(all) enum Priority {
  /// Before any node, lowest number first (global shortcuts, debug keys).
  Early(Int32)
  /// Attached to a node: front-most node first. Pointer events only reach it
  /// when the pointer is over the node's rectangle.
  Node(@scene.NodeId)
  /// After every node, lowest number first (e.g. "tap anywhere else").
  Late(Int32)
}

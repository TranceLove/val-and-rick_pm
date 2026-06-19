/*
 * $Id: pad.d,v 1.1.1.1 2005/03/13 16:15:04 kenta Exp $
 *
 * Copyright 2004 Kenta Cho. Some rights reserved.
 */
module abagames.util.sdl.pad;

private import std.string;
private import std.conv;
private import std.stdio;
private import bindbc.sdl;
private import abagames.util.sdl.input;
private import abagames.util.sdl.recordableinput;
private import abagames.util.sdl.sdlexception;

/**
 * Joystick and keyboard input.
 */
public class Pad: Input {
 public:
  ubyte *keys;
  bool buttonReversed = false;
 private:
  SDL_Joystick *stick = null;
  const int JOYSTICK_AXIS = 16384;
  PadState state;

  public this() {
    state = new PadState;
  }

  public void openJoystick() {

  }

  public void handleEvents() {
    keys = SDL_GetKeyboardState(null);
  }

  private bool keyPressed(SDL_Scancode sc) {
    if (keys is null)
      keys = SDL_GetKeyboardState(null);
    return keys !is null && keys[sc] == SDL_PRESSED;
  }

  public PadState getState() {
    int x = 0, y = 0;
    state.dir = 0;
    if (stick) {
      x = SDL_JoystickGetAxis(stick, 0);
      y = SDL_JoystickGetAxis(stick, 1);
    }
    if (keyPressed(SDL_SCANCODE_RIGHT) || keyPressed(SDL_SCANCODE_KP_6) ||
        keyPressed(SDL_SCANCODE_D) || x > JOYSTICK_AXIS)
      state.dir |= PadState.Dir.RIGHT;
    if (keyPressed(SDL_SCANCODE_LEFT) || keyPressed(SDL_SCANCODE_KP_4) ||
        keyPressed(SDL_SCANCODE_A) || x < -JOYSTICK_AXIS)
      state.dir |= PadState.Dir.LEFT;
    if (keyPressed(SDL_SCANCODE_DOWN) || keyPressed(SDL_SCANCODE_KP_2) ||
        keyPressed(SDL_SCANCODE_S) || y > JOYSTICK_AXIS)
      state.dir |= PadState.Dir.DOWN;
    if (keyPressed(SDL_SCANCODE_UP) ||  keyPressed(SDL_SCANCODE_KP_8) ||
        keyPressed(SDL_SCANCODE_W) || y < -JOYSTICK_AXIS)
      state.dir |= PadState.Dir.UP;
    state.button = 0;
    int btn1 = 0, btn2 = 0, btn3 = 0, btn4 = 0, btn5 = 0, btn6 = 0, btn7 = 0, btn8 = 0;
    if (stick) {
      btn1 = SDL_JoystickGetButton(stick, 0);
      btn2 = SDL_JoystickGetButton(stick, 1);
      btn3 = SDL_JoystickGetButton(stick, 2);
      btn4 = SDL_JoystickGetButton(stick, 3);
      btn5 = SDL_JoystickGetButton(stick, 4);
      btn6 = SDL_JoystickGetButton(stick, 5);
      btn7 = SDL_JoystickGetButton(stick, 6);
      btn8 = SDL_JoystickGetButton(stick, 7);
    }
    if (keyPressed(SDL_SCANCODE_Z) || keyPressed(SDL_SCANCODE_PERIOD) ||
        keyPressed(SDL_SCANCODE_LCTRL) ||
        btn1 || btn4 || btn5 || btn8) {
      if (!buttonReversed)
        state.button |= PadState.Button.A;
      else
        state.button |= PadState.Button.B;
    }
    if (keyPressed(SDL_SCANCODE_X) || keyPressed(SDL_SCANCODE_SLASH) ||
        keyPressed(SDL_SCANCODE_LALT) || keyPressed(SDL_SCANCODE_LSHIFT) ||
        btn2 || btn3 || btn6 || btn7) {
      if (!buttonReversed)
        state.button |= PadState.Button.B;
      else
        state.button |= PadState.Button.A;
    }
    return state;
  }

  public PadState getNullState() {
    state.clear();
    return state;
  }

}

public class PadState {
 public:
  static enum Dir {
    UP = 1, DOWN = 2, LEFT = 4, RIGHT = 8,
  };
  static enum Button {
    A = 16, B = 32, ANY = 48,
  };
  int dir, button;
 private:

  public static PadState newInstance() {
    return new PadState;
  }

  public static PadState newInstance(PadState s) {
    return new PadState(s);
  }

  public this() {
  }

  public this(PadState s) {
    this();
    set(s);
  }

  public void set(PadState s) {
    dir = s.dir;
    button = s.button;
  }

  public void clear() {
    dir = button = 0;
  }

  public void read(File fd) {
    int s;
    fd.rawRead((&s)[0..1]);
    dir = s & (Dir.UP | Dir.DOWN | Dir.LEFT | Dir.RIGHT);
    button = s & Button.ANY;
  }

  public void write(File fd) {
    int s = dir | button;
    fd.rawWrite((&s)[0..1]);
  }

  public bool equals(PadState s) {
    if (dir == s.dir && button == s.button)
      return true;
    else
      return false;
  }
}

public class RecordablePad: Pad {
  mixin RecordableInput!(PadState);
 private:

  public override PadState getState() {
    return getState(true);
  }

  public PadState getState(bool doRecord) {
    PadState s = super.getState();
    if (doRecord)
      record(s);
    return s;
  }
}

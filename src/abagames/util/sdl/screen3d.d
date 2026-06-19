/*
 * $Id: screen3d.d,v 1.1.1.1 2005/03/13 16:15:04 kenta Exp $
 *
 * Copyright 2005 Kenta Cho. Some rights reserved.
 */
module abagames.util.sdl.screen3d;

private import std.string;
private import std.conv;
private import bindbc.sdl;
private import opengl;
private import abagames.util.vector;
private import abagames.util.sdl.screen;
private import abagames.util.sdl.sdlexception;

/**
 * SDL screen handler(3D, OpenGL).
 */
public class Screen3D: Screen, SizableScreen {
 private:
  static float _brightness = 1;
  static float _farPlane = 1000;
  static float _nearPlane = 0.1;
  static int _width = 640;
  static int _height = 480;
  static int screenWidth = 640;
  static int screenHeight = 480;
  static int screenStartX = 0;
  static int screenStartY = 0;
  static string _name = "";
  static bool _windowMode = false;
  static SDL_Window* _window;
  static SDL_GLContext context;
  uint _videoFlags;

  protected abstract void init();
  protected abstract void close();

  public void initSDL() {
    // Initialize SDL.
    if (SDL_Init(SDL_INIT_VIDEO) < 0) {
      throw new SDLInitFailedException(
        "Unable to initialize SDL: " ~ to!string(SDL_GetError()));
    }
    // Create an OpenGL screen.
    if (_windowMode) {
      _videoFlags = SDL_WINDOW_OPENGL | SDL_WINDOW_RESIZABLE;
    } else {
      _videoFlags = SDL_WINDOW_OPENGL | SDL_WINDOW_FULLSCREEN;
    }
    _window = SDL_CreateWindow(std.string.toStringz(_name), SDL_WINDOWPOS_CENTERED, SDL_WINDOWPOS_CENTERED, screenWidth, screenHeight, _videoFlags);
    if (_window == null) {
      throw new SDLInitFailedException
        ("Unable to create SDL screen: " ~ to!string(SDL_GetError()));
    }
    context = SDL_GL_CreateContext(_window);
    if (context == null) {
      SDL_DestroyWindow(_window);
      _window = null;
      throw new SDLInitFailedException
        ("Unable to create OpenGL context: " ~ to!string(SDL_GetError()));
    }
    SDL_GetWindowSize(_window, &screenWidth, &screenHeight);
    glViewport(screenStartX, screenStartY, screenWidth, screenHeight);
    glClearColor(0.0f, 0.0f, 0.0f, 0.0f);
    resized(screenWidth, screenHeight);
    SDL_ShowCursor(SDL_DISABLE);
    init();
  }

  // Reset a viewport when the screen is resized.
  public void screenResized() {
      static if (SDL_VERSION_ATLEAST(2, 0, 1)) {
          SDL_version linked;
          SDL_GetVersion(&linked);
          if (SDL_version(linked.major, linked.minor, linked.patch) >= SDL_version(2, 0, 1)) {
              int glwidth, glheight;
              SDL_GL_GetDrawableSize(_window, &glwidth, &glheight);
              if ((cast(float)(glwidth)) / _width <= (cast(float)(glheight)) / _height) {
                  screenStartX = 0;
                  screenWidth = glwidth;
                  screenHeight = (glwidth * _height) / _width;
                  screenStartY = (glheight - screenHeight) / 2;
              } else {
                  screenStartY = 0;
                  screenHeight = glheight;
                  screenWidth = (glheight * _width) / _height;
                  screenStartX = (glwidth - screenWidth) / 2;
              }
          }
      }
      glViewport(screenStartX, screenStartY, screenWidth, screenHeight);
    glMatrixMode(GL_PROJECTION);
    glLoadIdentity();
    //gluPerspective(45.0f, cast(GLfloat) width / cast(GLfloat) height, nearPlane, farPlane);
    glFrustum(-_nearPlane,
              _nearPlane,
              -_nearPlane * cast(GLfloat) _height / cast(GLfloat) _width,
              _nearPlane * cast(GLfloat) _height / cast(GLfloat) _width,
              0.1f, _farPlane);
    glMatrixMode(GL_MODELVIEW);
  }

  public void resized(int w, int h) {
    this.screenWidth = w;
    this.screenHeight = h;
    screenResized();
  }

  public void closeSDL() {
    close();
    SDL_ShowCursor(SDL_ENABLE);
    SDL_GL_DeleteContext(context);
    SDL_DestroyWindow(_window);
  }

  public void flip() {
    handleError();
    SDL_GL_SwapWindow(_window);
  }

  public void clear() {
    glClear(GL_COLOR_BUFFER_BIT);
  }

  public void handleError() {
    GLenum error = glGetError();
    if (error == GL_NO_ERROR)
      return;
    closeSDL();
    throw new Exception("OpenGL error(" ~ to!string(error) ~ ")");
  }

  protected void setCaption(string name) {
    if (_window != null) {
      SDL_SetWindowTitle(_window, std.string.toStringz(name));
    }
  }

  public bool windowMode(bool v) {
    return _windowMode = v;
  }

  public bool windowMode() {
    return _windowMode;
  }

  public int width(int v) {
    return _width = v;
  }

  public int width() {
    return _width;
  }

  public int height(int v) {
    return _height = v;
  }

  public int height() {
    return _height;
  }

  public static void glVertex(Vector3 v) {
    glVertex3f(v.x, v.y, v.z);
  }

  public static void glTranslate(Vector v) {
    glTranslatef(v.x, v.y, 0);
  }

  public static void glTranslate(Vector3 v) {
    glTranslatef(v.x, v.y, v.z);
  }

  public static void setColor(float r, float g, float b, float a = 1) {
    glColor4f(r * _brightness, g * _brightness, b * _brightness, a);
  }

  public static void setClearColor(float r, float g, float b, float a = 1) {
    glClearColor(r * _brightness, g * _brightness, b * _brightness, a);
  }

  public static float brightness(float v) {
    return _brightness = v;
  }
}

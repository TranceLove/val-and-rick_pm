/*
 * $Id: logger.d,v 1.1.1.1 2005/03/13 16:15:04 kenta Exp $
 *
 * Copyright 2004 Kenta Cho. Some rights reserved.
 */
module abagames.util.logger;

private import std.stdio;
private import std.string;
private import std.conv;

/**
 * Logger(error/info).
 */
version(Win32_release) {

private import std.string;
private import std.c.windows.windows;

public class Logger {

  public static void info(string msg, bool nline = true) {
    // Win32 exe crashes if it writes something to stderr.
    /*if (nline)
      stderr.writeln(msg);
    else
    stderr.write(msg);*/
  }

  public static void info(double n, bool nline = true) {
    /*if (nline)
      stderr.writeln(to!string(n));
    else
    stderr.write(to!string(n) ~ " ");*/
  }

  private static void putMessage(string msg) {
    MessageBoxA(null, std.string.toStringz(msg), "Error", MB_OK | MB_ICONEXCLAMATION);
  }

  public static void error(string msg) {
    putMessage("Error: " ~ msg);
  }

  public static void error(Throwable e) {
    putMessage("Error: " ~ e.toString());
  }
}

} else {

public class Logger {

  public static void info(string msg, bool nline = true) {
    if (nline)
      stderr.writeln(msg);
    else
      stderr.write(msg);
  }

  public static void info(double n, bool nline = true) {
    if (nline)
      stderr.writeln(to!string(n));
    else
      stderr.write(to!string(n) ~ " ");
  }

  public static void error(string msg) {
    stderr.writeln("Error: " ~ msg);
  }

  public static void error(Throwable e) {
    stderr.writeln("Error: " ~ e.toString());
    if (e.next)
      error(e.next);
  }
}

}

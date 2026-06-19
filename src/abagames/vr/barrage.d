/*
 * $Id: barrage.d,v 1.1.1.1 2005/03/13 16:15:04 kenta Exp $
 *
 * Copyright 2005 Kenta Cho. Some rights reserved.
 */
module abagames.vr.barrage;

private import std.math;
private import std.string;
private import std.path;
private import std.file;
private import bulletml;
private import abagames.util.rand;
private import abagames.util.logger;
private import abagames.vr.bulletactor;
private import abagames.vr.bulletactorpool;
private import abagames.vr.bulletimpl;
private import abagames.vr.bullettarget;
private import abagames.vr.shape;

/**
 * Barrage manager(BulletMLs' loader).
 */
public class BarrageManager {
 private:
  static BulletMLParserTinyXML *[string][string] parser;
  static const string BARRAGE_DIR_NAME = "barrage";

  public static void load() {
    auto dirs = dirEntries(BARRAGE_DIR_NAME, SpanMode.shallow);
    foreach (string fullDirName; dirs) {
      string dirName = baseName(fullDirName);
      auto files = dirEntries(fullDirName, SpanMode.shallow);
      parser[dirName] = null;
      foreach (string fullFileName; files) {
        string fileName = baseName(fullFileName);
        if (extension(fileName) != ".xml")
          continue;
        parser[dirName][fileName] = getInstance(dirName, fileName);
      }
    }
  }

  public static BulletMLParserTinyXML* getInstance(string dirName, string fileName) {
    if (dirName !in parser || fileName !in parser[dirName]) {
      string barrageName = dirName ~ "/" ~ fileName;
      Logger.info("Loading BulletML: " ~ barrageName);
      parser[dirName][fileName] = 
        BulletMLParserTinyXML_new(std.string.toStringz(BARRAGE_DIR_NAME ~ "/" ~ barrageName));
      BulletMLParserTinyXML_parse(parser[dirName][fileName]);
    }
    return parser[dirName][fileName];
  }

  public static BulletMLParserTinyXML*[] getInstanceList(string dirName) {
    BulletMLParserTinyXML *[] pl;
    foreach (BulletMLParserTinyXML *p; parser[dirName]) {
      pl ~= p;
    }
    return pl;
  }

  public static void unload() {
    foreach (BulletMLParserTinyXML *[string] pa; parser) {
      foreach (BulletMLParserTinyXML *p; pa) {
        BulletMLParserTinyXML_delete(p);
      }
    }
  }
}

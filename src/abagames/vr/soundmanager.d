/*
 * $Id: soundmanager.d,v 1.1.1.1 2005/03/13 16:15:04 kenta Exp $
 *
 * Copyright 2005 Kenta Cho. Some rights reserved.
 */
module abagames.vr.soundmanager;

private import std.path;
private import std.file;
private import abagames.util.rand;
private import abagames.util.logger;
private import abagames.util.sdl.sound;

/**
 * Manage BGMs and SEs.
 */
public class SoundManager: abagames.util.sdl.sound.SoundManager {
 private static:
  string[] seFileName =
    ["shot.wav", "zako_dest.wav", "large_dest.wav", "ship_dest.wav", "blaster.wav",
     "crystal.wav", "rocket.wav"];
  int[] seChannel =
    [0, 1, 2, 3, 4, 5, 6, 7];
  Music[string] bgm;
  Chunk[string] se;
  bool bgmDisabled = false;
  bool seDisabled = false;

  private TypeInfo hack1() { return typeid(se); } //workaround for compiler/linker bug in gdc-4.6 0.29.1-4.6.4-3
  private TypeInfo hack2() { return typeid(bgm); } //workaround for compiler/linker bug in gdc-4.6 0.29.1-4.6.4-3

  public static void loadSounds() {
    bgm = loadMusics();
    se = loadChunks();
  }

  private static Music[string] loadMusics() {
    Music[string] musics;
    auto files = dirEntries(Music.dir, SpanMode.shallow);
    foreach (string fullFileName; files) {
      string fileName = baseName(fullFileName);
      string ext = extension(fileName);
      if (ext != ".ogg" && ext != ".wav")
        continue;
      Music music = new Music();
      music.load(fileName);
      musics[fileName] = music;
      Logger.info("Load bgm: " ~ fileName);
    }
    return musics;
  }

  private static Chunk[string] loadChunks() {
    Chunk[string] chunks;
    int i = 0;
    foreach (string fileName; seFileName) {
      Chunk chunk = new Chunk();
      chunk.load(fileName, seChannel[i]);
      chunks[fileName] = chunk;
      Logger.info("Load SE: " ~ fileName);
      i++;
    }
    return chunks;
  }

  public static void playBgm(string name) {
    if (bgmDisabled)
      return;
    Music.haltMusic();
    bgm[name].play();
  }

  public static void fadeBgm() {
    Music.fadeMusic();
  }

  public static void haltBgm() {
    Music.haltMusic();
  }

  public static void playSe(string name) {
    if (seDisabled)
      return;
    se[name].play();
  }

  public static void disableSe() {
    seDisabled = true;
  }

  public static void enableSe() {
    seDisabled = false;
  }

  public static void disableBgm() {
    bgmDisabled = true;
  }

  public static void enableBgm() {
    bgmDisabled = false;
  }
}

/*
 * $Id: prefmanager.d,v 1.1.1.1 2005/03/13 16:15:04 kenta Exp $
 *
 * Copyright 2005 Kenta Cho. Some rights reserved.
 */
module abagames.vr.prefmanager;

private import std.math;
private import std.stdio;
private import abagames.util.prefmanager;
private import abagames.vr.ship;

/**
 * Save/Load the high score.
 */
public class PrefManager: abagames.util.prefmanager.PrefManager {
 private:
  static const int VERSION_NUM = 10;
  static const string PREF_FILE = "val-and-rick.prf";
  PrefData _prefData;

  public this() {
    _prefData = new PrefData;
  }

  public void load() {
    scope File fd;
    try {
      int[1] ver;
      fd.open(PREF_FILE);
      fd.rawRead(ver);
      if (ver[0] != VERSION_NUM)
        throw new Error("Wrong version num");
      _prefData.load(fd);
    } catch (Exception e) {
      _prefData.init();
    } finally {
      if (fd.isOpen())
        fd.close();
    }
  }

  public void save() {
    scope File fd;
    try {
      fd.open(PREF_FILE, "wb");
      int[1] write_data = [VERSION_NUM];
      fd.rawWrite(write_data);
      _prefData.save(fd);
    } finally {
      fd.close();
    }
  }

  public PrefData prefData() {
    return _prefData;
  }
}

public class PrefData {
 private:
  float _hiDistance;

  public this() {
  }

  public void init() {
    _hiDistance = 0;
  }

  public void load(File fd) {
    int[1] read_data;
    fd.rawRead(read_data);
    _hiDistance = read_data[0];
  }

  public void save(File fd) {
    int i = cast(int) round(_hiDistance);
    int[1] write_data = [i];
    fd.rawWrite(write_data);
  }

  public void recordResult(float dist) {
    if (dist > _hiDistance)
      _hiDistance = dist;
  }

  public float hiDistance() {
    return _hiDistance;
  }
}

/*
 * $Id: replay.d,v 1.1.1.1 2005/03/13 16:15:04 kenta Exp $
 *
 * Copyright 2005 Kenta Cho. Some rights reserved.
 */
module abagames.vr.replay;

private import std.stdio;
private import abagames.util.sdl.recordableinput;
private import abagames.util.sdl.pad;

/**
 * Manage a replay data.
 */
public class ReplayData {
 public:
  static const string dir = "replay";
  static const int VERSION_NUM = 10;
  InputRecord!(PadState) inputRecord;
  long seed;
 private:

  public void save(string fileName) {
    scope File fd;
    fd.open(dir ~ "/" ~ fileName, "wb");
    int[1] write_data_int = [VERSION_NUM];
    fd.rawWrite(write_data_int);
    long[1] write_data_long = [seed];
    fd.rawWrite(write_data_long);
    inputRecord.save(fd);
    fd.close();
  }

  public void load(string fileName) {
    scope File fd;
    fd.open(dir ~ "/" ~ fileName);
    int ver;
    fd.rawRead((&ver)[0..1]);
    if (ver != VERSION_NUM)
      throw new Error("Wrong version num");
    fd.rawRead((&seed)[0..1]);
    inputRecord = new InputRecord!(PadState);
    inputRecord.load(fd);
    fd.close();
  }
}

# val-and-rick for [PortMaster](https://portmaster.games/)

<img src="_images/large-6fb8eeba11b82c6e788bc54ab7cc3d18.png" alt="val-and-rick screenshot">

From the description found in val-and-rick's Debian package

> Val and Rick is probably the precursor to Gunroar, featuring similar controls but in a different environment. Only 2D sprites and backgrounds are used in what seems like a tribute to Xevious and Star Soldier.

This is yet another piece of Kenta-Cho's bullet hell shumps. It's less known than others like noiz2sa or rRootage, yet it's the same enjoyable and exciting as ever.

The source is taken from the repository for [Debian Trixia](https://packages.debian.org/trixie/val-and-rick), added some of the patches for Debian itself, as well as the changes seen from [@Cebion](https://github.com/Cebion) done on [Gunroar](https://github.com/Cebion/gunroar_pm) and [Parsec47](https://github.com/Cebion/parsec47_pm/) to make it PortMaster compatible.

[BindBC-SDL for SDL2](https://github.com/BindBC/bindbc-sdl/tree/SDL2) is used for the SDL binding. It's licensed under the [Boost Software License](https://www.boost.org/LICENSE_1_0.txt).

## Build instructions

You should be able to build it for x86_64 and arm64 (where I enjoy the game on a Raspberry Pi CM4).

<img src="_images/PXL_20260620_085906504.MV.jpg" alt="val-and-rick on PSPi6 CM4">

In a Debian Trixia container/machine, install these:

```
gdc
gdc-14-aarch64-linux-gnu
gcc-14-aarch64-linux-gnu
binutils-aarch64-linux-gnu
libbulletml-dev:arm64
libsdl2-dev:arm64
libglu1-mesa-dev:arm64
libsdl2-mixer-dev:arm64
libgl1-mesa-dev:arm64
crossbuild-essential-arm64 (needed for cross building the binary)
```

Remove `/usr/include/d/libbulletml.d` since it's using outdated D syntax.

Then invoke `build-linux.sh`, and you will get the binary.

When put on the device, you also need these folders available

```
barrage
images
sounds
```

As well as the files required for PortMaster/host to pick up as a port.


### TODO

- Make a Dockerfile to create reproducible, PortMaster-compliant build
- BGM is choppy - log file suggested ALSA buffer underrun issue

### Thanks

- [@Cebion](https://github.com/Cebion) for the sources available for reference
- [@othermod](https://github.com/othermod) for the [PSPi6](https://github.com/othermod/PSPi-Version-6) - really cool design where I can put my CM4 on the go
- [Kenta-cho](https://www.asahi-net.or.jp/~cs8k-cyu/index.html) for the game!

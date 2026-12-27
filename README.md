# Neo Turf Masters: distance from a bad lie

While you choose a club, hold D to show how far it goes from the current lie, and what
percentage of its printed distance that is, such as `79% 158y`. This appears directly above the
club's printed distance. It works in rough, deep
rough, bunkers and other penalised lies, but not on the tee, fairway or green, or with the
putter. It disappears when you release D or lock in the shot power. In a two-player game, only
the player whose turn it is can use it. Shots play exactly as before.

![Landolt in the rough with D held: the 2-iron's printed distance is 220 yards, and the display above it reads 68% 149y](screenshot.png)

*Landolt in the rough with D held. His 2-iron is printed as 220 yards, but effective distance is 149 yards or 68% power.*

## Applying the patch

You need the `.ips` patch file: `200-p1.p1.hazard-trainer.ips`. To apply it to your ROM:

1. Extract `200-p1.p1` from `turfmast.zip` (do not patch the zip itself)
2. Use an IPS patcher tool such as [Rom Patcher JS](https://www.marcrobledo.com/RomPatcher.js/) to apply `200-p1.p1.hazard-trainer.ips` to `200-p1.p1`

The patch file must be applied to the correct ROM file (SHA1 `e7ef87e1de21d2bb17ef17bb08657e92363f0e9a`).

## What the number means

Printed distance x (carry from this lie / carry from the fairway), for a straight, full power
shot on flat ground without wind. The game's lie penalty reduces launch speed, so the distance
lost is larger than the penalty in its table: 92% of the speed is about 78% of the distance.
The values were measured by running the game's own shot code for every golfer, lie and club.

These values differ from the ones on the [Mizuumi wiki](https://mizuumi.wiki/w/Neo_Turf_Masters)
because they are calculated from the game itself.

## What it changes

| File offset | 68000 address | Bytes | |
|---|---|---|---|
| `0x155B08` | `0x055B08` | 6 | call, each frame while choosing a club |
| `0x155BF6` | `0x055BF6` | 6 | call, each frame while the club changes |
| `0x155C28` | `0x055C28` | 6 | call, when club selection ends |
| `0x1E0000` | `0x0E0000` | 854 | code and distance table, in unused space |

## Building the patch

Building the patch requires the original `200-p1.p1` ROM file (extracted from `turfmast.zip`). The build script analyzes the ROM to generate an accurate patch file.

**Before building, extract `200-p1.p1` from `turfmast.zip` and place it in this directory.**

### Option 1: Docker (easiest)

A `Dockerfile` is included. Build and extract the patch file directly:
```
docker build --output type=local,dest=. .
```

This outputs `200-p1.p1.hazard-trainer.ips` to your current directory. The build will fail if `200-p1.p1` is not present.

### Option 2: Local build

Requires Python packages (listed in `requirements.txt`) and `vasmm68k_mot` (the Motorola 68000 assembler from vasm).

**Install vasm from binary:**

Download the archive for your platform from http://sun.hasenbraten.de/vasm/index.php?view=binrel and extract it:

| Platform | Archive |
|---|---|
| Linux x86_64 | `vasmm68k_mot_linux.tar.gz` |
| Windows 64-bit | `vasmm68k_mot_win64.zip` |
| Windows 32-bit | `vasmm68k_mot_win32.zip` |

There is no macOS or Linux ARM binary there, so use Docker on those. The Dockerfile runs the Linux x86_64 binary, which needs amd64 emulation on an ARM machine.

Then run:
```
pip install -r requirements.txt
python3 build.py 200-p1.p1 path/to/vasmm68k_mot
```

This writes `200-p1.p1.hazard-trainer.ips`, as the Docker build does.

## Acknowledgments

This code was generated with [Claude](https://claude.ai) with reference to the [ntm-decomp](https://github.com/blakebratcher/ntm-decomp) repository, a byte-exact decompilation of Neo Turf Masters / Big Tournament Golf for Neo Geo.

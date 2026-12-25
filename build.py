#!/usr/bin/env python3
"""Assemble lie_distance.s and write 200-p1.p1.hazard-trainer.ips for 200-p1.p1.

    build.py 200-p1.p1 [path to vasmm68k_mot]
"""
import hashlib
import pathlib
import re
import struct
import subprocess
import sys
import tempfile

HERE = pathlib.Path(__file__).resolve().parent
SHA1 = "e7ef87e1de21d2bb17ef17bb08657e92363f0e9a"
FIXED = 0x100000                    # file offset of 68000 address 0
CODE = 0xE0000
# (address, original bytes, offset of the replacement routine in the code)).
HOOKS = (
    (0x55B08, "4A3900107084", "idle_hook"),     # tst.b $107084.l
    (0x55BF6, "042E0010003B", "step_hook"),     # subi.b #$10,$3b(a6)
    (0x55C28, "4EB900000598", "done_hook"),     # jsr $598.l
)


def swap(data):
    out = bytearray(data)
    out[0::2], out[1::2] = out[1::2], out[0::2]
    return bytes(out)


rom = pathlib.Path(sys.argv[1]).read_bytes()
vasm = sys.argv[2] if len(sys.argv) > 2 else "vasmm68k_mot"
if hashlib.sha1(rom).hexdigest() != SHA1:
    sys.exit("not the stock 200-p1.p1")
with tempfile.TemporaryDirectory() as tmp:
    out = pathlib.Path(tmp, "code.bin")
    subprocess.run([vasm, "-quiet", "-Fbin", "-m68000", "-o", out,
                    "-L", tmp + "/list", "lie_distance.s"], cwd=HERE, check=True)
    code = out.read_bytes()
    listing = pathlib.Path(tmp, "list").read_text()
code += bytes(len(code) & 1)

# vasm lists each symbol as "name  A:address"
labels = {m[1]: int(m[2], 16) for m in re.finditer(r"^(\w+)\s+A:([0-9A-F]+)$", listing, re.M)}
patches = [(address, bytes.fromhex(old), b"\x4e\xb9" + struct.pack(">I", labels[name]))
           for address, old, name in HOOKS]
patches.append((CODE, bytes(len(code)), code))

ips = b"PATCH"
for address, old, new in patches:
    offset = FIXED + address
    if swap(rom[offset:offset + len(new)]) != old:
        sys.exit(f"unexpected ROM contents at {offset:#x}")
    ips += offset.to_bytes(3, "big") + struct.pack(">H", len(new)) + swap(new)
    print(f"file {offset:#08x}-{offset + len(new) - 1:#08x}  68000 {address:#08x}  {len(new)} bytes")
(HERE / "200-p1.p1.hazard-trainer.ips").write_bytes(ips + b"EOF")

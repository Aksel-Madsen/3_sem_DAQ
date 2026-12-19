import os
import select
import fcntl
import time

# Koshava 5 magnetometer, VID:PID = 21c5:03e8 (VUKIC COMPUTER INSTRUMENTS)
# Output/input reports (0x00-0x10) just echo byte 0 + a fixed "K2" suffix,
# not real opcodes. The descriptor also declares a 2-byte FEATURE report,
# which needs HIDIOCGFEATURE/HIDIOCSFEATURE ioctls instead of read()/write().
path = "/dev/hidraw0"

# Linux ioctl encoding (asm-generic/ioctl.h)
_IOC_READ = 2
_IOC_WRITE = 1


def _ioc(direction, type_char, nr, size):
    return (direction << 30) | (size << 16) | (ord(type_char) << 8) | nr


def hidiocgfeature(length):
    return _ioc(_IOC_READ | _IOC_WRITE, "H", 0x07, length)


def hidiocsfeature(length):
    return _ioc(_IOC_READ | _IOC_WRITE, "H", 0x06, length)


fd = os.open(path, os.O_RDWR)

# Report ID byte (0, device doesn't use report IDs) + 2 feature data bytes
buf = bytearray(3)
try:
    fcntl.ioctl(fd, hidiocgfeature(len(buf)), buf, True)
    print("Current feature report:", buf.hex())
except OSError as e:
    print("GFEATURE failed:", e)

# Try setting the feature byte(s) to a few values and see if that changes
# anything, or makes the device start pushing input reports on its own.
for value in [0x00, 0x01, 0xFF]:
    set_buf = bytearray([0x00, value, 0x00])
    try:
        fcntl.ioctl(fd, hidiocsfeature(len(set_buf)), set_buf, True)
        print(f"Set feature to 0x{value:02x}")
    except OSError as e:
        print(f"SFEATURE(0x{value:02x}) failed:", e)
        continue

    get_buf = bytearray(3)
    try:
        fcntl.ioctl(fd, hidiocgfeature(len(get_buf)), get_buf, True)
        print("  Feature now reads:", get_buf.hex())
    except OSError as e:
        print("  GFEATURE failed:", e)

    # Listen for a couple seconds in case this unlocked spontaneous input reports
    deadline = time.time() + 2.0
    while time.time() < deadline:
        ready, _, _ = select.select([fd], [], [], 0.2)
        if ready:
            reply = os.read(fd, 64)
            print("  Input report:", reply.hex())

os.close(fd)

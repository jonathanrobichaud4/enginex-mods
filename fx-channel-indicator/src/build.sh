#!/bin/sh
# Builds ../lib/libfxbands.so for the SC LIVE 4 (32-bit ARM, hard float). Ubuntu 24.04:
#   sudo apt install gcc-arm-linux-gnueabihf
# The deck has glibc 2.39, the same as Ubuntu 24.04.
set -eu
cd "$(dirname "$0")"
arm-linux-gnueabihf-gcc -O2 -Wall -Wextra -march=armv7-a -mfpu=neon -mfloat-abi=hard \
    -shared -fPIC -Wl,-z,now -Wl,-z,defs -Wl,-z,max-page-size=4096 \
    -o ../lib/libfxbands.so fxbands.c -ldl -lpthread -lm
arm-linux-gnueabihf-strip ../lib/libfxbands.so
ls -l ../lib/libfxbands.so

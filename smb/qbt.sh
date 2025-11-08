#!/bin/bash
set -e

# Quick Build and Test for SuperMarioBros-C
cd /game/smb/
echo "[QBT] Starting Quick Build and Test for SuperMarioBros-C..."

if [ -d build ]; then
    rm -rf build
    echo "[QBT] Removed existing build directory and created a new one."
fi

mkdir build
cd build
export AFL_LLVM_DENYLIST=/game/vgFuzz/smb/denylist.txt
echo "[QBT] Trying cmake..."
if ! cmake .. -DCMAKE_BUILD_TYPE=Debug -DCMAKE_CXX_COMPILER=afl-clang-fast++ -DCMAKE_C_COMPILER=afl-clang-fast; then
    echo "[QBT] CMAKE failed!"
    exit 1
fi
echo "[QBT] Trying make..."
if ! make -j16; then
    echo "[QBT] Make failed!"
    exit 1
fi
make -j16
echo "[QBT] Build completed."

cp "../Super Mario Bros. (JU) (PRG0) [!].nes" "./"

echo "[QBT] Testing with one fuzz input from seed/1"
echo "[QBT] Do Check if the program runs without any error or endless loop!"
./smbc 0 < ../seed/a
echo "[QBT] Test completed."
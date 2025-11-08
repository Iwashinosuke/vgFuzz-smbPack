#!/bin/bash

set -e


echo "[BUILD] Reading config..."
if [ -f /game/vgFuzz/smb/mode.conf ]; then
    source /game/vgFuzz/smb/mode.conf
    echo "Config loaded."

    # コンフィグによる割り当て
    # Clear existing env vars first
    # unset MODE_IJON
    # unset MODE_VGIN
    # unset VGFUZZ_CR1
    # unset VGFUZZ_CR2

    sutName="smbc"
    modeFlags=""

    methodName=""
    if [ "$Method" == "0" ]; then
        methodName="NON_SUT"
    elif [ "$Method" == "1" ]; then
        methodName="DICT"
        sutName="smbc_dict"
    elif [ "$Method" == "2" ]; then
        methodName="IJON"
        modeFlags+=" -DMODE_IJON=1 -D_USE_ION=1"
        sutName="smbc_ijon"
    elif [ "$Method" == "3" ]; then
        methodName="VGIN"
        modeFlags+=" -DMODE_VGIN=1"
        sutName="smbc_vgin"
    elif [ "$Method" == "4" ]; then
        methodName="DICT+IJON"
        modeFlags+=" -DMODE_IJON=1 -D_USE_ION=1 -DMODE_VGIN=1"
        sutName="smbc_ijon_vgin"
    else
        echo "Unknown Method: $Method"
        exit 1
    fi

    


    # crashTypeName=""
    # if [ "$CrashType" == "0" ]; then
    #     crashTypeName="CRASH1"
    #     export VGFUZZ_CR1
    #     sutName="${sutName}_cr1"
    # elif [ "$CrashType" == "1" ]; then
    #     crashTypeName="CRASH2"
    #     export VGFUZZ_CR2
    #     sutName="${sutName}_cr2"
    # else
    #     echo "Unknown CrashType: $CrashType"
    #     exit 1
    # fi

    echo "Method: $Method ($methodName)"
    # echo "CrashType: $CrashType ($crashTypeName)"
else
    echo "No config file found. Stop Compiling."
    exit 1
fi


echo "[BUILD] Setting denylist..."
if [ -f /game/vgFuzz/smb/denylist.txt ]; then
    export AFL_LLVM_DENYLIST=/game/vgFuzz/smb/denylist.txt
    echo "Setting denylist to /game/vgFuzz/smb/denylist.txt"
else
    echo "No denylist file found. Stop Compiling."
    exit 1
fi


echo "[BUILD] Starting Build for SuperMarioBros-C..."
cd /game/smb/

if [ -d build ]; then
    rm -rf build
    echo "[BUILD] Removed existing build directory and created a new one."
fi

mkdir build
cd build
echo "[BUILD] Trying cmake..."
if ! cmake .. $modeFlags -DCMAKE_BUILD_TYPE=Debug -DCMAKE_CXX_COMPILER=afl-clang-fast++ -DCMAKE_C_COMPILER=afl-clang-fast; then
    echo "[BUILD] CMAKE failed!"
    exit 1
fi
echo "[BUILD] Trying make..."
if ! make CFLAGS="$CFLAGS" -j16; then
    echo "[BUILD] Make failed!"
    exit 1
fi
make -j16
echo "[BUILD] Build completed."


echo "[BUILD] Copying SUT to /game/vgFuzz/smb/sut/ ..."
cp "smbc" "/game/vgFuzz/smb/sut/$sutName"

cd /game/vgFuzz/smb/sut/
echo "[BUILD] Testing with one fuzz input from in/default/1"
echo "[BUILD] Do Check if the program runs without any error or endless loop!"
./$sutName 0 < ../in/default/a
echo "[BUILD] Test completed."
echo "[BUILD] All done."
echo "Created: /game/vgFuzz/smb/sut/$sutName"
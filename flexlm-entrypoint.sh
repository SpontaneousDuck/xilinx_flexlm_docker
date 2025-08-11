#!/bin/bash
set -e


INSTALL_DIR="/usr/local/bin"

# Find the first zip file in /home
ZIP_PATH=$(find /home -maxdepth 1 -type f -name "*.zip" | head -n 1)
if [ -z "$ZIP_PATH" ]; then
    echo "[flexlm-entrypoint] ERROR: No FlexLM zip file found in /home!" >&2
    exit 1
fi

# Only install if not already present
if [ ! -f "$INSTALL_DIR/lmgrd" ]; then
    echo "[flexlm-entrypoint] Installing FlexLM binaries from $ZIP_PATH..."
    unzip "$ZIP_PATH" -d /home
    # Find the lnx64.o directory inside the extracted tree
    LNX64_DIR=$(find /home -type d -name "lnx64.o" | head -n 1)
    if [ -z "$LNX64_DIR" ]; then
        echo "[flexlm-entrypoint] ERROR: lnx64.o directory not found after extracting $ZIP_PATH!" >&2
        exit 1
    fi
    cp -v $LNX64_DIR/* "$INSTALL_DIR" || true
    chmod +x "$INSTALL_DIR"/lmgrd "$INSTALL_DIR"/lmutil "$INSTALL_DIR"/xilinxd || true
    # Clean up extracted directories
    EXTRACTED_DIR=$(dirname "$LNX64_DIR")
    rm -rf "$EXTRACTED_DIR"
    echo "[flexlm-entrypoint] FlexLM install complete."
fi

# Ensure /usr/tmp exists
mkdir -p /usr/tmp
ldconfig

# Start lmgrd in the background
lmgrd -z -c /home/xilinx_xup.lic -l /home/lm.log &
LMGRD_PID=$!

# Wait for the log file to be created
while [ ! -f /home/lm.log ]; do
    sleep 1
    # If lmgrd exited, break
    if ! kill -0 $LMGRD_PID 2>/dev/null; then
        echo "lmgrd exited unexpectedly."
        wait $LMGRD_PID
        exit $?
    fi
    echo "Waiting for /home/lm.log to be created..."
done

# Tail the log file
exec tail -F /home/lm.log

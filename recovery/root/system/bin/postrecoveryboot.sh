#!/system/bin/sh
# Copyright (c) 2026 ssch71
# SPDX-License-Identifier: GPL-3.0-or-later
#
# Run a pending OpenRecoveryScript on this FBE device.
#
# TWRP only runs /cache/recovery/openrecoveryscript at startup while
# tw_is_encrypted is 0 (twrp.cpp: "Run any outstanding OpenRecoveryScript").
# On z3q /data is file-based encrypted and TWRP decrypts it on its own without
# a decrypt page, which leaves tw_is_encrypted at 1, so the script is skipped
# and Android deletes it on the next boot. UN1CA Updates installs through that
# script, and ended up on the TWRP main menu instead.
#
# This hook runs before that check. Take the script over and feed its lines to
# the running TWRP through the twrp command (ORS input pipe), which waits until
# the GUI and the ORS listener are up; /data is decrypted by then.

ORS=/cache/recovery/openrecoveryscript
JOB=/tmp/unica_ors

if ! grep -q " /cache " /proc/mounts; then
    mount -t ext4 /dev/block/bootdevice/by-name/cache /cache 2>/dev/null || exit 0
    MOUNTED=1
fi
if [ ! -s "$ORS" ]; then
    [ -n "$MOUNTED" ] && umount /cache
    exit 0
fi
cp "$ORS" "$JOB" && rm -f "$ORS"
sync
[ -n "$MOUNTED" ] && umount /cache

(
    while IFS= read -r line || [ -n "$line" ]; do
        case "$line" in ''|'#'*) continue ;; esac
        echo "ors: $line"
        # word-split on purpose: twrp takes the command and its arguments
        twrp $line
    done < "$JOB"
) < /dev/null > /tmp/unica_ors.log 2>&1 &

exit 0

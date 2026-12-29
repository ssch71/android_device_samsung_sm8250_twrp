#!/system/bin/sh
# Copyright (c) 2026 ssch71
# SPDX-License-Identifier: GPL-3.0-or-later
#
# Run a pending OpenRecoveryScript on this FBE device, then boot Android.
#
# TWRP only runs /cache/recovery/openrecoveryscript at startup while
# tw_is_encrypted is 0 (twrp.cpp: "Run any outstanding OpenRecoveryScript").
# On gts7lwifi /data is file-based encrypted and TWRP decrypts it on its own without
# a decrypt page, which leaves tw_is_encrypted at 1, so the script is skipped
# and Android deletes it on the next boot. UN1CA Updates installs through that
# script, and ended up on the TWRP main menu instead.
#
# This hook runs before that check. Take the script over and hand the whole
# file to the running TWRP with "twrp runscript", which waits until the GUI and
# the ORS listener are up (/data is decrypted by then) and runs it with TWRP's
# own script engine, stopping at the first failing command.
#
# At startup TWRP then reboots into Android once the script succeeded
# (openrecoveryscript.cpp: Run_OpenRecoveryScript_Action), but runscript does
# not. Do that reboot here, the same way: wait 2 seconds and use TWRP's own
# reboot (twrp reboot, "reboot,"), like Reboot > System. A bare "adb reboot"
# sends "reboot,adb", which lands back in recovery on these devices.
# Success means every install of the script logged "Updater process ended
# with RC=0". A script with its own reboot line reboots by itself.

ORS=/cache/recovery/openrecoveryscript
JOB=/tmp/unica_ors
RUN=/tmp/unica_ors.run
LOG=/tmp/recovery.log
OK="Updater process ended with RC=0"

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
    cat "$JOB"
    # runscript deletes the file it runs, keep $JOB for the log
    cp "$JOB" "$RUN"

    INSTALLS="$(grep -c '^install ' "$JOB")"
    BEFORE="$(grep -c "$OK" "$LOG" 2>/dev/null)"
    twrp runscript "$RUN"
    AFTER="$(grep -c "$OK" "$LOG" 2>/dev/null)"
    DONE=$(( ${AFTER:-0} - ${BEFORE:-0} ))

    if grep -q '^reboot' "$JOB"; then
        echo "ors: script reboots by itself"
    elif [ "$INSTALLS" -gt 0 ] && [ "$DONE" -ge "$INSTALLS" ]; then
        echo "ors: $DONE of $INSTALLS installs succeeded, rebooting into Android"
        sync
        sleep 2
        twrp reboot
    else
        echo "ors: $DONE of $INSTALLS installs succeeded, staying in recovery"
    fi
) < /dev/null > /tmp/unica_ors.log 2>&1 &

exit 0

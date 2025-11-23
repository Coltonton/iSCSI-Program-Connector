#!/bin/bash

SERVICE="plexmediaserver"      # Service to activate/restart
TARGET_IQN="iqn.2025-11.net.poopoo:pee:iqn.2025-11.net.poopoo:media" # iSCSI target IQN
TARGET_IP="192.168.1.XXX"      # iSCSI target IP
MOUNT_POINT="/mnt/media"  # Desired mount point on system
MOUNT_FORMAT="exfat"           # iSCSI Targets file format - blank for auto

## Check active iSCSI sessions
if iscsiadm -m session | grep -q "$TARGET_IQN"; then
    echo "|✓| Target $TARGET_IQN is already connected!"
else
    echo "|X| Target $TARGET_IQN is NOT connected."
    echo "|↺|  Connecting $TARGET_IQN"
    iscsiadm -m node -T "$TARGET_IQN" -p "$TARGET_IP" --login
    iscsiadm -m node -T "$TARGET_IQN" -p "$TARGET_IP" --op update -n node.startup -v automatic
    echo "|✓| Target $TARGET_IQN should now be connected."
fi

##Detect the newly connected iSCSI device
DEVICE=$(lsblk -ndo NAME,TYPE,TRAN | grep "iscsi" | awk '$3=="iscsi"{print $1}' | tail -n1)
DEVICE="/dev/$DEVICE"
echo "|✓| Target $TARGET_IQN Connected as $DEVICE."

## Mount to location if not mounted
if findmnt "$MOUNT_POINT" > /dev/null; then
    echo "|✓| Already Mounted at $MOUNT_POINT"
else
    echo "|X| Not mounted..."
    if [ -z "$MOUNT_FORMAT" ]; then
        mount "$DEVICE" "$MOUNT_POINT"
    else
        mount -t "$MOUNT_FORMAT" "$DEVICE" "$MOUNT_POINT"
    fi
    echo "|✓|  Mounted Target $TARGET_IQN at $MOUNT_POINT"
fi

## Restart Service
if systemctl is-active --quiet "$SERVICE"; then
    echo "|↺| $SERVICE is running, restarting..."
    systemctl restart "$SERVICE"
    echo "|✓| $SERVICE restarted!"
else
    echo "|↺| $SERVICE is not running, starting..."
    systemctl start "$SERVICE"
    echo "|✓| $SERVICE started!"
fi
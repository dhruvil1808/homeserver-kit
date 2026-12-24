#!/bin/sh
# go2rtc runs this each time it connects. home-map finds the camera by its hardware address (/etc/home-map.json)
# and keeps its current address in camera-ip, so nothing needs changing when the router gives it a new one.
read -r ip < /run/home-map/camera-ip || exit 1
echo "rtsp://@@CAMERA_USER@@:$(cat "$CREDENTIALS_DIRECTORY/CAM_PASS")@${ip}:@@CAMERA_PORT@@@@CAMERA_PATH@@#media=video"

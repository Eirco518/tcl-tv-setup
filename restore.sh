#!/bin/sh
# TCL TV setup restore — install apps, set default launcher, apply debloat set
# Recorded from TCL ak30a5 (Android 9) on 2026-12-18. APKs live in ./apks (not in git).
# Usage: ./restore.sh <TV_IP>
set -u
IP="${1:?usage: restore.sh <TV_IP>}"
DIR="$(cd "$(dirname "$0")" && pwd)"
adb connect "$IP:5555"
S="adb -s $IP:5555 shell"

echo "== Installing APKs from $DIR/apks =="
for apk in "$DIR"/apks/*.apk; do
  [ -f "$apk" ] || { echo "No APKs found in $DIR/apks — see README (APKs are not in git)"; break; }
  echo "-- $apk"
  adb -s "$IP:5555" install -r -d "$apk" || echo "FAILED: $apk (continue)"
done

echo "== Setting default launcher: com.tcl.cyberui/.MainActivity =="
$S cmd package set-home-activity com.tcl.cyberui/.MainActivity || \
  echo "set-home-activity failed; pick CyberUI manually in TV settings > default launcher"

echo "== Applying debloat: disabling 13 =="
for p in com.tcl.TFDS.service com.tcl.bi com.tcl.browser com.tcl.healthinfo \
  com.tcl.recognize.service com.tcl.tclmusic com.tcl.tvweishi com.tcl.usagestats \
  com.tcl.usercenter com.tcl.versionUpdateApp com.tcl.vod com.tcl.wholenetsearch \
  com.tcl.xian.StartandroidService; do
  $S pm disable-user --user 0 "$p" || echo "skip disable $p"
done

echo "== Applying debloat: removing for user 0 (18) =="
for p in com.sohu.inputmethod.sogou.tv com.tcl.appmarket2 com.tcl.appreciate.art \
  com.tcl.bootadservice com.tcl.c2dm.client com.tcl.common.weather com.tcl.convergehome \
  com.tcl.ffeducation com.tcl.ffkaraoke com.tcl.gamecenter com.tcl.imageplayer \
  com.tcl.miracast com.tcl.playskill com.tcl.tliveplay com.tcl.tshop \
  com.tcl.tvhealthcheck com.tcl.walleve com.tcl.weixin; do
  $S pm uninstall --user 0 "$p" || echo "skip uninstall $p"
done

echo "== Verify =="
$S cmd package resolve-activity --brief -a android.intent.action.MAIN -c android.intent.category.HOME
$S pm list packages -3
echo "Done. Reboot the TV, then re-login Emby/Jellyfin and re-add TVBox source config."

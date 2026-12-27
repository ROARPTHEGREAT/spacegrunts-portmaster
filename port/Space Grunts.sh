#!/bin/bash

XDG_DATA_HOME=${XDG_DATA_HOME:-$HOME/.local/share}

if [ -d "/opt/system/Tools/PortMaster/" ]; then
  controlfolder="/opt/system/Tools/PortMaster"
elif [ -d "/opt/tools/PortMaster/" ]; then
  controlfolder="/opt/tools/PortMaster"
elif [ -d "$XDG_DATA_HOME/PortMaster/" ]; then
  controlfolder="$XDG_DATA_HOME/PortMaster"
else
  controlfolder="/roms/ports/PortMaster"
fi

source "$controlfolder/control.txt"
[ -f "${controlfolder}/mod_${CFW_NAME}.txt" ] && source "${controlfolder}/mod_${CFW_NAME}.txt"
get_controls

GAMEDIR="/${directory#/}/ports/spacegrunts"
GAMEJAR="$GAMEDIR/gamedata/spacegrunts.dat"
SAVEDIR="$GAMEDIR/saves"
weston_runtime="weston_pkg_0.2"
java_runtime="zulu17.54.21-ca-jre17.0.13-linux"
weston_dir="/tmp/weston"
export JAVA_HOME="/tmp/javaruntime"

> "$GAMEDIR/log.txt" && exec > >(tee "$GAMEDIR/log.txt") 2>&1

fail() {
  pm_message "Space Grunts: $1"
  sleep 5
  exit 1
}

[ -f "$GAMEJAR" ] || fail "Copy spacegrunts.dat from your GOG install into ports/spacegrunts/gamedata."

# The game names its save file "config.prefs" plus four trailing spaces, which
# FAT refuses. Make a copy of that one class using ".xml" instead of the spaces.
prefs_class="com/orangepixel/spacegrunts/DesktopPreferences.class"
if [ ! -f "$GAMEDIR/patched/.done" ]; then
  $ESUDO mkdir -p "$GAMEDIR/patched/$(dirname "$prefs_class")"
  unzip -p "$GAMEJAR" "$prefs_class" > "$GAMEDIR/patched/$prefs_class"
  [ "$(dd if="$GAMEDIR/patched/$prefs_class" bs=1 skip=1424 count=16 2>/dev/null)" = "config.prefs    " ] \
    || fail "Unsupported spacegrunts.dat. This port needs the GOG version 1.7.5."
  printf '.xml' | dd of="$GAMEDIR/patched/$prefs_class" bs=1 seek=1436 conv=notrunc 2>/dev/null \
    && touch "$GAMEDIR/patched/.done"
fi

mount_runtime() {
  $ESUDO mkdir -p "$2"
  if [ ! -f "$controlfolder/libs/$1.squashfs" ]; then
    [ -f "$controlfolder/harbourmaster" ] || fail "Please update PortMaster, see https://portmaster.games/"
    $ESUDO "$controlfolder/harbourmaster" --quiet --no-check runtime_check "$1.squashfs"
  fi
  [[ "$PM_CAN_MOUNT" != "N" ]] && $ESUDO umount "$2" 2>/dev/null
  $ESUDO mount "$controlfolder/libs/$1.squashfs" "$2" || fail "Could not mount $1. Go online and launch again."
}
mount_runtime "$weston_runtime" "$weston_dir"
mount_runtime "$java_runtime" "$JAVA_HOME"

# The game writes crash logs to the current directory
$ESUDO mkdir -p "$SAVEDIR"
cd "$SAVEDIR" || fail "Could not open the saves folder."

$GPTOKEYB2 "java" -c "$GAMEDIR/spacegrunts.ini" &
pm_platform_helper "$JAVA_HOME/bin/java"

# steamstub.jar and patched/ come before the game so their classes win
$ESUDO env WESTON_HEADLESS_WIDTH="$DISPLAY_WIDTH" WESTON_HEADLESS_HEIGHT="$DISPLAY_HEIGHT" \
  "$weston_dir/westonwrap.sh" headless noop kiosk crusty_glx_gl4es \
  PATH="$JAVA_HOME/bin:$PATH" JAVA_HOME="$JAVA_HOME" HOME="$SAVEDIR" XDG_DATA_HOME="$SAVEDIR" WAYLAND_DISPLAY= \
  java -Xmx256m -XX:+UseSerialGC -Duser.home="$SAVEDIR" \
  -cp "$GAMEDIR/steamstub.jar:$GAMEDIR/patched:$GAMEJAR" \
  com.orangepixel.spacegrunts.Main nocontroller

$ESUDO "$weston_dir/westonwrap.sh" cleanup
if [[ "$PM_CAN_MOUNT" != "N" ]]; then
  $ESUDO umount "$weston_dir"
  $ESUDO umount "$JAVA_HOME"
fi
pm_finish

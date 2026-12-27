#!/bin/sh
# Runs the offline tests under Wine. Needs ../../refs/x64/SOR4.exe (the game's exe, personal copy only).
set -e
cd "$(dirname "$0")"
CC=${CC:-x86_64-w64-mingw32-gcc}
WINE=${WINE:-/workspace/tools/wine-11.21-amd64-wow64/bin/wine}
export WINEPREFIX=${WINEPREFIX:-/workspace/tools/wineprefix} WINEDEBUG=-all
OUT=../../test; mkdir -p $OUT
$CC -O2 -o $OUT/meta_test.exe meta_test.c ../sor4meta.c
$CC -O2 -o $OUT/state_test.exe state_test.c ../sor4state.c ../sor4brain.c ../sor4meta.c
$CC -O2 -o $OUT/test_host2.exe test_host2.c
$CC -O2 -o $OUT/brain_test.exe brain_test.c ../sor4brain.c ../sor4state.c ../sor4meta.c
$CC -O2 -o $OUT/mania_test.exe mania_test.c ../sor4brain.c ../sor4state.c ../sor4meta.c
$CC -O2 -o $OUT/jitter_test.exe jitter_test.c ../sor4brain.c ../sor4state.c ../sor4meta.c
$CC -O2 -o $OUT/replay_test.exe replay_test.c ../sor4brain.c ../sor4state.c ../sor4meta.c
$CC -O2 -o $OUT/menu_test.exe menu_test.c ../sor4menu.c -lgdi32 -luser32
$CC -O2 -o $OUT/nav_test.exe nav_test.c ../sor4state.c ../sor4meta.c
$CC -O2 -o $OUT/fs_test.exe fs_test.c
$CC -O2 -o $OUT/pads_test.exe pads_test.c
cp ../../build/SDL2.dll $OUT/ && cp ../../third_party/sdl2-runtime/SDL2.dll $OUT/SDL2_real.dll
cp ../../refs/x64/SOR4.exe $OUT/
cd $OUT
echo "== resolver vs offline values";  timeout 300 $WINE ./meta_test.exe SOR4.exe | tail -1
echo "== fake world: search, identify, fight"; timeout 300 $WINE ./state_test.exe SOR4.exe > state_test.out; tail -3 state_test.out
grep -E '^m3|^m4|^m7' state_test.out
echo "== m4 brain: defense, combos, health budget, pickups, per-character moves (synthetic worlds)"; timeout 300 $WINE ./brain_test.exe > brain_test.out; grep -E '^FAIL' brain_test.out || true; echo "$(grep -c '^OK' brain_test.out) checks OK; $(tail -1 brain_test.out)"
echo "== v1.1 Bot skill: Easy = the v1.0 brain (no Normal-skill decision), Normal behaviors (synthetic worlds)"; timeout 300 $WINE ./mania_test.exe > mania_test.out; grep -E '^FAIL' mania_test.out || true; echo "$(grep -c '^OK' mania_test.out) checks OK; $(tail -1 mania_test.out)"
for L in m3-run1 m4-run1 m5-run1 m5.1-run1 m6-run1 m6-run1b m6.2-run1 m6.2-run1b m6.2-run1c m6.5-run1 m6.6-run1 m6.6-run1b m7.1-run1/SoR4Bots m7.2-run1/SoR4Bots m7.3-run2/SoR4Bots m7.4-run1/SoR4Bots v1.1-run2/SoR4Bots v1.1-run3/SoR4Bots; do if [ -f ../logs/$L.log ]; then echo "== brain replayed on the world snapshots of a real game log (logs/$L.log)"; timeout 300 $WINE ./replay_test.exe ../logs/$L.log; fi; done
for L in m6.6-run1 m6.6-run1b m6.5-run1; do if [ -f ../logs/$L.log ]; then echo "== m6.7 back-and-forth check: 3 bots walked 3 s from every snapshot of logs/$L.log (m6.6 build: 17 episodes on m6.6-run1)"; timeout 600 $WINE ./jitter_test.exe ../logs/$L.log | grep -E '^JITTER|jitter_test' || true; fi; done
for L in m6.6-run1b m7.3-run2/SoR4Bots m7.4-run1/SoR4Bots v1.1-run1/SoR4Bots v1.1-run2/SoR4Bots v1.1-run3/SoR4Bots; do if [ -f ../logs/$L.log ]; then echo "== v1.1 Normal skill (RB_SKILL=1) replayed on logs/$L.log"; RB_SKILL=1 timeout 300 $WINE ./replay_test.exe ../logs/$L.log | grep -E 'decisions|^replay: snapshots|^replay: OK|FAIL'; fi; done
for L in m6.6-run1 v1.1-run1/SoR4Bots v1.1-run2/SoR4Bots v1.1-run3/SoR4Bots; do if [ -f ../logs/$L.log ]; then echo "== v1.1 Normal skill (RB_SKILL=1) back-and-forth check on logs/$L.log"; RB_SKILL=1 timeout 600 $WINE ./jitter_test.exe ../logs/$L.log | grep -E '^JITTER|jitter_test' || true; fi; done
for L in v1.1-run1/SoR4Bots v1.1-run2/SoR4Bots v1.1-run3/SoR4Bots; do if [ -f ../logs/$L.log ]; then echo "== v1.1 stage 2: Normal skill as Axel (RB_CHAR=Axel: air special) replayed and back-and-forth checked on logs/$L.log"; RB_SKILL=1 RB_CHAR=Axel timeout 300 $WINE ./replay_test.exe ../logs/$L.log | grep -E 'decisions|^replay: OK|FAIL'; RB_SKILL=1 RB_CHAR=Axel timeout 600 $WINE ./jitter_test.exe ../logs/$L.log | grep -E '^JITTER|jitter_test' || true; fi; done
for CH in Max Floyd Estel Shiva Blaze Cherry Adam; do echo "== v1.1 stage 4: Normal skill as $CH (per-character specials) replayed and back-and-forth checked on logs/v1.1-run3"; RB_SKILL=1 RB_CHAR=$CH timeout 300 $WINE ./replay_test.exe ../logs/v1.1-run3/SoR4Bots.log | grep -E 'decisions|^replay: OK|FAIL'; RB_SKILL=1 RB_CHAR=$CH timeout 600 $WINE ./jitter_test.exe ../logs/v1.1-run3/SoR4Bots.log | grep -E '^JITTER|jitter_test' || true; done
echo "== v1.2 pad dedupe (Steam Deck / Steam Input / second SDL driver)"; timeout 60 $WINE ./pads_test.exe | tail -1
echo "== m7.1 character-select navigation (real roster of logs/m7-run1)"; timeout 120 $WINE ./nav_test.exe | grep -E "^FAIL|^  |Roo_SOR3|nav_test:"
for v in 1 0; do printf '[Display]\r\nForceBorderless=%s\r\n' $v > SoR4Bots.ini; echo "== v1.1 stage 3: ForceBorderless=$v (real SDL 2.32 under Wine on a 1920x1080 Xvfb screen)"; if command -v xvfb-run >/dev/null; then xvfb-run -a -s "-screen 0 1920x1080x24" timeout 120 $WINE ./fs_test.exe 2>/dev/null | grep -v "X connection"; else echo "(no xvfb-run: skipped)"; fi; grep -h "display:" SoR4Bots.log | cut -c14- | head -2; done
echo "== F7 menu model and drawing"; timeout 120 $WINE ./menu_test.exe menu_preview.bgra | tail -2
echo "decision log lines: $(grep -c ' decision: ' state_test.out); samples:"; grep ' decision: ' state_test.out | grep -E 'attack|approach|paused|not in any' | sort -u -t: -k2,2 | head -4
grep -E 'Found game.state|controllerId is|stick check|human-only|late human|^character select|in-level pause|after the GameState|pause:|respawn:|slot gone|^menu|^stage|^focus|^jumps|title-like' state_test.out | grep -v decision
printf '[Bots]\r\nP2Bot=1\r\n[Brain]\r\nFallbackToTestPattern=1\r\n[Debug]\r\nTestAssumeFocus=1\r\n' > SoR4Bots.ini
echo "== host: P2 bot ON, F7 menu open/close, fallback pattern (FallbackToTestPattern=1, focus assumed)"; timeout 120 $WINE ./test_host2.exe f7 | tail -3
printf '[Bots]\r\nP2Bot=1\r\n[Brain]\r\nFallbackToTestPattern=1\r\n' > SoR4Bots.ini
echo "== host: same, but no game window has focus (expect no presses, stick 0..0)"; timeout 120 $WINE ./test_host2.exe f7 | tail -2 | head -1
grep -h 'lost focus' SoR4Bots.log | head -1 | cut -c14-
printf '[Bots]\r\nP2Bot=1\r\n' > SoR4Bots.ini
echo "== host: P2 bot ON, F7, no game state, default settings (expect no presses, stick 0..0)"; timeout 120 $WINE ./test_host2.exe f7 | tail -2 | head -1
printf '[General]\r\nInputFallbackSeconds=1\r\n[Bots]\r\nP2Bot=1\r\nAttachMode=Auto\r\nReorderLatePads=1\r\nAttachDelayMs=500\r\n' > SoR4Bots.ini
echo "== host: late controller re-ordering"; timeout 120 $WINE ./test_host2.exe late | grep -E "CONTROLLERDEVICE|plugged"
printf '[General]\r\nInputFallbackSeconds=1\r\n[Bots]\r\nP2Bot=1\r\nAttachMode=Auto\r\nAttachDelayMs=500\r\n' > SoR4Bots.ini
echo "== host: late controller, default ReorderLatePads=0 (bot keeps index 0, nothing unplugged)"; timeout 120 $WINE ./test_host2.exe late | grep -E "CONTROLLERDEVICE|plugged"

printf '[Debug]\r\nTestAssumeFocus=1\r\n' > SoR4Bots.ini
echo "== host: F7 menu swallows the human's pad and keys, is driven by pad and keys, saves the choice"; timeout 120 $WINE ./test_host2.exe menu | grep -E "OK|FAIL|PASS|expect"
grep -h -E "Bots menu|Menu:|menu overlay|Renderer|saved" SoR4Bots.log | cut -c14- | head -12

echo "== logging: opened once, rotated once, not truncated, quit never blocks"
rm -f SoR4Bots.log SoR4Bots.prev.log SoR4Bots.pid*.log
printf '[Bots]\r\nP2Bot=1\r\n' > SoR4Bots.ini
timeout 120 $WINE ./test_host2.exe f7 > /dev/null; cp SoR4Bots.log run1.log
timeout 120 $WINE ./test_host2.exe f7 > /dev/null
echo "run1 log $(wc -c < run1.log) bytes; now: SoR4Bots.log $(wc -c < SoR4Bots.log) bytes, prev.log $(wc -c < SoR4Bots.prev.log) bytes"
cmp -s run1.log SoR4Bots.prev.log && echo "prev.log == run 1 log: OK" || echo "prev.log differs: FAIL"
echo "'opened once' headers in current log: $(grep -c 'log opened once' SoR4Bots.log)"
grep -h 'SDL_Quit done' SoR4Bots.log
echo "-- two processes at once in the same folder"
rm -f SoR4Bots.pid*.log
timeout 120 $WINE ./test_host2.exe f7 > /dev/null & sleep 1; timeout 120 $WINE ./test_host2.exe f7 > /dev/null; wait
ls SoR4Bots*.log | tr '\n' ' '; echo
grep -h 'ANOTHER PROCESS' SoR4Bots.pid*.log | cut -c1-120

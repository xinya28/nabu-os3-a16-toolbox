#!/system/bin/sh
# 每 900 秒：活跃 wakelock 快照 + 最近的 suspend/resume/wakeup 内核事件
LOG=/data/local/tmp/powerwatch-wl.log
STOP=/data/local/tmp/powerwatch.stop
while [ ! -f "$STOP" ]; do
	echo "# WL SNAP $(date +%s)" >> "$LOG"
	dumpsys power 2>/dev/null | grep -E "mWakefulness=|mHoldingDisplaySuspendBlocker=|Wake Locks: size=" >> "$LOG"
	dumpsys power 2>/dev/null | sed -n '/Wake Locks:/,/^$/p' | sed -n '2,25p' >> "$LOG"
	echo "# DMESG $(date +%s)" >> "$LOG"
	dmesg -t 2>/dev/null | grep -Ei "suspend|resume|wakeup|freeze|PM:" | tail -n 25 >> "$LOG"
	sleep 900
done
echo "# WL_STOP $(date +%s)" >> "$LOG"

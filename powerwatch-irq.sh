#!/system/bin/sh
# 每 600 秒追加一次完整 /proc/interrupts 快照（用于事后算增量、定位唤醒源）
LOG=/data/local/tmp/powerwatch-irq.log
STOP=/data/local/tmp/powerwatch.stop
while [ ! -f "$STOP" ]; do
	echo "# IRQ SNAP $(date +%s)" >> "$LOG"
	cat /proc/interrupts >> "$LOG"
	sleep 600
done
echo "# IRQ_STOP $(date +%s)" >> "$LOG"

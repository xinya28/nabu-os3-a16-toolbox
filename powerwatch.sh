#!/system/bin/sh
# 每 120 秒记一行：电池明细 + 休眠统计 + 屏幕状态
LOG=/data/local/tmp/powerwatch.log
STOP=/data/local/tmp/powerwatch.stop
[ -f "$LOG" ] || echo "# ts bt_ms status cap ch_uah cur_ua volt_uv temp_d10 susp_ok susp_fail last_failed_dev last_failed_errno autosleep wakefulness" > "$LOG"
while [ ! -f "$STOP" ]; do
	ts=$(date +%s)
	bt=$(awk '{printf "%d", $1*1000}' /proc/uptime)
	st=$(cat /sys/class/power_supply/battery/status 2>/dev/null)
	cap=$(cat /sys/class/power_supply/battery/capacity 2>/dev/null)
	ch=$(cat /sys/class/power_supply/battery/charge_counter 2>/dev/null)
	cur=$(cat /sys/class/power_supply/battery/current_now 2>/dev/null)
	volt=$(cat /sys/class/power_supply/battery/voltage_now 2>/dev/null)
	temp=$(cat /sys/class/power_supply/battery/temp 2>/dev/null)
	ok=$(cat /sys/power/suspend_stats/success 2>/dev/null)
	fl=$(cat /sys/power/suspend_stats/fail 2>/dev/null)
	lfd=$(cat /sys/power/suspend_stats/last_failed_dev 2>/dev/null)
	lfe=$(cat /sys/power/suspend_stats/last_failed_errno 2>/dev/null)
	as=$(cat /sys/power/autosleep 2>/dev/null)
	wf=$(dumpsys power 2>/dev/null | sed -n 's/.*mWakefulness=\([A-Za-z]*\).*/\1/p' | head -1)
	printf '%s %s %s %s %s %s %s %s %s %s %s %s %s %s\n' \
		"$ts" "$bt" "${st:-?}" "${cap:-?}" "${ch:-0}" "${cur:-0}" "${volt:-0}" "${temp:-0}" \
		"${ok:-0}" "${fl:-0}" "${lfd:-none}" "${lfe:-0}" "${as:-?}" "${wf:-unknown}" >> "$LOG"
	sleep 120
done
echo "# PW_STOP $(date +%s)" >> "$LOG"

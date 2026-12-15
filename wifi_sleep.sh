#!/system/bin/sh
# 休眠关 Wi-Fi（opt-in）：息屏且未在充电时关闭 Wi-Fi，亮屏后恢复；
# 充电（含充满）期间息屏不关，避免插电时白白断网。
# 由 service.sh 在存在 /data/adb/nabu_toolbox/wifi_sleep.on 时启动。
# 说明：靠系统事件 screen_toggled 驱动，不做轮询；关 Wi-Fi 期间用内核 wakelock 撑住，防止操作被休眠打断。

MARK=/data/local/tmp/wifi_sleep.disabled
LOG=/data/local/tmp/wifi_sleep.log
WAKE=/sys/power/wake_lock
UNWAKE=/sys/power/wake_unlock

log() { echo "$(date '+%m-%d %H:%M:%S') $*" >> "$LOG"; }

wifi_is_enabled() { cmd wifi status 2>/dev/null | grep -q '^Wifi is enabled'; }

is_charging() {
	[ "$WIFI_SLEEP_IGNORE_CHARGER" = "1" ] && return 1
	case "$(cat /sys/class/power_supply/battery/status 2>/dev/null)" in
		Charging|Full) return 0 ;;
	esac
	return 1
}

hold() { echo wifi_sleep > "$WAKE" 2>/dev/null; }
release() { echo wifi_sleep > "$UNWAKE" 2>/dev/null; }

on_screen_off() {
	hold
	if is_charging; then
		log "screen off: charging, keep Wi-Fi"
	elif wifi_is_enabled; then
		cmd wifi set-wifi-enabled disabled >/dev/null 2>&1 || svc wifi disable >/dev/null 2>&1
		echo $$ > "$MARK"
		log "screen off: Wi-Fi disabled"
	else
		log "screen off: Wi-Fi already off"
	fi
	release
}

on_screen_on() {
	if [ -f "$MARK" ]; then
		hold
		cmd wifi set-wifi-enabled enabled >/dev/null 2>&1 || svc wifi enable >/dev/null 2>&1
		rm -f "$MARK"
		log "screen on: Wi-Fi restored"
		release
	fi
}

log "daemon start (pid $$)"
case "$(dumpsys power 2>/dev/null | sed -n 's/.*mWakefulness=//p' | head -1)" in
	Awake) on_screen_on ;;
	*) on_screen_off ;;
esac

# 事件日志：screen_toggled: 0 息屏 / 1 亮屏。用 -T 从当前时刻开始，避免重放缓冲区里的历史事件。
START=$(date '+%m-%d %H:%M:%S.000')
logcat -b events -s screen_toggled -T "$START" 2>/dev/null | while read -r line; do
	case "$line" in
		*screen_toggled*": 0"*) on_screen_off ;;
		*screen_toggled*": 1"*) on_screen_on ;;
	esac
done
log "daemon exit (logcat stream ended)"

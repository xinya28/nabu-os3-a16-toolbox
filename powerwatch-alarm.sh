#!/system/bin/sh
# 每 300 秒记录一次 AlarmManager 统计摘要（Top Alarms），用于事后做差值得知哪些闹钟在唤醒。
# dumpsys alarm 的计数是自开机累计的，两次快照相减即该时段的触发/唤醒次数。
LOG=/data/local/tmp/powerwatch-alarm.log
STOP=/data/local/tmp/powerwatch.stop
while [ ! -f "$STOP" ]; do
	echo "# ALARM SNAP $(date +%s)" >> "$LOG"
	dumpsys alarm 2>/dev/null | awk '/Top Alarms:/{f=1} f && /Alarm Stats:/{exit} f{print}' >> "$LOG"
	sleep 300
done
echo "# ALARM_STOP $(date +%s)" >> "$LOG"

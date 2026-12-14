#!/system/bin/sh
# 启动三个耗电采集器。每个用 pidfile 判活——本机的 pkill/pgrep -f 对 shell 脚本不可靠，
# 会把调用者自己和已死的僵尸都算进去。
DIR=${1:-/data/adb/modules/nabu_toolbox}
STOP=/data/local/tmp/powerwatch.stop

if [ -f "$STOP" ]; then
	echo "powerwatch: stop file present, skip"
	exit 0
fi

for s in powerwatch powerwatch-irq powerwatch-wl powerwatch-alarm; do
	pidf=/data/local/tmp/$s.pid
	if [ -f "$pidf" ] && kill -0 "$(cat "$pidf" 2>/dev/null)" 2>/dev/null; then
		echo "powerwatch: $s already running"
		continue
	fi
	setsid sh "$DIR/$s.sh" >/dev/null 2>&1 &
	echo $! > "$pidf"
	echo "powerwatch: started $s (pid $!)"
done

# 更新记录

## v1.0.8

- 新增可选的「休眠关 Wi-Fi」：存在 `/data/adb/nabu_toolbox/wifi_sleep.on` 时，`service.sh` 启动
  `wifi_sleep.sh` 守护进程（掉线由监督循环自愈）。息屏且未在充电时关闭 Wi-Fi，亮屏后恢复；充电期间息屏不处理。
  日志写入 `/data/local/tmp/wifi_sleep.log`。

## v1.0.7

- 耗电采集新增第四个采集器 powerwatch-alarm.sh：每 300 秒把 `dumpsys alarm` 的 Top Alarms 摘要写入
  `/data/local/tmp/powerwatch-alarm.log`，用于事后做差值得知哪些闹钟在唤醒设备。
- 它和另外三个采集器一样由 `powerwatch.on` 开关控制、开机自启、掉线自愈。

## v1.0.6

- 新增可选的开机自动耗电采集：存在 `/data/adb/nabu_toolbox/powerwatch.on` 时，`service.sh` 会拉起
  `powerwatch` / `powerwatch-irq` / `powerwatch-wl` 三个采集进程（分别记录电池明细、中断快照、
  wakelock 与挂起事件），并在监督循环里用 pidfile 判活自动重启。
- 采集是 opt-in：没有该开关文件时完全不启动，不影响其他使用者。
- 日志仍在 `/data/local/tmp/powerwatch*.log`；创建 `/data/local/tmp/powerwatch.stop` 可让采集自行退出。

## v1.0.5

- 修复系统返回键直接退出 WebUI：每次切页写入一条 history 记录并监听 `popstate`，现在会先回到上一级页面。

## v1.0.4

- 修复 WebUI 在 BakaSU 管理器里完全不生效：该管理器的 ksu.exec 是同步接口、只接受一个参数、直接返回 stdout，
  原来的代码按 `{errno, stdout, stderr}` 解析，取到 undefined 后整页交互失效。现在按真实接口实现，并用 `echo __rc=$?` 取退出码。
- 读取配置失败时不再覆盖现有配置；保存改为后台执行 apply.sh，避免界面卡住。
- 版本号改为从 module.prop 动态读取。

## v1.0.3

- 互斥锁记录持有者 pid：进程被杀后不会留下死锁（否则所有开关会静默失效）。
- 发现重复的 `penbtnd` 时自动清理并只保留一个。

## v1.0.2

- `apply.sh` 加互斥锁：WebUI 保存与 `service.sh` 监督循环并发调用时不再拉起重复的
  `penbtnd` / `adb_keep.sh`（重复守护进程会导致侧键动作被触发两次）。

## v1.0.1

- **WebUI 重做**：改为 Miuix 风格，首页只放四个功能开关与运行状态；调度参数、电池容量说明、
  ADB 保活说明、侧键映射各自独立成页，不再堆在一起。
- **支持管理器内检查更新**：`module.prop` 增加 `updateJson`，指向本仓库的 `update.json`。
- 修复守护进程判活在 toybox 下误匹配自身的问题（改用 `ps` + 自排除匹配）。

## v1.0.0

- 首个版本：把 `sched-tuning`、`battery-fix`、`adb-enable`、`pen-buttons` 四个模块合并为
  `nabu_toolbox`，用 WebUI 里的四个开关分别控制。
- 安装时自动停用旧模块（保留数据），卸载时恢复；自动导入旧的侧键配置。

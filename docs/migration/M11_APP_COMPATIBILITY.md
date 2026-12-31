# M11 应用装配兼容性说明

## 1. 构建与产物路径

- 当前构建入口：
  - `./scripts/zig-fast.sh build test-fast`：Zig fmt + Zig 单测（213 测试声明）+ C++ ABI smoke。
  - `./scripts/zig-fast.sh build test`：CMake/C++ oracle 子集（196/196）。
  - `./scripts/zig-fast.sh build gnb`：配置 `build-zig/cmake`（`ENABLE_ZIG_*=ON` 含 `ENABLE_ZIG_APPS=ON`）并构建 gNB；产物位于 `build-zig/cmake/apps/gnb/gnb`。
  - 兼容路径：`build/apps/gnb/gnb` 可通过复制最新 `build-zig/cmake/apps/gnb/gnb` 保持 ZeroMQ/B210 脚本的既有路径不变；M11 验证二进制 sha256 `8e354038...`，包含 `srsran_apps_zig` 符号。
- 静态 Zig 库：`zig-out/lib/libsrsran_apps_zig.a`（另有既有 `srsvec_zig`、`srsran_support_zig`、`srslog_zig`、`pcap_zig`、`config_zig`、`ran_zig`、`fapi_zig`、`proto_zig`、`up_zig`、`mac_zig`、`phy_zig`、`ofh_zig`、`radio_zig`）。
- 独立无 CMake 构建/物理删除 C++ 装配尚未切换到发布路径；当前仍保留 `zig-fast build gnb` → CMake 编排的过渡方式。

## 2. 启动方式与命令行

- 启动方式不变：`gnb -c <config.yaml> [--dryrun ...]`；`gnb_split_6` / `gnb_split_7_2` / `gnb_split_8` 目标与配置语法保持。
- CPU affinity 语法保持：逗号列表与闭区间 `start-stop`（例如 `0-3` 包含 0,1,2,3），并校验可用 CPU 位图。
- `--dryrun` 解析 32 个现有配置样例（含 `gnb_zmq_info.yaml`、`gnb_b210_n3.yaml`）退出码与输出与 fallback 完全一致；切片自动推导（`slicing.yml`）输出一致。
- 信号处理：
  - SIGINT/SIGTERM/SIGHUP 调用中断处理器并启动 5 秒 alarm；
  - SIGALRM 输出 `Could not stop application after 5 seconds. Forcing exit.`，调用清理处理器并 `SIGKILL` 退出；
  - 注册接口 ABI `srsran::register_interrupt_signal_handler` / `register_cleanup_signal_handler` 不变。

## 3. 配置兼容

- 配置 YAML/CLI schema 未改；RU OFH 应用校验保持原诊断文本与检查顺序（cell 数量、affinity、txrx、时序窗口、端口数量/重复、scaling、DPDK EAL）。
- 配置解析中 `zig/config` 既有迁移与 M11 `zig/apps` 迁移叠加后，`configs/*` 全量样本 dryrun 退出码与 stdout/stderr 与 fallback 一致（32/32）。

## 4. 日志与指标兼容

- 日志通道名和 JSON schema 未改（`METRICS`、`JSON_channel`、`app_resource_usage` 字段）。
- 应用资源指标计算迁入 Zig 后保持原单位与公式：`cpu_usage_percentage`、`cpu_utilization_nof_cpus`、`memory_usage` 字节数与尾随 `power_usage_watts` 计算接口一致。
- 能耗采样仍由 C++ `energy_consumption_reader`（powercap/RAPL）读取；Zig 计算环回差值与功率。

## 5. 保留边界

- C++：`main` 进程装配、CLI11 schema/YAML writer、app unit factories、事件循环/executor/timer、第三方 UHD/DPDK/ZeroMQ 适配，以及 gNB 日志初始化与组件启动顺序。
- 第三方/生成代码：CLI11、yaml-cpp、nlohmann::json、fmt、UHD、DPDK、ZeroMQ、ASN.1 生成代码。
- 下游脚本：`run_zero_zmq_e2e.sh`、`run_b210_stability_m11.sh` 仍使用兼容路径 `build/apps/gnb/gnb` 与 `srsRAN_4G/build/srsue/src/srsue`；M11 证据保存于 `results_zmq/m11_final1/` 与 `results_b210_m11_stability/`。

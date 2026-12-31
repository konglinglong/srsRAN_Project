# M11 完成报告：应用装配与 C++ 下线（应用层迁移切片）

- 状态：Completed（应用层纯逻辑、配置准入、指标 helper 与信号处理迁入 Zig；Zig/C++ 单测、回退/跨架构构建、配置矩阵、ZeroMQ 与双 B210 32 分钟长稳门禁全部通过）
- 日期：2026-12-31
- 分支：`zig-migration`
- 代码提交：`13669a3`（文档与验证证据单独提交）
- 范围：CPU affinity 解析、RU OFH 应用配置校验与时序窗口转换、MAC 地址解析、gNB slicing 自动推导、应用资源使用/能耗指标计算、信号处理注册与状态机；新增 `zig/apps` 模块与 `srsran_apps_zig` 静态库
- 说明：M11 按绞杀者迁移口径完成应用层可迁移纯逻辑与进程信号边界；C++ 仍保留 `main`/CLI11、YAML 序列化、app unit 装配、第三方 UHD/DPDK/ZeroMQ 与 gNB 启动管线薄适配；这些保留项在 `M11_COVERAGE_REVIEW.md` 中逐项列明，未将其宣称为已删除。

## 1. 边界与接线

- 新增扁平 C ABI：`include/srsran/zig/apps.h`（13 个导出）；Zig 实现：`zig/apps/root.zig`；Zig 测试：`zig/tests/apps_tests.zig`；静态库：`libsrsran_apps_zig.a`。
- 顶层 CMake 新增 `ENABLE_ZIG_APPS` / `SRSRAN_ZIG_APPS_LIB`；`build.zig` 增加 `apps` module/library/test、`test-fast`/`test` 依赖，以及 CMake configure 参数与库路径。
- 目标接线：
  - `srsran_cpu_affinities_helper`、`srsran_split_7_2_app_unit_helpers`、`srsran_resource_usage_app_service`、`gnb`/`gnb_split_*`、`srsran_support` 通过 `SRSRAN_USE_ZIG_APPS` 接入，原 C++ 逻辑保留在 `#else`；
  - `lib/support/signal_handling.cpp` 的注册与告警超时退出状态机迁入 Zig；C++ 仅保留 C ABI 薄封装；
  - 新增 `worker_manager_cpu_affinity_test` 与 `ru_ofh_config_validator_app_test` C++ oracle 测试（Zig ON 与 fallback OFF 均验证）。
- C ABI 仅传标量、`(ptr, len)`、POD `extern struct` 与 C 函数指针；Zig 侧校验空指针/长度/枚举并返回错误码；所有导出无动态分配、无锁（仅信号 handler 指针使用原子交换）、无线程。

## 2. 迁移内容

### 2.1 应用配置与准入

- **CPU affinity 解析**：逗号列表与 `start-stop` 区间、可用 CPU 位图校验、`std::stoi` 兼容整数解析、原错误码/错误 token/区间顺序诊断迁入 Zig；C++ 只格式化原始错误文本并填充 `os_sched_affinity_bitmask`。
- **RU OFH 应用配置校验**：cell/affinity/txrx 数量检查、DL/UL CP 与 DL UP 时序窗口符号时长检查、DL/UL/PRACH 端口数量与重复端口检查、RU scaling/legacy scaling 区间检查、DPDK EAL 参数检查迁入 Zig；C++ 保留原诊断文本与顺序。
- **RU OFH 时序窗口转换**：`Ta4_min/Ta4_max` 到接收窗口符号（floor/ceil）、`T1a_max/min` 到发送窗口 6 个符号字段（floor/ceil）迁入 Zig；C++ 继续计算 symbol duration 并填充配置结构体。
- **MAC 地址解析**：6 组 1–2 位十六进制 `%02x` 风格解析迁入 Zig，非法地址保持原诊断。
- **gNB slicing 自动推导**：DU cell slice 去重、CU-CP 已有 slice 过滤并补齐缺失 slice 的顺序敏感逻辑迁入 Zig；C++ 仅构建输入/输出数组并写回 `slice_cfg`。

### 2.2 指标与信号处理

- **应用资源指标**：CPU 百分比/CPU 利用率（微秒与纳秒计数按原公式精确复现）、内存字节数、能耗环形差值与功率 Watts 计算迁入 Zig；`app_resource_usage` 保留采样、日志与 metrics service 编排。
- **信号处理**：`SIGINT/SIGTERM/SIGHUP/SIGALRM` 处理状态机、首次中断调用已注册 C 回调后启动 5 秒 alarm、超时清理回调并强制退出迁入 Zig；C++ 接口函数仅转发到 Zig。

## 3. 验证证据

### Zig 与 C++ 单测

- `./scripts/zig-fast.sh build test-fast`：exit 0（Debug 与 `-Dtest-optimize=ReleaseSafe` 均通过）
  - Zig 测试声明：**213/213**（原有 208 + `apps_tests.zig` 5 个测试组，覆盖 13 个 M11 导出）
- `./scripts/zig-fast.sh build test`：**196/196** 通过
- M11 回归 CTest（Zig ON）：**166/166** 通过（M10 OFH/RU/radio 159 项 + 新增 affinity/RU app 测试 6 项 + `du_high_scheduler_cell_metrics_consumer_stdout_test`）
- 回退路径（全 `ENABLE_ZIG_*=OFF`，含 `ENABLE_ZIG_APPS=OFF`）：
  - 受影响目标（`srsran_support`、`srsran_cpu_affinities_helper`、`srsran_split_7_2_app_unit_helpers`、`srsran_resource_usage_app_service`、`gnb` 等）构建 **exit 0**；
  - M11 新增/相关 app 测试在 fallback 下 **7/7** 通过。
- 配置解析兼容：`build-zig/cmake/apps/gnb/gnb`（Zig ON）与 `build-zig/cmake-fallback/apps/gnb/gnb`（all Zig OFF）对 `configs/*.yml|yaml` + `gnb_zmq_info.yaml` + `gnb_b210_n3.yaml` 共 **32/32** 运行 `--dryrun`，退出码与 stdout/stderr 完全一致（`results_zmq/m11_final1/config_matrix.txt`）。
- 信号处理分发：独立 C 驱动测试注册 interrupt 处理后 `raise(SIGTERM)`，接收 `received_signal=15 expected=15`，exit 0（`results_zmq/m11_final1/signal_dispatch.log`）。
- ASAN+UBSAN（`build-zig/cmake-asan`）：新增 `worker_manager_cpu_affinity_test` 与 `ru_ofh_config_validator_app_test` 均 rc=0，无 sanitizer 输出（`results_zmq/m11_final1/asan/`）。

### 构建与跨架构

- `./scripts/zig-fast.sh build gnb`：**exit 0**（gNB 包含 `srsran_apps_zig` 符号，最终 sha256 `8e354038...`）
- `./scripts/zig-fast.sh build -Dcmake=false -Dtarget=aarch64-linux-gnu`：**exit 0**
- 原生库恢复与 `build-zig/cmake-test` 重配置通过。

### 系统验证

- ZeroMQ（`/data/workspace/srs/results_zmq/m11_final1/zmq/`）：通过：RACH、RRC Connected、PDU Session `10.45.1.2`、RRC NR reconfiguration 成功；三向 ping 5/5 0% 丢包；iPerf3 上行/下行 UDP 与 3 Mbps capacity 0% 丢包，上行 TCP receiver 51.2 Mbps；PUSCH `crc=OK 11971`、`crc=KO 0`。
- 双 B210 32 分钟长稳（`/data/workspace/srs/results_b210_m11_stability/`）：通过：连续运行 **1920 s（32 分钟）**；RACH、RRC Connected、PDU Session `10.45.1.2`、RRC NR reconfiguration 成功；初始/扩展 ping 双向 0% 丢包；持续双向 ping 各 **1919/1919 0% 丢包**；结束 ping 5/5 0% 丢包；65 个检查点全程 `gnb_alive=1 ue_alive=1 rf_failures=0`，`Real-time failure` 计数 0；最终二进制 sha256 `8e354038...`；证据含脚本、配置、日志与 sha256/符号归档。

## 4. 退出条件核对

| 退出条件 | 结果 |
|---|---|
| 应用层纯逻辑、配置、日志/指标 helper 与信号处理迁入 Zig | 通过：13 个导出，`zig/apps` + `srsran_apps_zig`，原始 C++ `#else` 保留 |
| 全量相关单测、集成测试与配置矩阵 | 通过：Zig 213/213；M11 CTest 166/166；fallback app 7/7；配置矩阵 32/32 输出一致 |
| `zig build` 构建入口与产物兼容说明 | 通过（当前阶段）：`zig-fast build gnb` exit 0，`M11_APP_COMPATIBILITY.md` 记录路径/启动/配置/日志/指标兼容；独立无 CMake 构建与删除全部 C++ 薄装配列入后续下线边界（见覆盖率评审） |
| ZeroMQ 快速回归 | 通过：`results_zmq/m11_final1/zmq/` |
| 双 B210 端到端与 32 分钟长稳 | 通过：`results_b210_m11_stability/`，详见 `M11_VALIDATION.txt` |

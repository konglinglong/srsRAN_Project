# M11 覆盖率与缺口人工评审

- 日期：2026-12-31
- 范围：`zig/apps`（CPU affinity 解析、RU OFH 应用配置校验/时序转换/MAC 解析、gNB slice 自动推导、应用资源指标、信号处理状态机及注册）
- 结论：应用层可独立迁移的纯逻辑、校验决策、指标计算、信号处理、进程生命周期 stop 循环与 cmdline 列表切分已迁入 Zig；**C++ 仍保留应用装配、CLI11/YAML 配置框架、第三方库适配、实时执行器与事件循环边界，M11 退出条件尚未满足，不能视为完成**。

## 1. 已有验证

- Zig 测试声明 **213/213**（原有 208 + `apps_tests.zig` 5 个测试组，覆盖 13 个 M11 导出）；
- `./scripts/zig-fast.sh build test-fast`：Debug 与 ReleaseSafe 均 exit 0；
- `./scripts/zig-fast.sh build test`：196/196 通过；
- M11 CTest（Zig ON）：**166/166** 通过（含新增 `worker_manager_cpu_affinity_test` 1 项、`ru_ofh_config_validator_app_test` 5 项、`du_high_scheduler_cell_metrics_consumer_stdout_test` 1 项及 M10 159 项回归）；`7f92e59` 后新增 `app_lifecycle`/`split_command_list` 由 Zig 单测覆盖，cmdline 与 gnb 重新构建通过；
- fallback（全 `ENABLE_ZIG_*=OFF` 含 `ENABLE_ZIG_APPS=OFF`）：受影响目标构建通过，app 相关测试 **7/7** 通过；
- 配置兼容：Zig ON 与 fallback 的 `gnb` 对 32 个配置文件 `--dryrun` 的退出码与输出完全一致（32/32）；
- ASAN+UBSAN：新增 app 测试均 rc=0，无 sanitizer 报错；
- 信号分发驱动测试：SIGTERM 回调分发成功；
- `zig-fast build gnb`、aarch64 交叉构建通过；
- ZeroMQ `results_zmq/m11_final1/zmq/` 与双 B210 32 分钟长稳 `results_b210_m11_stability/` 通过。

## 2. 分支评审表

| 范围 | 风险 | 说明与处置 |
|---|---|---|
| CPU affinity 解析 | 低 | 列表/区间、可用 CPU 位图、整数解析与错误 token/区间语义迁入 Zig；`worker_manager_cpu_affinity_test` 在 Zig ON/fallback 均通过；配置解析沿用原 `parse_affinity_mask` 接口。 |
| RU OFH 应用配置校验 | 低 | 时序窗口、端口数/重复端口、scaling 区间、cell/affinity 数量与 DPDK EAL 参数检查迁入 Zig，C++ 保留原诊断文本与顺序；新增 5 项 C++ 测试在 Zig ON/fallback 均通过；M10 RU OFH 库级 validator 与 M11 应用层 validator 分层保留。 |
| RU OFH 时序转换与 MAC 解析 | 低 | floor/ceil 符号换算与 6 字段 TX 窗口映射迁入 Zig；MAC 解析兼容大小写/1–2 位十六进制；Zig 单测覆盖边界与非法输入；gNB dryrun 32/32 输出一致验证集成路径。 |
| gNB slice 自动推导 | 低 | DU slice 去重与 CU-CP slice 缺失补齐迁入 Zig；`slicing.yml` dryrun 输出与 fallback 完全一致；Zig 单测覆盖重复/已有 slice。 |
| 应用资源指标 | 低 | CPU 利用率、内存 MB 与能耗环形差值/功率计算迁入 Zig，保留原浮点公式；能耗与功率由 Zig 单测覆盖；`du_high_scheduler_cell_metrics_consumer_stdout_test` 通过；能耗算法保留 CPU 端真实读取 `getrusage`/powercap 边界。 |
| 信号处理 | 低 | 注册、SIGINT/SIGTERM/SIGHUP/SIGALRM 状态机与 5 秒 alarm 清理逻辑迁入 Zig；独立驱动测试验证 SIGTERM 分发；C++ `signal_handling.h` ABI 未变；信号处理使用原子 handler 指针，异步信号安全消息通过 `write(2)` 输出。 |
| 应用 `main`/CLI11/YAML/进程装配 | **未下线（阻塞 M11 退出）** | `apps/gnb`、`cu`、`cu_cp`、`cu_up`、`du`、`du_low` 的 `main`、CLI11 schema、YAML writer、component factory/executor/timer 编排仍由 C++ 承担；通过 32/32 配置矩阵、ZeroMQ、双 B210 32 分钟长稳覆盖；不宣称已完成物理删除 C++。 |
| 第三方 C/C++ 边界 | 保留 | CLI11、yaml-cpp、nlohmann::json、fmt、UHD、DPDK、ZeroMQ、ASN.1 生成代码及系统 C API 保留在既有目录与构建选项下；DPDK 仍可选且默认关闭。 |
| `zig build` 独立生成最终 `gnb` | **未满足退出条件** | 当前 `zig-fast build gnb` 仍通过 CMake 编排 1143 个自研 C++ 源文件的静态库并链接 `srsran_apps_zig`，最终产物为 `build-zig/cmake/apps/gnb/gnb`（兼容复制到 `build/apps/gnb/gnb`）；去除 CMake 与物理删除 C++ 的工作未完成。 |
| 真实 aarch64 运行 | 保留 | 仅完成 Zig aarch64 交叉构建；无真实 aarch64 硬件。 |
| 双 B210 长稳 | 通过 | `results_b210_m11_stability`：32 分钟连续双向 ping 0% 丢包、PDU Session、RF failure=0；脚本与配置归档。 |

## 3. 结论

M11 应用层迁移切片（affinity 解析、RU OFH 应用校验/转换、MAC 解析、gNB slice 推导、资源/能耗指标、信号处理、生命周期 stop 循环、cmdline 列表切分）的切片级验证通过；13669a3 的双 B210 32 分钟长稳通过，7f92e59 的 ZeroMQ 复跑通过。C++ 薄适配与第三方/CLI11/YAML 依赖仍保留，物理下线 C++ 装配与独立无 CMake `zig build` 产线未完成，M11 退出条件未满足。

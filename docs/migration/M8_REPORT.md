# M8 完成报告：调度器、MAC 与 DU 高层

- 状态：Completed（实现、软件门禁与双 B210 正式 RF 门禁全部通过）
- 日期：2026-12-31
- 分支：`zig-migration`
- 代码提交：`8becc8b`、`92dda93`、`70b0bfc`、`d0541d0`
- 范围：scheduler、MAC、DU manager/DU high 的纯判定、资源换算、时序映射与配置/资源校验；新增 `zig/mac` 模块与 `srsran_mac_zig` 静态库

## 1. 边界与接线

- 新增扁平 C ABI：`include/srsran/zig/mac.h`；Zig 实现：`zig/mac/root.zig`；Zig 测试：`zig/tests/mac_tests.zig`；静态库：`libsrsran_mac_zig.a`（33 个导出）。
- 顶层 CMake 新增 `ENABLE_ZIG_MAC` / `SRSRAN_ZIG_MAC_LIB`；`build.zig` 增加 `mac` module/library/test、`test-fast`/`test`/`gnb` 传入 `-DENABLE_ZIG_MAC=ON` 及库路径。
- 各目标库通过 `SRSRAN_USE_ZIG_MAC` 接入原 C++ `#else` 回退：
  - `sched_support`、`sched_cell`、`sched_ue_context`、`srsran_sched`（policy/预算）；
  - `srsran_mac`（PUBLIC 编译定义与链接，覆盖 `ul_bsr.h`/`ul_phr.h`/`rnti_manager.h` 等 header inline 调用点）；
  - `du_resource_manager`、`du_ue`、`srsran_du_config_validators`。
- C ABI 仅传标量/定长指针/标量输出指针，Zig 侧对空指针与范围做保护；导出函数无动态分配、无锁、无线程。
- 保留薄适配边界：调度器 slot 流程、HARQ/pool/bitmap 容器、PUCCH/RBG 资源管理器、executor/协程、DU/RRC ASN.1 解码与协议结构仍由 C++ 承担。

## 2. 迁移内容

### 2.1 Scheduler

- CQI→MCS 三张表映射、SNR→UL MCS 三张表映射（含 transform precoder 上限）；
- SR opportunity slot 的 modulo 判定；
- Timing Advance：N_TA 样本均值与离群过滤、新 TA 命令计算、TA 阈值判定；
- DRX on-duration 窗口判定；
- RBG/PRB 资源换算：nominal RBG size、RBG 数量/大小、PRB→RBG 索引；
- 调度策略：PF metric、QoS/GBR/Priority/Delay 权重组合、slot elapsed 上限；
- duplicate-weight / fallback 等既有调度策略测试继续覆盖调度行为。

### 2.2 MAC

- BSR：Short/Long/SBSR 解码字段、5/8-bit Buffer Size 表与 550000 offset；
- PHR：PH→dB 区间、P_CMAX→dBm 区间；
- RNTI 分配候选取模；
- DL HARQ 最大 PDU 字节数；
- SFN-time 打包/解包和时间重建；
- CFRA preamble 判定；
- UCI HARQ ACK/NACK/DTX 状态映射。

### 2.3 DU manager / DU high

- DRB setup/modification 预检查（QoS/5QI、RLC mode、UL TNL、DRB 存在性）；
- DRB LCID 最小空闲分配（`du_bearer_resource_manager`、`du_ue_bearer_manager`）；
- long DRX 使能条件；
- SRS 起始符号计算（FDD/TDD pattern1/pattern2/6-symbol cap）；
- CSI offset 超过 PUCCH grant 上限判定；
- CORESET#0 / SearchSpaceZero 索引校验。

## 3. 验证证据

### Zig 与 C++ 单测

- `./scripts/zig-fast.sh build test-fast`：exit 0
  - Zig 测试声明：**183/183**（原有 177 + `mac_tests.zig` 6 个测试组）
- `./scripts/zig-fast.sh build test`：**196/196** 通过

### M8 相关 CTest / 集成 / 基准

```bash
ctest --test-dir build-zig/cmake-test \
  -L '^(sched|mac|du_high|du_manager)$' \
  --output-on-failure -j 8
ctest --test-dir build-zig/cmake-test \
  -R '^(du_high_test|mac_test_mode_adapter_test|cu_du_test)' \
  --output-on-failure -j 4
```

结果：
- M8 标签 CTest：**2249/2249** 通过（`sched` 722、`mac` 135、`du_high` 1392、`du_manager` 1354，标签可重叠；包含 integrationtest 37、du_high_test 35 用例、多小区/多 UE/并发测试）；
- integration regex：**16/16** 通过；
- 直接运行 44 个 M8 测试可执行文件：**全部 exit 0**（记录 `results_zmq/m8_final1/m8_direct_exec.txt`）；
- DU-High 基准 `du_high_benchmark`（200 slots，1/5/10 UEs，TDD，time_qos）：
  - 0 个 late indication / real-time failure；
  - slot 处理时延中位 17.9 / 24.0 / 26.2 us，最差 28.9 / 55.5 / 55.2 us；
  - 10 UE 场景 PDSCH 5.42/slot、PUSCH 3.45/slot；记录 `results_zmq/m8_final1/m8_du_high_benchmark.txt`。

### 回退与跨架构

- 关闭全部 `ENABLE_ZIG_*` 后构建受影响目标：`sched_support`、`sched_cell`、`sched_ue_context`、`srsran_sched`、`srsran_mac`、`du_resource_manager`、`du_ue`、`srsran_du_config_validators`、`srsran_du_manager`、`srsran_du_high`、`srsran_o_du_high`：**exit 0**。
- `./scripts/zig-fast.sh build -Dcmake=false -Dtarget=aarch64-linux-gnu`：**exit 0**。
- `./scripts/zig-fast.sh build gnb`：**exit 0**。

### 系统验证

- ZeroMQ（`/data/workspace/srs/results_zmq/m8_final1/zmq/`）：通过：RACH、RRC Connected、PDU Session `10.45.1.2`、RRC NR reconfiguration 成功；UE→网关、host→UE、UE→host ping 均 5/5 0% 丢包；iPerf3 上行 UDP 10 Mbps（0/8632 丢包）、下行 UDP 10 Mbps（0/8632 丢包）、上行 TCP 65.8 Mbps、3 Mbps UDP capacity（0/2590 丢包）全部 0% 丢包；gNB info 日志 PUSCH `crc=OK 14017`、`crc=KO 0`。证据：`gnb_info.log`、`gnb_info.log.gz`、`gnb_pusch_crc_summary.txt`、`ue.log`、`ping_*.txt`、`iperf3_*.log`、`run_stdout.log`、`gnb_zmq_info.yaml`
- 双 B210 验证（`/data/workspace/srs/results_b210_m8_attempt7/`）：通过：两块 B210 `jiagui_11`（gNB）与 `jiagui_22`（srsUE）完成 UHD 初始化；早期 attempts 1–6 受 RF timing/underflow 影响（attempt2/6 记录 underflow/late，日志保留于 `results_b210_m8_attempt*`）；attempt7 完成 RACH、RRC Connected、PDU Session `10.45.1.2`、RRC NR reconfiguration；UE→网关 ping 5/5 与扩展 10/10 均 0% 丢包；host→UE ping 5/5 与扩展 10/10 均 0% 丢包；gNB `Real-time failure` 计数为 0。证据：`gnb_stdout.log`、`gnb_b210.log`、`ue_stdout.log`、`ping_*.log`、`run_stdout.log`、`run_b210_local_m8.sh`、配置副本

## 4. 退出条件核对

| 退出条件 | 结果 |
|---|---|
| 调度/MAC/DU 纯逻辑迁入 Zig，保留 C++ 回退路径 | 通过：scheduler support/cell/ue_context/policy、MAC、DU resource/validators，全部 `#ifdef SRSRAN_USE_ZIG_MAC` + `#else` |
| 调度器/MAC/DU 单测与集成测试 | 通过：2249/2249 M8 CTest；16/16 integration regex；44 个测试目标直接运行 exit 0 |
| 调度时序/基准/无新增 late indication | 通过：du_high_benchmark 1/5/10 UEs 200 slots，0 late/failure，时延记录归档 |
| Zig 单测、`zig build test` | 通过：183/183 Zig；196/196 |
| 回退构建与 aarch64 交叉构建 | 通过：全部受影响库 `ENABLE_ZIG_*=OFF` exit 0；aarch64 exit 0 |
| gNB 链接构建 | 通过：`zig-fast build gnb` exit 0 |
| ZeroMQ Open5GS 用户面门禁 | 通过：m8_final1 启动/PDU Session/三向 ping/iPerf3 0% 丢包；PUSCH crc=OK 14017、KO 0 |
| 双 B210 正式 RF 门禁 | 通过：`results_b210_m8_attempt7`，PDU Session、双向 ping 5/5 与 10/10 均 0% 丢包、RF failure=0 |

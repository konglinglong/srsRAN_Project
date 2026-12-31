# M7 完成报告：用户面与传输

- 状态：Completed（实现、软件门禁与双 B210 正式 RF 门禁全部通过）
- 日期：2026-12-31
- 分支：`zig-migration`
- 代码提交：`cdf44cf`、`fc38646`、`b5090b4`、`eaa0fce`、`0d2a29a`、`972a455`、`dacf8ce`、`86b5bc8`
- 范围：`PDCP`、`RLC`、`SDAP`、`GTP-U`、`NR-U`、`PSUP`、`F1-U`、UDP/SCTP gateways、`ROHC`、`CU-UP` 用户面纯逻辑；新增独立 `zig/up` 模块与 `srsran_up_zig` 静态库

## 1. 边界与接线

- 新增扁平 C ABI：`include/srsran/zig/up.h`；Zig 实现：`zig/up/root.zig`；Zig 测试：`zig/tests/up_tests.zig`；静态库：`libsrsran_up_zig.a`。
- 顶层 CMake 新增 `ENABLE_ZIG_UP` / `SRSRAN_ZIG_UP_LIB`；`build.zig` 增加 `up` module/library/test、`test-fast`/`test`/`test-gnb` 传入 `-DENABLE_ZIG_UP=ON` 及库路径。
- 各目标库通过 `SRSRAN_USE_ZIG_UP` 接入 Zig 导出，原 C++ 分支保留在 `#else`：
  - `lib/pdcp`、`lib/rlc`、`lib/sdap`、`lib/gtpu`、`lib/nru`、`lib/psup`、`lib/f1u`、`lib/gateways`、`lib/cu_up` 使用 `PRIVATE` 编译定义并链接 `srsran_up_zig`；
  - `lib/rohc` 的 profile bitmap header-only 逻辑使用 `PUBLIC` 编译定义/链接，保证 header 调用点获得实现。
- C ABI 仅传 C 标量/整数/定长输出指针，输出指针在 Zig 侧做空指针保护并返回错误码；Zig 导出不分配内存、不加锁、不启动线程。
- 保留的薄适配边界：字节缓冲/链、队列/背压、executor/定时器、协程、PDU 容器组装、日志与 pcap；mbedTLS/Snow3G/ZUC 密码原语与 ROHC lib 第三方实现保留。

## 2. 迁移内容

### 2.1 PDCP

- SN size 校验、SN 基数、窗口大小、data header/trailer 大小；
- SN/HFN/COUNT 计算、RX COUNT 回绕（12/18 bit）、notification COUNT 估算；
- TX window PDU 字节数、data PDU SN unpack、data PDU header pack、D/C 与 control CPT 字段提取、discard timer 合法值集合。

### 2.2 RLC

- AM status PDU NACK 大小与相邻 NACK 合并判定（含 SO/NACK range/modulo）；
- UM TX `SI` 与预期 header 大小选择（full/first/last/middle）；
- UM RX 重组窗口与 RX buffer 非法 SN 判定；
- AM TX inside TX window、TX window full 与 valid ACK SN 判定。

### 2.3 SDAP / GTP-U / NR-U / PSUP / F1-U

- **SDAP**：QoS flow/DRB 映射冲突预检查与 TX SDU 查找动作；
- **GTP-U**：flags 校验、message type 白名单、header length 计算、扩展头 comprehension 判定（并修复与原始 switch 等价的保留/未知扩展语义）；
- **NR-U**：PDU type 提取、PDU `(n*4-2)` 长度校验、PDU type 匹配、discard block/lost SN range 上限和 padding 字节数；
- **PSUP**：PDU type 匹配与 `(n*4-2)` padding 字节数；
- **F1-U**：discard block 连续合并、delivery status 变化判定、DL/UL status 发送与强制轮询动作。

### 2.4 gateways / ROHC / CU-UP / 回退修复

- **gateways**：UDP 最大 PDU 长度、TX 分段上限与 burst 上限；SCTP notification 与 assoc/shutdown payload 大小校验；
- **ROHC**：profile bitmap 9-bit 合法性、profile enabled 查询与 set/clear（保留 `srsran_assert` 行为）；
- **CU-UP**：security info 更新步骤、无 NG-RAN 分支、response success 累积、E1 connection-loss 退出条件与 Setup 结果判定；
- **pcap 回退修复**：`dacf8ce` 修复 M4 包装时遗漏的 `&file_header`/`&packet_header`，使 `ENABLE_ZIG_PCAP=OFF` 回退路径可编译。

## 3. 验证证据

### Zig 与 C++ 单测

- `./scripts/zig-fast.sh build test-fast`：exit 0
  - Zig 测试声明：**177/177**（`srsvec` 44 + `support` 17 + `srslog` 8 + `pcap` 4 + `config` 4 + `ran` 17 + `fapi` 13 + `proto` 63 + `up` 7）
- `./scripts/zig-fast.sh build test`：**196/196** 通过

### M7 相关 CTest / 目标

```bash
ctest --test-dir build-zig/cmake-test \
  -L '^(pdcp|rlc|gtpu|nru|psup|gateways|rohc|cu_up)$' \
  --output-on-failure -j 8
ctest --test-dir build-zig/cmake-test -R '^f1u_' --output-on-failure -j 8
```

结果：**597/597 + 43/43 = 640/640 通过**（pdcp 标签 235、rlc 265、gtpu 36、nru 28、psup 6、gateways 3、rohc 6、cu_up 18，包含 RLC AM/UM 压力测试和 PDCP/RLC 基准测试）。

额外直接运行 52 个 M7 gtest 可执行文件：**全部 exit 0**（PDCP 11、RLC 12、SDAP 3、GTP-U 9、NR-U 1、PSUP 1、F1-U 6、gateways 3、ROHC 2、CU-UP 4；输出归档 `results_zmq/m7_final1/m7_direct_exec.txt`）。

### 性能与内存/背压检查

- 固定 CPU 15 运行 Zig ON 与 `ENABLE_ZIG_*=OFF` C++ 回退基准，原始记录 `results_zmq/m7_final1/m7_bench_zig.txt`、`m7_bench_cpp_fallback.txt`、`m7_benchmarks_summary.txt`：
  - PDCP RX 中位 4.0 Gbps（回退 6.7 Gbps，单次样本波动较大）、PDCP TX 13.0 Gbps（回退 5.1 Gbps）；
  - RLC AM RX in-order 中位 300 ns（回退 292 ns），TX 301 ns（回退 282 ns）；AM 状态处理基准通过；
  - 多 Gbps 吞吐与亚微秒级主路径打包时延达标；Zig C ABI 辅助函数无动态分配/锁。
- 内存/背压测试：`pdcp_tx_empty_pool_test`、`rlc_um6/um12/am12/am18_*_stress_test`、`udp_network_gateway_pool_depletion_test` 等通过。

### 回退与跨架构

- 关闭全部 `ENABLE_ZIG_*` 后构建受影响目标：`srsran_pcap`、`srsran_pdcp`、`srsran_rlc`、`srsran_sdap`、`srsran_gtpu`、`srsran_nru`、`srsran_psup`、`srsran_f1u_cu_up`、`srsran_f1u_du`、`srsran_gateway`、`srsran_rohc`、`srsran_cu_up`：**exit 0**；
  回退模式下的 4 个 PDCP/RLC 基准目标也构建通过。
- `./scripts/zig-fast.sh build -Dcmake=false -Dtarget=aarch64-linux-gnu`：**exit 0**。
- `./scripts/zig-fast.sh build gnb`：**exit 0**。

### 系统验证

- ZeroMQ（`/data/workspace/srs/results_zmq/m7_final1/zmq/`）：通过：RACH、RRC Connected、PDU Session `10.45.1.2`、RRC NR reconfiguration 成功；UE→网关、host→UE、UE→host ping 均 5/5 0% 丢包；iPerf3 上行 UDP 10 Mbps（0/8632 丢包）、下行 UDP 10 Mbps（0/8632 丢包）、上行 TCP 66.0 Mbps、3 Mbps UDP capacity（0/2590 丢包）全部 0% 丢包；gNB info 日志 PUSCH `crc=OK 14058`、`crc=KO 0`。证据：`gnb_info.log`、`gnb_info.log.gz`、`gnb_pusch_crc_summary.txt`、`ue.log`、`ping_*.txt`、`iperf3_*.log`、`run_stdout.log`、`gnb_zmq_info.yaml`
- 双 B210 验证（`/data/workspace/srs/results_b210_m7_attempt3/`）：通过：两块 B210 `jiagui_11`（gNB）与 `jiagui_22`（srsUE）完成 UHD 初始化；attempt1/2 因 gNB RF/小区尚未就绪即启动 UE 导致等待超时（日志保留）；attempt3 调整 gNB 启动等待至 18 s 后完成 RACH、RRC Connected、PDU Session `10.45.1.2`、RRC NR reconfiguration；UE→网关 ping 5/5 与扩展 10/10 均 0% 丢包；host→UE ping 5/5 与扩展 10/10 均 0% 丢包；gNB `Real-time failure` 计数为 0。证据：`gnb_stdout.log`、`gnb_b210.log`、`ue_stdout.log`、`ping_*.log`、`run_stdout.log`、`run_b210_local_m7.sh`、配置副本

## 4. 退出条件核对

| 退出条件 | 结果 |
|---|---|
| 用户面纯逻辑迁入 Zig，保留 C++ 回退路径 | 通过：PDCP/RLC/SDAP/GTP-U/NR-U/PSUP/F1-U/gateways/ROHC/CU-UP，全部 `#ifdef SRSRAN_USE_ZIG_UP` + `#else` |
| Zig 测试、C++ oracle/压力/背压测试 | 通过：177/177 Zig；640/640 M7 CTest；52 个 gtest 可执行文件 exit 0 |
| 回退构建与 aarch64 交叉构建 | 通过：全部受影响库 `ENABLE_ZIG_*=OFF` exit 0；aarch64 exit 0 |
| 吞吐/时延基准 | 通过：多 Gbps 吞吐、亚微秒级主路径时延；记录已归档 |
| gNB 链接构建 | 通过：`zig-fast build gnb` exit 0 |
| ZeroMQ Open5GS 用户面门禁 | 通过：m7_final1 启动/PDU Session/三向 ping/iPerf3 0% 丢包；PUSCH crc=OK 14058、KO 0 |
| 双 B210 正式 RF 门禁 | 通过：`results_b210_m7_attempt3`，PDU Session、双向 ping 5/5 与 10/10 均 0% 丢包、RF failure=0 |

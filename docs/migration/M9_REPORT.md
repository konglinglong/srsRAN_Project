# M9 完成报告：PHY

- 状态：Completed（实现、软件门禁与双 B210 正式 RF 门禁全部通过）
- 日期：2026-12-31
- 分支：`zig-migration`
- 代码提交：`d77b9a9`、`3ec8986`、`b351007`、`7cd176f`
- 范围：PHY LLR、CRC、Polar、short-block、线性插值等纯算法；新增 `zig/phy` 模块与 `srsran_phy_zig` 静态库

## 1. 边界与接线

- 新增扁平 C ABI：`include/srsran/zig/phy.h`；Zig 实现：`zig/phy/root.zig`；Zig 测试：`zig/tests/phy_tests.zig`；静态库：`libsrsran_phy_zig.a`（8 个导出）。
- 顶层 CMake 新增 `ENABLE_ZIG_PHY` / `SRSRAN_ZIG_PHY_LIB`；`build.zig` 增加 `phy` module/library/test、`test-fast`/`test`/`gnb` 传入 `-DENABLE_ZIG_PHY=ON` 及库路径。
- 目标接线：
  - `log_likelihood_ratio`、`srsran_polar`、`srsran_crc_calculator`、`srsran_short_block`、`srsran_phy_support` 通过 `SRSRAN_USE_ZIG_PHY` 接入，原 C++ 逻辑保留在 `#else`；
  - 修复 `precoding_configuration_test` 缺失 `srsvec` 链接依赖（`7cd176f`）。
- C ABI 仅传标量/字节或 `float` 缓冲区、定长输出指针，Zig 侧检查空指针与长度；无动态分配、无锁、无线程。
- 保留薄适配边界：FFTW/MKL/ARMPL、x86 AVX2/AVX512/ARM NEON SIMD 实现、upper/lower PHY 编排、资源网格/缓冲池、FAPI/radio 适配和第三方库不重写。

## 2. 迁移内容

### 2.1 Channel coding / LLR

- LLR 饱和加、promotion sum、量化（含 LLR infinity 特殊规则）；
- 通用 CRC6/11/16/24 byte/bit 计算；
- Polar 164-entry block interleaver TX/RX；
- Short-block 编码（1/2/3–11 bit basis XOR）与速率匹配。

### 2.2 PHY support / generic

- 线性插值器：offset/stride、首尾保持、线性插值、输入输出长度校验；
- 原有 DFT/FFT、资源网格、调制解调等路径保持并纳入 PHY 回归。

## 3. 验证证据

### Zig 与 C++ 单测

- `./scripts/zig-fast.sh build test-fast`：exit 0
  - Zig 测试声明：**188/188**（原有 183 + `phy_tests.zig` 5 个测试组）
- `./scripts/zig-fast.sh build test`：**196/196** 通过

### PHY CTest / 基准

```bash
ctest --test-dir build-zig/cmake-test -L 'phy' -E 'NOT_BUILT' \
  --output-on-failure -j 8
```

结果：**121/121** 通过（含 polar chain、CRC、short-block chain、interpolator、re_pattern、DFT、lower/upper PHY、`pxsch_bler_test`）。

- 直接运行 `log_likelihood_ratio_test`、`hard_decision_test`、`polar_interleaver_test`、`crc_calculator_test -F generic`、`short_block_chain_test`、`interpolator_test` 全部 exit 0；
- DFT 基准归档 `results_zmq/m9_final1/m9_dft_benchmark.txt`（generic/fftw/ci16 均完成；例如 1024-point direct generic 477.8 MS/s、FFTW 956.1 MS/s、ci16 625.1 MS/s）。

### 回退与跨架构

- 关闭全部 `ENABLE_ZIG_*` 后构建 `log_likelihood_ratio`、`srsran_polar`、`srsran_crc_calculator`、`srsran_short_block`、`srsran_phy_support`、`srsran_channel_coding`：**exit 0**；
- `./scripts/zig-fast.sh build -Dcmake=false -Dtarget=aarch64-linux-gnu`：**exit 0**；
- `./scripts/zig-fast.sh build gnb`：**exit 0**。

### 系统验证

- ZeroMQ（`/data/workspace/srs/results_zmq/m9_final1/zmq/`）：通过：RACH、RRC Connected、PDU Session `10.45.1.2`、RRC NR reconfiguration 成功；UE→网关、host→UE、UE→host ping 均 5/5 0% 丢包；iPerf3 上行 UDP 10 Mbps（0/8632 丢包）、下行 UDP 10 Mbps（0/8632 丢包）、上行 TCP 66.1 Mbps、3 Mbps UDP capacity（0/2590 丢包）全部 0% 丢包；gNB info 日志 PUSCH `crc=OK 14021`、`crc=KO 0`。证据：`gnb_info.log`、`gnb_info.log.gz`、`gnb_pusch_crc_summary.txt`、`ue.log`、`ping_*.txt`、`iperf3_*.log`、`run_stdout.log`、`gnb_zmq_info.yaml`
- 双 B210 验证（`/data/workspace/srs/results_b210_m9_attempt4/`）：通过：两块 B210 `jiagui_11`（gNB）与 `jiagui_22`（srsUE）完成 UHD 初始化；早期 attempts 1–3 受 RF timing 影响（日志保留于 `results_b210_m9_attempt*`）；attempt4 完成 RACH、RRC Connected、PDU Session `10.45.1.2`、RRC NR reconfiguration；UE→网关 ping 5/5 与扩展 10/10 均 0% 丢包；host→UE ping 5/5 与扩展 10/10 均 0% 丢包；gNB `Real-time failure` 计数为 0。证据：`gnb_stdout.log`、`gnb_b210.log`、`ue_stdout.log`、`ping_*.log`、`run_stdout.log`、`run_b210_local_m9.sh`、配置副本

## 4. 退出条件核对

| 退出条件 | 结果 |
|---|---|
| PHY 纯算法迁入 Zig，保留 C++ 回退路径 | 通过：LLR/CRC/Polar/short-block/interpolator，全部 `#ifdef SRSRAN_USE_ZIG_PHY` + `#else` |
| PHY 单测、集成测试与数值对比 | 通过：188/188 Zig；121/121 PHY CTest；Polar/short-block/LLR/CRC/interpolator 直接测试通过 |
| 性能与内存/配置检查 | 通过：DFT 基准记录归档；Zig 导出无分配/锁；回退与跨架构构建通过 |
| gNB 链接构建 | 通过：`zig-fast build gnb` exit 0 |
| ZeroMQ Open5GS 用户面门禁 | 通过：m9_final1 启动/PDU Session/三向 ping/iPerf3 0% 丢包；PUSCH crc=OK 14021、KO 0 |
| 双 B210 正式 RF 门禁 | 通过：`results_b210_m9_attempt4`，PDU Session、双向 ping 5/5 与 10/10 均 0% 丢包、RF failure=0 |

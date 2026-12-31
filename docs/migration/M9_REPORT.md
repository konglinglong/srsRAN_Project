# M9 完成报告：PHY

- 状态：Completed（实现、软件门禁、可用 test vector、sanitizer、基准与双 B210 正式 RF 门禁全部通过；外部 `release_25_10` PRACH 向量 archive 与当前测试表不兼容的 79 例显式 skip 并记录）
- 日期：2026-12-31
- 分支：`zig-migration`
- 代码提交：`d77b9a9`、`3ec8986`、`b351007`、`7cd176f`、`2e4f930`、`c9b0115`、`8935fe7`、`0f1dba2`、`c6d9623`、`f72c58d`、`2d6b378`、`77f462d`、`8d2ffef`、`762f98a`、`6797172`、`929a2f0`（文档与验证证据单独提交）
- 范围：PHY LLR、CRC、Polar（交织/编码/速率匹配/解速率匹配）、short-block（编码/检测）、PRG 状态机、low-PAPR 序列参数、线性插值与 调制映射（scalar LUT）与 PDSCH/PDCCH/PUSCH/PUCCH/PRACH 校验等纯逻辑切片；新增 `zig/phy` 模块与 `srsran_phy_zig` 静态库

## 1. 边界与接线

- 新增扁平 C ABI：`include/srsran/zig/phy.h`；Zig 实现：`zig/phy/root.zig`；Zig 测试：`zig/tests/phy_tests.zig`；静态库：`libsrsran_phy_zig.a`（28 个导出）。
- 顶层 CMake 新增 `ENABLE_ZIG_PHY` / `SRSRAN_ZIG_PHY_LIB`；`build.zig` 增加 `phy` module/library/test、`test-fast`/`test`/`gnb` 传入 `-DENABLE_ZIG_PHY=ON` 及库路径。
- 目标接线：
  - `log_likelihood_ratio`、`srsran_polar`、`srsran_crc_calculator`、`srsran_short_block`、`srsran_phy_support`、`srsran_sequence_generators`、`srsran_pdsch_processor`、`srsran_pdcch_processor`、`srsran_pusch_processor`、`srsran_pucch_processor`、`srsran_prach_detector`、`srsran_channel_modulation` 通过 `SRSRAN_USE_ZIG_PHY` 接入，原 C++ 逻辑保留在 `#else`；
  - 修复 `precoding_configuration_test` 与 `channel_precoder_benchmark` 缺失 `srsvec` 链接依赖；修复 PDSCH validator 测试中 bounded_bitset 赋值触发的 sanitizer/优化编译警告；
  - 补建 `uplink_processor_test`、`uplink_request_processor_test`、`upper_phy_rx_symbol_handler_test`，PHY CTest 不再包含 `NOT_BUILT` 占位。
- C ABI 仅传标量/字节或 `float` 缓冲区、只读参数结构体和定长输出指针，Zig 侧检查空指针与长度；无动态分配、无锁、无线程。
- 保留薄适配边界：FFTW/MKL/ARMPL、x86 AVX2/AVX512/ARM NEON SIMD 实现、upper/lower PHY 编排、资源网格/缓冲池、complex exponential 表、FAPI/radio 适配和第三方库不重写。

## 2. 迁移内容

### 2.1 Channel coding / LLR

- LLR 饱和加、promotion sum、量化（含 LLR infinity 特殊规则）；
- 通用 CRC6/11/16/24 byte/bit 计算；
- Polar 164-entry block interleaver TX/RX、递归编码、速率匹配/解速率匹配（块交织、内部 bit interleaver、puncturing/repetition/shortening 与 promotion sum）；
- Short-block 编码（1/2/3–11 bit basis XOR）与速率匹配；Short-block 检测（1-bit、2-bit ML、3–11 bit 全 1024-codeword ML、rate dematch 与 GLRT 阈值）。

### 2.2 Sequence generators / PHY support / validators

- TS38.211 §5.2.1 PRG 状态机 `init`/`advance`/`step`/`step64` 迁入 Zig（`comptime` 线性幂映射，用于加扰、DMRS/CSI-RS/PRS/SRS 等序列生成；SIMD float/XOR 路径保留 C++）；
- TS38.211 §5.2.2 low-PAPR 序列参数生成迁入 Zig（长度 6/12/18/24 Phi 表、长度 30 公式、M_ZC≥36 的 prime-lower/Zadoff-Chu 参数与 `zc_sequence_q`；complex exponential 查表和循环移位保留 C++）；
- 线性插值器：offset/stride、首尾保持、线性插值、输入输出长度校验；
- Scalar LUT 调制映射（BPSK、π/2-BPSK、QPSK、16/64/256-QAM）的 bit 提取、符号索引映射与 cf_t/ci8_t 输出迁入 Zig；C++ 保留 `#else` 回退及 AVX512/NEON 专用 SIMD 实现；
- PDSCH、PDCCH、PUSCH、PUCCH Format 0–4 PDU 校验决策迁入 Zig（BWP、DMRS mask/类型、CDM 组、符号分配、码字/LBRM、保留 RE 冲突、CORESET/REG bundle/interleaver/aggregation、UCI 字段/CSI Part2/transform precoding/DC position、PUCCH PRB/symbol/ports/code rate/UCI/OCC）；PRACH 769 项阈值决策表与 `validate_prach_detector_phy` 判定迁入 Zig；C++ 负责字段提取、code rate helper 与错误信息格式化；
- 原有 DFT/FFT、资源网格、调制解调、LDPC、信号处理器等路径保持并纳入 PHY 回归。

## 3. 验证证据

### Zig 与 C++ 单测

- `./scripts/zig-fast.sh build test-fast`：exit 0（Debug 与 `-Dtest-optimize=ReleaseSafe` 均通过）
  - Zig 测试声明：**198/198**（原有 183 + `phy_tests.zig` 15 个测试组）
- `./scripts/zig-fast.sh build test`：**196/196** 通过

### PHY CTest / test vector / 基准

- 全 PHY CTest（无 `NOT_BUILT` 占位）：

```bash
ctest --test-dir build-zig/cmake-test -L 'phy' --output-on-failure -j 8
```

结果：**154/154** 通过（含 `radio_ssb_zmq_*`、polar chain、CRC、short-block chain、PRG、interpolator、validators、DFT、lower/upper PHY、`pxsch_bler_test`、`uplink_processor_test` 等）。

- 外部 test vector 归档（`release_25_10/phy_testvectors.tar`、`USE_PHY_TESTVECTORS=ON`）：通过：USE_PHY_TESTVECTORS=ON 时 all_vector_tests 构建成功；54/54 vector tests 通过
    （日志 results_zmq/m9_final4/vector_tests_zig.log）。包含 short_block_encoder_test、
    short_block_detector_test、low_papr_sequence_generator_test、modulation_mapper_test、
    demodulation_mapper_test、pucch/pdcch/pdsch/pusch/ssb/uci 处理器 vector、ofdm/dft 等。
    prach_detector_vectortest: 41/120 compatible cases passed, 79 skipped with explicit reason
    (release_25_10 archive lacks / dimension-mismatches newer PRACH vector table; same result with
    ENABLE_ZIG_PHY=OFF; pre-skip abort logs archived as *_before_skip.log).
    Archive sha256: 816d75db7c0d175ea906cae1c515a6ea5295d91e1db14b5285a950c452fa70b5
    Extracted test vectors were removed after validation (source tree stays clean).
- 直接运行关键 PHY 目标（`log_likelihood_ratio_test`、`hard_decision_test`、`polar_interleaver_test`、`crc_calculator_test -F generic`、`short_block_chain_test`、`interpolator_test`、`pseudo_random_test`、PDSCH/PDCCH/PUSCH validator tests）：全部 exit 0（证据 `results_zmq/m9_final4/direct/`）。
- 关键链路基准与内核微基准：内核微基准归档 `results_zmq/m9_final4/m9_kernel_bench.txt`（LLR ~517 Mops/s、PRG step64 14.56 Gbit/s、polar encode 1.96 us/N1024、rate match/dematch 9.2/10.3 us/N1024/E8192、CRC24 237.9 MB/s、low-PAPR arg 4.08 us/1632）；关键链路基准归档 `results_zmq/m9_final4/bench/key_chain_benchmarks.txt`（调制/解调、EVM、预编码 447-19782 Mbit/或MRE/s 量级、PDSCH 6.7 Mbit/s、PUSCH 4.6 Mbit/s）、标量/SIMD 对比 `results_zmq/m9_final4/bench/scalar_simd_precoder.txt`（precoder generic vs AVX512 auto：1x1 534.6 vs 1848.8 MRE/s、4x4 49.5 vs 561.5 MRE/s）与 DFT 基准；详见 `M9_VALIDATION.txt`。

### Sanitizer / 回退与跨架构

- ASAN+UBSAN（`ENABLE_ASAN=ON ENABLE_UBSAN=ON`，RelWithDebInfo）：13/13 PHY 测试 rc=0，无 AddressSanitizer/LeakSanitizer/UBSAN 错误（证据 `results_zmq/m9_final4/asan/`）；修复 sanitizer 发现的两个既有问题（PRG bit-buffer 批次 count 未重置导致超大移位、PUSCH `dec_force_decoding` 未初始化），并修复 PDSCH validator 测试 bounded_bitset 赋值编译警告。
- 关闭全部 `ENABLE_ZIG_*` 后构建受影响目标（`log_likelihood_ratio`、`srsran_polar`、`srsran_crc_calculator`、`srsran_short_block`、`srsran_phy_support`、`srsran_channel_coding`、`srsran_sequence_generators`、`srsran_pdsch_processor`、`srsran_pdcch_processor`、`srsran_pusch_processor`、`srsran_pucch_processor`、`srsran_prach_detector`、`srsran_channel_modulation`）：**exit 0**；
- `./scripts/zig-fast.sh build -Dcmake=false -Dtarget=aarch64-linux-gnu`：**exit 0**；
- `./scripts/zig-fast.sh build gnb`：**exit 0**。

### 系统验证

- ZeroMQ（`/data/workspace/srs/results_zmq/m9_final4/zmq/`）：通过：RACH、RRC Connected、PDU Session `10.45.1.2`、RRC NR reconfiguration 成功；UE→网关、host→UE、UE→host ping 均 5/5 0% 丢包；iPerf3 上行 UDP 10 Mbps（receiver 9.94 Mbps、0/8632 丢包）、下行 UDP 10 Mbps（0/8632 丢包）、上行 TCP 66.0 Mbps、3 Mbps UDP capacity（0/2590 丢包）全部 0% 丢包；gNB info 日志 PUSCH `crc=OK 14133`、`crc=KO 0`。证据：`gnb_info.log`、`gnb_info.log.gz`、`gnb_pusch_crc_summary.txt`、`ue.log`、`ping_*.txt`、`iperf3_*.log`、`run_stdout.log`、`gnb_zmq_info.yaml`
- 双 B210 验证（`/data/workspace/srs/results_b210_m9_attempt8/`）：通过：两块 B210 `jiagui_11`（gNB）与 `jiagui_22`（srsUE）完成 UHD 初始化；早期 attempts 1–5 受 RF timing/attach 影响（日志保留于 `results_b210_m9_attempt*`）；attempt8 完成 RACH、RRC Connected、PDU Session `10.45.1.2`、RRC NR reconfiguration；UE→网关 ping 5/5 与扩展 10/10 均 0% 丢包；host→UE ping 5/5 与扩展 10/10 均 0% 丢包；gNB stdout/日志 `Real-time failure` 计数为 0（`gnb_b210.log` 无 warning/error）。证据：`gnb_stdout.log`、`gnb_b210.log`、`ue_stdout.log`、`ping_*.log`、`run_stdout.log`、`run_b210_local_m9.sh`、配置副本

## 4. 退出条件核对

| 退出条件 | 结果 |
|---|---|
| PHY 纯算法迁入 Zig，保留 C++ 回退路径 | 通过：LLR/CRC/Polar/short-block/PRG/low-PAPR/interpolator/validators，全部 `#ifdef SRSRAN_USE_ZIG_PHY` + `#else` |
| PHY 单测、集成测试与数值对比 | 通过：198/198 Zig；154/154 常规 PHY CTest（启用 vector 后 `-L phy` 203/203）；54/54 PHY vector tests 通过（Zig ON 与 fallback OFF 各 54/54；PRACH 外部 archive 不匹配的 79 例显式 skip） |
| 性能与内存/配置检查 | 通过：内核微基准（PRG 14.56 Gbit/s、polar encode 1.96us/N1024 等）与调制/预编码/PDSCH/PUSCH/DFT 关键链路基准归档；Zig 导出无分配/锁；回退与跨架构构建通过 |
| gNB 链接构建 | 通过：`zig-fast build gnb` exit 0 |
| ZeroMQ Open5GS 用户面门禁 | 通过：m9_final4 启动/PDU Session/三向 ping/iPerf3 0% 丢包；PUSCH crc=OK 14133、KO 0 |
| 双 B210 正式 RF 门禁 | 通过：`results_b210_m9_attempt8`，PDU Session、双向 ping 0% 丢包、RF failure=0 |

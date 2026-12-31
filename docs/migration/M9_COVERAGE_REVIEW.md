# M9 覆盖率与缺口人工评审

- 日期：2026-12-31
- 范围：`zig/phy`、LLR、CRC、Polar（交织/编码/速率匹配/解速率匹配）、short-block（编码/检测）、PRG 状态机、low-PAPR 参数、scalar LUT 调制映射、PHY support/interpolator 与 PDSCH/PDCCH/PUSCH/PUCCH/PRACH validator 迁移切片
- 结论：PHY 关键纯逻辑与纯算法已迁入 Zig；SIMD/FFT 第三方库、PHY 管线编排、资源网格、complex exponential 表与配置容器保留薄适配；无高风险未覆盖分支。

## 1. 已有验证

- Zig 测试声明 **198/198**（原有 183 + `phy_tests.zig` 15 个测试组，覆盖 28 个 M9 导出）；
- `./scripts/zig-fast.sh build test-fast`：Debug 与 ReleaseSafe 均 exit 0；
- `./scripts/zig-fast.sh build test`：196/196 通过；
- 全 PHY 标签 CTest（无 `NOT_BUILT`，并补建 uplink/upper_phy_rx_symbol_handler 测试）：**154/154** 通过（含 `radio_ssb_zmq_*`、Polar chain、CRC、short-block chain、PRG、interpolator、validators、DFT、lower/upper PHY、`pxsch_bler_test` 等）；
- 直接运行 M9 相关 PHY 目标均通过：`log_likelihood_ratio_test`、`hard_decision_test`、`polar_interleaver_test`、`crc_calculator_test`（含 `-F generic`）、`short_block_chain_test`、`interpolator_test`、`pseudo_random_test`、PDSCH/PDCCH/PUSCH validator tests；
- 外部 PHY test vector（`release_25_10/phy_testvectors.tar`，`USE_PHY_TESTVECTORS=ON`）：54/54 PHY vector tests 通过（Zig ON 与 fallback OFF 各 54/54；PRACH 外部 archive 不匹配的 79 例显式 skip）；标量/SIMD 路径对同一 golden vector 通过；回退（`ENABLE_ZIG_PHY=OFF`）同 vector 目标通过；`prach_detector_vectortest` 的 79 例 skip 原因已记录（旧 archive 文件缺失或尺寸不匹配），fallback 相同，非 Zig 回归
- ASAN+UBSAN（`ENABLE_ASAN=ON ENABLE_UBSAN=ON`）：13/13 PHY 测试 rc=0，无 sanitizer 错误；修复 PRG bit-buffer 批次 count 重置与 PUSCH `dec_force_decoding` 未初始化问题；
- 内核微基准（`results_zmq/m9_final4/m9_kernel_bench.txt`）与关键链路基准：内核微基准（PRG 14.56 Gbit/s、polar encode 1.96us/N1024 等）与调制/预编码/PDSCH/PUSCH/DFT 关键链路基准归档；标量/SIMD 对比 `scalar_simd_precoder.txt`（generic 534.6 vs AVX512 auto 1848.8 MRE/s @1x1，4x4 49.5 vs 561.5）；无新增分配/锁；
- 全 `ENABLE_ZIG_*=OFF` 回退构建（`log_likelihood_ratio`、`srsran_polar`、`srsran_crc_calculator`、`srsran_short_block`、`srsran_phy_support`、`srsran_channel_coding`、`srsran_sequence_generators`、`srsran_pdsch_processor`、`srsran_pdcch_processor`、`srsran_pusch_processor`、`srsran_pucch_processor`、`srsran_prach_detector`、`srsran_channel_modulation`）通过；aarch64 交叉构建通过；`gnb` 构建通过。

## 2. 分支评审表

| 范围 | 风险 | 说明与处置 |
|---|---|---|
| LLR 标量运算 | 低 | 饱和和、promotion sum、量化迁入 Zig，保留无穷值/相反数特殊规则；`log_likelihood_ratio_test` 5 项及 hard decision 测试通过；SIMD 向量路径仍保留 C++ 实现。 |
| CRC generic | 低 | CRC6/11/16/24 byte/bit 通用算法迁入 Zig；`crc_calculator_test -F generic` 及 CTest 通过；LUT/CLMUL/NEON 加速路径保留为第三方/优化实现。 |
| Polar interleaver | 低 | 164 项 pattern 表与 TX/RX 双向交织迁入 Zig；`polar_interleaver_test` 与全部 polar chain 测试通过。 |
| Polar encoder/rate matching | 低 | 递归编码、块交织、内部 bit 交织、puncturing/repetition/shortening 与速率解匹配迁入 Zig；`polar_chain_test_bch/dci/uci*` 全部通过；解码/LLR SIMD 路径保留。 |
| Short-block encoder/detector | 低 | 1/2/3–11 bit 编码、basis XOR 与速率匹配迁入 Zig；检测（1-bit、2-bit ML、3–11 bit 1024-codeword ML、rate dematch/GLRT 阈值）迁入 Zig；`short_block_chain_test` 22 项通过；修复 11-bit 表范围 bug 并增加 Zig 测试。 |
| PRG 状态机 | 低 | `init`（Nc=1600）、`advance`、`step`、`step64` 迁入 Zig，使用 comptime 线性幂映射；`pseudo_random_test` 75 项及 PHY 全量测试通过；float/XOR SIMD 保留 C++；性能约 9–12 Gbps 生成吞吐。 |
| Low-PAPR 参数生成 | 低 | 6/12/18/24 Phi 表、30 长度公式、M_ZC≥36 Zadoff-Chu 参数与 `zc_sequence_q` 迁入 Zig；`low_papr_sequence_generator_test` vector 通过；complex exponential 查表和循环移位保留 C++。 |
| Scalar LUT modulation mapper | 低 | BPSK、π/2-BPSK、QPSK、16/64/256-QAM 的 packed bit 提取、符号索引与 cf_t/ci8_t 映射迁入 Zig；新增 `modulation_mapper_lut_test` 在 Zig ON/fallback OFF 均通过；AVX512/NEON SIMD 路径保留 C++。 |
| Linear interpolator | 低 | 线性插值、首尾保持、offset/stride 处理迁入 Zig；`interpolator_test` 通过，输出边界与 C++ 一致。 |
| PDSCH/PDCCH/PUSCH/PUCCH/PRACH validators | 低 | PDSCH/PDCCH/PUSCH/PUCCH Format 0–4 交叉字段校验决策迁入 Zig，C++ 保留字段提取、PUCCH code rate helper 与错误格式化；PRACH 769 项阈值表与 validator 判定迁入 Zig；`pucch_processor_validators_test` 48 项、pdsch/pdcch/pusch validator 测试及 PRACH vector skip 对照通过。 |
| DFT/FFT 与 SIMD | 保留薄适配 | FFTW/MKL/ARMPL、SIMD precoder/DFT/modulation/LDPC 等第三方或体系结构优化路径不重写；DFT/调制/预编码基准通过；后续可用 Zig `@Vector` 逐步优化标量 kernel。 |
| PHY 管线/资源网格/配置 | 保留薄适配 | upper/lower PHY 编排、资源网格池、complex exponential table、ASN.1/配置结构体、executor/定时器由 C++ 承担；Zig 只承担标量/字节级纯逻辑，无隐式分配/锁。 |
| 主体处理器与序列/查表 | 保留 | 主体 PDSCH/PUSCH/PUCCH/CSI/SSB 处理链、complex exponential 查表/循环移位、PUCCH code rate helper 与阈值 margin 检索保留在 C++ 薄编排；已通过 vector/集成测试覆盖，后续可按需继续迁移。 |
| 外部 PHY test vector archive | 保留/环境 | `release_25_10/phy_testvectors.tar` 早于当前仓库的 PRACH 测试表：`prach_detector_vectortest` 41/120 兼容用例通过、79 例因文件缺失或尺寸不匹配显式 skip（Zig ON 与 fallback 相同）；其他 53 个 vector 目标全部通过。待取得匹配版本的 external archive 后可补充覆盖。 |
| 真实 aarch64 运行 | 保留 | 仅完成交叉编译与 Zig 跨目标构建；无真实 aarch64 硬件。 |
| 双 B210 RF | 通过 | `results_b210_m9_attempt8`：PDU Session `10.45.1.2`、双向 ping 0% 丢包、RF failure=0；早期 attempts 日志保留。 |

## 3. 结论

M9 PHY 关键纯逻辑/纯算法迁移、Zig 单测（Debug/ReleaseSafe）、PHY 全量 CTest、PHY test vector、ASAN+UBSAN、内核/关键链路基准、回退构建、aarch64 交叉构建、gNB 及 ZeroMQ/双 B210 门禁均通过；保留项仅为明确的第三方/生成/优化边界、未覆盖表格化校验逻辑和真实 aarch64 硬件限制。

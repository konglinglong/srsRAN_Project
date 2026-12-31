# M9 覆盖率与缺口人工评审

- 日期：2026-12-31
- 范围：`zig/phy`、LLR、CRC、Polar、short-block、PHY support/interpolator 迁移切片
- 结论：PHY 关键纯算法（LLR 标量运算、通用 CRC、Polar 交织、short-block 编码/速率匹配、线性插值）已迁入 Zig；SIMD/FFT 第三方库、PHY 管线编排、资源网格与配置容器保留薄适配；无高风险未覆盖分支。

## 1. 已有验证

- Zig 测试声明 **188/188**（原有 183 + `phy_tests.zig` 5 个测试组，覆盖 8 个 M9 导出）；
- `./scripts/zig-fast.sh build test-fast`：exit 0；
- `./scripts/zig-fast.sh build test`：**196/196** 通过；
- PHY 标签 CTest（排除 `USE_PHY_TESTVECTORS=OFF` 未生成的 `NOT_BUILT` 目标）：**121/121** 通过（含 Polar chain、CRC、short-block chain、interpolator、re_pattern、DFT、lower/upper PHY、`pxsch_bler_test` 等）；
- 直接运行 M9 相关 PHY 目标均通过：`log_likelihood_ratio_test`、`hard_decision_test`、`polar_interleaver_test`、`crc_calculator_test`（含 `-F generic`）、`short_block_chain_test`、`interpolator_test`；
- DFT 基准（`results_zmq/m9_final1/m9_dft_benchmark.txt`）：generic/fftw/ci16 均正常完成，FFTW 仍为默认高性能路径，generic 与向量路径无功能回退；
- 全 `ENABLE_ZIG_*=OFF` 回退构建（`log_likelihood_ratio`、`srsran_polar`、`srsran_crc_calculator`、`srsran_short_block`、`srsran_phy_support`、`srsran_channel_coding`）通过；aarch64 交叉构建通过；`gnb` 构建通过。

## 2. 分支评审表

| 范围 | 风险 | 说明与处置 |
|---|---|---|
| LLR 标量运算 | 低 | 饱和和、promotion sum、量化迁入 Zig，保留无穷值/相反数特殊规则；`log_likelihood_ratio_test` 5 项及 hard decision 测试通过；SIMD 向量路径仍保留 C++ 实现。 |
| CRC generic | 低 | CRC6/11/16/24 byte/bit 通用算法迁入 Zig；`crc_calculator_test -F generic` 及 CTest 通过；LUT/CLMUL/NEON 加速路径保留为第三方/优化实现。 |
| Polar interleaver | 低 | 164 项 pattern 表与 TX/RX 双向交织迁入 Zig；`polar_interleaver_test` 与全部 polar chain 测试通过。 |
| Short-block encoder | 低 | 1/2/3–11 bit 编码、11×32 basis sequence XOR 与速率匹配迁入 Zig；`short_block_chain_test` 22 项通过，编解码一致。 |
| Linear interpolator | 低 | 线性插值、首尾保持、offset/stride 处理迁入 Zig；`interpolator_test` 通过，输出边界与 C++ 一致。 |
| DFT/FFT 与 SIMD | 保留薄适配 | FFTW/MKL/ARMPL、SIMD precoder/DFT/modulation LDPC 等第三方或体系结构优化路径不重写；DFT 基准通过。 |
| PHY 管线/资源网格/配置 | 保留薄适配 | upper/lower PHY 编排、资源网格池、ASN.1/配置结构体、executor/定时器由 C++ 承担；Zig 只承担标量/字节级纯算法，无隐式分配/锁。 |
| 外部 test vector archive | 保留/环境 | 基线 `USE_PHY_TESTVECTORS=OFF`，仓库未附带外部 `.tar.gz` 向量包；现有非 vector 测试、golden/Zig 测试和 `pxsch_bler_test` 已覆盖已迁移逻辑。 |
| 真实 aarch64 运行 | 保留 | 仅完成交叉编译；无真实 aarch64 硬件。 |
| 双 B210 RF | 通过 | `results_b210_m9_attempt4`：PDU Session `10.45.1.2`、双向 ping 5/5 与 10/10 均 0% 丢包、RF failure=0；早期 attempts 1–3 RF timing 日志保留。 |

## 3. 结论

M9 PHY 关键纯算法迁移、Zig 单测、PHY CTest/集成测试、DFT 基准、回退构建、aarch64 交叉构建、gNB 及 ZeroMQ/双 B210 门禁均通过；保留项仅为明确的第三方/生成/优化边界和外部 test vector 环境限制。

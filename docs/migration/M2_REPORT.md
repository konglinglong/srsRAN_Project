# M2 完成报告：srsvec 迁移到 Zig

- 状态：Completed
- 日期：2026-12-30
- 分支：`zig-migration`
- 范围：`lib/srsvec` 与 `include/srsran/srsvec` 的自研数值运算实现

## 1. 完成内容

`lib/srsvec` 下全部源文件已完成 Zig 路由，并补齐主要头文件模板实现：

| 模块 | 迁移内容 |
|---|---|
| 基础算术 | `add`、`subtract`、`prod`、`sc_prod`、`dot_prod`、`accumulate`、`mean` |
| 复数/定点运算 | complex/bf16 乘法、模平方、模平方加 offset、复数点积、平均功率、f32/i16 转换 |
| 位运算 | `bit_unpack`、`bit_pack`、`copy_offset`、`binary_xor/and/or` |
| 波形/辅助 | `clip`、`clip_magnitude`、`unwrap_arguments`、`divide`、`convolution`、`convolution_same` |
| 通用工具 | `copy`、`zero`、`fill`、`compare`、`circ_shift`、`equal` |

主要实现：

- Zig 实现位于 `zig/srsvec/root.zig`，C ABI 声明位于 `include/srsran/zig/srsvec.h`。
- C++ 包装通过 `ENABLE_ZIG_SRSVEC` 切换；保留 `ENABLE_ZIG_SRSVEC=OFF` 的原始 C++ 回退路径。
- 保留泛型兼容回退（非浮点/复数类型、非平凡类型等），不改变现有 C++ API 和模板调用方式。
- 热路径使用自适应宽度的 `@Vector` 实现：按目标 CPU 选择 512/256/128-bit 向量宽度；复数乘法在无硬件 FMA 的目标（如 baseline x86-64）避免 `@mulAdd` 退化为 `fmaf` 调用。
- `convertF32ToI16` 在 AVX-512 + AVX-512BW 目标提供 `vcvtps2dq {rn-sae}` + `vpmovsdw` 快速路径（语义与 C++ SIMD 的 nearest-even + 饱和一致），其他目标使用可移植 `@Vector` 舍入/饱和实现；尾部保持与 C++ 标量路径一致的 `std::round` 语义。
- `build.zig` 为 `srsvec` 库和 Zig 单测显式启用 LLVM 后端（`.use_llvm = true`）以支持全局汇编快速路径；可通过 `ENABLE_ZIG_SRSVEC=OFF` 完全回退。

## 2. TDD 与测试证据

最终命令与结果：

```bash
./scripts/zig-fast.sh build test
```

- Zig 单测：**44/44 通过**（含新增转换舍入、饱和、向量/标量尾部测试）。
- C++ `srsvec` oracle 测试：**17/17 通过**（CTest 全通过，覆盖现有全部公开接口及长度参数化边界）。
- 完整 gNB 链接：

```bash
./scripts/zig-fast.sh build gnb
```

结果：**成功**（`apps/gnb/gnb` 链接完成）。

跨目标测试（验证编译期 SIMD 分支与可移植回退）：

```bash
./scripts/zig-fast.sh build test-fast -Dtarget=x86_64-linux-gnu -Dcpu=haswell
./scripts/zig-fast.sh build test-fast -Dtarget=x86_64-linux-gnu -Dcpu=baseline
```

结果：**均通过**（44 个 Zig 单测 + C++ ABI 冒烟）。

现有 C++ 测试清单（均为 Zig 实现下通过）：

```text
srsvec_add_test
srsvec_subtract_test
srsvec_accumulate_test
srsvec_fill_mean_test
srsvec_circ_equal_test
srsvec_bit_test
srsvec_compare_test
srsvec_binary_test
srsvec_convert_test
srsvec_division_test
srsvec_dot_prod_test
srsvec_modulus_square_test
srsvec_prod_test
srsvec_sc_prod_test
srsvec_clipping_test
srsvec_convolution_test
srsvec_unwrap_test
```

Zig 测试覆盖正常值、空输入、尾部长度、边界值、整数回绕、舍入/饱和、NaN/Inf（bf16 转换）、bf16 特殊值、相位展开、位偏移、循环移位、指针/空输入错误路径等类别。

### 覆盖率缺口评审

Zig 0.17.1 CLI 未提供覆盖率/profile 插桩选项（`zig test --help`、`zig build-lib --help` 已确认），无法生成本环境可信的 Zig 行/分支覆盖率百分比。已按计划 3.5 完成**人工分支评审 + 跨目标执行验证**，详见：

- `docs/migration/M2_COVERAGE_REVIEW.md`

评审列出未覆盖/部分覆盖分支、原因与风险，包括原始 C ABI 包装器统一错误分支、f32→i16 非有限值契约、卷积空 kernel/非法长度、精确 `pi` 相位边界及非 x86 架构回退；结论为无高风险缺口，均已记录后续改进项。C++ 回退开关在移除前作为跨架构与错误路径风险缓冲保留。

## 3. 性能验证

基准程序：`tests/benchmarks/srsvec_migration_bench.cpp`  
脚本：

- Native（AVX-512）：`scripts/bench_srsvec_migration.sh`
- AVX2 / 通用路径：`scripts/bench_srsvec_migration_arch.sh`

执行命令：

```bash
BENCH_CPU=12 BENCH_RUNS=5 ./scripts/bench_srsvec_migration.sh
BENCH_CPU=12 BENCH_RUNS=5 ./scripts/bench_srsvec_migration_arch.sh
```

### 3.1 Native AVX-512（最终结果，取 5 次最小值）

```text
benchmark                    cpp_ns     zig_ns    ratio       gate
add_f32                      550.55     462.07     0.84         OK
add_cf32                    1179.79     903.25     0.77         OK
prod_cf32                   1565.85    1221.20     0.78         OK
sc_prod_cf32                 938.30     709.13     0.76         OK
dot_prod_cf32               1518.02    1341.52     0.88         OK
modulus_square_cf32          601.30     566.66     0.94         OK
clip_magnitude_cf32         7611.16    4223.72     0.55         OK
convert_cf32_i16             611.04     595.48     0.97         OK
convert_i16_f32              185.34     191.14     1.03         OK

limit: ratio <= 1.05; result: PASS
```

### 3.2 AVX2 与通用路径（结论摘要）

- AVX2（Haswell）：全部 ratio ≤ 0.96，快速路径已适配 256-bit 向量。
- 通用（baseline x86-64 SSE2）：全部 ratio ≤ 0.92；修复了 `@mulAdd` 在无 FMA 目标退化为 `fmaf` 调用的问题，并使用 128-bit 向量宽度。
- 详细表格见 `docs/migration/M2_BENCH_RESULTS.txt`。

所有基准热点在 native、AVX2、generic 三种目标下均满足“回退不超过 5%”的门禁；多数路径显著快于原始 C++ 实现（`clip_magnitude` 约 0.42–0.72x，复数乘/标量乘约 0.30–0.86x）。

## 4. ZeroMQ RF 快速冒烟

M2 按要求使用本地 loopback ZeroMQ RF 完成端到端冒烟（真实 B210 基线沿用此前归档，不在本阶段强制重跑）。最终结果：

- UE 接入：`Random Access Complete. c-rnti=0x4601, ta=0` → `RRC Connected` → `PDU Session Establishment successful. IP: 10.45.1.2` → `RRC NR reconfiguration successful.`
- `tun_srsue`：`10.45.1.2/24`，路由经 `10.45.1.1`。
- 用户面 ping：UE→网关 5/5 收到，0% 丢包；VM→UE 5/5 收到，0% 丢包。
- gNB 日志：PUSCH `crc=OK 45`，无 `crc=KO`，UE 无 `Scheduling request failed`。

详细记录见 `docs/migration/M2_ZMQ_SMOKE.md`；原始日志、配置与 ping 输出保存在 `/data/workspace/srs/results_zmq/m2_final/`。

## 5. M2 退出条件核对

| 退出条件 | 结果 |
|---|---|
| `srsvec` 全部现有单测在 Zig 实现下通过 | 通过（17/17 C++ oracle + 44/44 Zig） |
| 所有新增/迁移公共函数有先行测试，覆盖正常/边界/错误路径 | 通过（并有跨目标测试与覆盖率缺口评审） |
| 数值结果与 C++ 基线逐项对比通过 | 通过（C++ oracle 测试全部通过） |
| 覆盖率达到 3.5 目标，或对未覆盖分支记录原因并评审通过 | 工具链限制已记录；人工分支评审完成，无高风险缺口（`M2_COVERAGE_REVIEW.md`） |
| 热点性能不回退超过 5% | 通过（native/AVX2/generic 全部 ratio ≤ 1.05，`M2_BENCH_RESULTS.txt`） |
| 记录 x86_64 AVX2 与通用路径性能对比 | 通过（`scripts/bench_srsvec_migration_arch.sh` + 结果文件） |
| ZeroMQ RF 快速冒烟通过 | 通过（RACH/RRC/PDU Session/ping/CRC OK，证据已归档） |
| 保留一个里程碑的 C++ 回退开关 | 保留：`ENABLE_ZIG_SRSVEC=OFF` 可回退原始 C++ 实现 |

## 6. 后续

- M2 的 C++ 回退实现保留到下一个里程碑，待 M3 稳定后评估移除。
- 按覆盖率评审建议，后续补充原始 C ABI 表驱动错误路径测试，并冻结非有限值转换契约。
- 下一步进入 M3：`support` 与 `srslog` 基础库迁移；继续沿用 ZeroMQ RF 快速回归与 B210 基线归档。

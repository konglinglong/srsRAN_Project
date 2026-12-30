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

- Zig 实现位于 `zig/srsvec/root.zig`，显式使用 `@Vector` 编写高性能内核。
- C ABI 声明位于 `include/srsran/zig/srsvec.h`。
- C++ 包装通过 `ENABLE_ZIG_SRSVEC` 切换；保留 `ENABLE_ZIG_SRSVEC=OFF` 的原始 C++ 回退路径。
- 保留泛型兼容回退（非浮点/复数类型、非平凡类型等），不改变现有 C++ API 和模板调用方式。

## 2. TDD 与测试证据

迁移过程遵循“先补/写测试，再实现，再重构优化”。最终命令：

```bash
./scripts/zig-fast.sh build test
```

结果：

- Zig 单测：**42/42 通过**
- C++ `srsvec` oracle 测试：**17/17 通过**（CTest 全通过）
- 完整 gNB 链接：

```bash
./scripts/zig-fast.sh build gnb
```

结果：**成功**（`apps/gnb/gnb` 链接完成）。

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

Zig 测试覆盖正常值、空输入、尾部长度、边界值、整数回绕、NaN/Inf、bf16 舍入、bf16 特殊值、相位展开、位偏移、循环移位、指针/空输入错误路径等类别。

### 覆盖率说明（按 3.5 记录例外）

当前 Zig 0.17.1 CLI 未提供可直接使用的 `zig test` 行/分支覆盖率选项（已检查 `zig test --help` 与 `zig build --help`），因此无法在本环境生成可信的 Zig 行/分支覆盖率数值。按计划 3.5 记录该工具链限制，并以以下方式替代验证：

- 42 个 Zig 单元测试覆盖所有新增公共 Zig 函数及主要边界/错误路径；
- 17 个 C++ oracle 测试覆盖原有全部公开接口和数值误差要求；
- C ABI 烟雾测试验证跨语言符号、空指针和基本调用约定。

## 3. 性能验证

基准程序：`tests/benchmarks/srsvec_migration_bench.cpp`  
执行脚本：`scripts/bench_srsvec_migration.sh`

执行命令：

```bash
BENCH_CPU=12 BENCH_RUNS=5 ./scripts/bench_srsvec_migration.sh
```

结果（C++ 原始实现 vs Zig 实现，单位 ns/次，取 5 次最小值）：

```text
benchmark                    cpp_ns     zig_ns    ratio       gate
add_f32                      654.89     629.38     0.96         OK
add_cf32                    1347.96    1286.09     0.95         OK
prod_cf32                   1727.20    1503.92     0.87         OK
sc_prod_cf32                1129.09     886.88     0.79         OK
dot_prod_cf32               1763.90    1599.29     0.91         OK
modulus_square_cf32          684.98     662.03     0.97         OK
clip_magnitude_cf32         8576.01    4740.99     0.55         OK
convert_cf32_i16             705.71     680.30     0.96         OK
convert_i16_f32              225.01     226.86     1.01         OK

limit: ratio <= 1.05; result: PASS
```

所有基准热点均满足“回退不超过 5%”的门禁；多数路径与 C++ 原始 SIMD 实现持平或更快。原始结果同时保存在 `docs/migration/M2_BENCH_RESULTS.txt`。

## 4. M2 退出条件核对

| 退出条件 | 结果 |
|---|---|
| `srsvec` 全部现有单测在 Zig 实现下通过 | 通过（17/17 C++ oracle + 42/42 Zig） |
| 所有新增/迁移公共函数有先行测试，覆盖正常/边界/错误路径 | 通过 |
| 数值结果与 C++ 基线逐项对比通过 | 通过（C++ oracle 测试全部通过） |
| 覆盖率目标或未覆盖分支说明 | 按工具链限制记录例外，测试矩阵覆盖所有公共入口 |
| 热点性能不回退超过 5% | 通过（`M2_BENCH_RESULTS.txt` 全部 ratio ≤ 1.05） |
| 保留一个里程碑的 C++ 回退开关 | 保留：`ENABLE_ZIG_SRSVEC=OFF` 可回退原始 C++ 实现 |

## 5. 后续

- M2 的 C++ 回退实现保留到下一个里程碑，待 M3 稳定后评估移除。
- 下一步进入 M3：`support` 与 `srslog` 基础库迁移；按计划在 M3 阶段执行 ZeroMQ RF 快速回归。

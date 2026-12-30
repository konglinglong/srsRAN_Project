# M2 `srsvec` 覆盖率缺口人工评审

- 日期：2026-12-30
- 范围：`zig/srsvec/root.zig`、`zig/tests/srsvec_tests.zig` 与 C++ `srsvec` oracle 测试
- 结论：工具链无法生成可信的行/分支覆盖率百分比；按计划 3.5 以**人工分支评审 + 跨目标执行**替代，下列未覆盖分支均无高风险，评审通过并保留为后续改进项。

## 1. 覆盖率工具链限制

检查结果：

```text
zig test --help      无覆盖率/profile instrumentation 选项
zig build-lib --help 无覆盖率/profile instrumentation 选项
```

系统存在 `llvm-cov-18` / `llvm-profdata-18`，但 Zig 0.17.1 前端未暴露 LLVM profile/coverage 插桩参数，因此无法从 Zig 单测直接产出可信的 `llvm-cov` 行/分支报告。未用 C++ 覆盖率伪装 Zig 覆盖率；改为：

1. 逐项检查 `zig/srsvec/root.zig` 的分支类别与现有测试断言；
2. 运行 44 个 Zig 单测；
3. 运行 17 个 C++ oracle 测试（含长度参数化，覆盖 1/5/7/19/23/257/1234 等尾部与多向量边界）；
4. 分别以 native（AVX-512 + FMA）、AVX2（Haswell）和通用（baseline SSE2）目标运行 Zig 测试，验证不同编译期 SIMD 分支。

跨目标测试命令与结果：

| 目标 | 命令 | 结果 |
|---|---|---|
| Native AVX-512 | `./scripts/zig-fast.sh build test-fast` | 通过 |
| AVX2 Haswell | `./scripts/zig-fast.sh build test-fast -Dtarget=x86_64-linux-gnu -Dcpu=haswell` | 通过 |
| Generic SSE2 | `./scripts/zig-fast.sh build test-fast -Dtarget=x86_64-linux-gnu -Dcpu=baseline` | 通过 |

## 2. 分支评审表

| 范围 / 未覆盖或仅部分覆盖分支 | 测试现状 | 原因 | 风险与处置 |
|---|---|---|---|
| `srsvec_zig_*` 原始 C ABI 包装器的空指针/错误返回分支（多数 `*Raw` 函数） | 仅 `srsvec_zig_add_f32` 的空指针和 `len=0` 在 C++ ABI 冒烟中覆盖；其余包装器的合法路径由 C++ oracle 覆盖，但逐函数空指针分支未逐一执行 | 包装器数量多、校验模板统一（`len==0` 返回成功、空指针返回 `-1`），C++ 封装在进入 C ABI 前已有 size assert | 低风险。建议后续用表驱动 C ABI 测试统一覆盖所有原始导出函数的空指针/零长度分支。 |
| `convertF32ToI16` 直接 `f32 -> i16` 的非有限输入（NaN / ±Inf） | 有限值舍入（nearest-even）、饱和、向量/AVX-512/标量尾部均覆盖；非有限值未直接断言 | C++ 原实现的 SIMD 与标量尾部对 NaN/Inf 本身存在行为差异且无 oracle 断言；PHY 传入有限有界采样 | 低风险，但契约未明确。建议在 PHY 正式依赖前冻结 NaN/Inf 饱和规则并补充 characterization 测试。 |
| AVX-512 全局汇编快路径与 `portable` 向量回退的切换 | Native 测试覆盖 AVX-512 快路径 + 标量尾部；AVX2/Generic 跨目标测试覆盖 `portable` 向量回退与尾部 | 单次运行只能执行一个编译目标的分支 | 已通过跨目标测试覆盖，风险低。非 x86 目标（如 ARM）未在本机执行，保留 `ENABLE_ZIG_SRSVEC=OFF` 回退开关作为风险缓冲。 |
| `convolutionSameF32*` 的空 kernel / 空信号早期返回，以及 kernel 长度大于信号长度的非法输入 | C++ oracle 覆盖实数奇/偶 kernel、复数 kernel、两种复数组合；Zig 单测覆盖实数 identity/偶 kernel | 现有 oracle 与 Zig 单测未显式构造 `y.len == 0` 或 `y.len > x.len` 用例 | 低风险（空输入会先清零输出并返回；非法长度由 debug assert 约束）。建议后续迁移到可配置错误返回时补齐。 |
| 复数卷积两个变体（`F32Cf32` / `Cf32F32`）的 Zig 单测 | 由 C++ oracle 的 `ComplexY`、`ComplexEvenX`、`ComplexOddX` 在 Zig 实现下逐项通过 | Zig 单测集中在实数基础行为 | 低风险，数值与分支已由 C++ oracle 验证。 |
| `unwrapArgumentsF32` 中 `|jump| == pi` 的精确相等边界 | 覆盖 ramp-up / ramp-down（分别触发 `< -pi` 与 `> pi`）及空输入 | 浮点 atan2 测试向量不产生精确等于 `pi` 的差值；实现与 C++ 同样是严格 `>` | 极低风险；如后续有边界要求，可增加人工构造相位差精确为 `pi` 的测试。 |
| `averagePowerCbf16` / `findU8` / `equalBytes` 的部分空输入或不等长分支 | `averagePowerCf32` 空输入、`findU8` 命中/未命中、`equalBytes` 相等/不等均已覆盖；`averagePowerCbf16` 空输入与 `equalBytes` 不等长分支未单独断言 | 现有测试组合未覆盖这些零/长度分支 | 低风险（均为直接防御式分支，C++ oracle 长度参数覆盖主要路径）。后续可随 M3 测试基础设施补充。 |
| 原始 wrapper 的参数长度溢出保护（如 `len > maxInt(usize)/2`） | 未构造超大长度调用（会触发切片长度溢出边界） | 无法在实际内存中分配对应长度；该分支用于防止算术溢出 | 低风险；逻辑为纯标量检查，代码审查确认存在且不执行危险切片。 |

## 3. 评审结论

- 已覆盖正常、边界、空输入、尾长度、舍入/饱和、整数回绕、NaN/Inf（bf16 转换）、非法/异常浮点除法等主要类别；
- 未覆盖分支集中于统一 C ABI 防御检查、少数未定义的边界输入和未在本机执行的架构分支，均无高风险的业务逻辑缺口；
- 接受上述缺口并记录后续改进动作；在移除 `ENABLE_ZIG_SRSVEC=OFF` C++ 回退前，必须重新评估非 x86 目标与原始 C ABI 错误路径测试。

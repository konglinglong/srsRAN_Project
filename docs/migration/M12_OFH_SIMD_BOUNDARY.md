# M12 P17 OFH 架构相关 SIMD 路径收口决策

## 决策

在 `SRSRAN_USE_ZIG_OFH` 开启时，OFH BFP/none 的 AVX2、AVX512、NEON 专用 `compress`/`decompress` 入口统一委托给 Zig-backed generic `iq_compression_bfp_impl` / `iq_compression_none_impl` 实现；原始 SIMD intrinsics 实现完整保留在 `#else` fallback 中，用于 `ENABLE_ZIG_OFH=OFF` 构建。

## 原因

- 避免 `SRSRAN_USE_ZIG_OFH` 构建中仍实际执行 C++ SIMD 算法，消除“已有 Zig 分支但算法仍在 C++”的双路径覆盖缺口。
- 保证所有支持的 IQ 位宽在 Zig ON 构建下使用同一套 Zig 每 PRB 算法，避免 SIMD 与 generic 路径行为分叉。
- 本次不在 P17 手工移植 AVX2/AVX512/NEON intrinsics 到 Zig；如后续 profiling 显示瓶颈，再以单独性能批次实现 Zig 向量化路径。
- 修复 BFP decompress 对非法/随机输入 exponent>=16 的行为：Zig 路径按 C++ fallback 的 16-bit 截断语义处理，避免 `ofh_integration_test` 随机压测数据触发断言，保持与 fallback 一致。

## 回退边界

- `ENABLE_ZIG_OFH=OFF` 或未定义 `SRSRAN_USE_ZIG_OFH` 时，6 个 SIMD `.cpp` 仍编译并执行原 AVX2/AVX512/NEON 实现。
- 不删除任何 `.cpp`，不改变 `ENABLE_ZIG_*` 配置开关，保持 M11 OFF fallback 约束。

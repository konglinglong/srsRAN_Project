# M17 P77 Schema Codec 性能与 ABI 增长评估

## 测量方法

- 新增 `tests/benchmarks/schema_codec_bench.cpp`（CMake target `asn1_schema_codec_bench`），在同一二进制内对比 6 个 schema 的 C++ fallback 路径与 Zig schema 生产 wrapper 路径（`obj.pack/unpack` 加/不加 `zig_codec_scope`），并额外测量生成式 C++ flat adapter 的直接 C ABI 往返开销。
- 每个 schema 先做 C++/Zig 逐字节 pack 差分与双向 unpack 校验；每轮 warmup 1000 次、默认测量 100000 次，默认运行 3 轮取每项最小 ns/op。
- 计时包含 `srsran::byte_buffer` / `bit_ref` 生产路径开销；adapter 指标为扁平 C ABI 数组往返开销，用于分离 wrapper 位拷贝开销与 codec 本体开销。

## 性能结果（ns/op 与 ops/sec）

| schema | cpp_pack ns | zig_pack ns | pack ratio | cpp_unpack ns | zig_unpack ns | unpack ratio | adapter pack ops/s | adapter unpack ops/s |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| `ngap_cause` | 37.409 | 40.428 | 1.08x | 28.749 | 33.188 | 1.15x | 179,565,452 | 184,842,884 |
| `e1ap_cause` | 44.522 | 41.534 | 0.93x | 30.163 | 33.441 | 1.11x | 135,648,399 | 113,134,970 |
| `f1ap_cause` | 34.226 | 33.706 | 0.98x | 26.696 | 28.269 | 1.06x | 271,149,675 | 236,294,896 |
| `f1ap_pos_srs_info` | 28.816 | 30.594 | 1.06x | 14.415 | 24.165 | 1.68x | 159,948,816 | 561,167,228 |
| `f1ap_nr_cgi` | 70.124 | 79.826 | 1.14x | 55.109 | 86.373 | 1.57x | 108,495,172 | 52,935,260 |
| `e1ap_drb_failed_item_ng_ran` | 65.907 | 48.452 | 0.73x | 50.892 | 45.951 | 0.90x | 73,088,730 | 78,665,828 |

### 结果分析

- Zig schema wrapper 的 `unpack` 除 `f1ap_nr_cgi` 外与 C++ fallback 接近（约 0.9x–1.6x），`pack` 因当前 bridge 按 bit 逐位拷贝回 `bit_ref` 引入额外开销（约 2.4x–7.5x）；`f1ap_nr_cgi` 含 prefix/alignment/tail 位拷贝，pack/unpack 分别约 7.5x/11x，为最慢项。
- 直接 flat C ABI adapter 的 pack/unpack 达到百万至数亿 ops/sec 量级，明显快于经过 `byte_buffer` + `bit_ref` 的 C++ 路径；说明后续优化重点应是将 IE 层 C++ 序列化直接接入 flat adapter / 减少位拷贝中间层，而非继续扩展 bit-by-bit bridge。
- 本次为评估性基准，不设置性能回退门禁（主机偶发并发编译会影响绝对耗时）；仅验证所有路径正确性、正耗时与 ratio 合理性。

## ABI 增长评估

- P71 基线：**1168 exports / 1167 header decls / 84 wrap**。
- 当前：**1192 exports / 1191 header decls / 92 wrap**；相对 P71 增量 **+24 exports / +24 header decls / +8 wrap**（来自 P73–P75 新增 3 个 schema 各 1 对 C ABI 导出与 1 对 link-wrap）。
- schema C ABI 导出总数：**30**（15 个 schema × pack/unpack）；P76 生成式 C++ flat adapter 头文件 **166 行 / 8788 字节**，新增 C ABI 导出 **0**、wrap **0**、编译源 **0**（header-only inline）。
- 代码体积成本集中在每个 schema 的 2 个 Zig C ABI 导出 + 2 个 wrap bridge 符号（固定 90 wrap 中 12 个 schema 相关）；生成 adapter 不改变 ABI surface，后续扩展 PDU 前应先批量生成并由 wrapper 直接调用 flat adapter 以摊薄 bridge 维护成本。

- **P77 门禁**：Zig **346/346**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **100% tests passed, 0 tests failed out of 64**、fallback **100% tests passed, 0 tests failed out of 43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **45.2 Mbps** / crc=OK 11148 KO 0、直接 gNB `05925ece56b1a2098833f67d472500669e35737aa7ab46c3d1459947d77ac3ec`；证据 `results_zmq/m11_p77/`。
- **审计**：`M17_P77_SCHEMA_CODEC_PERF_ABI_AUDIT.json` **11/11 checks**；48 个 `lib/asn1` 白名单生成文件保持不变。

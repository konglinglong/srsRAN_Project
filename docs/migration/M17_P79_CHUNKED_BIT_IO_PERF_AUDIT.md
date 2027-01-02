# M17 P79 Schema Bit-IO 分块优化与性能回归门禁

- **优化内容**：新增 `include/srsran/asn1/schema_codec_bit_io.h`，把 bridge 中按 bit 逐位 `bref->pack(bit, 1)` / `probe.unpack(bit, 1)` 替换为最多 32-bit 分块拷贝，同时支持任意 bit offset 与首尾邻接位保护；6 个 schema bridge 全部接入。
- **正确性验证**：`asn1_e1ap_test` 新增 `chunked_schema_bit_io_matches_msb_boundaries`，覆盖 dst offset 0/1/3/7、src offset 0/1/5/7 与长度 1..70 bits；原有 C++/Zig 差分与 fallback 测试全部通过。
- **性能结果（P79 实测 ns/op，3 轮最小）**：

| schema | cpp_pack ns | zig_pack ns | pack ratio | P77 pack ratio | pack 改善 | cpp_unpack ns | zig_unpack ns | unpack ratio | P77 unpack ratio | flat pack ops/s |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| `ngap_cause` | 36.29 | 38.08 | 1.05x | 2.80x | 62% | 27.89 | 30.20 | 1.08x | 1.04x | 220,848,056 |
| `e1ap_cause` | 36.37 | 42.22 | 1.16x | 2.60x | 55% | 28.32 | 36.15 | 1.28x | 1.12x | 147,514,383 |
| `f1ap_cause` | 36.53 | 35.17 | 0.96x | 2.41x | 60% | 27.53 | 28.91 | 1.05x | 0.98x | 287,521,564 |
| `f1ap_pos_srs_info` | 30.38 | 31.58 | 1.04x | 2.60x | 60% | 15.17 | 23.38 | 1.54x | 1.51x | 174,185,682 |
| `f1ap_nr_cgi` | 73.22 | 80.00 | 1.09x | 7.54x | 86% | 57.02 | 83.83 | 1.47x | 11.05x | 117,785,630 |
| `e1ap_drb_failed_item_ng_ran` | 62.07 | 48.91 | 0.79x | 2.77x | 72% | 52.39 | 43.49 | 0.83x | 0.93x | 78,425,222 |

- **回归门禁**：所有 schema `pack ratio <= 2.0x`、`unpack ratio <= 2.0x`，且所有 schema 的 pack ratio 相对 P77 基线改善 >= 25%；`f1ap_nr_cgi` unpack ratio <= 2.0x。该检查纳入 `M17_P79_CHUNKED_BIT_IO_PERF_AUDIT.json`。
- **P79 门禁**：Zig **346/346**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **100% tests passed, 0 tests failed out of 64**、fallback **100% tests passed, 0 tests failed out of 43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ three-way ping 0% loss / TCP **53.4 Mbps** / crc=OK 12338 KO 0、直接 gNB `03db8b0b7f2a015b4f723cbaea0b943da5dfd7b0f97e038f0472713010056dc2`；证据 `results_zmq/m11_p79/`。
- **审计**：`M17_P79_CHUNKED_BIT_IO_PERF_AUDIT.json` **11/11 checks**；48 个 `lib/asn1` 白名单生成文件保持不变。

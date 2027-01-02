# M17 P79 Schema Bit-IO 分块优化与性能回归门禁

- **优化内容**：新增 `include/srsran/asn1/schema_codec_bit_io.h`，把 bridge 中按 bit 逐位 `bref->pack(bit, 1)` / `probe.unpack(bit, 1)` 替换为最多 32-bit 分块拷贝，同时支持任意 bit offset 与首尾邻接位保护；6 个 schema bridge 全部接入。
- **正确性验证**：`asn1_e1ap_test` 新增 `chunked_schema_bit_io_matches_msb_boundaries`，覆盖 dst offset 0/1/3/7、src offset 0/1/5/7 与长度 1..70 bits；原有 C++/Zig 差分与 fallback 测试全部通过。
- **性能结果（P79 实测 ns/op，3 轮最小）**：

| schema | cpp_pack ns | zig_pack ns | pack ratio | P77 pack ratio | pack 改善 | cpp_unpack ns | zig_unpack ns | unpack ratio | P77 unpack ratio | flat pack ops/s |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| `ngap_cause` | 37.42 | 37.78 | 1.01x | 2.80x | 64% | 27.82 | 28.45 | 1.02x | 1.04x | 200,320,513 |
| `e1ap_cause` | 37.47 | 41.10 | 1.10x | 2.60x | 58% | 27.85 | 33.79 | 1.21x | 1.12x | 135,427,952 |
| `f1ap_cause` | 35.41 | 34.59 | 0.98x | 2.41x | 60% | 27.14 | 28.26 | 1.04x | 0.98x | 263,574,064 |
| `f1ap_pos_srs_info` | 29.66 | 32.24 | 1.09x | 2.60x | 58% | 14.70 | 23.66 | 1.61x | 1.51x | 163,880,695 |
| `f1ap_nr_cgi` | 72.21 | 80.29 | 1.11x | 7.54x | 85% | 58.33 | 82.20 | 1.41x | 11.05x | 109,649,123 |
| `e1ap_drb_failed_item_ng_ran` | 61.62 | 48.96 | 0.79x | 2.77x | 71% | 52.12 | 44.92 | 0.86x | 0.93x | 72,764,316 |

- **回归门禁**：所有 schema `pack ratio <= 2.0x`、`unpack ratio <= 2.0x`，且所有 schema 的 pack ratio 相对 P77 基线改善 >= 25%；`f1ap_nr_cgi` unpack ratio <= 2.0x。该检查纳入 `M17_P79_CHUNKED_BIT_IO_PERF_AUDIT.json`。
- **P79 门禁**：Zig **346/346**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **100% tests passed, 0 tests failed out of 64**、fallback **100% tests passed, 0 tests failed out of 43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ three-way ping 0% loss / TCP **53.4 Mbps** / crc=OK 12338 KO 0、直接 gNB `03db8b0b7f2a015b4f723cbaea0b943da5dfd7b0f97e038f0472713010056dc2`；证据 `results_zmq/m11_p79/`。
- **审计**：`M17_P79_CHUNKED_BIT_IO_PERF_AUDIT.json` **11/11 checks**；48 个 `lib/asn1` 白名单生成文件保持不变。

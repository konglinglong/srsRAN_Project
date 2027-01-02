# M17 P79 Schema Bit-IO 分块优化与性能回归门禁

- **优化内容**：新增 `include/srsran/asn1/schema_codec_bit_io.h`，把 bridge 中按 bit 逐位 `bref->pack(bit, 1)` / `probe.unpack(bit, 1)` 替换为最多 32-bit 分块拷贝，同时支持任意 bit offset 与首尾邻接位保护；6 个 schema bridge 全部接入。
- **正确性验证**：`asn1_e1ap_test` 新增 `chunked_schema_bit_io_matches_msb_boundaries`，覆盖 dst offset 0/1/3/7、src offset 0/1/5/7 与长度 1..70 bits；原有 C++/Zig 差分与 fallback 测试全部通过。
- **性能结果（P79 实测 ns/op，3 轮最小）**：

| schema | cpp_pack ns | zig_pack ns | pack ratio | P77 pack ratio | pack 改善 | cpp_unpack ns | zig_unpack ns | unpack ratio | P77 unpack ratio | flat pack ops/s |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| `ngap_cause` | 36.56 | 38.17 | 1.04x | 2.80x | 63% | 27.78 | 28.64 | 1.03x | 1.04x | 199,163,513 |
| `e1ap_cause` | 40.17 | 42.91 | 1.07x | 2.60x | 59% | 27.65 | 38.60 | 1.40x | 1.12x | 138,542,533 |
| `f1ap_cause` | 41.22 | 38.44 | 0.93x | 2.41x | 61% | 30.41 | 31.27 | 1.03x | 0.98x | 278,086,763 |
| `f1ap_pos_srs_info` | 33.72 | 34.56 | 1.02x | 2.60x | 61% | 16.41 | 25.21 | 1.54x | 1.51x | 163,880,695 |
| `f1ap_nr_cgi` | 79.94 | 88.18 | 1.10x | 7.54x | 85% | 64.69 | 84.72 | 1.31x | 11.05x | 110,717,449 |
| `e1ap_drb_failed_item_ng_ran` | 61.75 | 47.99 | 0.78x | 2.77x | 72% | 50.53 | 45.10 | 0.89x | 0.93x | 72,796,098 |

- **回归门禁**：所有 schema `pack ratio <= 2.0x`、`unpack ratio <= 2.0x`，且所有 schema 的 pack ratio 相对 P77 基线改善 >= 25%；`f1ap_nr_cgi` unpack ratio <= 2.0x。该检查纳入 `M17_P79_CHUNKED_BIT_IO_PERF_AUDIT.json`。
- **P79 门禁**：Zig **346/346**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **100% tests passed, 0 tests failed out of 64**、fallback **100% tests passed, 0 tests failed out of 43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ three-way ping 0% loss / TCP **53.4 Mbps** / crc=OK 12338 KO 0、直接 gNB `03db8b0b7f2a015b4f723cbaea0b943da5dfd7b0f97e038f0472713010056dc2`；证据 `results_zmq/m11_p79/`。
- **审计**：`M17_P79_CHUNKED_BIT_IO_PERF_AUDIT.json` **11/11 checks**；48 个 `lib/asn1` 白名单生成文件保持不变。

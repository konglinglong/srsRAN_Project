# M17 P79 Schema Bit-IO 分块优化与性能回归门禁

- **优化内容**：新增 `include/srsran/asn1/schema_codec_bit_io.h`，把 bridge 中按 bit 逐位 `bref->pack(bit, 1)` / `probe.unpack(bit, 1)` 替换为最多 32-bit 分块拷贝，同时支持任意 bit offset 与首尾邻接位保护；6 个 schema bridge 全部接入。
- **正确性验证**：`asn1_e1ap_test` 新增 `chunked_schema_bit_io_matches_msb_boundaries`，覆盖 dst offset 0/1/3/7、src offset 0/1/5/7 与长度 1..70 bits；原有 C++/Zig 差分与 fallback 测试全部通过。
- **性能结果（P79 实测 ns/op，3 轮最小）**：

| schema | cpp_pack ns | zig_pack ns | pack ratio | P77 pack ratio | pack 改善 | cpp_unpack ns | zig_unpack ns | unpack ratio | P77 unpack ratio | flat pack ops/s |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| `ngap_cause` | 35.97 | 38.32 | 1.06x | 2.80x | 62% | 27.78 | 28.93 | 1.04x | 1.04x | 195,388,824 |
| `e1ap_cause` | 36.64 | 41.08 | 1.12x | 2.60x | 57% | 28.21 | 34.57 | 1.23x | 1.12x | 136,239,782 |
| `f1ap_cause` | 35.88 | 34.94 | 0.97x | 2.41x | 60% | 27.64 | 27.74 | 1.00x | 0.98x | 254,971,953 |
| `f1ap_pos_srs_info` | 30.42 | 31.94 | 1.05x | 2.60x | 60% | 14.84 | 24.02 | 1.62x | 1.51x | 158,252,888 |
| `f1ap_nr_cgi` | 71.94 | 79.88 | 1.11x | 7.54x | 85% | 56.29 | 83.14 | 1.48x | 11.05x | 110,692,938 |
| `e1ap_drb_failed_item_ng_ran` | 62.44 | 48.90 | 0.78x | 2.77x | 72% | 51.57 | 45.75 | 0.89x | 0.93x | 71,194,646 |

- **回归门禁**：所有 schema `pack ratio <= 2.0x`、`unpack ratio <= 2.0x`，且所有 schema 的 pack ratio 相对 P77 基线改善 >= 25%；`f1ap_nr_cgi` unpack ratio <= 2.0x。该检查纳入 `M17_P79_CHUNKED_BIT_IO_PERF_AUDIT.json`。
- **P79 门禁**：Zig **346/346**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **100% tests passed, 0 tests failed out of 64**、fallback **100% tests passed, 0 tests failed out of 43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ three-way ping 0% loss / TCP **53.4 Mbps** / crc=OK 12338 KO 0、直接 gNB `03db8b0b7f2a015b4f723cbaea0b943da5dfd7b0f97e038f0472713010056dc2`；证据 `results_zmq/m11_p79/`。
- **审计**：`M17_P79_CHUNKED_BIT_IO_PERF_AUDIT.json` **11/11 checks**；48 个 `lib/asn1` 白名单生成文件保持不变。

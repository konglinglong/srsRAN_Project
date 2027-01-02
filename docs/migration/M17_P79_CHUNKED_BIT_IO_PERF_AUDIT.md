# M17 P79 Schema Bit-IO 分块优化与性能回归门禁

- **优化内容**：新增 `include/srsran/asn1/schema_codec_bit_io.h`，把 bridge 中按 bit 逐位 `bref->pack(bit, 1)` / `probe.unpack(bit, 1)` 替换为最多 32-bit 分块拷贝，同时支持任意 bit offset 与首尾邻接位保护；6 个 schema bridge 全部接入。
- **正确性验证**：`asn1_e1ap_test` 新增 `chunked_schema_bit_io_matches_msb_boundaries`，覆盖 dst offset 0/1/3/7、src offset 0/1/5/7 与长度 1..70 bits；原有 C++/Zig 差分与 fallback 测试全部通过。
- **性能结果（P79 实测 ns/op，3 轮最小）**：

| schema | cpp_pack ns | zig_pack ns | pack ratio | P77 pack ratio | pack 改善 | cpp_unpack ns | zig_unpack ns | unpack ratio | P77 unpack ratio | flat pack ops/s |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| `ngap_cause` | 36.48 | 37.97 | 1.04x | 2.80x | 63% | 28.16 | 27.57 | 0.98x | 1.04x | 198,965,380 |
| `e1ap_cause` | 36.35 | 41.32 | 1.14x | 2.60x | 56% | 27.22 | 33.70 | 1.24x | 1.12x | 135,703,623 |
| `f1ap_cause` | 34.85 | 34.36 | 0.99x | 2.41x | 59% | 26.32 | 28.10 | 1.07x | 0.98x | 274,951,883 |
| `f1ap_pos_srs_info` | 30.00 | 32.03 | 1.07x | 2.60x | 59% | 14.66 | 22.94 | 1.56x | 1.51x | 163,559,045 |
| `f1ap_nr_cgi` | 70.97 | 79.95 | 1.13x | 7.54x | 85% | 58.41 | 82.92 | 1.42x | 11.05x | 110,411,836 |
| `e1ap_drb_failed_item_ng_ran` | 62.10 | 48.38 | 0.78x | 2.77x | 72% | 51.71 | 45.61 | 0.88x | 0.93x | 73,670,252 |

- **回归门禁**：所有 schema `pack ratio <= 2.0x`、`unpack ratio <= 2.0x`，且所有 schema 的 pack ratio 相对 P77 基线改善 >= 25%；`f1ap_nr_cgi` unpack ratio <= 2.0x。该检查纳入 `M17_P79_CHUNKED_BIT_IO_PERF_AUDIT.json`。
- **P79 门禁**：Zig **346/346**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **100% tests passed, 0 tests failed out of 64**、fallback **100% tests passed, 0 tests failed out of 43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ three-way ping 0% loss / TCP **53.4 Mbps** / crc=OK 12338 KO 0、直接 gNB `03db8b0b7f2a015b4f723cbaea0b943da5dfd7b0f97e038f0472713010056dc2`；证据 `results_zmq/m11_p79/`。
- **审计**：`M17_P79_CHUNKED_BIT_IO_PERF_AUDIT.json` **11/11 checks**；48 个 `lib/asn1` 白名单生成文件保持不变。

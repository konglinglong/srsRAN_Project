# M17 P79 Schema Bit-IO 分块优化与性能回归门禁

- **优化内容**：新增 `include/srsran/asn1/schema_codec_bit_io.h`，把 bridge 中按 bit 逐位 `bref->pack(bit, 1)` / `probe.unpack(bit, 1)` 替换为最多 32-bit 分块拷贝，同时支持任意 bit offset 与首尾邻接位保护；6 个 schema bridge 全部接入。
- **正确性验证**：`asn1_e1ap_test` 新增 `chunked_schema_bit_io_matches_msb_boundaries`，覆盖 dst offset 0/1/3/7、src offset 0/1/5/7 与长度 1..70 bits；原有 C++/Zig 差分与 fallback 测试全部通过。
- **性能结果（P79 实测 ns/op，3 轮最小）**：

| schema | cpp_pack ns | zig_pack ns | pack ratio | P77 pack ratio | pack 改善 | cpp_unpack ns | zig_unpack ns | unpack ratio | P77 unpack ratio | flat pack ops/s |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| `ngap_cause` | 39.97 | 44.16 | 1.10x | 2.80x | 60% | 31.72 | 33.09 | 1.04x | 1.04x | 173,913,044 |
| `e1ap_cause` | 45.84 | 51.60 | 1.13x | 2.60x | 57% | 34.27 | 42.78 | 1.25x | 1.12x | 117,647,059 |
| `f1ap_cause` | 43.99 | 42.66 | 0.97x | 2.41x | 60% | 33.32 | 33.94 | 1.02x | 0.98x | 230,893,558 |
| `f1ap_pos_srs_info` | 35.08 | 37.94 | 1.08x | 2.60x | 58% | 18.13 | 27.28 | 1.50x | 1.51x | 138,389,150 |
| `f1ap_nr_cgi` | 85.72 | 94.09 | 1.10x | 7.54x | 85% | 67.15 | 97.19 | 1.45x | 11.05x | 93,764,651 |
| `e1ap_drb_failed_item_ng_ran` | 72.57 | 56.38 | 0.78x | 2.77x | 72% | 61.28 | 52.60 | 0.86x | 0.93x | 62,445,360 |

- **回归门禁**：所有 schema `pack ratio <= 2.0x`、`unpack ratio <= 2.0x`，且所有 schema 的 pack ratio 相对 P77 基线改善 >= 25%；`f1ap_nr_cgi` unpack ratio <= 2.0x。该检查纳入 `M17_P79_CHUNKED_BIT_IO_PERF_AUDIT.json`。
- **P79 门禁**：Zig **346/346**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **100% tests passed, 0 tests failed out of 64**、fallback **100% tests passed, 0 tests failed out of 43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ three-way ping 0% loss / TCP **53.4 Mbps** / crc=OK 12338 KO 0、直接 gNB `03db8b0b7f2a015b4f723cbaea0b943da5dfd7b0f97e038f0472713010056dc2`；证据 `results_zmq/m11_p79/`。
- **审计**：`M17_P79_CHUNKED_BIT_IO_PERF_AUDIT.json` **11/11 checks**；48 个 `lib/asn1` 白名单生成文件保持不变。

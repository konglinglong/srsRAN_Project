# M17 P79 Schema Bit-IO 分块优化与性能回归门禁

- **优化内容**：新增 `include/srsran/asn1/schema_codec_bit_io.h`，把 bridge 中按 bit 逐位 `bref->pack(bit, 1)` / `probe.unpack(bit, 1)` 替换为最多 32-bit 分块拷贝，同时支持任意 bit offset 与首尾邻接位保护；6 个 schema bridge 全部接入。
- **正确性验证**：`asn1_e1ap_test` 新增 `chunked_schema_bit_io_matches_msb_boundaries`，覆盖 dst offset 0/1/3/7、src offset 0/1/5/7 与长度 1..70 bits；原有 C++/Zig 差分与 fallback 测试全部通过。
- **性能结果（P79 实测 ns/op，3 轮最小）**：

| schema | cpp_pack ns | zig_pack ns | pack ratio | P77 pack ratio | pack 改善 | cpp_unpack ns | zig_unpack ns | unpack ratio | P77 unpack ratio | flat pack ops/s |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| `ngap_cause` | 36.38 | 37.87 | 1.04x | 2.80x | 63% | 27.78 | 28.43 | 1.02x | 1.04x | 206,100,577 |
| `e1ap_cause` | 36.68 | 40.43 | 1.10x | 2.60x | 58% | 27.64 | 34.61 | 1.25x | 1.12x | 137,760,022 |
| `f1ap_cause` | 34.32 | 33.84 | 0.99x | 2.41x | 59% | 27.18 | 26.88 | 0.99x | 0.98x | 277,161,862 |
| `f1ap_pos_srs_info` | 28.79 | 30.77 | 1.07x | 2.60x | 59% | 14.55 | 23.85 | 1.64x | 1.51x | 161,108,426 |
| `f1ap_nr_cgi` | 71.13 | 80.06 | 1.13x | 7.54x | 85% | 55.59 | 83.31 | 1.50x | 11.05x | 110,778,775 |
| `e1ap_drb_failed_item_ng_ran` | 61.11 | 48.42 | 0.79x | 2.77x | 71% | 51.67 | 44.93 | 0.87x | 0.93x | 73,670,252 |

- **回归门禁**：所有 schema `pack ratio <= 2.0x`、`unpack ratio <= 2.0x`，且所有 schema 的 pack ratio 相对 P77 基线改善 >= 25%；`f1ap_nr_cgi` unpack ratio <= 2.0x。该检查纳入 `M17_P79_CHUNKED_BIT_IO_PERF_AUDIT.json`。
- **P79 门禁**：Zig **346/346**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **100% tests passed, 0 tests failed out of 64**、fallback **100% tests passed, 0 tests failed out of 43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ three-way ping 0% loss / TCP **53.4 Mbps** / crc=OK 12338 KO 0、直接 gNB `03db8b0b7f2a015b4f723cbaea0b943da5dfd7b0f97e038f0472713010056dc2`；证据 `results_zmq/m11_p79/`。
- **审计**：`M17_P79_CHUNKED_BIT_IO_PERF_AUDIT.json` **11/11 checks**；48 个 `lib/asn1` 白名单生成文件保持不变。

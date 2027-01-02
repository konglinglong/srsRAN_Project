# M17 P79 Schema Bit-IO 分块优化与性能回归门禁

- **优化内容**：新增 `include/srsran/asn1/schema_codec_bit_io.h`，把 bridge 中按 bit 逐位 `bref->pack(bit, 1)` / `probe.unpack(bit, 1)` 替换为最多 32-bit 分块拷贝，同时支持任意 bit offset 与首尾邻接位保护；6 个 schema bridge 全部接入。
- **正确性验证**：`asn1_e1ap_test` 新增 `chunked_schema_bit_io_matches_msb_boundaries`，覆盖 dst offset 0/1/3/7、src offset 0/1/5/7 与长度 1..70 bits；原有 C++/Zig 差分与 fallback 测试全部通过。
- **性能结果（P79 实测 ns/op，3 轮最小）**：

| schema | cpp_pack ns | zig_pack ns | pack ratio | P77 pack ratio | pack 改善 | cpp_unpack ns | zig_unpack ns | unpack ratio | P77 unpack ratio | flat pack ops/s |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| `ngap_cause` | 37.25 | 37.13 | 1.00x | 2.80x | 64% | 29.45 | 29.48 | 1.00x | 1.04x | 191,021,968 |
| `e1ap_cause` | 42.20 | 50.50 | 1.20x | 2.60x | 54% | 31.89 | 33.10 | 1.04x | 1.12x | 129,215,661 |
| `f1ap_cause` | 36.42 | 36.74 | 1.01x | 2.41x | 58% | 28.72 | 28.89 | 1.01x | 0.98x | 259,134,491 |
| `f1ap_pos_srs_info` | 31.88 | 36.97 | 1.16x | 2.60x | 55% | 17.37 | 26.86 | 1.55x | 1.51x | 151,745,068 |
| `f1ap_nr_cgi` | 80.88 | 99.82 | 1.23x | 7.54x | 84% | 68.09 | 104.45 | 1.53x | 11.05x | 102,870,075 |
| `e1ap_drb_failed_item_ng_ran` | 76.79 | 63.05 | 0.82x | 2.77x | 70% | 65.27 | 49.55 | 0.76x | 0.93x | 69,396,253 |

- **回归门禁**：所有 schema `pack ratio <= 2.0x`、`unpack ratio <= 2.0x`，且所有 schema 的 pack ratio 相对 P77 基线改善 >= 25%；`f1ap_nr_cgi` unpack ratio <= 2.0x。该检查纳入 `M17_P79_CHUNKED_BIT_IO_PERF_AUDIT.json`。
- **P79 门禁**：Zig **346/346**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **100% tests passed, 0 tests failed out of 64**、fallback **100% tests passed, 0 tests failed out of 43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ three-way ping 0% loss / TCP **53.4 Mbps** / crc=OK 12338 KO 0、直接 gNB `03db8b0b7f2a015b4f723cbaea0b943da5dfd7b0f97e038f0472713010056dc2`；证据 `results_zmq/m11_p79/`。
- **审计**：`M17_P79_CHUNKED_BIT_IO_PERF_AUDIT.json` **11/11 checks**；48 个 `lib/asn1` 白名单生成文件保持不变。

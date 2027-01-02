# M17 P75 嵌套 Schema 组合试点与协议级覆盖评估

- **生成器扩展**：CHOICE emitter 新增内部状态级 `packInto/unpackFrom`，SEQUENCE 支持 `schema` 嵌套字段与 INTEGER `has_ext`（drb_id extension bit + 5-bit constrained），可在同一 Zig codec 内组合嵌套 schema。
- **协议级组合试点**：新增 `e1ap_drb_failed_item_ng_ran`（ext + extension presence guard + drb_id 1..32 + 嵌套 `e1ap_cause`），生成 2 个 C ABI 导出（P8D **1174 exports / 1173 header decls**）；新增 `zig/asn1/e1ap_drb_failed_item_schema_bridge.cpp` link-wrap `drb_failed_item_ng_ran_s::pack/unpack`（新增 2 wrap，总 **90**），保留 choice-Extension/presence 非空场景 C++ fallback。
- **PDU 覆盖评估**：生成 `M18_SCHEMA_CODEC_COVERAGE.md`，记录当前已生成 schema 与 PDU 化剩余缺口（非固定长度 octet/bit string、SEQUENCE OF、非空 extension container、多层嵌套与顶层 protocol IE container）。
- **验证**：新增 Zig 单测（6 组 ext/drb_id/嵌套 Cause 组合 + presence guard 拒绝）与 C++ 2 用例（6 组嵌套组合含位偏移 0/3/5 差分、extension-container fallback），现有 `asn1_e1ap_test` 向量通过；direct manifest 更新为 65 combos / 1074 sources / 192 archives。
- **P75 门禁**：Zig **346/346**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **100% tests passed, 0 tests failed out of 64**、fallback **100% tests passed, 0 tests failed out of 43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **49.8 Mbps** / crc=OK 11551 KO 0、直接 gNB `6374cbd54aaaad116639423f91be6f168d4daa1288b1ad9bff6ba0443fc8ab28`；证据 `results_zmq/m11_p75/`。
- **审计**：`M17_P75_NESTED_SCHEMA_COVERAGE_AUDIT.json` **13/13 checks**；48 个 `lib/asn1` 白名单生成文件保持不变。

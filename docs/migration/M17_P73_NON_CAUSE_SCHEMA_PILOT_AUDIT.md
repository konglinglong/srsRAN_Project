# M17 P73 非 Cause Schema 生产试点：F1AP PosSRSInfo

- **首个非 Cause SEQUENCE 生产试点**：`zig/schema/asn1_schema_pilot.json` 新增 `f1ap_pos_srs_info`（SEQUENCE，extension bit + constrained integer 0..63 aligned），由 P72 生成器生成 2 个新的 C ABI 导出（P8D **1170 exports / 1169 header decls**）。
- **生产路径**：新增 `zig/asn1/f1ap_pos_srs_info_schema_bridge.cpp` 与头文件，在 `f1ap_asn1` 中通过 linker `--wrap` 包装 `asn1::f1ap::pos_srs_info_s::pack/unpack`（新增 2 wrap，总 **86**）；支持任意 bit offset 位拷贝，未激活/`ENABLE_ZIG_PROTO=OFF` 调用原 C++ `__real_*`。
- **验证**：新增 Zig 单测 `M17 P73 generated F1AP PosSRSInfo sequence codec`（ext 0/1、边界 0/1/31/63、非法 64/-1）与 C++ `f1ap_pos_srs_info_wrapper_uses_generated_zig_sequence_codec`（6 组 ext/value 差分、双向解析、后端调用计数增长）；direct manifest 更新为 65 combos / 1072 sources / 192 archives。
- **P73 门禁**：Zig **344/344**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **100% tests passed, 0 tests failed out of 64**、fallback **100% tests passed, 0 tests failed out of 43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **47.9 Mbps** / crc=OK 11524 KO 0、直接 gNB `d525e8b6a5a125b5427235e63df1bbc7244d71ef42c93a75dd2eb7c8220c8836`；证据 `results_zmq/m11_p73/`。
- **审计**：`M17_P73_NON_CAUSE_SCHEMA_PILOT_AUDIT.json` **12/12 checks**；48 个 `lib/asn1` 白名单生成文件保持不变。

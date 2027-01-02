# M17 P70 多协议 Schema Codec 生成扩展与 F1AP Cause 生产试点

- **生成器扩展**：同一 `scripts/gen_asn1_schema_codec.py` 与 `zig/schema/asn1_schema_pilot.json` 现同时生成 E1AP Cause 与 F1AP Cause 两套 C ABI 导出，生成文件 `zig/proto/asn1_schema_pilot_generated.zig` 可复现且通过 `zig fmt`；F1AP Cause 分支规格 radioNetwork 41/30、transport 4/2、protocol 7/0、misc 5/0。
- **F1AP 生产路径**：新增 `zig/asn1/f1ap_cause_schema_bridge.cpp` 与 `f1ap_cause_schema_bridge.h`，在 `f1ap_asn1` 目标中通过 linker `--wrap` 包装 `asn1::f1ap::cause_c::pack/unpack`（新增 2 wrap，总 **84**），位偏移兼容、choice-Extension fallback 与 P67/P69 一致；新增 Zig 单测（8 组值）与 C++ `asn1_f1ap_schema_codec_pilot_test` 2 用例。
- **三协议试点评估**：`M17_SCHEMA_CODEC_PILOT_REPORT.md` 汇总 NGAP/E1AP/F1AP Cause 三个协议 schema 试点（6 个 schema 导出、84 wrap、P8D **1168 exports / 1167 header decls**、生成器与 fallback 策略、B210 不执行长稳说明）。
- **P70 门禁**：Zig **343/343**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **100% tests passed, 0 tests failed out of 64**、fallback **100% tests passed, 0 tests failed out of 43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **53.2 Mbps** / crc=OK 12277 KO 0、直接 gNB `a0925a0ba9254baeb81eb0d57c11a3e4cc7349eecafe90fcdea8774055789c44`；证据 `results_zmq/m11_p70/`。
- **审计**：`M17_P70_PROTOCOL_SCHEMA_PILOT_AUDIT.json` **13/13 checks**；48 个 `lib/asn1` 白名单生成文件保持不变。

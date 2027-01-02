# M17 P69 Schema Codec 生成器与 E1AP Cause 第二协议试点

- **生成器**：新增 `scripts/gen_asn1_schema_codec.py`（`--spec/--output/--check`）与 `zig/schema/asn1_schema_pilot.json`，生成 `zig/proto/asn1_schema_pilot_generated.zig`；生成结果可由同一输入逐字节复现，禁止手改生成文件。
- **第二协议试点**：E1AP Cause CHOICE 的 4 个 extensible ENUMERATED 分支（radioNetwork 40/15、transport 3/1、protocol 7/0、misc 5/0）由生成 Zig codec 编解码，新增 2 个 C ABI 导出（P8D **1166 exports / 1165 header decls**）并经 output `root.zig`/`proto.h` re-export。
- **生产路径**：新增 `zig/asn1/e1ap_cause_schema_bridge.cpp` 与 `e1ap_cause_schema_bridge.h`，在 `e1ap_asn1` 目标中通过 linker `--wrap` 包装 `asn1::e1ap::cause_c::pack/unpack`（新增 2 个 wrap 符号，总 **82**），位偏移兼容、choice-Extension fallback 与 NGAP P67 一致；生成源自动进入 direct gNB manifest（65 combos / 1070 sources / 192 archives）。
- **验证**：新增 Zig 单测 `M17 P69 generated E1AP Cause schema codec`（8 组值 + 非法输入）与 C++ `asn1_e1ap_schema_codec_pilot_test` 2 用例（wrapper 差分 + choice-Extension fallback），现有 `asn1_e1ap_test` 全部向量在 Zig scope 下运行通过。
- **P69 门禁**：Zig **342/342**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **100% tests passed, 0 tests failed out of 64**、fallback **100% tests passed, 0 tests failed out of 43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **53.2 Mbps** / crc=OK 12324 KO 0、直接 gNB `15af67160ee7b761d6bfd04a84db5ac7bc03f9f1e543e33b0a9cf1ccf4d725b0`；证据 `results_zmq/m11_p69/`。
- **审计**：`M17_P69_SCHEMA_CODEC_GENERATOR_AUDIT.json` **12/12 checks**；48 个 `lib/asn1` 白名单生成文件保持不变。

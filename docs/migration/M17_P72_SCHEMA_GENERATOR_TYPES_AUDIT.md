# M17 P72 Schema 生成器 SEQUENCE / INTEGER / OPTIONAL 支持

- **生成器扩展**：`scripts/gen_asn1_schema_codec.py` 按 `kind` 分派 CHOICE（保留既有 E1AP/F1AP Cause 输出不变）与 SEQUENCE；SEQUENCE 支持 extension bit、有符号/无符号 constrained INTEGER 字段（`lb/ub/aligned`）及 OPTIONAL 标量字段（presence bit + 条件编码）。
- **自检夹具**：新增 `zig/schema/asn1_sequence_selftest.json`（required uint 0..63 + optional int16 -127..127），生成结果逐字节确定并通过 `zig fmt --check`；默认生产生成文件 `--check` 仍保持 up to date（既有 CHOICE codec 输出未变）。
- **P72 门禁**：Zig **343/343**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **100% tests passed, 0 tests failed out of 64**、fallback **100% tests passed, 0 tests failed out of 43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **48.8 Mbps** / crc=OK 11726 KO 0、直接 gNB `1d989702d4daf923810797ab984288682bbbcbfb51db6cf17cff6af404a5b883`；证据 `results_zmq/m11_p72/`。
- **审计**：`M17_P72_SCHEMA_GENERATOR_TYPES_AUDIT.json` **8/8 checks**；48 个 `lib/asn1` 白名单生成文件保持不变。

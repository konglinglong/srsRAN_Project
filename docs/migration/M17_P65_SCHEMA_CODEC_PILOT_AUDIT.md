# M17 P65 Schema 级 Zig Codec 试点：NGAP Cause

- 试点对象：`NGAP Cause` CHOICE（`radioNetwork`/`transport`/`nas`/`protocol`/`misc` 五个 extensible ENUMERATED 分支），Zig 侧新增 2 个 C ABI 导出（`srsran_proto_zig_asn1_schema_ngap_cause_pack/unpack`），直接生成/解析 X.691 CHOICE + 可扩展枚举位流；`choice-Extensions` 分支试点阶段显式拒绝。
- 边界接入：`lib/ngap/ngap_asn1_utils.cpp` 新增 `pack/unpack_ngap_cause_schema_pilot`，通过扁平 C ABI 与生成 C++ `asn1::ngap::cause_c` 结构体互相转换；`#ifdef SRSRAN_USE_ZIG_PROTO` 走 Zig schema codec，`#else` 保留原 C++ `cause.pack/unpack` fallback，不修改 48 个 `lib/asn1` 白名单生成文件。
- 一致性验证：新增 `ngap_schema_codec_pilot_test`（C++）覆盖 14 组值（含扩展枚举值 45–56、NAS 扩展值、无扩展枚举边界）与生成 C++ codec 逐字节对比及双向解析；新增 Zig 单测覆盖 8 组值及非法 choice/value 拒绝。
- **P65 门禁**：Zig **341/341**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **100% tests passed, 0 tests failed out of 62**、fallback **100% tests passed, 0 tests failed out of 43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **54.2 Mbps** / crc=OK 12465 KO 0、直接 gNB `b9ab23a5b8e9cd5f01013dd037a4297c3ac434440bda18843122bff588980fe8`；证据 `results_zmq/m11_p65/`。
- **ABI 与白名单**：P8D ABI 审计更新为 **1164 exports / 1163 header decls**；48 个白名单哈希不变。
- **审计**：`M17_P65_SCHEMA_CODEC_PILOT_AUDIT.json` **10/10 checks**。

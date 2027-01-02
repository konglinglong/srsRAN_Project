# M17 P87T Direct C++ Cutover 第二十三批：App CLI11 Schema、FAPI Config/Translator 与 Worker Validator 内联化

- **cutover 对象**：10 个 App 配置/校验 C++ 对象退役（HAL/Services Metrics/Helpers Metrics/App Resource Usage/Remote Control/Tracing/FAPI CLI11 schema、FAPI translator、Worker Manager validator、O-CU-CP E2 schema）；4 个不再含源文件的 target 转为 INTERFACE（archives **-4**）。
- **直接构建指标**：direct manifest 由 **986 target-sources / 979 objects / 188 archives** 降至 **976 target-sources / 969 C++ objects / 184 archives**（**-10 objects / -4 archives**；累计自 P87 1068→969 = **-99 objects**），combos **65**。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P76–P87S 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87T 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **100% tests passed, 0 tests failed out of 64**、fallback **100% tests passed, 0 tests failed out of 43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ three-way ping 0% loss / TCP **55.0 Mbps** / crc=OK 12605 KO 0、直接 gNB `49199d8b6cb8887bbabd6907ea2c0ce43e94e4c4dc10cb86024dc080fe5d1883`；证据 `results_zmq/m11_p87t/`。
- **审计**：`M17_P87T_DIRECT_CPP_CUTOVER_BATCH23_AUDIT.json` **9/9 checks**；48 个 `lib/asn1` 白名单生成文件保持不变。

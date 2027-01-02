# M17 P87U Direct C++ Cutover 第二十四批：UDP/E2/F1U/App Metrics CLI11 Schema 与 F1U Validator 内联化

- **cutover 对象**：8 个 App 配置/校验 C++ 对象退役（UDP/E2/F1U CLI11 schema、F1U validator、Buffer Pool schema、Executor Metrics schema、O-DU-High E2 schema、O-CU-UP E2 schema）；3 个不再含源文件的 target 转为 INTERFACE（archives **-3**）。
- **直接构建指标**：direct manifest 由 **976 target-sources / 969 objects / 184 archives** 降至 **968 target-sources / 961 C++ objects / 181 archives**（**-8 objects / -3 archives**；累计自 P87 1068→961 = **-107 objects**），combos **67**。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P76–P87T 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87U 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **100% tests passed, 0 tests failed out of 64**、fallback **100% tests passed, 0 tests failed out of 43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ three-way ping 0% loss / TCP **53.2 Mbps** / crc=OK 12297 KO 0、直接 gNB `0e46d8bcbca8d13e2be9bdbf9abadc61830368c4ee117494f5c5c7d10dfc970c`；证据 `results_zmq/m11_p87u/`。
- **审计**：`M17_P87U_DIRECT_CPP_CUTOVER_BATCH24_AUDIT.json` **9/9 checks**；48 个 `lib/asn1` 白名单生成文件保持不变。

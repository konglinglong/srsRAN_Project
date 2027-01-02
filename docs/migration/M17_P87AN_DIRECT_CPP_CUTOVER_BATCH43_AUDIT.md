# M17 P87AN Direct C++ Cutover 第四十三批：E2 配置 Translator 与 Flexible O-DU Metrics Helpers 内联化

- **cutover 对象**：O-DU-high/O-CU-CP/O-CU-UP E2 config translator、DU metrics consumers、flexible O-DU metrics consumers/aggregator 共 **6 个 C++ 对象**退役；5 个空源 target 转为 INTERFACE（archives **-5**）。
- **直接构建指标**：direct manifest 由 **857 target-sources / 850 objects / 173 archives** 降至 **851 target-sources / 844 C++ objects / 168 archives**（**-6 objects / -5 archives**；累计自 P87 1068→844 = **-224 objects**），combos **67**。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P76–P87AM 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87AN 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **100% tests passed, 0 tests failed out of 64**、fallback **100% tests passed, 0 tests failed out of 43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ three-way ping 0% loss / TCP **61.1 Mbps** / crc=OK 13405 KO 0、直接 gNB `d95a2b45407d14a70aa2474c947374fc07118bd2de0c75667350a405f707d5a6`；证据 `results_zmq/m11_p87an/`。
- **审计**：`M17_P87AN_DIRECT_CPP_CUTOVER_BATCH43_AUDIT.json` **9/9 checks**；48 个 `lib/asn1` 白名单生成文件保持不变。

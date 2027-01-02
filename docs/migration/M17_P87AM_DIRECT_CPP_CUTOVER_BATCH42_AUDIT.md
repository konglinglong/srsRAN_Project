# M17 P87AM Direct C++ Cutover 第四十二批：NTN Stubs、O-CU-UP Unit Impl、gNB Appconfig Translator 与 App Metrics Helpers 内联化

- **cutover 对象**：NTN command/config-manager stubs、`o_cu_up_unit_impl.cpp`、`gnb_appconfig_translators.cpp`、`du_high_rlc_metrics_consumers.cpp`、`flexible_o_du_metrics_builder.cpp` 共 **6 个 C++ 对象**退役；方法内联至头文件。
- **直接构建指标**：direct manifest 由 **863 target-sources / 856 objects / 173 archives** 降至 **857 target-sources / 850 C++ objects / 173 archives**（**-6 objects**；累计自 P87 1068→850 = **-218 objects**），combos **67**。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P76–P87AL 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87AM 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **100% tests passed, 0 tests failed out of 64**、fallback **100% tests passed, 0 tests failed out of 43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ three-way ping 0% loss / TCP **60.1 Mbps** / crc=OK 13237 KO 0、直接 gNB `3e49983723432730ed1b2e84d29734806c1338ed1bd3e60598b64f8141728b68`；证据 `results_zmq/m11_p87am/`。
- **审计**：`M17_P87AM_DIRECT_CPP_CUTOVER_BATCH42_AUDIT.json` **9/9 checks**；48 个 `lib/asn1` 白名单生成文件保持不变。

# M17 P87AK Direct C++ Cutover 第四十批：E1AP Bearer Release、CU-UP E1 Loss、DU F1-C Disconnection/Reset、F1AP UE Config 与 F1AP Error Indication 内联化

- **cutover 对象**：E1AP CU-CP bearer context release procedure、CU-UP E1 connection loss routine、DU F1-C disconnection handling procedure、DU UE reset procedure、F1AP DU UE config update、F1AP common error indication 共 **6 个 C++ 对象**退役；方法内联至头文件。
- **直接构建指标**：direct manifest 由 **875 target-sources / 868 objects / 173 archives** 降至 **869 target-sources / 862 C++ objects / 173 archives**（**-6 objects**；累计自 P87 1068→862 = **-206 objects**），combos **67**。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P76–P87AJ 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87AK 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **100% tests passed, 0 tests failed out of 64**、fallback **100% tests passed, 0 tests failed out of 43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ three-way ping 0% loss / TCP **60.6 Mbps** / crc=OK 13302 KO 0、直接 gNB `6cf8a832e598c8cffb07825001f1f87c5ae8a08de748b797efbf40c4cddb008c`；证据 `results_zmq/m11_p87ak/`。
- **审计**：`M17_P87AK_DIRECT_CPP_CUTOVER_BATCH40_AUDIT.json` **9/9 checks**；48 个 `lib/asn1` 白名单生成文件保持不变。

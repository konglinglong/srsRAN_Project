# M17 P87AI Direct C++ Cutover 第三十八批：AMF Loss、E1AP/F1AP Stop/Release、NGAP DL NAS 与 E2 Connection Update Procedures 内联化

- **cutover 对象**：`amf_connection_loss_routine.cpp`、E1AP CU-CP stop procedure、E1AP CU-UP bearer context release procedure、F1AP CU-CP stop procedure、`ngap_dl_nas_message_transfer_procedure.cpp`、`e2_connection_update_procedure.cpp` 共 **6 个 C++ 对象**退役；方法内联至头文件。
- **直接构建指标**：direct manifest 由 **887 target-sources / 880 objects / 173 archives** 降至 **881 target-sources / 874 C++ objects / 173 archives**（**-6 objects**；累计自 P87 1068→874 = **-194 objects**），combos **67**。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P76–P87AH 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87AI 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **100% tests passed, 0 tests failed out of 64**、fallback **100% tests passed, 0 tests failed out of 43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ three-way ping 0% loss / TCP **61.8 Mbps** / crc=OK 13549 KO 0、直接 gNB `fcce5b528a631019ab9e3716a839ab4faf13e13be675b4e28723fc3c8ec47c52`；证据 `results_zmq/m11_p87ai/`。
- **审计**：`M17_P87AI_DIRECT_CPP_CUTOVER_BATCH38_AUDIT.json` **9/9 checks**；48 个 `lib/asn1` 白名单生成文件保持不变。

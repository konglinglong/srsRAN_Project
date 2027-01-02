# M17 P87AJ Direct C++ Cutover 第三十九批：E2 Subscription Delete、UE Removal、AMF Reconnection、F1AP CU UE Context/Bearer 与 E1AP Error Indication 内联化

- **cutover 对象**：`e2_subscription_delete_procedure.cpp`、`ue_removal_routine.cpp`、`amf_reconnection_routine.cpp`、`f1ap_cu_ue_context.cpp`、`ue_ul_bearer_manager.cpp`、`e1ap_common_messages.cpp` 共 **6 个 C++ 对象**退役；方法内联至头文件。
- **直接构建指标**：direct manifest 由 **881 target-sources / 874 objects / 173 archives** 降至 **875 target-sources / 868 C++ objects / 173 archives**（**-6 objects**；累计自 P87 1068→868 = **-200 objects**），combos **67**。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P76–P87AI 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87AJ 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **100% tests passed, 0 tests failed out of 64**、fallback **100% tests passed, 0 tests failed out of 43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ three-way ping 0% loss / TCP **61.0 Mbps** / crc=OK 13441 KO 0、直接 gNB `7bdc5d3c7690601685a85249b4b351b25e14d0db0afb32e322b2b80077954fba`；证据 `results_zmq/m11_p87aj/`。
- **审计**：`M17_P87AJ_DIRECT_CPP_CUTOVER_BATCH39_AUDIT.json` **9/9 checks**；48 个 `lib/asn1` 白名单生成文件保持不变。

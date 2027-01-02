# M17 P87AH Direct C++ Cutover 第三十七批：CU-CP Handover/AMF Routines、DU Stop Procedure 与 F1AP Positioning Procedures 内联化

- **cutover 对象**：`inter_cu_handover_source_routine.cpp`、`inter_cu_handover_target_routine.cpp`、`ue_amf_context_release_request_routine.cpp`、`amf_connection_removal_routine.cpp`、`du_stop_procedure.cpp`、`f1ap_du_positioning_procedures.cpp` 共 **6 个 C++ 对象**退役；方法内联至头文件。
- **直接构建指标**：direct manifest 由 **893 target-sources / 886 objects / 173 archives** 降至 **887 target-sources / 880 C++ objects / 173 archives**（**-6 objects**；累计自 P87 1068→880 = **-188 objects**），combos **67**。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P76–P87AG 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87AH 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **100% tests passed, 0 tests failed out of 64**、fallback **100% tests passed, 0 tests failed out of 43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ three-way ping 0% loss / TCP **61.3 Mbps** / crc=OK 13381 KO 0、直接 gNB `b34d62a62fa32fd8044c98059cec7e002f7e118aa07004934ec87e58aff53e06`；证据 `results_zmq/m11_p87ah/`。
- **审计**：`M17_P87AH_DIRECT_CPP_CUTOVER_BATCH37_AUDIT.json` **9/9 checks**；48 个 `lib/asn1` 白名单生成文件保持不变。

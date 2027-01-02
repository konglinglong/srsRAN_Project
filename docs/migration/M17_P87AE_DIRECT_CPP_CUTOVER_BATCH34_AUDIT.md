# M17 P87AE Direct C++ Cutover 第三十四批：NGAP/DU/CU-CP Procedures、Scheduler Policy Factory、F1AP DU UE 与 O-CU-CP Unit Impl 内联化

- **cutover 对象**：`ngap_handover_preparation_procedure.cpp`、`du_mac_si_pdu_update_procedure.cpp`、`inter_cu_handover_execution_target_routine.cpp`、`f1ap_du_ue.cpp`、`scheduler_policy_factory.cpp`、`o_cu_cp_unit_impl.cpp` 共 **6 个 C++ 对象**退役；方法内联至头文件并解除 F1AP UE/procedure 循环 include。
- **直接构建指标**：direct manifest 由 **911 target-sources / 904 objects / 174 archives** 降至 **905 target-sources / 898 C++ objects / 174 archives**（**-6 objects**；累计自 P87 1068→898 = **-170 objects**），combos **67**。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P76–P87AD 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87AE 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **100% tests passed, 0 tests failed out of 64**、fallback **100% tests passed, 0 tests failed out of 43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ three-way ping 0% loss / TCP **62.0 Mbps** / crc=OK 13533 KO 0、直接 gNB `2b897dfba8811a03aeb073a648563f1e0e2ae4a048030eced29ee6ebe3a2f87f`；证据 `results_zmq/m11_p87ae/`。
- **审计**：`M17_P87AE_DIRECT_CPP_CUTOVER_BATCH34_AUDIT.json` **9/9 checks**；48 个 `lib/asn1` 白名单生成文件保持不变。

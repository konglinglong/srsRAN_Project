# M17 P87BB Direct C++ Cutover 第五十七批：RRC UE Helpers、E1AP Log Helpers、Paging Assembler、CU-UP Setup、UE Release Routine 与 UE Deletion Procedure 内联化

- **cutover 对象**：`rrc_ue_helpers.cpp`、`e1ap/common/log_helpers.cpp`、`paging_pdu_assembler.cpp`、`cu_up_setup_routine.cpp`、`ue_context_release_routine.cpp`、`ue_deletion_procedure.cpp` 共 **6 个 C++ 对象**退役；方法内联至头文件（`srsran_e1ap_common` target 转为 INTERFACE，archives **-1**，scoped-sources 26→25）。
- **直接构建指标**：direct manifest 由 **772 target-sources / 766 objects / 166 archives / 66 combos** 降至 **766 target-sources / 760 C++ objects / 165 archives / 65 combos**（**-6 objects / -1 archive / -1 combo**；累计自 P87 1068→760 = **-308 objects**）。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P76–P87BA 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87BB 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **100% tests passed, 0 tests failed out of 64**、fallback **100% tests passed, 0 tests failed out of 43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ three-way ping 0% loss / TCP **58.7 Mbps** / crc=OK 12999 KO 0、直接 gNB `35764d90f9ed391279a50b6c42b28ccb3e9dbc94aa4cad72a779e0dc57705d86`；证据 `results_zmq/m11_p87bb/`。
- **审计**：`M17_P87BB_DIRECT_CPP_CUTOVER_BATCH57_AUDIT.json` **9/9 checks**；48 个 `lib/asn1` 白名单生成文件保持不变。

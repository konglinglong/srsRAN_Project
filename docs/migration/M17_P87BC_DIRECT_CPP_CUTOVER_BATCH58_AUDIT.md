# M17 P87BC Direct C++ Cutover 第五十八批：CU-UP Test Mode Routines、F1 Removal/Release Procedures、MAC DL Processor/Repository 与 CU-CP Controller 内联化

- **cutover 对象**：`cu_up_test_mode_routines.cpp`、`f1_removal_procedure.cpp`、`ue_context_release_procedure.cpp`、`mac_dl_processor.cpp`、`mac_dl_ue_repository.cpp`、`cu_cp_controller.cpp` 共 **6 个 C++ 对象**退役；方法内联至头文件。
- **直接构建指标**：direct manifest 由 **766 target-sources / 760 objects / 165 archives / 65 combos** 降至 **760 target-sources / 754 C++ objects / 165 archives / 65 combos**（**-6 objects**；累计自 P87 1068→754 = **-314 objects**）。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P76–P87BB 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87BC 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **100% tests passed, 0 tests failed out of 64**、fallback **100% tests passed, 0 tests failed out of 43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ three-way ping 0% loss / TCP **53.3 Mbps** / crc=OK 12255 KO 0、直接 gNB `31d1df70f596abb28d875f1d5ad8b36cb0af7ec61a188629aa3f9f8ce979b21c`；证据 `results_zmq/m11_p87bc/`。
- **审计**：`M17_P87BC_DIRECT_CPP_CUTOVER_BATCH58_AUDIT.json` **9/9 checks**；48 个 `lib/asn1` 白名单生成文件保持不变。

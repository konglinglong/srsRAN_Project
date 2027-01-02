# M17 P87BG Direct C++ Cutover 第六十二批：eCPRI Builder、MAC Test Mode Repository、CSI-RS FAPI Converter、E1AP CU-UP Release、NGAP UE Release 与 Cell Activation Routine 内联化

- **cutover 对象**：`ecpri_packet_builder_impl.cpp`、`mac_test_mode_ue_repository.cpp`、`csi_rs.cpp`、`e1ap_cu_up_release_procedure.cpp`、`ngap_ue_context_release_procedure.cpp`、`cell_activation_routine.cpp` 共 **6 个 C++ 对象**退役；方法内联至头文件。
- **直接构建指标**：direct manifest 由 **742 target-sources / 736 objects / 164 archives / 64 combos** 降至 **736 target-sources / 730 C++ objects / 164 archives / 64 combos**（**-6 objects**；累计自 P87 1068→730 = **-338 objects**）。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P76–P87BF 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87BG 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **100% tests passed, 0 tests failed out of 64**、fallback **100% tests passed, 0 tests failed out of 43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ three-way ping 0% loss / TCP **60.5 Mbps** / crc=OK 13327 KO 0、直接 gNB `942498c8e8d91d365756c59be0429f53105b367eaedb41b48bb364d36a5a5cfd`；证据 `results_zmq/m11_p87bg/`。
- **审计**：`M17_P87BG_DIRECT_CPP_CUTOVER_BATCH62_AUDIT.json` **9/9 checks**；48 个 `lib/asn1` 白名单生成文件保持不变。

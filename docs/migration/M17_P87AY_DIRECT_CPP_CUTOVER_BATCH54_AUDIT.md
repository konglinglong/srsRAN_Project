# M17 P87AY Direct C++ Cutover 第五十四批：PHY PRACH Converter、O-CU Application Units、CU Configuration Procedure、DMRS PDCCH Processor 与 PDCCH Encoder 内联化

- **cutover 对象**：`fapi_adaptor/phy/p7/messages/prach.cpp`、`o_cu_cp_application_unit_impl.cpp`、`o_cu_up_application_unit_impl.cpp`、`cu_configuration_procedure.cpp`、`dmrs_pdcch_processor_impl.cpp`、`pdcch_encoder_impl.cpp` 共 **6 个 C++ 对象**退役；方法内联至头文件。
- **直接构建指标**：direct manifest 由 **790 target-sources / 784 objects / 167 archives** 降至 **784 target-sources / 778 C++ objects / 167 archives**（**-6 objects**；累计自 P87 1068→778 = **-290 objects**），combos **67**。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P76–P87AX 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87AY 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **100% tests passed, 0 tests failed out of 64**、fallback **100% tests passed, 0 tests failed out of 43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ three-way ping 0% loss / TCP **60.7 Mbps** / crc=OK 13320 KO 0、直接 gNB `e650fecb068c85387d464f526a25625d5d4e344251350238a72d08d69b9c9621`；证据 `results_zmq/m11_p87ay/`。
- **审计**：`M17_P87AY_DIRECT_CPP_CUTOVER_BATCH54_AUDIT.json` **9/9 checks**；48 个 `lib/asn1` 白名单生成文件保持不变。

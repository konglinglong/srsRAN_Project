# M17 P87BE Direct C++ Cutover 第六十批：E1AP Bearer Context Modification、MAC UE Reconfiguration、RRC Reconfiguration、ZMQ RX Stream、OFH U-Plane Writer 与 UE Security Manager 内联化

- **cutover 对象**：`bearer_context_modification_procedure.cpp`、`ue_reconfiguration_procedure.cpp`、`rrc_reconfiguration_procedure.cpp`、`radio_zmq_rx_stream.cpp`、`ofh_uplane_rx_symbol_data_flow_writer.cpp`、`ue_security_manager_impl.cpp` 共 **6 个 C++ 对象**退役；方法内联至头文件（`srsran_ue_security_manager` target 转为 INTERFACE，archives **-1**）。
- **直接构建指标**：direct manifest 由 **754 target-sources / 748 objects / 165 archives / 65 combos** 降至 **748 target-sources / 742 C++ objects / 164 archives / 64 combos**（**-6 objects / -1 archive / -1 combo**；累计自 P87 1068→742 = **-326 objects**）。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P76–P87BD 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87BE 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **100% tests passed, 0 tests failed out of 64**、fallback **100% tests passed, 0 tests failed out of 43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ three-way ping 0% loss / TCP **59.7 Mbps** / crc=OK 13148 KO 0、直接 gNB `e43d966899b01d42767507f628d8bd3bf4c99e6cffa34e0250ed6e6553180d51`；证据 `results_zmq/m11_p87be/`。
- **审计**：`M17_P87BE_DIRECT_CPP_CUTOVER_BATCH60_AUDIT.json` **9/9 checks**；48 个 `lib/asn1` 白名单生成文件保持不变。

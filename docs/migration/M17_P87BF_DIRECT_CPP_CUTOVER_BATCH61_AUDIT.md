# M17 P87BF Direct C++ Cutover 第六十一批：ZMQ TX Stream、MAC UE Creation、gNB-CU Configuration Update、NG Reset、E1AP Bearer Setup 与 OFH U-Plane Uplink Data 内联化

- **cutover 对象**：`radio_zmq_tx_stream.cpp`、`ue_creation_procedure.cpp`、`gnb_cu_configuration_update_procedure.cpp`、`ng_reset_procedure.cpp`、`bearer_context_setup_procedure.cpp`、`ofh_data_flow_uplane_uplink_data_impl.cpp` 共 **6 个 C++ 对象**退役；方法内联至头文件。
- **直接构建指标**：direct manifest 由 **748 target-sources / 742 objects / 164 archives / 64 combos** 降至 **742 target-sources / 736 C++ objects / 164 archives / 64 combos**（**-6 objects**；累计自 P87 1068→736 = **-332 objects**）。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P76–P87BE 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87BF 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **100% tests passed, 0 tests failed out of 64**、fallback **100% tests passed, 0 tests failed out of 43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ three-way ping 0% loss / TCP **60.9 Mbps** / crc=OK 13408 KO 0、直接 gNB `5b8b7a78a8a0685964d986b363797c18b8b51e8102962d92bc083892038e830c`；证据 `results_zmq/m11_p87bf/`。
- **审计**：`M17_P87BF_DIRECT_CPP_CUTOVER_BATCH61_AUDIT.json` **9/9 checks**；48 个 `lib/asn1` 白名单生成文件保持不变。

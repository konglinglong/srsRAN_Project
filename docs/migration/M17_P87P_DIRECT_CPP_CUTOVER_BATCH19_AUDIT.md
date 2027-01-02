# M17 P87P Direct C++ Cutover 第十九批：E2 Metrics Connector、CU-CP Metrics Consumer 与 RU Uplink Handler 内联化

- **cutover 对象**：`ngap_metrics_consumers.cpp`、`rrc_metrics_consumers.cpp`、`e2_cu_metrics_connector.cpp`、`e2_du_metrics_connector.cpp`、`ru_lower_phy_uplink_request_handler_impl.cpp` 共 **5 个 C++ 对象**退役；同时将 `srsran_cu_cp_unit_metrics_consumers` 改为 INTERFACE target，**减少 1 个 archive**。
- **直接构建指标**：direct manifest 由 **1007 target-sources / 1000 objects / 189 archives** 降至 **1002 target-sources / 995 C++ objects / 188 archives**（**-5 objects / -1 archive**；累计自 P87 1068→995 = **-73 objects**），combos **65**。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P76–P87O 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87P 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **100% tests passed, 0 tests failed out of 64**、fallback **100% tests passed, 0 tests failed out of 43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ three-way ping 0% loss / TCP **54.4 Mbps** / crc=OK 12451 KO 0、直接 gNB `9dc1561b70566184c7a7844a753a2047feb844c314136724b870c05b4628851c`；证据 `results_zmq/m11_p87p/`。
- **审计**：`M17_P87P_DIRECT_CPP_CUTOVER_BATCH19_AUDIT.json` **9/9 checks**；48 个 `lib/asn1` 白名单生成文件保持不变。

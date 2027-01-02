# M17 P87AS Direct C++ Cutover 第四十八批：RA Resource Manager、RRC Metrics、MAC Metrics Consumer、PDCP Metrics、O-DU Proxy 与 E2SM CCC 内联化

- **cutover 对象**：`ra_resource_manager.cpp`、`rrc_du_metrics_aggregator.cpp`、`mac_metrics_consumers.cpp`、`pdcp_metrics_aggregator.cpp`、`o_du_high_metrics_notifier_proxy.cpp`、`e2sm_ccc_impl.cpp` 共 **6 个 C++ 对象**退役；方法内联至头文件。
- **直接构建指标**：direct manifest 由 **826 target-sources / 820 objects / 168 archives** 降至 **820 target-sources / 814 C++ objects / 168 archives**（**-6 objects**；累计自 P87 1068→814 = **-254 objects**），combos **67**。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P76–P87AR 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87AS 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **100% tests passed, 0 tests failed out of 64**、fallback **100% tests passed, 0 tests failed out of 43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ three-way ping 0% loss / TCP **56.2 Mbps** / crc=OK 12676 KO 0、直接 gNB `8c3900aa64965e4a63b4c643cbf4fa6cc693dd5716f08d1fe1863b2046fff47e`；证据 `results_zmq/m11_p87as/`。
- **审计**：`M17_P87AS_DIRECT_CPP_CUTOVER_BATCH48_AUDIT.json` **9/9 checks**；48 个 `lib/asn1` 白名单生成文件保持不变。

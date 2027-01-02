# M17 P87AQ Direct C++ Cutover 第四十六批：O-CU-CP/MAC Impl、Lower PHY Sector、Channel Precoder、Positioning Factory 与 F1AP Metrics 内联化

- **cutover 对象**：`o_cu_cp_impl.cpp`、`mac_impl.cpp`、`lower_phy_sector.cpp`、`channel_precoder_impl.cpp`、`du_positioning_handler_factory.cpp`、`f1ap_du_metrics_collector_impl.cpp` 共 **6 个 C++ 对象**退役；方法内联至头文件。
- **直接构建指标**：direct manifest 由 **838 target-sources / 832 objects / 168 archives** 降至 **832 target-sources / 826 C++ objects / 168 archives**（**-6 objects**；累计自 P87 1068→826 = **-242 objects**），combos **67**。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P76–P87AP 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87AQ 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **100% tests passed, 0 tests failed out of 64**、fallback **100% tests passed, 0 tests failed out of 43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ three-way ping 0% loss / TCP **61.5 Mbps** / crc=OK 13431 KO 0、直接 gNB `07401aebe6fe622599396f54fd2f9b56cbb4fd1243a77ab33f984ea5c5aad57d`；证据 `results_zmq/m11_p87aq/`。
- **审计**：`M17_P87AQ_DIRECT_CPP_CUTOVER_BATCH46_AUDIT.json` **9/9 checks**；48 个 `lib/asn1` 白名单生成文件保持不变。

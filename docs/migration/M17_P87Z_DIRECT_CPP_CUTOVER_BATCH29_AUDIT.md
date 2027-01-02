# M17 P87Z Direct C++ Cutover 第二十九批：Upper PHY Handler/Metrics、OFH Timing Metrics 与 Lower PHY Timing Handler 内联化

- **cutover 对象**：`upper_phy_error_handler_impl.cpp`、`upper_phy_rx_symbol_handler_impl.cpp`、`upper_phy_rx_results_notifier_wrapper.cpp`、`uplink_processor_pool_impl.cpp`、`ofh_timing_metrics_collector_impl.cpp`、`upper_phy_ldpc_metrics_collector.cpp`、`lower_phy_sector_timing_handler.cpp` 共 **7 个 C++ 对象**退役；方法与 dummy notifier helper 内联至头文件。
- **直接构建指标**：direct manifest 由 **944 target-sources / 937 objects / 175 archives** 降至 **937 target-sources / 930 C++ objects / 175 archives**（**-7 objects**；累计自 P87 1068→930 = **-138 objects**），combos **67**。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P76–P87Y 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87Z 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **100% tests passed, 0 tests failed out of 64**、fallback **100% tests passed, 0 tests failed out of 43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ three-way ping 0% loss / TCP **55.7 Mbps** / crc=OK 12626 KO 0、直接 gNB `d6c2cc59834de17e255cbb5882b2df5a9e97a3c4a4d6c0a0008ead05f8006ecb`；证据 `results_zmq/m11_p87z/`。
- **审计**：`M17_P87Z_DIRECT_CPP_CUTOVER_BATCH29_AUDIT.json` **9/9 checks**；48 个 `lib/asn1` 白名单生成文件保持不变。

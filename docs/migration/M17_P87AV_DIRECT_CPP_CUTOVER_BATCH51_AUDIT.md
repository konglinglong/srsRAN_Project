# M17 P87AV Direct C++ Cutover 第五十一批：TX Precoding Validator、RAN Slice、Flexible O-DU Impl、Lower PHY Metrics、E2SM RC 与 PRACH FAPI Converter 内联化

- **cutover 对象**：`tx_precoding_and_beamforming_pdu.cpp`、`ran_slice_instance.cpp`、`flexible_o_du_impl.cpp`、`lower_phy_sector_metrics_collector.cpp`、`e2sm_rc_impl.cpp`、`fapi_adaptor/mac/p7/messages/prach.cpp` 共 **6 个 C++ 对象**退役；方法内联至头文件。
- **直接构建指标**：direct manifest 由 **808 target-sources / 802 objects / 168 archives** 降至 **802 target-sources / 796 C++ objects / 168 archives**（**-6 objects**；累计自 P87 1068→796 = **-272 objects**），combos **67**。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P76–P87AU 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87AV 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **100% tests passed, 0 tests failed out of 64**、fallback **100% tests passed, 0 tests failed out of 43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ three-way ping 0% loss / TCP **59.4 Mbps** / crc=OK 13190 KO 0、直接 gNB `fd2a137465b90d25d3d821b9b136b57f3a6197c0ede6112770106a081aa093a5`；证据 `results_zmq/m11_p87av/`。
- **审计**：`M17_P87AV_DIRECT_CPP_CUTOVER_BATCH51_AUDIT.json` **9/9 checks**；48 个 `lib/asn1` 白名单生成文件保持不变。

# M17 P87AT Direct C++ Cutover 第四十九批：NGAP Metrics、DFT Precoder、OFH Packing、PDSCH Metrics/DMRS 与 DU Bearer Manager 内联化

- **cutover 对象**：`ngap_metrics_aggregator.cpp`、`transform_precoder_dft_impl.cpp`、`packing_utils_generic.cpp`、`upper_phy_pdsch_metrics_collector.cpp`、`pdsch_dmrs_symbol_mask.cpp`、`du_ue_bearer_manager.cpp` 共 **6 个 C++ 对象**退役；方法内联至头文件。
- **直接构建指标**：direct manifest 由 **820 target-sources / 814 objects / 168 archives** 降至 **814 target-sources / 808 C++ objects / 168 archives**（**-6 objects**；累计自 P87 1068→808 = **-260 objects**），combos **67**。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P76–P87AS 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87AT 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **100% tests passed, 0 tests failed out of 64**、fallback **100% tests passed, 0 tests failed out of 43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ three-way ping 0% loss / TCP **50.8 Mbps** / crc=OK 11954 KO 0、直接 gNB `9f25e4cee56bf80a7d6ddbbd59cfb8ad0afd586129770252e1386f277916d6db`；证据 `results_zmq/m11_p87at/`。
- **审计**：`M17_P87AT_DIRECT_CPP_CUTOVER_BATCH49_AUDIT.json` **9/9 checks**；48 个 `lib/asn1` 白名单生成文件保持不变。

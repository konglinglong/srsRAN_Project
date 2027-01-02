# M17 P87AF Direct C++ Cutover 第三十五批：NEA2、OFH Decoder/RX Buffer/Timing、EVM、Lower PHY Notifier 与 Low-PAPR Collection 内联化

- **cutover 对象**：`ciphering_engine_nea2.cpp`、`ofh_uplane_message_decoder_dynamic_compression_impl.cpp`、`ethernet_rx_buffer_impl.cpp`、`ru_ofh_timing_notifier_impl.cpp`、`evm_calculator_generic_impl.cpp`、`processor_notifier_adaptor.cpp`、`low_papr_sequence_collection_impl.cpp` 共 **7 个 C++ 对象**退役；`srsran_lower_phy_adaptors` 转为 INTERFACE（archives **-1**）。
- **直接构建指标**：direct manifest 由 **905 target-sources / 898 objects / 174 archives** 降至 **898 target-sources / 891 C++ objects / 173 archives**（**-7 objects / -1 archive**；累计自 P87 1068→891 = **-177 objects**），combos **67**。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P76–P87AE 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87AF 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **100% tests passed, 0 tests failed out of 64**、fallback **100% tests passed, 0 tests failed out of 43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ three-way ping 0% loss / TCP **59.1 Mbps** / crc=OK 13095 KO 0、直接 gNB `748d28bf3ca1c061fd8442a68147c0448677812de57857585298a10f7033a99c`；证据 `results_zmq/m11_p87af/`。
- **审计**：`M17_P87AF_DIRECT_CPP_CUTOVER_BATCH35_AUDIT.json` **9/9 checks**；48 个 `lib/asn1` 白名单生成文件保持不变。

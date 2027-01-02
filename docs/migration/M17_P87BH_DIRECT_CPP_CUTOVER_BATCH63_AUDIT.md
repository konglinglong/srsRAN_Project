# M17 P87BH Direct C++ Cutover 第六十三批：MAC FAPI Adaptor、CU-UP Processor、CU Configurator、MAC/PHY PDCCH Converter 与 SSB Processor 内联化

- **cutover 对象**：`mac_fapi_p7_sector_fastpath_adaptor_impl.cpp`、`cu_up_processor_impl.cpp`、`cu_configurator_impl.cpp`、`mac/p7/messages/pdcch.cpp`、`phy/p7/messages/pdcch.cpp`、`ssb_processor_impl.cpp` 共 **6 个 C++ 对象**退役；方法内联至头文件。
- **直接构建指标**：direct manifest 由 **736 target-sources / 730 objects / 164 archives / 64 combos** 降至 **730 target-sources / 724 C++ objects / 164 archives / 64 combos**（**-6 objects**；累计自 P87 1068→724 = **-344 objects**）。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P76–P87BG 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87BH 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **100% tests passed, 0 tests failed out of 64**、fallback **100% tests passed, 0 tests failed out of 43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ three-way ping 0% loss / TCP **61.0 Mbps** / crc=OK 13377 KO 0、直接 gNB `cbbcfb83b8e9e91a050b1dfa7b9447dfc2a66f9cdb4c57280d43a6c923221d14`；证据 `results_zmq/m11_p87bh/`。
- **审计**：`M17_P87BH_DIRECT_CPP_CUTOVER_BATCH63_AUDIT.json` **9/9 checks**；48 个 `lib/asn1` 白名单生成文件保持不变。

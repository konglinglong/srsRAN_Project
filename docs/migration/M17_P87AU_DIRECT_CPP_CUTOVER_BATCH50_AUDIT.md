# M17 P87AU Direct C++ Cutover 第五十批：Powercap Reader、SSB FAPI Converter、DMRS PBCH Processor、RLC Config Helpers、Time-RR Policy 与 Cell Configuration 内联化

- **cutover 对象**：`powercap_energy_reader_impl.cpp`、`fapi_adaptor/mac/p7/messages/ssb.cpp`、`dmrs_pbch_processor_impl.cpp`、`rlc_config_helpers.cpp`、`scheduler_time_rr.cpp`、`cell_configuration.cpp` 共 **6 个 C++ 对象**退役；方法内联至头文件。
- **直接构建指标**：direct manifest 由 **814 target-sources / 808 objects / 168 archives** 降至 **808 target-sources / 802 C++ objects / 168 archives**（**-6 objects**；累计自 P87 1068→802 = **-266 objects**），combos **67**。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P76–P87AT 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87AU 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **100% tests passed, 0 tests failed out of 64**、fallback **100% tests passed, 0 tests failed out of 43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ three-way ping 0% loss / TCP **59.8 Mbps** / crc=OK 13249 KO 0、直接 gNB `172cfca82bd014b2e027d352495266ed8f41def9015d5ab335f84d41ee0581a4`；证据 `results_zmq/m11_p87au/`。
- **审计**：`M17_P87AU_DIRECT_CPP_CUTOVER_BATCH50_AUDIT.json` **9/9 checks**；48 个 `lib/asn1` 白名单生成文件保持不变。

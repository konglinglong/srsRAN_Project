# M17 P87N Direct C++ Cutover 第十七批：OFH 辅助组件、IQ Death、NRPPa Dummy 与 SR Helper 内联化

- **cutover 对象**：`ofh_sector_controller.cpp`、`ru_ofh_rx_symbol_handler_impl.cpp`、`ofh_rx_symbol_reorderer.cpp`、`iq_compression_death_impl.cpp`、`nrppa_dummy_impl.cpp`、`sr_helper.cpp` 共 **6 个 C++ 对象**退役；方法内联至头文件。
- **直接构建指标**：direct manifest 由 **1019 target-sources / 1012 objects / 189 archives** 降至 **1013 target-sources / 1006 C++ objects / 189 archives**（**-6 objects**；累计自 P87 1068→1006 = **-62 objects**），combos **65**。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P76–P87M 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87N 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **100% tests passed, 0 tests failed out of 64**、fallback **100% tests passed, 0 tests failed out of 43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ three-way ping 0% loss / TCP **55.0 Mbps** / crc=OK 12546 KO 0、直接 gNB `df011c44edc802b7c08e0836a2a64705583123370643860c1aeb0a3293b430a4`；证据 `results_zmq/m11_p87n/`。
- **审计**：`M17_P87N_DIRECT_CPP_CUTOVER_BATCH17_AUDIT.json` **9/9 checks**；48 个 `lib/asn1` 白名单生成文件保持不变。

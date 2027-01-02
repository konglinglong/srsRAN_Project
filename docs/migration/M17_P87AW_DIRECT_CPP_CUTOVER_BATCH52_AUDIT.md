# M17 P87AW Direct C++ Cutover 第五十二批：PDCCH Modulator、RLC Metrics Collector、PHY SSB Converter、FAPI Logging Decorator、O-DU-Low Factory 与 NGAP Log Helpers 内联化

- **cutover 对象**：`pdcch_modulator_impl.cpp`、`rlc_bearer_metrics_collector.cpp`、`fapi_adaptor/phy/p7/messages/ssb.cpp`、`logging_decorator_impl.cpp`、`o_du_low_unit_factory.cpp`、`ngap/log_helpers.cpp` 共 **6 个 C++ 对象**退役；方法内联至头文件。
- **直接构建指标**：direct manifest 由 **802 target-sources / 796 objects / 168 archives** 降至 **796 target-sources / 790 C++ objects / 168 archives**（**-6 objects**；累计自 P87 1068→790 = **-278 objects**），combos **67**。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P76–P87AV 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87AW 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **100% tests passed, 0 tests failed out of 64**、fallback **100% tests passed, 0 tests failed out of 43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ three-way ping 0% loss / TCP **60.9 Mbps** / crc=OK 13336 KO 0、直接 gNB `a7884443a0e5cb4d9f17942c1589fd7a81b8829066bbd420a814bb01e466cbd4`；证据 `results_zmq/m11_p87aw/`。
- **审计**：`M17_P87AW_DIRECT_CPP_CUTOVER_BATCH52_AUDIT.json` **9/9 checks**；48 个 `lib/asn1` 白名单生成文件保持不变。

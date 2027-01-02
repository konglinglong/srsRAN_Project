# M17 P87Q Direct C++ Cutover 第二十批：RU Metrics Collector、Polar Deallocator 与 PHY Processor Helper 内联化

- **cutover 对象**：`ru_dummy_metrics_collector.cpp`、`ru_metrics_collector_sdr_impl.cpp`、`polar_deallocator_impl.cpp`、`processor_handler_adaptor.cpp`、`downlink_processor_pool_impl.cpp` 共 **5 个 C++ 对象**退役；方法内联至头文件。
- **直接构建指标**：direct manifest 由 **1002 target-sources / 995 objects / 188 archives** 降至 **997 target-sources / 990 C++ objects / 188 archives**（**-5 objects**；累计自 P87 1068→990 = **-78 objects**），combos **65**。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P76–P87P 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87Q 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **100% tests passed, 0 tests failed out of 64**、fallback **100% tests passed, 0 tests failed out of 43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ three-way ping 0% loss / TCP **55.1 Mbps** / crc=OK 12564 KO 0、直接 gNB `05f1e23990051ec84e23d30be0e99df95834146cd18f8c1de129d1db1f2e0587`；证据 `results_zmq/m11_p87q/`。
- **审计**：`M17_P87Q_DIRECT_CPP_CUTOVER_BATCH20_AUDIT.json` **9/9 checks**；48 个 `lib/asn1` 白名单生成文件保持不变。

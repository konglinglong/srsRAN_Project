# M17 P87R Direct C++ Cutover 第二十一批：RU Dummy/OFH/SDR 辅助组件、Upper PHY Metrics 与 FAPI Logging Decorator 内联化

- **cutover 对象**：`ru_dummy_executor_mapper.cpp`、`ru_ofh_error_handler_impl.cpp`、`ru_ofh_uplink_plane_handler_proxy.cpp`、`ru_radio_metrics_collector.cpp`、`upper_phy_metrics_collector_impl.cpp`、`logging_error_notifier_decorator.cpp`、`logging_slot_time_notifier_decorator.cpp` 共 **7 个 C++ 对象**退役；方法内联至头文件。
- **直接构建指标**：direct manifest 由 **997 target-sources / 990 objects / 188 archives** 降至 **990 target-sources / 983 C++ objects / 188 archives**（**-7 objects**；累计自 P87 1068→983 = **-85 objects**），combos **65**。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P76–P87Q 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87R 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **100% tests passed, 0 tests failed out of 64**、fallback **100% tests passed, 0 tests failed out of 43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ three-way ping 0% loss / TCP **53.4 Mbps** / crc=OK 12319 KO 0、直接 gNB `3aa736d22fde1e82ba583334d212032fc3512d32445e08d550083207931c66f8`；证据 `results_zmq/m11_p87r/`。
- **审计**：`M17_P87R_DIRECT_CPP_CUTOVER_BATCH21_AUDIT.json` **9/9 checks**；48 个 `lib/asn1` 白名单生成文件保持不变。

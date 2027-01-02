# M17 P87AG Direct C++ Cutover 第三十六批：OFH Uplink Dispatcher、Downlink Processor 与 Polar/LDPC/PDSCH Encoder 内联化

- **cutover 对象**：`ofh_uplink_request_handler_task_dispatcher.cpp`、`downlink_processor_impl.cpp`、`polar_encoder_impl.cpp`、`ldpc_encoder_impl.cpp`、`pdsch_encoder_impl.cpp` 共 **5 个 C++ 对象**退役；方法内联至头文件。
- **直接构建指标**：direct manifest 由 **898 target-sources / 891 objects / 173 archives** 降至 **893 target-sources / 886 C++ objects / 173 archives**（**-5 objects**；累计自 P87 1068→886 = **-182 objects**），combos **67**。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P76–P87AF 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87AG 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **100% tests passed, 0 tests failed out of 64**、fallback **100% tests passed, 0 tests failed out of 43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ three-way ping 0% loss / TCP **61.0 Mbps** / crc=OK 13329 KO 0、直接 gNB `e93bd9eaf8b84b212ba14e1d11f22f0665d3893d9a18237b61b1600488374eff`；证据 `results_zmq/m11_p87ag/`。
- **审计**：`M17_P87AG_DIRECT_CPP_CUTOVER_BATCH36_AUDIT.json` **9/9 checks**；48 个 `lib/asn1` 白名单生成文件保持不变。

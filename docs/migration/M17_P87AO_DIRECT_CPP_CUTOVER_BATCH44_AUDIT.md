# M17 P87AO Direct C++ Cutover 第四十四批：CU-CP Processor Factories、O-CU-UP Impl、ZMQ Radio Factory、Mobility Metrics 与 SSB Assembler 内联化

- **cutover 对象**：CU-UP/DU processor factories、`o_cu_up_impl.cpp`、`radio_factory_zmq_impl.cpp`、`mobility_manager_metrics_aggregator.cpp`、`ssb_assembler.cpp` 共 **6 个 C++ 对象**退役；方法内联至头文件。
- **直接构建指标**：direct manifest 由 **851 target-sources / 844 objects / 168 archives** 降至 **845 target-sources / 838 C++ objects / 168 archives**（**-6 objects**；累计自 P87 1068→838 = **-230 objects**），combos **67**。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P76–P87AN 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87AO 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **100% tests passed, 0 tests failed out of 64**、fallback **100% tests passed, 0 tests failed out of 43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ three-way ping 0% loss / TCP **60.7 Mbps** / crc=OK 13349 KO 0、直接 gNB `f7c4fd7c1493a1bccf58b8874cc91376580f87e93efadfe506fe4ae697be4309`；证据 `results_zmq/m11_p87ao/`。
- **审计**：`M17_P87AO_DIRECT_CPP_CUTOVER_BATCH44_AUDIT.json` **9/9 checks**；48 个 `lib/asn1` 白名单生成文件保持不变。

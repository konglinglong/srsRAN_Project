# M17 P87W Direct C++ Cutover 第二十六批：OFH Ethernet/Compression/Metrics/Controller 与 SRSVec/ResourceUsage 内联化

- **cutover 对象**：`ethernet_frame_builder_impl.cpp`、`iq_decompressor_selector.cpp`、`ofh_metrics_collector_impl.cpp`、`ru_ofh_controller_impl.cpp`、`resource_usage.cpp`、`circ_shift.cpp`、`mean.cpp` 共 **7 个 C++ 对象**退役；方法与辅助函数内联至头文件。
- **直接构建指标**：direct manifest 由 **963 target-sources / 956 objects / 177 archives** 降至 **956 target-sources / 949 C++ objects / 177 archives**（**-7 objects**；累计自 P87 1068→949 = **-119 objects**），combos **67**。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P76–P87V 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87W 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **100% tests passed, 0 tests failed out of 64**、fallback **100% tests passed, 0 tests failed out of 43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ three-way ping 0% loss / TCP **54.0 Mbps** / crc=OK 12406 KO 0、直接 gNB `82fd3cce6f4e75fc3877cf2fc376bb892f0004706b0809c21b10815eaf345e2d`；证据 `results_zmq/m11_p87w/`。
- **审计**：`M17_P87W_DIRECT_CPP_CUTOVER_BATCH26_AUDIT.json` **9/9 checks**；48 个 `lib/asn1` 白名单生成文件保持不变。

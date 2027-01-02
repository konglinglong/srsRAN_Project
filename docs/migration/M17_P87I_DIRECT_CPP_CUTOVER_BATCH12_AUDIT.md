# M17 P87I Direct C++ Cutover 第十二批：PHY Capability 与 Amplitude Controller 内联化

- **cutover 对象**：`pusch_processor_phy_capabilities.cpp`、`amplitude_controller_scaling_impl.cpp` 共 **2 个 C++ 对象**退役；功能函数/处理方法内联至头文件。
- **直接构建指标**：direct manifest 由 **1031 target-sources / 1024 objects / 189 archives** 降至 **1029 target-sources / 1022 C++ objects / 189 archives**（**-2 objects**；累计自 P87 1068→1022 = **-46 objects**），combos **65**。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P76–P87H 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87I 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **100% tests passed, 0 tests failed out of 64**、fallback **100% tests passed, 0 tests failed out of 43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ three-way ping 0% loss / TCP **54.2 Mbps** / crc=OK 12376 KO 0、直接 gNB `c7351e86a7c7a25bbdd950bd8e5ec363c99731d8189943f9806c4cea0e858fde`；证据 `results_zmq/m11_p87i/`。
- **审计**：`M17_P87I_DIRECT_CPP_CUTOVER_BATCH12_AUDIT.json` **9/9 checks**；48 个 `lib/asn1` 白名单生成文件保持不变。

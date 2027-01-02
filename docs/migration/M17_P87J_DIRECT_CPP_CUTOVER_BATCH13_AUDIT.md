# M17 P87J Direct C++ Cutover 第十三批：RU Downlink Handler 与 OFH Timing Manager 内联化

- **cutover 对象**：`ru_lower_phy_downlink_handler_impl.cpp`、`ofh_timing_manager_impl.cpp` 共 **2 个 C++ 对象**退役；处理方法与 getter 内联至头文件。
- **直接构建指标**：direct manifest 由 **1029 target-sources / 1022 objects / 189 archives** 降至 **1027 target-sources / 1020 C++ objects / 189 archives**（**-2 objects**；累计自 P87 1068→1020 = **-48 objects**），combos **65**。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P76–P87I 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87J 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **100% tests passed, 0 tests failed out of 64**、fallback **100% tests passed, 0 tests failed out of 43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ three-way ping 0% loss / TCP **52.4 Mbps** / crc=OK 12144 KO 0、直接 gNB `2144418f0c3f5cd515f5c2117e83fcf00a9884a5f4114436e9ffbc3859747cff`；证据 `results_zmq/m11_p87j/`。
- **审计**：`M17_P87J_DIRECT_CPP_CUTOVER_BATCH13_AUDIT.json` **9/9 checks**；48 个 `lib/asn1` 白名单生成文件保持不变。

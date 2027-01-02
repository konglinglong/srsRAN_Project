# M17 P87AC Direct C++ Cutover 第三十二批：VLAN Ethernet、Amplitude Clipping、Polar Allocator、FAPI SRS Converters 与 Resource Grid 内联化

- **cutover 对象**：`vlan_ethernet_frame_builder_impl.cpp`、`vlan_ethernet_frame_decoder_impl.cpp`、`amplitude_controller_clipping_impl.cpp`、`polar_allocator_impl.cpp`、FAPI MAC/PHY SRS converters、`resource_grid_impl.cpp` 共 **7 个 C++ 对象**退役；方法与辅助函数内联至头文件。
- **直接构建指标**：direct manifest 由 **924 target-sources / 917 objects / 175 archives** 降至 **917 target-sources / 910 C++ objects / 175 archives**（**-7 objects**；累计自 P87 1068→910 = **-158 objects**），combos **67**。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P76–P87AB 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87AC 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **100% tests passed, 0 tests failed out of 64**、fallback **100% tests passed, 0 tests failed out of 43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ three-way ping 0% loss / TCP **62.1 Mbps** / crc=OK 13523 KO 0、直接 gNB `4d067ecfebec6a8d78e01dddac61fc551f5a5bf1cf0c51629bd96278b4e142f0`；证据 `results_zmq/m11_p87ac/`。
- **审计**：`M17_P87AC_DIRECT_CPP_CUTOVER_BATCH32_AUDIT.json` **9/9 checks**；48 个 `lib/asn1` 白名单生成文件保持不变。

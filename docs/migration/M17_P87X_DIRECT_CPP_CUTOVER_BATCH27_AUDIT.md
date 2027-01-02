# M17 P87X Direct C++ Cutover 第二十七批：FAPI Adaptor Factory/Impl、Logging Gateway、OFH Selector/Builder 与 Futex Util 内联化

- **cutover 对象**：`mac_fapi_fastpath_adaptor_factory_impl.cpp`、`mac_fapi_fastpath_adaptor_impl.cpp`、`phy_fapi_fastpath_adaptor_factory_impl.cpp`、`logging_slot_gateway_decorator.cpp`、`iq_compressor_selector.cpp`、`ofh_uplane_message_builder_dynamic_compression_impl.cpp`、`futex_util.cpp` 共 **7 个 C++ 对象**退役；2 个空源 FAPI target 转为 INTERFACE（archives **-2**）。DU 工厂补充包含 inline FAPI factory 实现头。
- **直接构建指标**：direct manifest 由 **956 target-sources / 949 objects / 177 archives** 降至 **949 target-sources / 942 C++ objects / 175 archives**（**-7 objects / -2 archives**；累计自 P87 1068→942 = **-126 objects**），combos **67**。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P76–P87W 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87X 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **100% tests passed, 0 tests failed out of 64**、fallback **100% tests passed, 0 tests failed out of 43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ three-way ping 0% loss / TCP **53.5 Mbps** / crc=OK 12311 KO 0、直接 gNB `deafefab711457dafd83427ac4c5f701f7962d06b840a810c01ef3a1098a134e`；证据 `results_zmq/m11_p87x/`。
- **审计**：`M17_P87X_DIRECT_CPP_CUTOVER_BATCH27_AUDIT.json` **9/9 checks**；48 个 `lib/asn1` 白名单生成文件保持不变。

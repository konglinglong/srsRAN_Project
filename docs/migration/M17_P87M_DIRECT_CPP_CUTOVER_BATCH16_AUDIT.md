# M17 P87M Direct C++ Cutover 第十六批：OFH 压缩编解码与 NEA1/NEA3 加密引擎内联化

- **cutover 对象**：`ofh_uplane_message_decoder_static_compression_impl.cpp`、`ofh_cplane_message_builder_dynamic_compression_impl.cpp`、`ciphering_engine_nea1.cpp`、`ciphering_engine_nea3.cpp` 共 **4 个 C++ 对象**退役；方法内联至头文件。
- **直接构建指标**：direct manifest 由 **1023 target-sources / 1016 objects / 189 archives** 降至 **1019 target-sources / 1012 C++ objects / 189 archives**（**-4 objects**；累计自 P87 1068→1012 = **-56 objects**），combos **65**。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P76–P87L 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87M 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **100% tests passed, 0 tests failed out of 64**、fallback **100% tests passed, 0 tests failed out of 43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ three-way ping 0% loss / TCP **52.4 Mbps** / crc=OK 12125 KO 0、直接 gNB `77036af4ae400e72a79d8c207769eef11e787a580d998ba4ecf066d17002549a`；证据 `results_zmq/m11_p87m/`。
- **审计**：`M17_P87M_DIRECT_CPP_CUTOVER_BATCH16_AUDIT.json` **9/9 checks**；48 个 `lib/asn1` 白名单生成文件保持不变。

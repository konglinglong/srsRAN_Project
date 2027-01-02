# M17 P87G Direct C++ Cutover 第十批：FAPI Repository Getter 内联化

- **cutover 对象**：`precoding_matrix_repository.cpp`、`uci_part2_correspondence_repository.cpp` 共 **2 个 C++ 对象**退役；getter 内联至头文件并保留 `SRSRAN_USE_ZIG_FAPI` 断言分支。
- **直接构建指标**：direct manifest 由 **1036 target-sources / 1029 objects / 189 archives** 降至 **1034 target-sources / 1027 C++ objects / 189 archives**（**-2 objects**；累计自 P87 1068→1027 = **-41 objects**），combos **65**。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P76–P87F 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87G 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **100% tests passed, 0 tests failed out of 64**、fallback **100% tests passed, 0 tests failed out of 43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ three-way ping 0% loss / TCP **53.6 Mbps** / crc=OK 12326 KO 0、直接 gNB `3435220332365e57c43d6228ea87d4f812305ab484ffa0d32002fc449295948f`；证据 `results_zmq/m11_p87g/`。
- **审计**：`M17_P87G_DIRECT_CPP_CUTOVER_BATCH10_AUDIT.json` **9/9 checks**；48 个 `lib/asn1` 白名单生成文件保持不变。

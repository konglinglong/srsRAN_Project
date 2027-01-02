# M17 P87S Direct C++ Cutover 第二十二批：PSS/SSS Processor、PRS Converter 与 RRC Meas Validator 内联化

- **cutover 对象**：`pss_processor_impl.cpp`、`sss_processor_impl.cpp`、`prs.cpp`、`meas_types_validators.cpp` 共 **4 个 C++ 对象**退役；方法内联至头文件并将 PSS/SSS sequence generator 定义为 inline static。
- **直接构建指标**：direct manifest 由 **990 target-sources / 983 objects / 188 archives** 降至 **986 target-sources / 979 C++ objects / 188 archives**（**-4 objects**；累计自 P87 1068→979 = **-89 objects**），combos **65**。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P76–P87R 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87S 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **100% tests passed, 0 tests failed out of 64**、fallback **100% tests passed, 0 tests failed out of 43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ three-way ping 0% loss / TCP **52.6 Mbps** / crc=OK 12191 KO 0、直接 gNB `86a29980c532bc45feb369962cbc355943e8a3eb41ee865e13e21f26f1824880`；证据 `results_zmq/m11_p87s/`。
- **审计**：`M17_P87S_DIRECT_CPP_CUTOVER_BATCH22_AUDIT.json` **9/9 checks**；48 个 `lib/asn1` 白名单生成文件保持不变。

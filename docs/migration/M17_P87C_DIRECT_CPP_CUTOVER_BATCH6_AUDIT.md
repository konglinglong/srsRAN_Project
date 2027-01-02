# M17 P87C Direct C++ Cutover 第六批：YAML Writer 内联化

- **cutover 对象**：logger/fapi/udp/app_resource_usage config YAML writer 共 **4 个 C++ 对象**退役；方法内联至对应头文件并补充配置 include，CMake 源列表清理。
- **直接构建指标**：direct manifest 由 **1049 target-sources / 1042 objects / 189 archives** 降至 **1045 target-sources / 1038 C++ objects / 189 archives**（**-4 objects**；累计自 P87 1068→1038 = **-30 objects**），combos **65**。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P76–P87B 审计保持 completed；48 个 `lib/asn1` 白名单不变。
- **P87C 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **100% tests passed, 0 tests failed out of 64**、fallback **100% tests passed, 0 tests failed out of 43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ three-way ping 0% loss / TCP **51.8 Mbps** / crc=OK 12113 KO 0、直接 gNB `1ad876d9134eac42c1443a2d0c9d15e44da084ce550671d1b06fd884fde6f9d8`；证据 `results_zmq/m11_p87c/`。
- **审计**：`M17_P87C_DIRECT_CPP_CUTOVER_BATCH6_AUDIT.json` **9/9 checks**；48 个 `lib/asn1` 白名单生成文件保持不变。

# M17 P87D Direct C++ Cutover 第七批：E2/Buffer/Executor YAML Writer 内联化

- **cutover 对象**：helpers e2、buffer_pool、app_execution_metrics、O-DU-high E2、CU-CP E2、CU-UP E2 共 **6 个 YAML writer C++ 对象**退役；方法内联至头文件并补充配置/metrics/E2 include，CMake 源列表清理。
- **直接构建指标**：direct manifest 由 **1045 target-sources / 1038 objects / 189 archives** 降至 **1039 target-sources / 1032 C++ objects / 189 archives**（**-6 objects**；累计自 P87 1068→1032 = **-36 objects**），combos **65**。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P76–P87C 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87D 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **100% tests passed, 0 tests failed out of 64**、fallback **100% tests passed, 0 tests failed out of 43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ three-way ping 0% loss / TCP **53.9 Mbps** / crc=OK 12461 KO 0、直接 gNB `b1f32899816d6b636f67dba6cfb7df93a0f4dc6ec7c39b3bb4b111365fe7c800`；证据 `results_zmq/m11_p87d/`。
- **审计**：`M17_P87D_DIRECT_CPP_CUTOVER_BATCH7_AUDIT.json` **9/9 checks**；48 个 `lib/asn1` 白名单生成文件保持不变。

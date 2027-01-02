# M17 P87E Direct C++ Cutover 第八批：F1-U YAML Writer 内联化

- **cutover 对象**：`apps/helpers/f1u/f1u_config_yaml_writer.cpp` 退役；F1-U YAML 配置写入逻辑内联至头文件并补充 f1u_appconfig/udp writer/five_qi include。
- **直接构建指标**：direct manifest 由 **1039 target-sources / 1032 objects / 189 archives** 降至 **1038 target-sources / 1031 C++ objects / 189 archives**（**-1 object**；累计自 P87 1068→1031 = **-37 objects**），combos **65**。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P76–P87D 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87E 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **100% tests passed, 0 tests failed out of 64**、fallback **100% tests passed, 0 tests failed out of 43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ three-way ping 0% loss / TCP **55.5 Mbps** / crc=OK 12621 KO 0、直接 gNB `dbb9c2ea23e59c6dfec098ff56a99c140f58cfd70c5a32f7fe60ae712f2d90d1`；证据 `results_zmq/m11_p87e/`。
- **审计**：`M17_P87E_DIRECT_CPP_CUTOVER_BATCH8_AUDIT.json` **9/9 checks**；48 个 `lib/asn1` 白名单生成文件保持不变。

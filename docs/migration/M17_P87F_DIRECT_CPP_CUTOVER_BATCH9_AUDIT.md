# M17 P87F Direct C++ Cutover 第九批：GNB/Dynamic O-DU YAML Writer 内联化

- **cutover 对象**：`apps/gnb/gnb_appconfig_yaml_writer.cpp` 与 `apps/units/flexible_o_du/split_dynamic/dynamic_o_du_unit_config_yaml_writer.cpp` 共 **2 个 YAML writer C++ 对象**退役；逻辑内联至头文件并补充 helper/config/fmt/span/zig-apps include。
- **直接构建指标**：direct manifest 由 **1038 target-sources / 1031 objects / 189 archives** 降至 **1036 target-sources / 1029 C++ objects / 189 archives**（**-2 objects**；累计自 P87 1068→1029 = **-39 objects**），combos **65**。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P76–P87E 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87F 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **100% tests passed, 0 tests failed out of 64**、fallback **100% tests passed, 0 tests failed out of 43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ three-way ping 0% loss / TCP **52.4 Mbps** / crc=OK 12151 KO 0、直接 gNB `d7a71e72465169122216edd0e0202fb792a77e0e96f4b80652c0ee40810fe227`；证据 `results_zmq/m11_p87f/`。
- **审计**：`M17_P87F_DIRECT_CPP_CUTOVER_BATCH9_AUDIT.json` **9/9 checks**；48 个 `lib/asn1` 白名单生成文件保持不变。

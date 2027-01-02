# M17 P87 Direct C++ Cutover 第四批：DU-low Metrics Collector 与 YAML Writer 内联化

- **cutover 对象**：DU-low/o-DU-low metrics collector 实现、helpers/services metrics config YAML writer、helpers tracing YAML writer 共 **5 个 C++ 对象**退役；方法内联至对应头文件并补充依赖 include。
- **直接构建指标**：direct manifest 由 P86 的 **1057 target-sources / 1050 objects** 降至 **1052 target-sources / 1045 C++ objects**（**-5 objects**；累计自 P83 基线 1068→1045 = **-23 objects**），archives **190**，combos **65**。
- **兼容性**：ABI/wrap 保持不变（1192 exports / 1191 header decls、92 wrap）；P64/P76–P86 审计保持 completed；48 个 `lib/asn1` 白名单生成文件不变。
- **P87 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **100% tests passed, 0 tests failed out of 64**、fallback **100% tests passed, 0 tests failed out of 43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ three-way ping 0% loss / TCP **53.7 Mbps** / crc=OK 12320 KO 0、直接 gNB `f5b757d1622084f0a4a20615490127221f546aa927675b674ba28dd41c4102d9`；证据 `results_zmq/m11_p87/`。
- **审计**：`M17_P87_DIRECT_CPP_CUTOVER_BATCH4_AUDIT.json` **9/9 checks**；48 个 `lib/asn1` 白名单生成文件保持不变。

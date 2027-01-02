# M17 P86 Direct C++ Cutover 第三批：Metrics Producer 头文件内联化

- **cutover 对象**：DU-high RLC/DU metrics producer、CU-CP metrics producer、CU-UP PDCP metrics producer、flexible O-DU metrics producer 共 **5 个 C++ 对象**从构建退役；方法均内联至对应头文件并补充 metrics 实现头文件 include。
- **直接构建指标**：direct manifest 由 P85 的 **1062 target-sources / 1055 objects** 降至 **1057 target-sources / 1050 C++ objects**（**-5 objects**；累计自 P83 基线 1068→1050 = **-18 objects**），archives **190**，combos **65**。
- **兼容性**：ABI/wrap 保持不变（1192 exports / 1191 header decls、92 wrap）；P64/P76–P85 审计保持 completed；48 个 `lib/asn1` 白名单生成文件不变。
- **P86 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **100% tests passed, 0 tests failed out of 64**、fallback **100% tests passed, 0 tests failed out of 43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ three-way ping 0% loss / TCP **52.1 Mbps** / crc=OK 12083 KO 0、直接 gNB `421291230758aa265124ea1236cbedcbb7c1e6f2083311bbb2c8c86493b431a4`；证据 `results_zmq/m11_p86/`。
- **审计**：`M17_P86_DIRECT_CPP_CUTOVER_BATCH3_AUDIT.json` **9/9 checks**；48 个 `lib/asn1` 白名单生成文件保持不变。

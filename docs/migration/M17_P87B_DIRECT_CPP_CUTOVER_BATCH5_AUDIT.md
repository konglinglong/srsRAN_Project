# M17 P87B Direct C++ Cutover 第五批：FAPI Notifier Dispatcher 内联化

- **cutover 对象**：error/slot_data/slot_last message notifier dispatcher 共 **3 个 C++ 对象**退役；构造与转发方法内联至头文件，默认 dummy notifier 改为 inline 函数局部静态变量；CMake target 转为 INTERFACE。
- **直接构建指标**：direct manifest 由 **1052 target-sources / 1045 objects / 190 archives** 降至 **1049 target-sources / 1042 C++ objects / 189 archives**（**-3 objects**；累计自 P83 1068→1042 = **-26 objects**），combos **65**。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P76–P87 审计保持 completed；48 个 `lib/asn1` 白名单不变。
- **P87B 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **100% tests passed, 0 tests failed out of 64**、fallback **100% tests passed, 0 tests failed out of 43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ three-way ping 0% loss / TCP **53.0 Mbps** / crc=OK 12286 KO 0、直接 gNB `112368eb37e6011393805613e547217ddf7660ddb59a74f8617be317ca05059f`；证据 `results_zmq/m11_p87b/`。
- **审计**：`M17_P87_DIRECT_CPP_CUTOVER_BATCH5_AUDIT.json` **9/9 checks**；48 个 `lib/asn1` 白名单生成文件保持不变。

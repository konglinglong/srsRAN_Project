# M17 P85 Direct C++ Cutover 第二批：Logger/PDCP/FAPI Dummy 头文件内联化

- **cutover 对象**：`lib/pdcp/pdcp_pdu.cpp`（仅 Zig anchor，无符号定义）、`apps/helpers/logger/logger_appconfig_validator.cpp`、`lib/fapi/decorator_helpers/{error,slot_data,slot_last,slot_time}_notifier_dummy.cpp` 共 **6 个 C++ 对象**从构建退役。
- **实现方式**：logger validator 与 4 个 FAPI dummy notifier 方法内联至其头文件；pdcp_pdu.cpp 仅包含 Zig anchor 且无外部符号，直接从 pdcp 源列表移除；CMake 构建列表同步清理，旧 fallback 源文件保留但不再编译。
- **直接构建指标**：direct manifest 由 P84 的 **1068 target-sources / 1061 objects** 降至 **1062 target-sources / 1055 C++ objects**（**-6 objects**；累计自 P83 基线 1068→1055 = **-13 objects**），archives **190**，combos **65**。
- **兼容性**：ABI/wrap 保持不变（1192 exports / 1191 header decls、92 wrap）；P64/P76–P84 审计保持 completed；48 个 `lib/asn1` 白名单生成文件不变。
- **P85 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **100% tests passed, 0 tests failed out of 64**、fallback **100% tests passed, 0 tests failed out of 43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ three-way ping 0% loss / TCP **51.5 Mbps** / crc=OK 12017 KO 0、直接 gNB `78a052b21ac443d91f53709c50e93f4db6c4d8770a344bef087bca571f9d66bc`；证据 `results_zmq/m11_p85/`。
- **审计**：`M17_P85_DIRECT_CPP_CUTOVER_BATCH2_AUDIT.json` **10/10 checks**；48 个 `lib/asn1` 白名单生成文件保持不变。

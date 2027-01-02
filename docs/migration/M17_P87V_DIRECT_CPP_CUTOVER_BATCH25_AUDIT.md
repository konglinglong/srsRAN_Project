# M17 P87V Direct C++ Cutover 第二十五批：Logger/Worker CLI11 Schema、Metrics Helpers 与 App Metrics Builder 内联化

- **cutover 对象**：`logger_appconfig_cli11_schema.cpp`、`worker_manager_cli11_schema.cpp`、`metrics_helpers.cpp`、`buffer_pool_metrics_builder.cpp`、`app_execution_metrics_builder.cpp` 共 **5 个 C++ 对象**退役；4 个空源 target 转为 INTERFACE（archives **-4**）。同时修复 logger callback 因捕获局部指针导致的段错误，并解除 buffer pool manager/builder 头文件循环依赖。
- **直接构建指标**：direct manifest 由 **968 target-sources / 961 objects / 181 archives** 降至 **963 target-sources / 956 C++ objects / 177 archives**（**-5 objects / -4 archives**；累计自 P87 1068→956 = **-112 objects**），combos **67**。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P76–P87U 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87V 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **100% tests passed, 0 tests failed out of 64**、fallback **100% tests passed, 0 tests failed out of 43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ three-way ping 0% loss / TCP **52.6 Mbps** / crc=OK 12191 KO 0、直接 gNB `41c4688e28d0fd57c4358e47a23d80bc1ade381c48b40443153852f655460d2d`；证据 `results_zmq/m11_p87v/`。
- **审计**：`M17_P87V_DIRECT_CPP_CUTOVER_BATCH25_AUDIT.json` **9/9 checks**；48 个 `lib/asn1` 白名单生成文件保持不变。

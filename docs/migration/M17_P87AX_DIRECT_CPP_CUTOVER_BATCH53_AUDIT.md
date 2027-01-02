# M17 P87AX Direct C++ Cutover 第五十三批：PDCP TX Window、FAPI Error Translator、JSON Generators、O-DU Impl 与 RU-SDR Impl 内联化

- **cutover 对象**：`pdcp_tx_window.cpp`、`fapi_to_mac_error_msg_fastpath_translator.cpp`、`json_generators/du_high/rlc.cpp`、`json_generators/cu_up/pdcp.cpp`、`o_du_impl.cpp`、`ru_sdr_impl.cpp` 共 **6 个 C++ 对象**退役；方法内联至头文件（CU-UP JSON helper target 转为 INTERFACE，archives **-1**）。
- **直接构建指标**：direct manifest 由 **796 target-sources / 790 objects / 168 archives** 降至 **790 target-sources / 784 C++ objects / 167 archives**（**-6 objects / -1 archive**；累计自 P87 1068→784 = **-284 objects**），combos **67**。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P76–P87AW 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87AX 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **100% tests passed, 0 tests failed out of 64**、fallback **100% tests passed, 0 tests failed out of 43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ three-way ping 0% loss / TCP **59.1 Mbps** / crc=OK 13079 KO 0、直接 gNB `a2f8913db45a0fe6c623575772d71c593913f3e2b585c9355bbafeefc6f3fc21`；证据 `results_zmq/m11_p87ax/`。
- **审计**：`M17_P87AX_DIRECT_CPP_CUTOVER_BATCH53_AUDIT.json` **9/9 checks**；48 个 `lib/asn1` 白名单生成文件保持不变。

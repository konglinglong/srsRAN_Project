# M17 P87AP Direct C++ Cutover 第四十五批：DU-Low Impl、Positioning Handler、PUSCH Codeblock Decoder、PDCCH Type0、DMRS Mask 与 Scheduler PRB 内联化

- **cutover 对象**：`du_low_impl.cpp`、`positioning_handler.cpp`、`pusch_codeblock_decoder.cpp`、`pdcch_type0_helpers.cpp`、`pusch_dmrs_symbol_mask.cpp`、`scheduler_prb.cpp` 共 **6 个 C++ 对象**退役；方法内联至头文件（`scheduler_prb.cpp` 原本被两个 archive 共同编译）。
- **直接构建指标**：direct manifest 由 **845 target-sources / 838 objects / 168 archives** 降至 **838 target-sources / 832 C++ objects / 168 archives**（**-7 target-sources / -6 unique objects**；累计自 P87 1068→832 = **-236 objects**），combos **67**。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P76–P87AO 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87AP 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **100% tests passed, 0 tests failed out of 64**、fallback **100% tests passed, 0 tests failed out of 43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ three-way ping 0% loss / TCP **59.7 Mbps** / crc=OK 13211 KO 0、直接 gNB `a8bddb19f0cb01bcd10eecee236fdd58fff418f55d52172a1b83c0a44f22f859`；证据 `results_zmq/m11_p87ap/`。
- **审计**：`M17_P87AP_DIRECT_CPP_CUTOVER_BATCH45_AUDIT.json` **9/9 checks**；48 个 `lib/asn1` 白名单生成文件保持不变。

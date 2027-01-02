# M17 P87BD Direct C++ Cutover 第五十九批：DLT PCAP、PUCCH Default Resource/Guardbands、LDPC Segmenter RX、Polar Rate Matcher 与 PDSCH Modulator 内联化

- **cutover 对象**：`dlt_pcap_impl.cpp`、`pucch_default_resource.cpp`、`pucch_guardbands.cpp`、`ldpc_segmenter_rx_impl.cpp`、`polar_rate_matcher_impl.cpp`、`pdsch_modulator_impl.cpp` 共 **6 个 C++ 对象**退役；方法内联至头文件。
- **直接构建指标**：direct manifest 由 **760 target-sources / 754 objects / 165 archives / 65 combos** 降至 **754 target-sources / 748 C++ objects / 165 archives / 65 combos**（**-6 objects**；累计自 P87 1068→748 = **-320 objects**）。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P76–P87BC 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87BD 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **100% tests passed, 0 tests failed out of 64**、fallback **100% tests passed, 0 tests failed out of 43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ three-way ping 0% loss / TCP **54.6 Mbps** / crc=OK 12486 KO 0、直接 gNB `80e9b06c70aaa4c32490bd722c4f222d86a38d255ab3ef1fc4e8e54eab4abc70`；证据 `results_zmq/m11_p87bd/`。
- **审计**：`M17_P87BD_DIRECT_CPP_CUTOVER_BATCH59_AUDIT.json` **9/9 checks**；48 个 `lib/asn1` 白名单生成文件保持不变。

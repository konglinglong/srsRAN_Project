# M17 P87AA Direct C++ Cutover 第三十批：FAPI Bufferer/Translator、SRS Validator、PUSCH Mapping 与 SRSVec Helpers 内联化

- **cutover 对象**：`message_bufferer_decorator_impl.cpp`、`phy_to_fapi_time_event_fastpath_translator.cpp`、`phy_to_fapi_error_event_fastpath_translator.cpp`、`srs_validator_generic_impl.cpp`、`pusch_antenna_port_mapping.cpp`、`srsvec/copy.cpp`、`srsvec/division.cpp` 共 **7 个 C++ 对象**退役；方法与辅助函数内联至头文件。
- **直接构建指标**：direct manifest 由 **937 target-sources / 930 objects / 175 archives** 降至 **930 target-sources / 923 C++ objects / 175 archives**（**-7 objects**；累计自 P87 1068→923 = **-145 objects**），combos **67**。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P76–P87Z 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87AA 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **100% tests passed, 0 tests failed out of 64**、fallback **100% tests passed, 0 tests failed out of 43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ three-way ping 0% loss / TCP **60.9 Mbps** / crc=OK 13372 KO 0、直接 gNB `9ed0bb7a27325189f7ff20cd42114468ea51e92dd142bfdc5b5c4b661198570d`；证据 `results_zmq/m11_p87aa/`。
- **审计**：`M17_P87AA_DIRECT_CPP_CUTOVER_BATCH30_AUDIT.json` **9/9 checks**；48 个 `lib/asn1` 白名单生成文件保持不变。

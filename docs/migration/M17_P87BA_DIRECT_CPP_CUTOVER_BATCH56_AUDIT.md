# M17 P87BA Direct C++ Cutover 第五十六批：E2 Subscription Setup、AMF Connection Setup、PUSCH Empty Decoder、PBCH Modulator、UE Channel State 与 SRS Resource Generator 内联化

- **cutover 对象**：`e2_subscription_setup_procedure.cpp`、`amf_connection_setup_routine.cpp`、`pusch_decoder_empty_impl.cpp`、`pbch_modulator_impl.cpp`、`ue_channel_state_manager.cpp`、`srs_resource_generator.cpp` 共 **6 个 C++ 对象**退役；方法内联至头文件。
- **直接构建指标**：direct manifest 由 **778 target-sources / 772 objects / 166 archives / 66 combos** 降至 **772 target-sources / 766 C++ objects / 166 archives / 66 combos**（**-6 objects**；累计自 P87 1068→766 = **-302 objects**）。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P76–P87AZ 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87BA 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **100% tests passed, 0 tests failed out of 64**、fallback **100% tests passed, 0 tests failed out of 43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ three-way ping 0% loss / TCP **60.1 Mbps** / crc=OK 13233 KO 0、直接 gNB `4d5ad69f5073ba1c22b4f132a37b800c4c70e4a226bf4ae090e75f2963cb72c1`；证据 `results_zmq/m11_p87ba/`。
- **审计**：`M17_P87BA_DIRECT_CPP_CUTOVER_BATCH56_AUDIT.json` **9/9 checks**；48 个 `lib/asn1` 白名单生成文件保持不变。

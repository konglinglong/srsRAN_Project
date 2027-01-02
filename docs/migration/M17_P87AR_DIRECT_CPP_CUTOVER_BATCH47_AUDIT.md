# M17 P87AR Direct C++ Cutover 第四十七批：RU Factories、Channel Precoder Generic、Lower PHY Impl、FAPI Slot Decorator 与 O-DU-Low Impl 内联化

- **cutover 对象**：`ru_ofh_factories.cpp`、`ru_sdr_factories.cpp`、`channel_precoder_generic.cpp`、`lower_phy_impl.cpp`、`message_bufferer_slot_time_notifier_decorator.cpp`、`o_du_low_impl.cpp` 共 **6 个 C++ 对象**退役；方法内联至头文件。
- **直接构建指标**：direct manifest 由 **832 target-sources / 826 objects / 168 archives** 降至 **826 target-sources / 820 C++ objects / 168 archives**（**-6 objects**；累计自 P87 1068→820 = **-248 objects**），combos **67**。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P76–P87AQ 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87AR 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **100% tests passed, 0 tests failed out of 64**、fallback **100% tests passed, 0 tests failed out of 43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ three-way ping 0% loss / TCP **60.7 Mbps** / crc=OK 13270 KO 0、直接 gNB `55735fc4104318633069647f3f96a5a698709831172a3865675e5b37ba67e6d6`；证据 `results_zmq/m11_p87ar/`。
- **审计**：`M17_P87AR_DIRECT_CPP_CUTOVER_BATCH47_AUDIT.json` **9/9 checks**；48 个 `lib/asn1` 白名单生成文件保持不变。

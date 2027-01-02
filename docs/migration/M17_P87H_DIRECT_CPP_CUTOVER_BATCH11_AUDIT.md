# M17 P87H Direct C++ Cutover 第十一批：FAPI Sector/Fastpath Adaptor Impl 内联化

- **cutover 对象**：MAC/PHY FAPI sector fastpath adaptor 与 PHY FAPI fastpath adaptor 共 **3 个 C++ 实现对象**退役；构造/getter/索引断言内联至头文件并保留 `SRSRAN_USE_ZIG_FAPI` 分支。
- **直接构建指标**：direct manifest 由 **1034 target-sources / 1027 objects / 189 archives** 降至 **1031 target-sources / 1024 C++ objects / 189 archives**（**-3 objects**；累计自 P87 1068→1024 = **-44 objects**），combos **65**。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P76–P87G 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87H 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **100% tests passed, 0 tests failed out of 64**、fallback **100% tests passed, 0 tests failed out of 43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ three-way ping 0% loss / TCP **56.4 Mbps** / crc=OK 12812 KO 0、直接 gNB `bc4fd20cead91813930401f4cbc44fc681ee5364af44166a564accc481f039ab`；证据 `results_zmq/m11_p87h/`。
- **审计**：`M17_P87H_DIRECT_CPP_CUTOVER_BATCH11_AUDIT.json` **9/9 checks**；48 个 `lib/asn1` 白名单生成文件保持不变。

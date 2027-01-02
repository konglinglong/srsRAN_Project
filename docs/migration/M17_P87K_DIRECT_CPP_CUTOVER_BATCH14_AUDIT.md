# M17 P87K Direct C++ Cutover 第十四批：NG-U Session Manager 内联化

- **cutover 对象**：`lib/cu_up/ngu_session_manager_impl.cpp` 退役；构造与轮询 `get_next_ngu_gateway()` 内联至头文件并保留 `SRSRAN_USE_ZIG_PROTO` 分支。
- **直接构建指标**：direct manifest 由 **1027 target-sources / 1020 objects / 189 archives** 降至 **1026 target-sources / 1019 C++ objects / 189 archives**（**-1 object**；累计自 P87 1068→1019 = **-49 objects**），combos **65**。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P76–P87J 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87K 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **100% tests passed, 0 tests failed out of 64**、fallback **100% tests passed, 0 tests failed out of 43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ three-way ping 0% loss / TCP **53.6 Mbps** / crc=OK 12322 KO 0、直接 gNB `96867453899cab3908ee226a12e7c63c2b1eee2d0b2b0a58b99c7554cbb5bbd5`；证据 `results_zmq/m11_p87k/`。
- **审计**：`M17_P87K_DIRECT_CPP_CUTOVER_BATCH14_AUDIT.json` **9/9 checks**；48 个 `lib/asn1` 白名单生成文件保持不变。

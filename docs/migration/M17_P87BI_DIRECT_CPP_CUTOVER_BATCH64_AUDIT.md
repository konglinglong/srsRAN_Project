# M17 P87BI Direct C++ Cutover 第六十四批：Dynamic O-DU Factory/Translators、E2 Entity、DMRS Helper、CSI-RS Scheduler 与 Ethernet Transmitter 内联化

- **cutover 对象**：`dynamic_o_du_factory.cpp`、`dynamic_o_du_translators.cpp`、`e2_entity.cpp`、`dmrs_helper.cpp`、`csi_rs_scheduler.cpp`、`ethernet_transmitter_impl.cpp` 共 **6 个 C++ 对象**退役；方法内联至头文件，空的 `srsran_dmrs_helper` 静态库转为 INTERFACE target。
- **直接构建指标**：direct manifest 由 **730 target-sources / 724 objects / 164 archives / 64 combos** 降至 **724 target-sources / 718 C++ objects / 163 archives / 64 combos**（**-6 objects**；累计自 P87 1068→718 = **-350 objects**）。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P76–P87BH 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87BI 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **100% tests passed, 0 tests failed out of 64**、fallback **100% tests passed, 0 tests failed out of 43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ three-way ping 0% loss / TCP **60.9 Mbps** / crc=OK 13405 KO 0、直接 gNB `01e9bc907e903875ca2779eb26d5cf167d038eba48f8a73f09c1c87f5846c2b3`；证据 `results_zmq/m11_p87bi/`。
- **审计**：`M17_P87BI_DIRECT_CPP_CUTOVER_BATCH64_AUDIT.json` **9/9 checks**；48 个 `lib/asn1` 白名单生成文件保持不变。

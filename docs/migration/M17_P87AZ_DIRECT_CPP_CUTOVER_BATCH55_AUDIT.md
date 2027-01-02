# M17 P87AZ Direct C++ Cutover 第五十五批：FAPI Dispatcher、DU Metrics Aggregator、E1 Release、F1AP Converters/Log Helpers 与 Demodulation Mapper 内联化

- **cutover 对象**：`message_bufferer_slot_gateway_task_dispatcher.cpp`、`du_metrics_aggregator_impl.cpp`、`e1_release_procedure.cpp`、`f1ap_asn1_converters.cpp`、`f1ap/log_helpers.cpp`、`demodulation_mapper_impl.cpp` 共 **6 个 C++ 对象**退役；方法内联至头文件（`srsran_f1ap_du_helpers` target 转为 INTERFACE，archives **-1**）。
- **直接构建指标**：direct manifest 由 **784 target-sources / 778 objects / 167 archives / 67 combos** 降至 **778 target-sources / 772 C++ objects / 166 archives / 66 combos**（**-6 objects / -1 archive / -1 combo**；累计自 P87 1068→772 = **-296 objects**）。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P76–P87AY 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87AZ 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **100% tests passed, 0 tests failed out of 64**、fallback **100% tests passed, 0 tests failed out of 43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ three-way ping 0% loss / TCP **57.7 Mbps** / crc=OK 12929 KO 0、直接 gNB `31863f0d3864e1ebcadf0a34b593cb0a51cd56aa4ac7dde8808e517bcced7fb6`；证据 `results_zmq/m11_p87az/`。
- **审计**：`M17_P87AZ_DIRECT_CPP_CUTOVER_BATCH55_AUDIT.json` **9/9 checks**；48 个 `lib/asn1` 白名单生成文件保持不变。

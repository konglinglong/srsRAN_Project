# M17 P87AB Direct C++ Cutover 第三十一批：Priority Task Worker、UE Bearer Manager、NGAP Scheduler/Procedures 与 FAPI Data Logger 内联化

- **cutover 对象**：`priority_task_worker.cpp`、`ue_bearer_manager.cpp`、`ngap_task_scheduler.cpp`、`ngap_dl_ran_status_transfer_procedure.cpp`、`ngap_handover_resource_allocation_procedure.cpp`、`logging_slot_data_notifier_decorator.cpp` 共 **6 个 C++ 对象**退役；方法与辅助函数内联至头文件。
- **直接构建指标**：direct manifest 由 **930 target-sources / 923 objects / 175 archives** 降至 **924 target-sources / 917 C++ objects / 175 archives**（**-6 objects**；累计自 P87 1068→917 = **-151 objects**），combos **67**。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P76–P87AA 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87AB 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **100% tests passed, 0 tests failed out of 64**、fallback **100% tests passed, 0 tests failed out of 43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ three-way ping 0% loss / TCP **58.8 Mbps** / crc=OK 13043 KO 0、直接 gNB `52e179007fe3eafd73ac96e4a44b292b48545822be0161add4df914ed4453484`；证据 `results_zmq/m11_p87ab/`。
- **审计**：`M17_P87AB_DIRECT_CPP_CUTOVER_BATCH31_AUDIT.json` **9/9 checks**；48 个 `lib/asn1` 白名单生成文件保持不变。

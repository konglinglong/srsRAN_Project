# M14 阶段收口审计

- M13 遗留 proxy/fallback-only 文件：**276**
- P27 精分：`{'asn1_codec_or_packer_future_replacement': 12, 'dpdk_pcap_transport_boundary': 8, 'network_gateway_transport_boundary': 7, 'real_logic_candidate': 153, 'ru_du_low_wrapper_boundary': 32, 'support_runtime_boundary': 14, 'thin_factory_or_lifecycle_boundary': 50}`
- **full_repo_manual_migration_closed: false**
- **remaining_real_logic_candidate_count: 131**（P28–P33 已迁移候选文件 22 / 153）
- ASN.1 future replacement：**12**（按策略不进入手工迁移；后续替换为 Zig ASN.1 codec）
- P28–P33 批次审计全部 completed；P7/P8A/P8B/P8D 边界与 ABI 约束保持通过；M12 OFH/M13 阶段审计历史保持。

## P28–P33 迁移批次

| 批次 | 审计 | helper 数 | 候选文件数 | 候选文件 |
|---|---|---:|---:|---|
| P28 | `M11_P28_DUHIGH_RESOURCE_AUDIT.json` | 3 | 2 | lib/du/du_high/du_manager/ran_resource_management/du_srs_resource_manager.cpp<br>lib/du/du_high/du_manager/ran_resource_management/ra_resource_manager.cpp |
| P29 | `M11_P29_DUHIGH_CLOCK_TESTMODE_AUDIT.json` | 3 | 1 | lib/du/du_high/test_mode/mac_test_mode_ue_repository.cpp |
| P30 | `M11_P30_E2SM_E2_AUDIT.json` | 10 | 6 | lib/e2/e2sm/e2sm_ccc/e2sm_ccc_control_action_du_executor.cpp<br>lib/e2/e2sm/e2sm_ccc/e2sm_ccc_control_service_impl.cpp<br>lib/e2/e2sm/e2sm_ccc/e2sm_ccc_impl.cpp<br>lib/e2/e2sm/e2sm_kpm/e2sm_kpm_impl.cpp<br>lib/e2/e2sm/e2sm_rc/e2sm_rc_control_action_du_executor.cpp<br>lib/e2/e2sm/e2sm_rc/e2sm_rc_control_service_impl.cpp |
| P31 | `M11_P31_F1AP_DU_CUCP_AUDIT.json` | 5 | 4 | lib/f1ap/cu_cp/procedures/f1_removal_procedure.cpp<br>lib/f1ap/cu_cp/procedures/f1ap_stop_procedure.cpp<br>lib/f1ap/du/f1ap_du_connection_handler.cpp<br>lib/f1ap/du/ue_context/f1c_du_bearer_impl.cpp |
| P32 | `M11_P32_SECURITY_MAC_CTRL_AUDIT.json` | 10 | 6 | lib/mac/mac_ctrl/mac_controller.cpp<br>lib/mac/mac_ctrl/ue_creation_procedure.cpp<br>lib/mac/mac_ctrl/ue_reconfiguration_procedure.cpp<br>lib/mac/mac_sched/srsran_scheduler_adapter.cpp<br>lib/security/integrity_engine_generic.cpp<br>lib/security/zuc.cpp |
| P33 | `M11_P33_REMAINING_PROTOCOL_AUDIT.json` | 6 | 3 | lib/du/du_high/test_mode/f1ap_test_mode_adapter.cpp<br>lib/du/du_update_config_helpers.cpp<br>lib/ngap/metrics/ngap_metrics_aggregator.cpp |

## 剩余手工真实逻辑候选按模块 Top 30

| 模块 | remaining real candidates |
|---|---:|
| lib/du/du_high/du_manager | 25 |
| lib/cu_cp/routines/mobility | 5 |
| lib/e1ap/cu_cp/procedures | 3 |
| lib/f1ap/du/ue_context | 3 |
| lib/du/du_high/test_mode | 2 |
| lib/e2/e2sm/e2sm_rc | 2 |
| lib/f1ap/cu_cp/ue_context | 2 |
| lib/cu_cp/cu_configurator_impl.cpp | 1 |
| lib/cu_cp/cu_cp_controller/amf_connection_manager.cpp | 1 |
| lib/cu_cp/cu_cp_controller/cu_cp_controller.cpp | 1 |
| lib/cu_cp/cu_cp_controller/cu_up_connection_manager.cpp | 1 |
| lib/cu_cp/cu_cp_controller/du_connection_manager.cpp | 1 |
| lib/cu_cp/cu_cp_executor_mapper.cpp | 1 |
| lib/cu_cp/cu_cp_impl.cpp | 1 |
| lib/cu_cp/cu_up_processor/cu_up_processor_impl.cpp | 1 |
| lib/cu_cp/cu_up_processor/cu_up_processor_repository.cpp | 1 |
| lib/cu_cp/du_processor/du_processor_repository.cpp | 1 |
| lib/cu_cp/metrics_handler/metrics_handler_impl.cpp | 1 |
| lib/cu_cp/mobility_manager/metrics | 1 |
| lib/cu_cp/mobility_manager/mobility_manager_impl.cpp | 1 |
| lib/cu_cp/ngap_repository.cpp | 1 |
| lib/cu_cp/o_cu_cp_impl.cpp | 1 |
| lib/cu_cp/routines/amf_connection_loss_routine.cpp | 1 |
| lib/cu_cp/routines/amf_connection_removal_routine.cpp | 1 |
| lib/cu_cp/routines/ue_removal_routine.cpp | 1 |
| lib/cu_cp/routines/ue_transaction_info_release_routine.cpp | 1 |
| lib/cu_cp/task_schedulers/ngap_task_scheduler.cpp | 1 |
| lib/cu_cp/ue_manager/cu_cp_ue_impl.cpp | 1 |
| lib/cu_cp/ue_manager/ue_task_scheduler_impl.cpp | 1 |
| lib/cu_cp/ue_security_manager/ue_security_manager_impl.cpp | 1 |

## 结论与后续
- M14 P27–P34 阶段任务已完成：完成 backlog 精分与 6 个迁移批次，并形成全仓闭包审计；但仍有剩余非 ASN.1 手工真实逻辑候选（主要是边界收敛与协议/控制面文件），不能宣称全仓手工真实逻辑迁移完成。
- **ASN.1 策略**：`lib/asn1`/`include/srsran/asn1` 的 ASN.1 codec、生成代码与 packer/converters（12 项）不手工重写，单列为未来 Zig ASN.1 codec 替换项。
- 按既有政策，P34 仍为中间迭代，不触发最终双 B210 长稳；ZeroMQ 作为每批 RF smoke。待剩余手工真实逻辑 backlog 清零后再安排最终双 B210 32 分钟长稳并归档。
- 本轮门禁：Zig 331/331、`zig build test` 196/196、M11 CTest 307/307、fallback 153/153、32/32 配置矩阵、aarch64/native rc=0/0、ZeroMQ TCP 53.4 Mbps; crc=OK 12355 / KO 0、直接 gNB `8648f3e791b71b6820b9948ce82cd9adf28c8e6c9f680146e1b57d5d52a47dfa`。

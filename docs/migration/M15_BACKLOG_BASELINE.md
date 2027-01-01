# M15 P35 残余 backlog 精分基线

- 来源：`M14_CLOSURE_AUDIT` 剩余手工真实逻辑候选 **131**
- 本次精分：`{'manual_real_logic_target': 93, 'boundary_reclassified': 37, 'migrated_in_p35': 1}`
- P35 迁移：`['lib/security/s3g.cpp']`
- 剩余手工真实逻辑目标：**93**
- 重新归类 boundary：**37**
- ASN.1 future replacement：**12**（继续不手工迁移）

## Boundary 重新归类明细

| 文件 | 分类 | 原因 |
|---|---|---|
| `lib/cu_cp/task_schedulers/ngap_task_scheduler.cpp` | thin_factory_or_lifecycle_boundary | task scheduler lifecycle wrapper |
| `lib/cu_cp/ue_manager/ue_task_scheduler_impl.cpp` | thin_factory_or_lifecycle_boundary | UE task scheduler lifecycle wrapper |
| `lib/e1ap/common/log_helpers.cpp` | asn1_log_formatting_boundary | ASN.1 PDU logging formatter |
| `lib/e2/common/e2_cu_metrics_connector.cpp` | thin_factory_or_lifecycle_boundary | null-check metrics forwarding adapter |
| `lib/e2/common/e2_du_metrics_connector.cpp` | thin_factory_or_lifecycle_boundary | null-check metrics forwarding adapter |
| `lib/e2/common/e2_entity.cpp` | thin_factory_or_lifecycle_boundary | E2 entity wiring/lifecycle factory |
| `lib/e2/procedures/e2_connection_update_procedure.cpp` | error_stub_boundary | E2 connection update always-failure stub |
| `lib/f1ap/cu_cp/ue_context/ue_ul_bearer_manager.cpp` | thin_factory_or_lifecycle_boundary | UL bearer handler container wiring |
| `lib/f1ap/du/f1ap_du_metrics_collector_impl.cpp` | support_runtime_boundary | simple enabled-flag metrics counter |
| `lib/f1ap/du/procedures/f1ap_du_positioning_procedures.cpp` | error_stub_boundary | enterprise-only positioning error stub |
| `lib/f1ap/du/ue_context/f1ap_du_ue.cpp` | thin_factory_or_lifecycle_boundary | single coroutine dispatch wrapper |
| `lib/f1ap/du/ue_context/ue_bearer_manager.cpp` | thin_factory_or_lifecycle_boundary | bearer handler container wiring |
| `lib/f1ap/log_helpers.cpp` | asn1_log_formatting_boundary | ASN.1 PDU logging formatter |
| `lib/gtpu/gtpu_gateway.cpp` | network_gateway_transport_boundary | GTP-U transport gateway boundary |
| `lib/mac/mac_ctrl/mac_ue_removal_procedure.cpp` | thin_factory_or_lifecycle_boundary | coroutine removal sequence wrapper |
| `lib/mac/mac_impl.cpp` | thin_factory_or_lifecycle_boundary | MAC object wiring/lifecycle factory |
| `lib/mac/mac_sched/positioning_handler.cpp` | error_stub_boundary | enterprise-disabled positioning stub |
| `lib/ngap/log_helpers.cpp` | asn1_log_formatting_boundary | ASN.1 PDU logging formatter |
| `lib/nrppa/nrppa_dummy_impl.cpp` | error_stub_boundary | NRPPA dummy implementation stub |
| `lib/radio/uhd/radio_uhd_impl.cpp` | radio_driver_transport_boundary | UHD driver boundary |
| `lib/radio/uhd/radio_uhd_rx_stream.cpp` | radio_driver_transport_boundary | UHD RX stream boundary |
| `lib/radio/uhd/radio_uhd_tx_stream.cpp` | radio_driver_transport_boundary | UHD TX stream boundary |
| `lib/radio/zmq/radio_session_zmq_impl.cpp` | radio_driver_transport_boundary | ZMQ radio session boundary |
| `lib/radio/zmq/radio_zmq_tx_stream.cpp` | radio_driver_transport_boundary | ZMQ radio TX stream boundary |
| `lib/rohc/rohc_lib/rohc_lib_engine.cpp` | third_party_rohc_adapter_boundary | third-party ROHC engine adapter |
| `lib/rohc/rohc_support.cpp` | third_party_rohc_adapter_boundary | third-party ROHC support adapter |
| `lib/security/ciphering_engine_nea1.cpp` | thin_crypto_engine_adapter | thin engine adapter over security_nea1 -> Zig SNOW3G backend |
| `lib/security/ciphering_engine_nea3.cpp` | thin_crypto_engine_adapter | thin engine adapter over security_nea3 -> Zig ZUC backend |
| `lib/support/backtrace.cpp` | support_runtime_boundary | OS/backtrace runtime boundary |
| `lib/support/cpu_architecture_info.cpp` | support_runtime_boundary | CPU architecture runtime boundary |
| `lib/support/network/io_timer_source.cpp` | support_runtime_boundary | OS timer fd/network runtime boundary |
| `lib/support/synchronization/futex_util.cpp` | support_runtime_boundary | OS futex runtime boundary |
| `lib/support/sysinfo.cpp` | support_runtime_boundary | OS sysinfo/governor runtime boundary |
| `lib/support/tracing/event_tracing.cpp` | support_runtime_boundary | tracing runtime boundary |
| `lib/support/tracing/resource_usage.cpp` | support_runtime_boundary | OS resource usage runtime boundary |
| `lib/support/versioning/build_info.cpp` | support_runtime_boundary | build metadata boundary |
| `lib/support/versioning/version.cpp` | support_runtime_boundary | version metadata boundary |

## 后续手工真实逻辑目标（93）

- `lib/cu_cp/cu_configurator_impl.cpp`
- `lib/cu_cp/cu_cp_controller/amf_connection_manager.cpp`
- `lib/cu_cp/cu_cp_controller/cu_cp_controller.cpp`
- `lib/cu_cp/cu_cp_controller/cu_up_connection_manager.cpp`
- `lib/cu_cp/cu_cp_controller/du_connection_manager.cpp`
- `lib/cu_cp/cu_cp_executor_mapper.cpp`
- `lib/cu_cp/cu_cp_impl.cpp`
- `lib/cu_cp/cu_up_processor/cu_up_processor_impl.cpp`
- `lib/cu_cp/cu_up_processor/cu_up_processor_repository.cpp`
- `lib/cu_cp/du_processor/du_processor_repository.cpp`
- `lib/cu_cp/metrics_handler/metrics_handler_impl.cpp`
- `lib/cu_cp/mobility_manager/metrics/mobility_manager_metrics_aggregator.cpp`
- `lib/cu_cp/mobility_manager/mobility_manager_impl.cpp`
- `lib/cu_cp/ngap_repository.cpp`
- `lib/cu_cp/o_cu_cp_impl.cpp`
- `lib/cu_cp/routines/amf_connection_loss_routine.cpp`
- `lib/cu_cp/routines/amf_connection_removal_routine.cpp`
- `lib/cu_cp/routines/mobility/handover_reconfiguration_routine.cpp`
- `lib/cu_cp/routines/mobility/inter_cu_handover_execution_target_routine.cpp`
- `lib/cu_cp/routines/mobility/inter_cu_handover_source_routine.cpp`
- `lib/cu_cp/routines/mobility/inter_cu_handover_target_routine.cpp`
- `lib/cu_cp/routines/mobility/intra_cu_handover_target_routine.cpp`
- `lib/cu_cp/routines/ue_removal_routine.cpp`
- `lib/cu_cp/routines/ue_transaction_info_release_routine.cpp`
- `lib/cu_cp/ue_manager/cu_cp_ue_impl.cpp`
- `lib/cu_cp/ue_security_manager/ue_security_manager_impl.cpp`
- `lib/cu_cp/up_resource_manager/up_resource_manager_impl.cpp`
- `lib/cu_up/cu_up_executor_mapper.cpp`
- `lib/cu_up/cu_up_impl.cpp`
- `lib/cu_up/o_cu_up_impl.cpp`
- `lib/cu_up/routines/cu_up_test_mode_routines.cpp`
- `lib/du/du_high/du_high_executor_mapper.cpp`
- `lib/du/du_high/du_high_impl.cpp`
- `lib/du/du_high/du_manager/converters/f1ap_configuration_helpers.cpp`
- `lib/du/du_high/du_manager/converters/rlc_config_helpers.cpp`
- `lib/du/du_high/du_manager/converters/scheduler_configuration_helpers.cpp`
- `lib/du/du_high/du_manager/du_cell_manager.cpp`
- `lib/du/du_high/du_manager/du_manager_impl.cpp`
- `lib/du/du_high/du_manager/du_metrics_aggregator_impl.cpp`
- `lib/du/du_high/du_manager/du_ue/du_bearer.cpp`
- `lib/du/du_high/du_manager/du_ue/du_ue_adapters.cpp`
- `lib/du/du_high/du_manager/du_ue/du_ue_controller_impl.cpp`
- `lib/du/du_high/du_manager/du_ue/du_ue_manager.cpp`
- `lib/du/du_high/du_manager/procedures/cu_configuration_procedure.cpp`
- `lib/du/du_high/du_manager/procedures/du_cell_stop_procedure.cpp`
- `lib/du/du_high/du_manager/procedures/du_mac_si_pdu_update_procedure.cpp`
- `lib/du/du_high/du_manager/procedures/du_param_config_procedure.cpp`
- `lib/du/du_high/du_manager/procedures/du_setup_procedure.cpp`
- `lib/du/du_high/du_manager/procedures/du_stop_procedure.cpp`
- `lib/du/du_high/du_manager/procedures/du_ue_reset_procedure.cpp`
- `lib/du/du_high/du_manager/procedures/du_ue_ric_configuration_procedure.cpp`
- `lib/du/du_high/du_manager/procedures/f1c_disconnection_handling_procedure.cpp`
- `lib/du/du_high/du_manager/procedures/ue_configuration_procedure.cpp`
- `lib/du/du_high/du_manager/procedures/ue_creation_procedure.cpp`
- `lib/du/du_high/du_manager/procedures/ue_deletion_procedure.cpp`
- `lib/du/du_high/du_manager/ran_resource_management/du_meas_config_manager.cpp`
- `lib/du/du_high/du_manager/ran_resource_management/du_ran_resource_manager_impl.cpp`
- `lib/du/du_high/du_manager/ran_resource_management/ue_capability_manager.cpp`
- `lib/du/du_high/o_du_high_impl.cpp`
- `lib/du/du_high/o_du_high_metrics_notifier_proxy.cpp`
- `lib/du/du_high/test_mode/mac_test_mode_adapter.cpp`
- `lib/du/du_high/test_mode/mac_test_mode_helpers.cpp`
- `lib/du/o_du_impl.cpp`
- `lib/e1ap/cu_cp/procedures/bearer_context_release_procedure.cpp`
- `lib/e1ap/cu_cp/procedures/e1_release_procedure.cpp`
- `lib/e1ap/cu_cp/procedures/e1ap_stop_procedure.cpp`
- `lib/e1ap/cu_up/e1ap_cu_up_connection_handler.cpp`
- `lib/e1ap/cu_up/procedures/bearer_context_release_procedure.cpp`
- `lib/e2/common/e2_connection_handler.cpp`
- `lib/e2/common/e2_impl.cpp`
- `lib/e2/e2sm/e2sm_manager.cpp`
- `lib/e2/e2sm/e2sm_rc/e2sm_rc_control_action_cu_executor.cpp`
- `lib/e2/e2sm/e2sm_rc/e2sm_rc_impl.cpp`
- `lib/e2/procedures/e2_subscription_delete_procedure.cpp`
- `lib/e2/procedures/e2_subscription_setup_procedure.cpp`
- `lib/f1ap/cu_cp/ue_context/f1ap_cu_ue_context.cpp`
- `lib/f1ap/du/ue_context/f1ap_du_ue_config_update.cpp`
- `lib/f1u/cu_up/split_connector/f1u_split_connector.cpp`
- `lib/f1u/du/split_connector/f1u_split_connector.cpp`
- `lib/f1u/local_connector/f1u_local_connector.cpp`
- `lib/f1u/split_connector/f1u_session_manager_impl.cpp`
- `lib/ngap/ngap_connection_handler.cpp`
- `lib/ngap/procedures/ngap_dl_nas_message_transfer_procedure.cpp`
- `lib/ngap/procedures/ngap_dl_ran_status_transfer_procedure.cpp`
- `lib/ngap/procedures/ngap_handover_preparation_procedure.cpp`
- `lib/ngap/procedures/ngap_handover_resource_allocation_procedure.cpp`
- `lib/ngap/procedures/ngap_pdu_session_resource_release_procedure.cpp`
- `lib/rrc/metrics/rrc_du_metrics_aggregator.cpp`
- `lib/rrc/rrc_du_impl.cpp`
- `lib/rrc/ue/rrc_ue_context.cpp`
- `lib/rrc/ue/rrc_ue_helpers.cpp`
- `lib/rrc/ue/rrc_ue_message_handlers.cpp`
- `lib/rrc/ue/rrc_ue_message_senders.cpp`

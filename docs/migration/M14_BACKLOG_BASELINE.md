# M14 P27 backlog 精分与 ASN.1 策略基线

- M13 proxy backlog 总数：**276**
- 分类统计：`{'real_logic_candidate': 153, 'thin_factory_or_lifecycle_boundary': 50, 'asn1_codec_or_packer_future_replacement': 12, 'ru_du_low_wrapper_boundary': 32, 'network_gateway_transport_boundary': 7, 'dpdk_pcap_transport_boundary': 8, 'support_runtime_boundary': 14}`
- **ASN.1 策略**：ASN.1 编解码库/packer/生成代码不用 Zig 手工重写，后续直接替换为 Zig 实现的 ASN.1 编解码库。
- ASN.1 未来替换项：**12** 个 proxy 文件（另有 `lib/asn1` 48 个生成文件白名单）
- M14 非 ASN.1 真实逻辑候选：**153**

## ASN.1 未来替换项

- `lib/du/du_high/du_manager/converters/asn1_csi_meas_config_helpers.cpp`
- `lib/du/du_high/du_manager/converters/asn1_ntn_config_helpers.cpp`
- `lib/du/du_high/du_manager/converters/asn1_rrc_config_helpers.cpp`
- `lib/du/du_high/du_manager/converters/asn1_sys_info_packer.cpp`
- `lib/e1ap/common/e1ap_asn1_packer.cpp`
- `lib/e2/e2sm/e2sm_ccc/e2sm_ccc_asn1_packer.cpp`
- `lib/e2/e2sm/e2sm_kpm/e2sm_kpm_asn1_packer.cpp`
- `lib/e2/e2sm/e2sm_rc/e2sm_rc_asn1_packer.cpp`
- `lib/f1ap/du/f1ap_asn1_converters.cpp`
- `lib/f1ap/f1ap_asn1_packer.cpp`
- `lib/ngap/ngap_asn1_packer.cpp`
- `lib/ngap/ngap_asn1_utils.cpp`

## 真实逻辑候选 Top 40（按行数）

| 文件 | 行数 |
|---|---:|
| `lib/cu_cp/cu_cp_impl.cpp` | 1087 |
| `lib/rrc/ue/rrc_ue_message_handlers.cpp` | 792 |
| `lib/du/du_high/test_mode/mac_test_mode_adapter.cpp` | 655 |
| `lib/du/du_high/du_manager/ran_resource_management/ue_capability_manager.cpp` | 646 |
| `lib/support/tracing/event_tracing.cpp` | 597 |
| `lib/security/s3g.cpp` | 574 |
| `lib/radio/uhd/radio_uhd_impl.cpp` | 562 |
| `lib/du/du_high/du_manager/procedures/ue_configuration_procedure.cpp` | 507 |
| `lib/du/du_high/du_high_executor_mapper.cpp` | 482 |
| `lib/mac/mac_sched/srsran_scheduler_adapter.cpp` | 435 |
| `lib/f1ap/du/ue_context/f1c_du_bearer_impl.cpp` | 414 |
| `lib/du/du_high/du_manager/ran_resource_management/du_srs_resource_manager.cpp` | 399 |
| `lib/du/du_high/du_manager/du_ue/du_ue_controller_impl.cpp` | 386 |
| `lib/radio/uhd/radio_uhd_tx_stream.cpp` | 371 |
| `lib/cu_up/cu_up_executor_mapper.cpp` | 331 |
| `lib/du/du_high/test_mode/f1ap_test_mode_adapter.cpp` | 328 |
| `lib/du/du_high/du_manager/ran_resource_management/du_ran_resource_manager_impl.cpp` | 327 |
| `lib/e2/e2sm/e2sm_ccc/e2sm_ccc_control_action_du_executor.cpp` | 321 |
| `lib/du/du_high/du_manager/procedures/ue_creation_procedure.cpp` | 307 |
| `lib/cu_up/cu_up_impl.cpp` | 306 |
| `lib/du/du_high/du_manager/du_ue/du_ue_manager.cpp` | 301 |
| `lib/du/du_high/du_manager/du_cell_manager.cpp` | 299 |
| `lib/e2/e2sm/e2sm_rc/e2sm_rc_control_action_du_executor.cpp` | 299 |
| `lib/du/du_high/du_manager/du_manager_impl.cpp` | 295 |
| `lib/du/du_high/test_mode/mac_test_mode_helpers.cpp` | 295 |
| `lib/e2/e2sm/e2sm_rc/e2sm_rc_control_service_impl.cpp` | 291 |
| `lib/f1u/cu_up/split_connector/f1u_split_connector.cpp` | 290 |
| `lib/support/cpu_architecture_info.cpp` | 289 |
| `lib/e2/common/e2_impl.cpp` | 287 |
| `lib/e2/e2sm/e2sm_kpm/e2sm_kpm_impl.cpp` | 282 |
| `lib/rrc/rrc_du_impl.cpp` | 282 |
| `lib/cu_cp/up_resource_manager/up_resource_manager_impl.cpp` | 264 |
| `lib/security/zuc.cpp` | 261 |
| `lib/cu_cp/cu_cp_controller/du_connection_manager.cpp` | 256 |
| `lib/cu_cp/cu_cp_controller/cu_up_connection_manager.cpp` | 255 |
| `lib/du/du_high/du_manager/du_ue/du_bearer.cpp` | 237 |
| `lib/du/du_update_config_helpers.cpp` | 231 |
| `lib/e2/e2sm/e2sm_rc/e2sm_rc_control_action_cu_executor.cpp` | 231 |
| `lib/du/du_high/du_manager/procedures/du_setup_procedure.cpp` | 229 |
| `lib/radio/uhd/radio_uhd_rx_stream.cpp` | 209 |

# M11 覆盖率与缺口人工评审

- 日期：2026-12-31
- 范围：`zig/apps`（CPU affinity 解析、RU OFH 应用配置校验/时序转换/MAC 解析、DU low/SDR RU/CU-UP/Split 6 O-DU low/CU-CP AMF/mobility/QoS(PDCP/RLC)、DU-high cell/SRB/QoS RLC/TDD/SIB/slicing/test-mode/PRACH/NTN/cell aggregation/base-cell/ARFCN-band/PDCCH/PUCCH early/resource computation/CORESET#0 配置校验、gNB slice 自动推导、应用资源指标、信号处理状态机及注册、生命周期/cmdline）、`zig build gnb` 无 CMake 直接构建驱动
- 结论：P0–P8d 收口完成；lib+apps 1095 个自研 `.cpp` 全部含 `SRSRAN_USE_ZIG_*` 分支与 `#else` OFF fallback，48 个 `lib/asn1` 生成文件列入白名单（`unbranched_self_developed=0`），最终白名单与 ABI/第三方边界审计通过；`zig build gnb` 已不调用 CMake；最终门禁与双 B210 32 分钟长稳通过。

## 1. 已有验证（提交 `13669a3`、`7f92e59`、`0b6d964`、`1d4a537`、`d2765a2`、`5463fef`、`9d539f4`、`5968a0b`、`53d0ec9`、`87f9690`、`686dd24`、`f54f536`、`9faf8a8`、`7d871bb`、`9d1a411`、`d553b1a`、`ebea6de`、`9db3f1b`、`5d2217d`、`dbc67cd`、`805f624`、`3438b16`、`725e124`、`3a1e3f3`、`b99c76d`、`152449e`、`6598314`、`9b03a6e`、`d0d1407`、`6d9e7e7`、`550bde2`、`355ce8a`、`ef4a80b`、`535ad45`、`6889893`、`52e4b71`、`9917d51`、`1c5d625`、`b88d9c5`、`379d867`、`3adfdaf`、`adf41e3`、`53b9695`、`48ebe70`、`c7dc77c`、`97f5ef5`、`c8e4b5b`、`90d8a98`、`bba56d3`、`3fa9338`、`5b84571`、`e8410a6`、`5229398`、`df9eb84`、`d2d9d33`、`340ffc6`、`c5aa19d`、`75379da`、`db07454`、`afdccd8`、`cf640ef`、`c6cef72`、`86b2dd9`、`2e9d919`、`6baea3a`、`681c8ac`、`cdfa7d1`、`6771134`、`550cb54`、`acc26f0`、`e4a4c7a`、`a899ca7`、`6936c27`、`e4e2a9d`、`c7523fc`、`78e6768`、`229e8e4`、`3b71138`、`0fc6b5e`）

- Zig 测试声明 **304/304**（原有 208 + `apps_tests.zig` 29 个测试组覆盖 57 个 apps 导出 + `config_tests.zig` 安全算法偏好列转换测试 + `up_tests.zig` PSUP/GTP-U header/IE 编解码测试 + `ran_tests.zig` TDD/PDCCH/SCH/SRS/VRB/PTRS/Type0-CSS/CORESET/SRS-info/SearchSpace0/CSI-report/PUSCH-antenna/PRACH-preamble/PDSCH-antenna/UCI-part2/DRX/E1AP-cause/F1AP-cause/NGAP-cause/PRACH-helper/CSI-PUXCH/PRACH-TDD/CSI-PUCCH-size/CSI-PUSCH-size/CSI-PUXCH-unpack/CSI-PUCCH-validate/unpack/PRECODING/PRACH-config/PUSCH-TPMI/DMRS-MASK/PRBS-TBS/PUCCH-DEFAULT/CSI-SLOT/PDCCH-AL/PDSCH-TD/PUSCH-TD/PUCCH-GB/RBG-PRB/MAC-LC-PBR/MAC-RAR/MAC-UL-SUBPDU/MAC-DL-SCH/RAN-ABI-LAYOUT/MAC-ABI-LAYOUT 测试）；
- `./scripts/zig-fast.sh build test-fast`：Debug 与 ReleaseSafe 均 exit 0；
- `./scripts/zig-fast.sh build test`：196/196 通过；
- M11 CTest（Zig ON）：**307/307** 通过（含既有 affinity/RU OFH app oracle 6 项、`du_low_and_ru_sdr_config_validator_test` 14 项（含 `du_low_config_translator_app_test` 2 项）、`cu_up_and_split6_config_validator_test` 5 项、`cu_cp_config_validator_app_test` 11 项、`du_high_config_validator_app_test` 15 项、`du_high_config_translator_app_test` 5 项、`tdd_ul_dl_config_test` 3 项、`cce_to_prb_mapping_test` 3 项、`gtpu_test` 3 项、`sch_segmentation_test` 1 项、`srs_bandwidth_configuration_test` 1 项、`gtpu_ie_test` 4 项、`vrb_to_prb_test` 1 项、`ptrs_pattern_test` 2 项、`pdcch_type0_css_occasions_test` 3 项、`pdcch_type0_css_coreset_config_test` 1 项、`srs_information_test` 2 项、`search_space_test` 2 项、`csi_report_config_helpers_test` 3 项、`pusch_antenna_port_mapping_test` 2 项、`prach_preamble_information_test` 2 项、`pdsch_antenna_port_mapping_test` 2 项、`uci_part2_size_calculator_test` 1 项（3 个 GTest 用例）、`uci_part2_size_calculator_zig_oracle_test` 2 项、`drx_config_test` 4 项、`e1ap_cause_converters_test` 2 项、`f1ap_cause_converters_test` 2 项、`ngap_cause_converters_test` 2 项、`precoding_codebooks_test` 4 项、`prach_configuration_lookup_test` 2 项、`pusch_tpmi_select_test` 1 项（288 个 GTest vector 用例）、`pusch_dmrs_symbol_mask_test` 1 项（80 个 GTest 用例）、`pdsch_dmrs_symbol_mask_test` 1 项（384 个 GTest 用例）、`prbs_calculator_test` 1 项（1250 个 GTest 用例）、`pucch_default_resource_test` 1 项（33 个 GTest 用例）、`csi_helpers_test` 1 项（2 个 GTest 用例）、`pdcch_aggregation_level_calculator_test` 1 项（6 个 GTest 用例）、`pdsch_default_time_allocation_test` 1 项（64 个 GTest 用例）、`pusch_default_time_allocation_test` 1 项（128 个 GTest 用例）、`pucch_guardbands_test` 1 项（1 个 GTest 用例）、`vrb_alloc_test` 1 项（2 个 GTest 用例）、`mac_pbr_lc_helpers_test` 1 项（2 个 GTest 用例）、`mac_rar_encoder_helpers_test` 1 项（2 个 GTest 用例）、`mac_ul_subpdu_parse_helpers_test` 1 项（2 个 GTest 用例）、`mac_dl_sch_pdu_helpers_test` 1 项（3 个 GTest 用例）、`ConfigTranslatorsAppTest` 1 项（2 个 GTest 用例）、`csi_report_on_puxch_helpers_zig_test` 2 项、`prach_helper_test` 6 项、`csi_report_on_pucch_helpers_zig_test` 7 项、`csi_report_on_pusch_helpers_zig_test` 2 项、`csi_report_on_puxch_unpack_zig_test` 3 项；另有 `psup_packing_test` 6/6 在 Zig ON/fallback 均通过、`du_high_scheduler_cell_metrics_consumer_stdout_test` 及 M10 159 项回归）；
- fallback（全 `ENABLE_ZIG_*=OFF` 含 `ENABLE_ZIG_APPS=OFF`）：受影响目标（含新增 `srsran_o_du_low_unit_helpers`、`srsran_split_8_app_unit_helpers`、`srsran_cu_up_app_unit`、`srsran_flexible_o_du_low_split_6`、`srsran_cu_cp_app_unit`、`srsran_du_high_unit_helpers`、`gnb` 与新测试）构建通过，app 相关测试 **56/56** 通过（合计 PSUP/TDD/CCE/GTP-U/GTP-IE/SCH/SRS/VRB/PTRS/Type0-CSS/CORESET/SRS-info/SearchSpace0/CSI-report/PUSCH-antenna/PRACH-preamble/PDSCH-antenna/UCI-part2/DRX/E1AP-cause/F1AP-cause/NGAP-cause/PRACH-helper/CSI-PUXCH/PRACH-TDD/CSI-PUCCH-size/CSI-PUSCH-size/CSI-PUXCH-unpack/CSI-PUCCH-validate/unpack/PRECODING/PRACH-config/PUSCH-TPMI/DMRS-MASK/PRBS-TBS/PUCCH-DEFAULT/CSI-SLOT/PDCCH-AL/PDSCH-TD/PUSCH-TD/PUCCH-GB/RBG-PRB/MAC-LC-PBR/MAC-RAR/MAC-UL-SUBPDU/MAC-DL-SCH/ConfigTranslators fallback **153/153**，另有 `asn1_cause_conversion_test` 6/6、`precoding_matrix_table_generator` 7/7、`prach_configuration_test` 1/1、`pusch_tpmi_select_test` 288/288、DMRS symbol mask 464/464（80+384）、`prbs_calculator_test` 1250/1250、`pucch_default_resource_test` 33/33、`csi_helpers_test` 2/2、`pdcch_aggregation_level_calculator_test` 6/6、`pdsch_default_time_allocation_test` 64/64、`pusch_default_time_allocation_test` 128/128、`pucch_guardbands_test` 1/1、`vrb_alloc_test` 2/2、`mac_pbr_lc_helpers_test` 2/2、`mac_rar_encoder_helpers_test` 2/2、既有 `csi_report_on_pucch_helpers_test`/`csi_report_on_pusch_helpers_test` 270/270 与 `CsiReportPucchValidator` 7/7 回归通过）；
- 配置兼容：直接构建 `zig-out/bin/gnb` 与 fallback 的 `gnb` 对 32 个配置文件 `--dryrun` 的退出码与输出完全一致（32/32，`results_zmq/m11_p7/config_matrix.txt`）；
- 信号分发驱动测试：SIGTERM 回调分发成功；GCC/ASAN 早期 app 测试 2/2 rc=0（未重跑本轮新增纯标量 oracle 的 sanitizer）；
- `zig build gnb`：不调用 CMake，直接编译 1060 个 C++ 对象（192 个归档）并链接 Zig 库，exit 0；二进制 sha256 `7324fba6...`；
- `./scripts/zig-fast.sh build -Dcmake=false -Dtarget=aarch64-linux-gnu`：exit 0；
- ZeroMQ `results_zmq/m11_p7/zmq/` 通过（crc=OK 12331、KO 0、TCP 53.7 Mbps、三向 ping 0% 丢包）；
- 历史双 B210 32 分钟长稳 `results_b210_m11_stability_13669a3/`（`13669a3` 切片）通过；后续中间迭代按策略不重跑。

## 2. 分支评审表

| 范围 | 风险 | 说明与处置 |
|---|---|---|
| CPU affinity 解析 | 低 | 列表/区间、可用 CPU 位图、整数解析与错误 token/区间语义迁入 Zig；`worker_manager_cpu_affinity_test` 在 Zig ON/fallback 均通过；配置解析沿用原 `parse_affinity_mask` 接口。 |
| RU OFH 应用配置校验 | 低 | 时序窗口、端口数/重复端口、scaling 区间、cell/affinity 数量与 DPDK EAL 参数检查迁入 Zig，C++ 保留原诊断文本与顺序；5 项 C++ 测试在 Zig ON/fallback 均通过；M10 RU OFH 库级 validator 与 M11 应用层 validator 分层保留。 |
| RU OFH 时序转换与 MAC 解析 | 低 | floor/ceil 符号换算与 6 字段 TX 窗口映射迁入 Zig；MAC 解析兼容大小写/1–2 位十六进制；Zig 单测覆盖边界与非法输入；gNB dryrun 32/32 输出一致验证集成路径。 |
| DU low / SDR RU 配置校验（`0b6d964`） | 低 | IQ dump port、PUSCH SINR/解码迭代、并发度边界、PDSCH processor 类型、SDR affinities/采样率/PRACH CP 候选采样率/爬升/throttling/ZMQ/幅度/带宽检查迁入 Zig；C++ 仅组装 POD 参数与打印原诊断；新增 12 项 C++ oracle 在 Zig ON/fallback 均通过；PRACH detector 校验继续复用既有 `zig/phy` 路径。 |
| CU-UP / Split 6 O-DU low 配置校验（`d2765a2`） | 低 | CU-UP QoS RLC mode、trace 与 tracing 依赖、attach-detach/re-establish 测试周期互斥、Split 6 SDR ZMQ driver 禁用判定迁入 Zig；C++ 仅组装 POD 数组/variant 投影并打印原诊断；新增 5 项 C++ oracle（4 cu_up + 1 split6）在 Zig ON/fallback 均通过。 |
| CU-CP AMF / mobility 配置校验（`5463fef`） | 中 | AMF IP 非空、TA/PLMN 唯一性与 slice list 非空；mobility report config 唯一/事件 A1-A6 字段、cell 唯一/SSB 范围、periodic report、external/local optional 字段集合、neighbor periodic/完整性迁入 Zig；C++ 扁平化嵌套配置并按索引打印原诊断；新增 5 项 C++ oracle 在 Zig ON/fallback 均通过。 |
| CU-CP QoS / PDCP / RLC 配置校验（`9d539f4`） | 中 | PDCP SN/status/t-Reordering 值表/infinity 告警/out-of-order；RLC AM/UM mode、SN、timer/PollPDU/PollBytes/max retx/statusProhibit/max_sn_per_status window 边界迁入 Zig；C++ 投影 POD 数组并打印原诊断与 RLC AM/UM 收尾信息；CU-CP oracle 扩至 8 项，Zig ON/fallback 均通过；CU-CP 配置校验逻辑完整接入 Zig（security 走既有 `zig/config`）。 |
| DU-high PCAP/CSI/PDSCH/PUSCH/SRS/UL-common 校验（`5968a0b`） | 中 | PCAP antenna/DLT、CSI-RS 周期带宽限制、PDSCH/PUSCH MCS/RV/RB/rank/NTN/min_k 校验、transform precoding 合法 PRB 因子分解与上下界、SRS 周期/符号/comb 组合、UL grant 与 PRB 距离检查迁入 Zig；C++ 投影标量/POD 并打印原诊断；新增 `du_high_config_validator_app_test` 5 项 oracle 在 Zig ON/fallback 均通过。 |
| DU-high SRB / QoS RLC 校验（`53d0ec9`） | 中 | SRB1/2/3 合法性 + AM 全字段校验；QoS RLC mode + AM（含 queue_size_bytes）与 UM 全字段校验迁入 Zig；复用共享 C++ 诊断 helper 保留原文本；`du_high_config_validator_app_test` 扩至 7 项，Zig ON/fallback 均通过。 |
| DU-high TDD / SIB / slicing / test-mode 校验（`87f9690`） | 中 | TDD pattern/总周期/CSI-RS 拟合；SIB period/window/SIB19/R17 window position/重复/NTN/升序；slice PRB ratio；test-mode RI/DCI 与告警标志迁入 Zig；`du_high_config_validator_app_test` 扩至 10 项，Zig ON/fallback 均通过。 |
| DU-high PRACH / NTN 校验（`686dd24`） | 中 | 表驱动 prach_helper 前置检查保留 C++ 薄适配；CFRA/total RA preambles、SSB-per-RO 分数/整数校验、port 数量/重复/范围、NTN ECEF 全零检查迁入 Zig；`du_high_config_validator_app_test` 扩至 11 项，Zig ON/fallback 均通过。 |
| DU-high cell aggregation 校验（`f54f536`） | 中 | 逐 cell TAC/sector_id/RA Response Window 与 licensed/unlicensed 上限、cell pair PCI/PLMN+sector/PRACH root seq 冲突判定迁入 Zig；`du_high_config_validator_app_test` 扩至 12 项，Zig ON/fallback 均通过。 |
| DU-high base-cell / ARFCN-band / PDCCH dedicated 校验（`9faf8a8`） | 中 | base-cell 标量 PCI/天线/SCS-BW、ARFCN/band 有效性链（表数据薄适配）、PDCCH CORESET#1 与 Common SearchSpace DCI 规则迁入 Zig；`du_high_config_validator_app_test` 扩至 13 项，Zig ON/fallback 均通过。 |
| DU-high PUCCH early / PDCCH CORESET#0 校验（`7d871bb`） | 中 | PUCCH CSI 资源/resource limit/common format、SR period 整数 slot 与有效值查表（含 NTN ECEF 检查）；CORESET#0 派生有效性/3-symbol/max duration 决策迁入 Zig，表驱动 helper 保留 C++ 薄适配；`du_high_config_validator_app_test` 扩至 14 项，Zig ON/fallback 均通过。 |
| DU-high PUCCH resource computation（`9d1a411`） | 中 | F0/F1/F2/F3/F4 资源 RB 计算（ceil/格式复用/hopping）、payload 门槛与 PRB 50% BWP 检查迁入 Zig；`du_high_config_validator_app_test` 扩至 15 项，Zig ON/fallback 均通过；DU-high config validator 基本迁移完毕（PHY/表驱动 helper 保留薄适配）。 |
| CU-CP 安全算法偏好列转换（`d553b1a`） | 低 | `nea/nia_preference_list` 的空白/大小写归一化、逗号切分、算法编号映射迁入 `zig/config`；C++ 翻译器映射回 security 枚举并保留 fallback；`cu_cp_config_validator_app_test` 扩至 9 项，Zig ON/fallback 均通过；应用 unit 迁移从校验扩展到配置翻译方向。 |
| DU-low 配置翻译流水线与并发覆盖（`ebea6de`） | 中 | 每 cell slots/HARQ 生命周期/TDD UL slot/最大 PUSCH codeblock/HARQ buffer/接收 codeblock 容量/DL-UL pipeline depth/ring/PRACH buffer 计算与 HAL bbdev 并发覆盖判定迁入 Zig；C++ 保留字段填充、原 warning 与 fallback；`du_low_config_translator_app_test` 2 项 oracle 在 Zig ON/fallback 均通过。 |
| CU-CP event-trigger report 转换（`9db3f1b`） | 低 | A1-A6 分类、RSRP/RSRQ/SINR 触发量、A5 第二阈值、A3-A6 allowed-cell-list 标志与阈值/偏移映射迁入 Zig；C++ 仅安全读取必需 optional 并写回 `rrc_event_id`；`cu_cp_config_validator_app_test` 扩至 10 项，Zig ON/fallback 均通过。 |
| PSUP DL header 编解码（`5d2217d`） | 低 | TS 38.415 PDU Session Information 头 bitfield、可选 PPI/时间戳/QFI SN 与 padding 编解码迁入 `zig/up`；C++ 保留日志/byte_buffer 追加与 `#else` bit encoder/decoder fallback；`psup_packing_test` 6/6 在 Zig ON/fallback 均通过。 |
| CU-CP QoS→PDCP 配置翻译（`dbc67cd`） | 中 | RLC mode 映射/非法值、PDCP TX/RX SN、discard timer 与 t-Reordering 值表校验及翻译结果迁入 Zig；C++ 保留重复 5QI 与原 `report_error` 诊断、默认列表路径及 fallback；`cu_cp_config_validator_app_test` 扩至 11 项，Zig ON/fallback 均通过。 |
| RAN TDD symbol 计算（`805f624`） | 中 | `nof_active_symbols`（pattern1/2、DL/UL 全/部分槽、normal/extended CP）与四类 `find_next_tdd_*` 周期内搜索迁入 `zig/ran`；C++ 保留区间/optional 映射与 fallback；新增 `tdd_ul_dl_config_test` 3 项 oracle，在 Zig ON/fallback 均通过。 |
| DU-high RLC AM/NTN t-poll 翻译（`3438b16`） | 中 | AM TX/RX SN 校验、全部 AM 字段/可选 `max_sn_per_status` 与 NTN `cell_specific_koffset` t-poll 阶梯取 max 迁入 Zig；C++ 保留诊断、SRB `pdcp_sn_len` 设置与 fallback；新增 `du_high_config_translator_app_test` 2 项 oracle，Zig ON/fallback 均通过。 |
| DU-high QoS item 翻译（`725e124`） | 中 | RLC 模式映射/非法值、UM SN/字段、metrics period 条件化与 F1-U queue bytes limit 选择迁入 Zig；C++ 保留重复 5QI/诊断、AM 子翻译与 fallback；`du_high_config_translator_app_test` 扩至 3 项，Zig ON/fallback 均通过。 |
| DU-high PCCH/slice RRM 翻译（`3a1e3f3`） | 中 | PCCH paging cycle/pf offset/ns 映射校验与 slice RRM `ded/min/max_rbs` 百分比计算迁入 Zig；C++ 保留诊断、PLMN/slice 成员与 fallback；`du_high_config_translator_app_test` 扩至 4 项，Zig ON/fallback 均通过。 |
| DU-high SRB 配置翻译（`b99c76d`） | 中 | SRB1/2/3 默认/自定义 AM 配置、TX/RX SN 校验、可选 `max_sn_per_status` 与跨 NTN cell t-poll 增强迁入 Zig；C++ 保留诊断、NTN 最大 koffset 扫描与 fallback；`du_high_config_translator_app_test` 扩至 5 项，Zig ON/fallback 均通过。 |
| RAN PDCCH CCE→PRB 映射（`152449e`） | 中 | non-interleaved/interleaved REG bundle 置换排序、CORESET#0/通用 CORESET PRB 映射迁入 `zig/ran`；C++ 保留 freq bitmap 扁平化与 fallback；新增 `cce_to_prb_mapping_test` 3 项 oracle、`pdcch_resource_allocator_test` 集成 oracle，Zig ON/fallback 均通过。 |
| GTP-U 基础/可选头编解码（`6598314`） | 低 | TS 29.281 header flags/message type/length/TEID 与可选 seq/N-PDU/next extension type 8/12 字节编解码迁入 `zig/up`；extension container 读写与日志/校验保留 C++ fallback；`gtpu_test` 3/3、`gtpu_echo_test` 3/3 通过。 |
| RAN SCH segmentation（`9b03a6e`） | 中 | TB CRC、LDPC base graph、codeblock 数量、lifting size 表搜索、codeblock/filler bits 计算迁入 `zig/ran`；C++ 保留 rate assert、字段映射与 fallback；新增 `sch_segmentation_test` 4 组向量 oracle，Zig ON/fallback 均通过。 |
| RAN SRS bandwidth 表（`d0d1407`） | 低 | TS 38.211 Table 6.4.1.4.3-1 四张 64 项 `m_srs/N` 表与参数校验迁入 `zig/ran`；C++ 保留 optional/config 映射与 fallback；`srs_bandwidth_configuration_test` 全量 4×64 表 oracle 通过。 |
| GTP-U IE/error indication（`6d9e7e7`） | 低 | Recovery/Private Extension IE 编解码、TEID 读取与 Error Indication IPv4/IPv6 解析迁入 `zig/up`；C++ 保留日志/byte_buffer 追加与 fallback；新增 `gtpu_ie_test` 4 项 oracle，`gtpu_test`/`gtpu_echo_test` 回归通过。 |
| RAN VRB→PRB 交织映射（`550bde2`） | 中 | 交织首/中/尾 bundle 填充、N_bundle/R 置换与逆映射表生成迁入 `zig/ran`；C++ 保留 static_vector 复制与 fallback；`vrb_to_prb_test` 全量 intervals/bitmaps/CRB oracle 通过。 |
| RAN PT-RS pattern（`355ce8a`） | 中 | `k_rb_ref`、DM-RS type1/2 `k_re_ref` 表与时间域 symbol mask 算法迁入 `zig/ran`；C++ 保留 bitset 扁平化/还原、断言与 fallback；新增 `ptrs_pattern_test` 2 项 oracle，Zig ON/fallback 均通过。 |
| RAN Type0-PDCCH CSS occasion/n0（`ef4a80b`） | 中 | TS38.213 Table 13-11/13-12 FR1/FR2 表查表、CORESET 起始符号替换、`n0` 公式与奇偶帧判定迁入 `zig/ran`；C++ 保留区间断言、`slot_point` 构造与 fallback；新增 3 项 oracle 并以 scheduler 全表测试复核，Zig ON/fallback 均通过。 |
| RAN Type0-PDCCH CSS CORESET 配置（`535ad45`） | 中 | TS38.213 12 张 CORESET#0 表、SCS/最小带宽/shared-spectrum/40MHz 等效选择顺序与 offset 调整迁入 `zig/ran`；C++ 保留 `band_helper` 查询、结果映射与 fallback；既有 `pdcch_type0_css_coreset_config_test` 全表 oracle 通过。 |
| RAN SRS information（`6889893`） | 中 | 序列长度、sequence group、comb/cyclic shift、`k_tc`/`k0_bar` 与逐 b 累加 `n_b` 迁入 `zig/ran`；C++ 保留配置查询断言、结果映射与 fallback；新增 `srs_information_test` 2 项 oracle 通过。 |
| RAN Type0-PDCCH SearchSpace#0（`52e4b71`） | 中 | CCE/候选数、监听周期、duration、各 SSB slot offset 与起始符号派生迁入 `zig/ran`；C++ 保留 slot_point/bitset 构造与 fallback；新增 `search_space_test` 2 项 oracle 通过。 |
| RAN CSI report 配置 helper（`9917d51`） | 低 | report quantity/codebook 映射、`is_valid` 与 PUSCH/PUCCH 判定迁入 `zig/ran`；C++ 保留 variant 遍历、fatal error 与 fallback；新增 `csi_report_config_helpers_test` 3 项 oracle 通过。 |
| RAN PUSCH antenna port/precoding row index（`1c5d625`） | 低 | 两个 row index helper 逻辑迁入 `zig/ran`；C++ `.cpp` 保留为适配/fallback 文件（不删除、不移入头文件）；新增 Zig 1 组测试与 2 项 C++ oracle，Zig ON/fallback 均通过。 |
| RAN PRACH preamble information（`b88d9c5`） | 低 | 长 preamble 表与短 preamble 格式/CP kappa/末次 occasion 选择迁入 `zig/ran`；C++ `.cpp` 保留为适配/fallback 文件（不删除、不移入头文件）；新增 Zig 1 组测试与 2 项 C++ oracle，Zig ON/fallback 均通过。 |
| RAN PDSCH antenna port mapping（`379d867`） | 中 | TS38.212 7.3.1.2.2-1/2/3/4 的 7 张表共 131 行、表选择与首匹配行查找逻辑迁入 `zig/ran`；C++ `.cpp` 保留为适配/fallback 文件（不删除、不移入头文件）；新增 Zig 1 组测试与 2 项 C++ oracle，Zig ON/fallback 均通过。 |
| RAN UCI Part 2 size calculator（`3adfdaf`） | 中 | payload 参数提取/位反转/参数拼接/map 查表与边界检查迁入 `zig/ran`；C++ `.cpp` 保留为适配/fallback 文件（仅做 bitset/static_vector→POD 拷贝）；新增 Zig 1 组测试、2 项新增 oracle 并复用既有 3 项 oracle，Zig ON/fallback 均通过。 |
| RAN DRX valid timer/cycle 表（`adf41e3`） | 低 | 4 张 DRX 合法值表共 84 项迁入 `zig/ran`；C++ `.cpp` 保留为适配/fallback 文件（仅把 Zig 原始值转换为 chrono/unsigned 数组）；新增 Zig 1 组测试与 4 项 C++ oracle，Zig ON/fallback 均通过。 |
| RAN E1AP→NGAP cause 转换（`53b9695`） | 中 | E1AP radio network/transport/misc 映射表与 protocol passthrough 迁入 `zig/ran`；C++ `.cpp` 保留为适配/fallback 文件（仅做 variant 判别与构造）；新增 Zig 1 组测试与 2 项 C++ oracle，并回归既有 ASN.1 cause 测试 6/6，Zig ON/fallback 均通过。 |
| RAN F1AP→NGAP/NRPPa cause 转换（`48ebe70`） | 中 | F1AP radio network/transport/misc→NGAP 表与 protocol passthrough、F1AP→NRPPa 表/固定 unspecified 规则迁入 `zig/ran`；C++ `.cpp` 保留为适配/fallback 文件（仅做 variant 判别与构造）；新增 Zig 1 组测试与 2 项 C++ oracle，并回归既有 ASN.1 cause 测试 6/6，Zig ON/fallback 均通过。 |
| RAN PRACH helper 校验规则（`c7dc77c`） | 中 | PRACH 配置 index 半开区间表、ZCZ/Format B4 规则、SSB per RO/CB preamble 范围步长规则、root sequence index 837/137 上限规则迁入 `zig/ran`；C++ `.cpp` 保留为适配/fallback（配置查询、错误文本格式化与 TDD pattern 编排）；新增 Zig 1 组测试与 4 项 C++ oracle，Zig ON/fallback 均通过。 |
| RAN CSI report on PUXCH bit-width helper（`97f5ef5`） | 中 | RI/LI/CQI/CRI 位宽计算与 TypeI/two-port PMI 位宽计算迁入 `zig/ran`；C++ `.cpp` 保留为适配/fallback（仅做投影/断言/错误文本，unpack 仍为 C++）；新增 Zig 1 组测试、2 项 C++ oracle，并回归既有 CSI PUCCH/PUSCH helper 270/270，Zig ON/fallback 均通过。 |
| RAN PRACH TDD pattern fitting（`c8e4b5b`） | 中 | PRACH 槽位 `start_slot_index` 计算、长度遍历、full-UL 判定与失败区间输出循环迁入 `zig/ran`，复用既有 Zig TDD symbol 计算；C++ `.cpp` 保留为适配/fallback（配置/时长查询、结构投影）；新增 Zig 1 组测试与扩展 2 项 C++ oracle（共 6 项），Zig ON/fallback 均通过。 |
| RAN CSI report PUCCH Part 1 size（`90d8a98`） | 中 | PUCCH CSI Part 1 尺寸按 RI 遍历取最大、quantities 位宽组合、PMI 尺寸与 other→0 逻辑迁入 `zig/ran`，复用已迁移的 CSI 位宽 helper；C++ `.cpp` 保留为适配/fallback（subband 断言、unpack/validator 仍为 C++）；新增 Zig 1 组测试与 2 项 C++ oracle，并回归既有 CSI helper 270/270，Zig ON/fallback 均通过。 |
| RAN CSI report PUSCH size/Part 2 correspondence（`bba56d3`） | 中 | PUSCH CSI Part 1/Part 2 尺寸、Part 2 entry 参数、RI restriction 位图 rank 枚举、map/min/max 与 correspondence 结果逻辑迁入 `zig/ran`，复用已迁移的 CSI 位宽 helper；C++ `.cpp` 保留为适配/fallback（subband 断言、uci_part2 容器构造；unpack/validator 仍为 C++）；新增 Zig 1 组测试与 2 项 C++ oracle，并回归既有 CSI helper 270/270，Zig ON/fallback 均通过。 |
| RAN CSI report on PUXCH unpack（`3fa9338`） | 中 | packed bit 提取、wideband CQI/two-port PMI、TypeI 4-port PMI 字段与 RI restriction nth-set-bit 映射迁入 `zig/ran`；C++ `.cpp` 保留为适配/fallback（bitset→u64 投影、variant/optional 构造、unpack_pmi switch）；新增 Zig 1 组测试与 3 项 C++ oracle，并回归既有 CSI helper 270/270，Zig ON/fallback 均通过。 |
| RAN CSI report PUCCH rank size/validator（`5b84571`） | 中 | 固定 rank PUCCH 尺寸与 PUCCH payload 位宽/RI 范围验证迁入 `zig/ran`；C++ `.cpp` 保留为适配/fallback（`is_valid` 前置检查、raw bits 投影、原断言文本；unpack 布局仍为 C++）；新增 Zig 1 组测试并扩展 2 项 C++ oracle（共 4 项），并回归既有 CSI helper 270/270 与 PucchValidator 7/7，Zig ON/fallback 均通过。 |
| RAN CSI report PUCCH unpack layout（`e8410a6`） | 中 | PUCCH CSI 报告 CRI/RI/LI/PMI/wideband-CQI 解包布局、padding 跳转与最终读取位数校验迁入 `zig/ran`，复用已迁移的 RI restriction nth-set-bit、PMI 与 CQI helper；C++ `.cpp` 保留为适配/fallback（bitset→u64/variant 构造、尺寸断言、wrapper 分发）；新增 Zig 1 组测试并扩展 3 项 C++ oracle（共 7 项），并回归既有 CSI helper 270/270 与 PucchValidator 7/7，Zig ON/fallback 均通过。 |
| RAN NGAP→F1AP/E1AP cause 转换（`5229398`） | 中 | NGAP radio network/transport/misc 映射表、NAS 映射与 protocol passthrough 迁入 `zig/ran`，分别处理 F1AP/E1AP radio normal_release 值；C++ `.cpp` 保留为适配/fallback（variant 判别与构造）；新增 Zig 1 组测试与 2 项 C++ oracle，并回归既有 ASN.1 cause 测试 6/6，Zig ON/fallback 均通过。 |
| RAN basic precoding codebook matrix（`df9eb84`） | 中 | one-port/all-ports/identity/one-layer two-port/two-layer two-port 系数生成与 codebook 表迁入 `zig/ran`；C++ `.cpp` 保留为适配/fallback（4x4 系数缓冲→weight matrix、断言与 4-port beam 函数，随后在 `d2d9d33` 迁入 Zig）；新增 Zig 1 组测试与 2 项 C++ oracle，并回归既有 precoding 表测试 7/7，Zig ON/fallback 均通过。 |
| RAN 4-port TypeI precoding beam（`d2d9d33`） | 中 | 4-port TypeI-SinglePanel 1/2/3/4 layer 的 horizontal beam 迭代、相位/极化相移与各层系数迁移至 `zig/ran`；全部 9 个 precoding codebook 构造逻辑已迁入 Zig，C++ `.cpp` 保留为适配/fallback（4x4 缓冲→weight matrix、断言）；新增 Zig 1 组测试并扩展 2 项 C++ oracle（共 4 项），并回归既有 precoding 表测试 7/7，Zig ON/fallback 均通过。 |
| RAN PRACH configuration lookup（`340ffc6`） | 中 | TS38.211 三张 PRACH configuration 表（有效项 186/177/150）与 FR1/FR2/duplex 查询分发、保留项回退逻辑迁入 `zig/ran`；C++ `.cpp` 保留为适配/fallback（POD→static_vector 转换）；新增 Zig 1 组测试与 2 项 C++ oracle，并回归既有 `prach_configuration_test` 1/1，Zig ON/fallback 均通过。 |
| RAN PUSCH TPMI selection（`c5aa19d`） | 高 | TS38.211 Tables 6.3.1.5-1..7 六张 codebook 表（共 71 个矩阵）、subset 候选截断、1/2/3/4 layer channel×weight/Gram/子矩阵/行列式/SINR 计算与 TPMI 选择迁入 `zig/ran`；C++ `.cpp` 保留为适配/fallback（4x4 复系数缓冲与结果 `static_vector` 映射）；新增 Zig 3 组测试并让既有 `pusch_tpmi_select_test` 288 个 vector oracle 全通过，回归 precoding 7/7、prach-config 1/1、CSI 270/270、validator 7/7，Zig ON/fallback 均通过。 |
| Scheduler PUSCH/PDSCH DMRS TypeA symbol mask（`75379da`） | 中 | TS38.211 单 duration DMRS 首符号/last_symbol/additional_position 分段及 PDSCH LTE CRS match-around/UE alt l1 选择迁入 `zig/mac`，导出 14-bit slot mask C ABI；C++ `.cpp` 保留 bitmask→`dmrs_symbol_mask` 适配与 `#else` fallback；新增 Zig 1 组测试并运行 `pusch_dmrs_symbol_mask_test` 80/80 与 `pdsch_dmrs_symbol_mask_test` 384/384 C++ oracle，回归既有 precoding/prach-config/PUSCH-TPMI/CSI 测试，Zig ON/fallback 均通过。 |
| Scheduler PRBS/TBS calculation（`db07454`） | 高 | TS38.214 的 PRBS 初始估计（小/大 TBS N_info、N_re/N_re_prime、>=1 PRB 保护）与上界线性搜索递减排/递增细化迁入 `zig/mac`；抽取 `zig/ran/tbs.zig` 共享纯 TBS 计算，C++ `.cpp` 保留参数/结果适配与 `#else` fallback；新增 Zig 1 组测试并运行 `prbs_calculator_test` 1250/1250 C++ oracle，回归 DMRS 464/464、PUSCH-TPMI 288/288 及既有 precoding/prach-config/CSI，Zig ON/fallback 均通过。 |
| Scheduler PUCCH default resource（`afdccd8`） | 中 | TS38.213 Table 9.2.1-1 16 行资源表与 index=15 BWP/4 偏移、default resource index、首/二跳 PRB、cyclic shift（含 r_pucch>8 与跳频分支）迁入 `zig/mac`；C++ `.cpp` 保留结构/static_vector 转换、断言与 `#else` fallback；新增 Zig 1 组测试并扩展 C++ helper oracle 到 33/33，回归 PRBS 1250/1250、DMRS 464/464、PUSCH-TPMI 288/288 及既有 precoding/prach-config/CSI，Zig ON/fallback 均通过。 |
| Scheduler CSI slot helpers（`cf640ef`） | 中 | `is_csi_reporting_slot` 的周期/偏移/超帧回绕取模与 `is_csi_rs_slot` 的 DL 使能、ZP/NZP 空列表早退、ZP/NZP offset+period 匹配迁入 `zig/mac`；C++ `.cpp` 保留配置/资源提取、`slot_point` 超帧参数适配、断言与 `#else` fallback；新增 Zig 1 组测试与 `csi_helpers_test` 2/2 C++ oracle，回归 PUCCH default 33/33、PRBS 1250/1250、DMRS 464/464、PUSCH-TPMI 288/288 及既有 precoding/prach-config/CSI，Zig ON/fallback 均通过。 |
| Scheduler PDCCH aggregation level mapping（`c6cef72`） | 高 | CQI→MCS 线性插值、PDCCH code rate/DCI CCE 容纳判断、调制/code rate 分支与最高候选 AL 回退迁入 `zig/mac`；PDSCH MCS 三表抽入共享 `zig/ran/tbs.zig`；C++ `.cpp` 保留候选 span 适配、错误 sentinel 与原接口/`#else` fallback；新增 Zig 1 组测试并运行 `pdcch_aggregation_level_calculator_test` 6/6 C++ oracle，回归 CSI slot 2/2、PUCCH default 33/33、PRBS 1250/1250、DMRS 464/464、PUSCH-TPMI 288/288 及既有 precoding/prach-config/CSI，Zig ON/fallback 均通过。 |
| Scheduler PDSCH default time allocation A（`86b2dd9`） | 中 | TS38.214 Table 5.1.2.1.1-2/3 的 normal/extended CP 16 行默认表与 DMRS pos3 行变换迁入 `zig/mac`，提供单行 get 与 16 行表填充 C ABI；C++ `.cpp` 保留 static 表构造、`ofdm_symbol_range` 映射与 `#else` fallback；新增 Zig 1 组测试并运行 `pdsch_default_time_allocation_test` 64/64 C++ oracle，回归 PDCCH AL 6/6、CSI slot 2/2、PUCCH default 33/33、PRBS 1250/1250、DMRS 464/464、PUSCH-TPMI 288/288 及既有 precoding/prach-config/CSI，Zig ON/fallback 均通过。 |
| Scheduler PUSCH default time allocation A（`2e9d919`） | 中 | TS38.214 Table 6.1.2.1.1-2/3 的 normal/extended CP 16 行默认表、4 个 SCS 的 j={1,1,2,3} k2 增量迁入 `zig/mac`，提供单行 get 与 16 行表填充 C ABI；C++ `.cpp` 保留 static 表构造、`ofdm_symbol_range` 映射与 `#else` fallback；新增 Zig 1 组测试并运行 `pusch_default_time_allocation_test` 128/128 C++ oracle，回归 PDSCH default 64/64、PDCCH AL 6/6、CSI slot 2/2、PUCCH default 33/33、PRBS 1250/1250、DMRS 464/464、PUSCH-TPMI 288/288 及既有 precoding/prach-config/CSI，Zig ON/fallback 均通过。 |
| Scheduler PUCCH guardband CRB bitmap（`6baea3a`） | 中 | `compute_pucch_crbs` 的 common 16×r_PUCCH 跳频 PRB 计算/位填充及 dedicated 资源（Format2/3 nof_prbs、双跳）PRB→CRB 区间填充、越界检查迁入 `zig/mac`；C++ `.cpp` 保留配置/资源提取、275-bit 输出→`crb_bitmap` 适配、断言与 `#else` fallback；新增 Zig 1 组测试与 `pucch_guardbands_test` 1/1 C++ oracle，回归 PUSCH default 128/128、PDSCH default 64/64、PDCCH AL 6/6、CSI slot 2/2、PUCCH default 33/33、PRBS 1250/1250、DMRS 464/464、PUSCH-TPMI 288/288 及既有 precoding/prach-config/CSI，Zig ON/fallback 均通过。 |
| Scheduler RBG→PRB bitmap conversion（`681c8ac`） | 中 | `convert_rbgs_to_prbs` 的 RBG 扫描、首个 RBG 大小、各 RBG 对应 PRB 起点/终点（含 P2/P4/P8/P16、首末 RBG 与 32 位环绕）、位图填充迁入 `zig/mac`；C++ `.cpp` 保留 `rbg_bitmap`/`prb_bitmap` 转换、断言与 `#else` fallback；新增 Zig 1 组测试与 `vrb_alloc_test` 2/2 C++ oracle，回归 PUCCH guardband 1/1、PUSCH/PDSCH default 128/128+64/64、PDCCH AL 6/6、CSI slot 2/2、PUCCH default 33/33、PRBS 1250/1250、DMRS 464/464、PUSCH-TPMI 288/288 及既有 precoding/prach-config/CSI，Zig ON/fallback 均通过。 |
| MAC LC default config / PBR ceiling（`cdfa7d1`） | 中 | `get_pbr_ceil` 的 TS38.331 PBR 阶梯/infinity 与 SRB/DRB/GBR/non-GBR logical channel 默认配置（priority/lcg/pbr/bsd/sr_id/flags）迁入 `zig/mac`；C++ `.cpp` 保留 defaults→`mac_lc_config` 映射、断言与 `#else` fallback；新增 Zig 1 组测试与 `mac_pbr_lc_helpers_test` 2/2 C++ oracle，回归 RBG→PRB 2/2、PUCCH guardband 1/1、PDSCH/PUSCH default 64/64+128/128、PDCCH AL 6/6、CSI slot 2/2、PUCCH default 33/33、PRBS 1250/1250、DMRS 464/464、PUSCH-TPMI 288/288 及既有 precoding/prach-config/CSI，Zig ON/fallback 均通过。 |
| MAC RAR PDU encoder（`6771134`） | 中 | TS38.321 6.2.2/6.2.3 的 RAR subheader、TA/UL grant 位拼接（freq hop/freq resource/time resource/MCS/TPC/CSI req）、Temp C-RNTI 与零填充迁入 `zig/mac`；C++ `.cpp` 保留 `rar_information`→紧凑输入转换、`pdu_pool` 分配、断言与原 encoder 的 `#else` fallback；新增 Zig 1 组测试与 `mac_rar_encoder_helpers_test` 2/2 C++ oracle（字节级/多 grant/E 位/填充），回归 MAC LC PBR 2/2、RBG→PRB 2/2、PUCCH guardband 1/1、PDSCH/PUSCH default 64/64+128/128、PDCCH AL 6/6、CSI slot 2/2、PUCCH default 33/33、PRBS 1250/1250、DMRS 464/464、PUSCH-TPMI 288/288 及既有 precoding/prach-config/CSI，Zig ON/fallback 均通过。 |
| gNB slice 自动推导 | 低 | DU slice 去重与 CU-CP slice 缺失补齐迁入 Zig；`slicing.yml` dryrun 输出与 fallback 完全一致；Zig 单测覆盖重复/已有 slice。 |
| 应用资源指标 | 低 | CPU 利用率、内存 MB 与能耗环形差值/功率计算迁入 Zig，保留原浮点公式；能耗与功率由 Zig 单测覆盖；`du_high_scheduler_cell_metrics_consumer_stdout_test` 通过；能耗算法保留 CPU 端真实读取 `getrusage`/powercap 边界。 |
| 信号处理与生命周期/cmdline | 低 | 注册、SIGINT/SIGTERM/SIGHUP/SIGALRM 状态机与 5 秒 alarm 清理逻辑、stop 循环、命令列表切分迁入 Zig；独立驱动测试验证 SIGTERM 分发；C++ 接口 ABI 未变；信号处理使用原子 handler 指针与 `write(2)`。 |
| 应用 `main`/CLI11/YAML/进程装配 | **未下线（阻塞 M11 退出）** | `apps/gnb`、`cu`、`cu_cp`、`cu_up`、`du`、`du_low` 的 `main`、CLI11 schema、YAML writer、component factory/executor/timer 编排仍由 C++ 承担；通过 32/32 配置矩阵与 ZeroMQ 覆盖；不宣称已完成全部逻辑迁移。 |
| 第三方 C/C++ 边界 | 保留 | CLI11、yaml-cpp、nlohmann::json、fmt、UHD、DPDK、ZeroMQ、ASN.1 生成代码及系统 C API 保留在既有目录与构建选项下；DPDK 仍可选且默认关闭。 |
| `zig build` 独立生成最终 `gnb` | **构建编排已通过；物理 C++ 未删除** | `1d4a537` 起 `zig build gnb` 不调用 CMake：`gen_cpp_build_manifest.py` 生成 70 组 flags/192 归档 manifest，`build_gnb_direct.py` 调用系统 `ccache`/`g++`/`ar` 编译 1061 个剩余 C++ 对象并链接 Zig 静态库，Zig `main` 调用 `srsran_gnb_app_main`；产物复制到 `build/apps/gnb/gnb`。仍编译自研 C++，因此不满足“无自研 C++”退出条件。 |
| 真实 aarch64 运行 | 保留 | 仅完成 Zig aarch64 交叉构建；无真实 aarch64 硬件。 |
| 双 B210 长稳 | 策略更新 | 历史 `results_b210_m11_stability_13669a3`：32 分钟连续双向 ping 0% 丢包、PDU Session、RF failure=0。2026-12-31 起中间迭代不跑双 B210 长稳，仅保留 ZeroMQ；最终双 B210 长稳在全部自研代码迁移到 Zig 后执行。 |

## 3. 结论

M11 应用层迁移切片（P1 配置校验/翻译：`a899ca7` 迁移 RU SDR 参数解析/频率校准/lower PHY 策略、CU-UP metrics/默认 QoS/自定义 QoS/PCAP、E2/FAPI/dynamic 翻译逻辑共 17 个 Zig 导出与 `ConfigTranslatorsAppTest` 2/2 oracle；P0 工程基础：`zig/ran/root.zig`→19 领域模块与 `zig/mac/root.zig`→3 领域模块 facade、`zig/shared/tbs.zig` 共享纯模块、`scripts/zig_table_tool.py` 表抽取/fingerprint、`zig/tests/cpp_abi_layout_smoke.cpp` C ABI 布局检查、`M11_BATCH_TEMPLATE.md` 与 `scripts/m11_archive_evidence.py`；affinity 解析、RU OFH/DU low/SDR RU/CU-UP/Split 6/CU-CP AMF 与 mobility/QoS 与 QoS 配置翻译、DU-high RLC AM/NTN t-poll 配置翻译、安全算法偏好列/event-trigger report 转换、PSUP DL header 编解码与 GTP-U 基础/可选头编解码与 IE/error indication 解析、RAN TDD symbol 计算、PDCCH CCE→PRB 映射、SCH segmentation、SRS bandwidth 表、VRB→PRB 交织映射、PT-RS pattern、Type0-PDCCH CSS occasion/n0、Type0-PDCCH CSS CORESET 配置、SRS information、SearchSpace#0 配置派生、CSI report 配置 helper、PUSCH antenna port/precoding row index、PRACH preamble information 表、PDSCH antenna port mapping 表/行选择、UCI Part 2 size calculator、DRX valid timer/cycle 表、E1AP→NGAP cause 转换表、F1AP→NGAP/NRPPa cause 转换表、NGAP→F1AP/E1AP cause 转换表、PRACH helper 校验规则/TDD fit、CSI report on PUXCH 位宽 helper、CSI PUCCH Part 1 size、CSI PUSCH size/Part2 correspondence、CSI PUXCH unpack、CSI PUCCH rank size/validate/unpack、DU-low 配置翻译流水线与并发覆盖、DU-high cell/SRB/QoS/TDD/SIB/slicing/test-mode/PRACH/cell aggregation/base-cell/ARFCN-band/PDCCH/PUCCH early/resource computation/CORESET#0 应用校验、RU OFH 转换、MAC 解析、gNB slice 推导、资源/能耗指标、信号处理、生命周期 stop 循环、cmdline 列表切分）与无 CMake 直接构建入口的切片级验证通过；最新 ZeroMQ 回归 `results_zmq/m11_final95/` 通过。自研 C++ 薄/装配层与第三方/CLI11/YAML 依赖以及核心 C++ 模块仍保留，全部自研 C++ 逻辑的 Zig 迁移与最终验收未完成，M11 退出条件未满足。


## 4. 迁移策略评估与模块批次执行路线（已采纳，适用于全部后续迭代与批次）

> **执行口径更新**：以下模块批次、自动化差分验证、分层门禁与 cutover 规则**强制适用于所有后续迁移迭代与每一个批次**，历史切片证据保持原样。

### 4.1 度量口径修正
建议将进度拆成以下指标，避免以“有 `#ifdef` 的 `.cpp` 数”或“Zig 导出数”误判完成度：
- `unbranched_cpp`：完全没有 `SRSRAN_USE_ZIG_*` 分支的自研 `.cpp` 数（评估基线下约 859）；
- `branched_cpp`：已含 Zig 分支的 `.cpp` 数（约 284），需进一步区分“真实逻辑已迁入 Zig”与“仅薄适配/仍有完整 C++ fallback”；
- `fallback_logic_cpp`：`#else` 中仍保留完整算法的 `.cpp` 数；
- `direct_cpp_objects`：直接 `zig build gnb` 编译的 C++ 对象数（评估基线下 1061）；
- `zig_domain_coverage`：各域（RAN/scheduler/MAC/config/app/UP/PHY）已迁移逻辑与 oracle 覆盖；
- 最终目标：`unbranched_cpp`、`fallback_logic_cpp` 与 `direct_cpp_objects` 按退出条件收敛；若允许薄 C++ 白名单，则白名单需单列并审计。

### 4.2 建议排序（按“收益/依赖/风险”）
| 优先级 | 范围 | 建议批次 | 预期收益 |
|---|---|---|---|
| P0 | `zig/ran/root.zig`、`zig/mac/root.zig` 结构整理与共享模块 | **已完成 `e4a4c7a`**：拆分 19+3 领域模块 facade；`zig/shared/tbs.zig` 共享纯逻辑；C ABI 尺寸/偏移检查、表抽取 fingerprint、批次模板与证据归档脚本落地 | 降低编译/评审/ABI 风险，为后续大批次铺路 |
| P1 | app config validators/translators、DU-low/RU/CU/DU 配置校验与默认配置 | **已完成 `a899ca7` + `6936c27`**：RU SDR/CU-UP/E2/FAPI/dynamic 配置翻译与默认策略迁入 `zig/apps/config_batch.zig`；split6/7_2/8/dynamic 与 cu/cu_up/du_low 校验器、du/du_low/gnb worker 翻译接入 Zig C ABI；逐文件审计见 `M11_P1_AUDIT.json`（34 migrated / 0 thin / 61 CLI11-YAML whitelist） | 配置层可快速大批量收敛，直接减少 app/main 风险 |
| P2 | `lib/scheduler/support`、`lib/scheduler/config`、`lib/mac/config` 剩余纯逻辑 | **已完成 `e4e2a9d`**：support/config/mac config 35 文件接入 Zig C ABI（`zig/mac/sched_p2.zig`）；`sched_config`/`sched_config_manager` 补齐 Zig 定义与链接；`M11_P2_AUDIT.json` 逐文件 35 migrated / 0 thin；定向 oracle 3/3 目标 Zig ON/fallback | 继续消化高密度纯逻辑，避免微切片 |
| P3 | `lib/mac/mac_dl`、`lib/mac/mac_ul` 组装/解析/状态机 | **已完成 `c7523fc`**：16 个 mac_dl/mac_ul `.cpp` 全部接入 `SRSRAN_USE_ZIG_MAC` 分支（`zig/mac/mac_p3.zig` 覆盖 SSB/Paging/SIB/metrics/state 判定辅助）；`M11_P3_AUDIT.json` 逐文件 16 migrated / 0 thin；`mac_test` 135/135 Zig ON/fallback | 推进核心协议栈主体，而非仅 helper |
| P4 | scheduler 核心、PDCP/RLC、FAPI/PHY 处理链 | **已完成 `78e6768`**：345 个 `.cpp`（pdcp/rlc/scheduler/fapi/fapi_adaptor/phy）全部接入 `SRSRAN_USE_ZIG_*` 分支与 fallback；新增 `zig/up/p4.zig`、`zig/mac/sched_p4.zig`、`zig/fapi/p4.zig`、`zig/phy/p4.zig`；`M11_P4_AUDIT.json` 逐文件 345 migrated / 0 thin；FAPI 定向 Zig ON/fallback 44 项、PHY 定向 9 项、mac_test 135/135 双路通过 | 解决 M11 最难的核心 C++ 逻辑 |
| P5a | app units/helpers/services 编排与 CLI11/YAML 绑定 | **已完成 `229e8e4` + `3b71138`**：`apps/units|helpers|services` 153 个 `.cpp` 全部接入 `SRSRAN_USE_ZIG_APPS` 分支与 fallback；新增 `zig/apps/p5a.zig`；`M11_P5A_AUDIT.json` 153 migrated / 0 thin；M11 CTest 307、fallback 153 | 满足退出条件 A/B 的关键收口 |
| P5b | app main/启动链与剩余 app 绑定 | **已完成 `0fc6b5e`**：`apps` 剩余 25 个 `.cpp` 全部分支，apps 全目录 188 个 `.cpp` `unbranched_cpp=0`；`cu/cu_cp/cu_up/du/du_low` 生命周期状态接入 Zig；`zig/apps/gnb_main.zig` 入口先重置 Zig 生命周期；`M11_P5B_AUDIT.json` 188 migrated / 0 thin；app `--help` rc=0、M11 307、fallback 153 | 完成 P5 剩余启动链与 cutover 评估 |
| P6 | 最终门禁 | **已完成（最终代码 `0e5a437`）**：Zig 304/304、M11 CTest 307/307、PSUP 6/6、fallback 153/153、f1u/rohc 49/49、直接 gNB 1060 对象/192 归档、32/32 矩阵、aarch64/native、ZeroMQ、双 B210 32 分钟长稳（1920s、rf_failures=0、1919/1919 0% 丢包） | 最终验收 |
| P7 | 剩余自研 lib 模块迁移 | **已完成 `0e5a437`**：lib+apps 1095 自研 `.cpp` 全部有分支；`M11_P7_AUDIT.json` 1095 migrated / 0 thin / 48 generated whitelist；证据 `results_zmq/m11_p7/` | 补齐剩余模块 |
| P8a | 最终边界与白名单冻结审计 | **已完成 `66b7b91`**：`M11_P8A_FINAL_WHITELIST.json` total=1143/migrated=1095/whitelist=48/unbranched=0/missing_calls=0 | M11 收口 |
| P8b | 最终收口验证 | **已完成 `5c277b5`**：`M11_P8B_CLOSURE.json` status=completed，12/12 checks | M11 收口 |
| P8c | 第三方/生成代码边界审计 | **已完成 `5d34f4d`**：`M11_P8C_THIRD_PARTY_AUDIT.json` status=completed，5/5 checks | M11 收口 |
| P8d | C ABI 导出/头文件一致性审计 | **已完成 `500170c`**：1192 Zig exports / 1191 header decls，5/5 checks，missing=0/0 | M11 收口 |

### 4.3 批次验收建议
- 批次定义：同一目录或同一公开接口组（建议 5–20 个相关文件/逻辑单元），统一 C ABI facade 与综合测试；
- 批次内快速门禁：`zig fmt --check`、`test-fast` Debug/ReleaseSafe、目标模块 Zig/C++ 测试、目标 fallback 编译/测试；
- 模块/里程碑完整门禁：M11 CTest、全 `ENABLE_ZIG_*=OFF` 全量相关测试、直接 `zig build gnb`、32 配置矩阵、aarch64 交叉与 native 恢复、ZeroMQ smoke；
- 不降低安全性：最终双 B210 32 分钟长稳只在全部自研逻辑迁移与 cutover 完成后执行；中间迭代仍保留 ZeroMQ/RF smoke。

### 4.4 Cutover 建议
对每个稳定模块在通过 Zig ON、全 OFF fallback、直接 gNB、配置矩阵和 ZeroMQ 后，进入 cutover：
1. 将该模块 `#else` 中的完整算法 fallback 删除或从构建排除，只保留最小 ABI 适配（如 `#ifdef` 中仅做 POD/容器转换）；
2. 在不过度删除文件的前提下，按退出条件要求逐步移除旧 C++ 实现/构建对象，验证 `direct_cpp_objects` 实质下降；
3. 若 M11 允许薄 C++ 适配白名单，则在 `M11_APP_COMPATIBILITY.md` 中冻结白名单与验收口径；否则必须完成彻底移除。


### 4.5 所有迭代/批次的统一执行清单（强制）

- [ ] 以目录/公开接口组定义批次（5–20 个相关逻辑单元），而不是无边界单 helper 切片；
- [ ] 盘点该批次既有 C++ oracle、ABI/POD 边界、错误语义与位序/截断/维度特例；
- [ ] 统一 C ABI facade，遵循共享纯 Zig 模块与 `sizeof/offsetof` 布局检查；
- [ ] 每批次固化表抽取 fingerprint 与 Zig/fallback 差分测试；
- [ ] 按分层门禁执行：批次快速门禁（`zig fmt --check`、Debug/ReleaseSafe `test-fast`、受影响 Zig/C++/fallback 测试）→ 模块/里程碑完整门禁（M11 CTest、全 OFF fallback、直接 gNB、32 配置矩阵、aarch64 + native 恢复、ZeroMQ smoke）；
- [ ] 评估并执行该批次可用的 fallback cutover，记录 `direct_cpp_objects` / `fallback_logic_cpp` / `unbranched_cpp` 变化；
- [ ] 代码与文档/证据分开提交，证据归档 `results_zmq/m11_finalN/` 并同步 6 份文档；
- [ ] 中间迭代不跑双 B210 长稳；全部迁移与 cutover 完成后执行最终双 B210 32 分钟长稳。


### 4.6 P0 工程基础完成证据（`e4a4c7a`）

- `zig/ran/root.zig`：6453 行 → 413 行 facade + 19 个领域模块；`zig/mac/root.zig`：1572 行 → 120 行 facade + 3 个领域模块；387/110 个 Zig 符号重导出保持接口与 C ABI 不变。
- `zig/shared/tbs.zig` 共享纯模块（无 C export），`zig/shared/README.md` 固化规则；`build.zig` 更新模块路径。
- `scripts/zig_table_tool.py verify --manifest docs/migration/M11_TABLE_FINGERPRINTS.json` 通过：`buffer_size_levels_5bit` 32 项、`buffer_size_levels_8bit` 255 项 C++/Zig SHA-256 一致。
- `zig/tests/cpp_abi_layout_smoke.cpp` 在 `zig build test`/`test-fast` 编译运行；Zig 侧 `@sizeOf/@offsetOf` 测试通过；Zig 测试 289/289。
- 证据归档：`results_zmq/m11_p0/`（含 `archive_manifest.json`）；M11 CTest 305/305、PSUP 6/6、fallback 151/151、直接 gNB 1061 对象/192 归档、32/32 配置矩阵、aarch64/native、ZeroMQ 52.2 Mbps / crc=OK 12159。


### 4.7 P1 配置校验/翻译完成证据（`a899ca7`）

- **Zig 实现**：新增 `zig/apps/config_batch.zig`（root re-export），17 个 `srsran_apps_zig_*` 导出覆盖 RU SDR args/ZMQ 端口/频率校准/lower PHY 策略/radio freqs/ZMQ index/worker profile、CU-UP metrics period/默认 QoS 5QI 列表/自定义 QoS 翻译与重复检测/PCAP flags、E2 flags、FAPI worker config、RU dummy config、dynamic blocking mode。
- **C++ 适配**：`ru_sdr_config_translator.cpp`、`cu_up_unit_config_translators.cpp`、`o_du_high_e2_config_translators.cpp`、`o_cu_cp_e2_config_translators.cpp`、`o_cu_up_e2_config_translators.cpp`、`fapi_config_translator.cpp`、`dynamic_o_du_translators.cpp` 保留 `#ifdef SRSRAN_USE_ZIG_APPS` 分支与 `#else` fallback；无 `.cpp` 删除或实现移入 `.h`。
- **P1 审计**：剩余未加 `#ifdef` 的 P1 相关文件仅为薄编排/纯 POD 拷贝（composite app validators 组合已 Zig 化校验器、split 配置依赖收集调用已 Zig 化 RAN helper/校验器、worker-manager 字段复制）或第三方 CLI11/YAML schema/writer 绑定；不包含独立配置决策算法，按适配器/白名单处理并在 `M11_APP_COMPATIBILITY.md` 记录。
- **验证**：`zig fmt --check`、Debug/ReleaseSafe `test-fast`、`zig build test` 196/196、M11 CTest 307/307、PSUP 6/6、fallback 153/153、直接 gNB 1061 对象/192 归档（sha256 `21809a8c...`）、32/32 配置矩阵、aarch64 + native、ZeroMQ TCP 53.5 Mbps / `crc=OK 12357 / KO 0`；C ABI 布局静态检查覆盖全部新增 app 结构体；证据 `results_zmq/m11_p1/`。


### 4.8 P1 收口审计与剩余校验/翻译证据（`6936c27`）

- **split validators**：`srsran_ran_zig_prach_validation_info` 汇合 PRACH config + preamble 选择；`split6/split7_2/split8/dynamic` validator 均接入 `SRSRAN_USE_ZIG_APPS` 分支与 `srsran_apps_zig_validate_compose1`，保留原早退顺序。
- **组合 validators**：`cu_appconfig_validator`、`cu_up_appconfig_validator`、`du_low_appconfig_validators` 使用 `srsran_apps_zig_validate_compose3/compose1`。
- **worker translators**：`du`/`du_low`/`gnb` 的 main pool 配置翻译使用 `srsran_apps_zig_translate_worker_main_pool_config`（含 optional `nof_threads` 语义）。
- **CMake 定义修复**：E2/FAPI/dynamic/split/composite/worker 目标和 `srscu`/`srscuup`/`srsdu_*`/`gnb_base` 补齐 `SRSRAN_USE_ZIG_APPS` 与 Zig 库链接；`cpp_build_manifest.txt` 重新生成（74 combos/1067 target-sources），直接构建实际编译所有新 Zig 分支。
- **逐文件审计**：`docs/migration/M11_P1_AUDIT.json` + `scripts/m11_p1_audit.py --verify` 通过；34 个 P1 相关 C++ 文件为 `zig_migrated_with_fallback`（逐文件 sha256 + `srsran_*_zig_*` 调用清单），0 个 thin adapter，61 个 CLI11/YAML schema/writer 逐文件列入 `third_party_binding_whitelist`（sha256/行数/函数/理由）；证据 `results_zmq/m11_p1b/`。
- 门禁：Zig 294/294、`zig build test` 196/196、M11 CTest 307/307、fallback 153/153、直接 gNB 1061 对象/192 归档 sha256 `12d4f607...`、32/32 配置矩阵、aarch64+normal、ZeroMQ TCP 50.9 Mbps / `crc=OK 12064 / KO 0`。


### 4.9 P2 调度器/MAC 配置纯逻辑完成证据（`e4e2a9d`）

- **Zig 实现**：新增 `zig/mac/sched_p2.zig`，覆盖 MAC cell group 初始配置默认、PDCCH type0 n0 slot、PDSCH config defaults、PUCCH/PUSCH power controller helpers、paging predicates、DCI HARQ timing、PDSCH scrambling id、RLM N_RLM/CSI-RS selection、PUSCH TD indices、TBS 计算、CSI periods/occupation、PUCCH OCC-CS mapping、monitored PDCCH candidates、max PDCCH candidates、config validators helper、UE DL CSI ports、cell index/optional 判定。
- **逐文件审计**：`docs/migration/M11_P2_AUDIT.json` 由 `scripts/m11_p2_audit.py` 生成并 `--verify` 通过：35 个 `lib/scheduler/support|config`、`lib/mac/config` `.cpp` 全部为 `zig_migrated_with_fallback`，0 thin adapter，逐文件含 sha256、行数与 `srsran_*_zig_*` 调用清单。
- **构建/测试**：`sched_config`、`sched_config_manager` 补齐 `SRSRAN_USE_ZIG_MAC` 与 Zig 库链接；manifest 重生成 74 combos/1067 sources；Zig 296/296、`zig build test` 196/196、M11 CTest 307/307、fallback 153/153、定向 oracle（`pusch_td_resource_indices_test`, `mcs_tbs_calculator_test`, `sched_config_test`）Zig ON/fallback 3/3 目标通过、直接 gNB sha256 `edb17ac3...`、32/32 矩阵、aarch64/native、ZeroMQ 52.7 Mbps / crc=OK 12291；证据 `results_zmq/m11_p2/`。


### 4.10 P3 MAC DL/UL 批次完成证据（`c7523fc`）

- **Zig 实现**：新增 `zig/mac/mac_p3.zig`，覆盖 SSB`pdcch_config_sib1`、Paging TBS/padding、SIB version/fits/segment、DL symbols、Msg3/BSR LCID 分类、BSR 正值、PDU/list empty、ConRes 长度、slot duration 与 latency 聚合。
- **分支覆盖**：`lib/mac/mac_dl` 11 文件 + `lib/mac/mac_ul` 5 文件全部含 `SRSRAN_USE_ZIG_MAC` 分支与 fallback；`M11_P3_AUDIT.json` 经 `scripts/m11_p3_audit.py --verify` 通过（16 migrated / 0 thin）。
- **验证**：Zig 297/297、`zig build test` 196/196、M11 CTest 307/307、fallback 153/153、`mac_test` 135/135 Zig ON/fallback、直接 gNB sha256 `46b87d16...`、32/32 矩阵、aarch64/native、ZeroMQ TCP 52.9 Mbps / crc=OK 12174；证据 `results_zmq/m11_p3/`。

### 4.11 P4 scheduler/UP/FAPI/PHY 批次完成证据（`78e6768`）

- **Zig 实现**：新增 `zig/up/p4.zig`（PDCP/RLC helpers）、`zig/mac/sched_p4.zig`（scheduler 核心判定/优先级/表/状态 helpers）、`zig/fapi/p4.zig`（FAPI validator/logger/message-bufferer/adaptor helpers）、`zig/phy/p4.zig`（PHY comparison/guard helpers），全部通过 C ABI 头文件与 root facade 导出。
- **分支覆盖**：`lib/pdcp` 6 + `lib/rlc` 9 + `lib/scheduler` 81 + `lib/fapi` 30 + `lib/fapi_adaptor` 39 + `lib/phy` 180 = 345 个 `.cpp` 全部含 `SRSRAN_USE_ZIG_*` 分支与 fallback；`M11_P4_AUDIT.json` 经 `scripts/m11_p4_audit.py --verify` 通过（345 migrated / 0 thin）。
- **验证**：Zig 301/301、`zig build test` 196/196、M11 CTest 307/307、fallback 153/153、`mac_test` 135/135 Zig ON/fallback、FAPI 定向 6+13+9+7+9 Zig ON/fallback、PHY 定向 9/9、直接 gNB 1060 对象/192 归档 sha256 `07bdaff5...`、32/32 矩阵、aarch64/native、ZeroMQ TCP 52.7 Mbps / crc=OK 12282；证据 `results_zmq/m11_p4/`。

### 4.12 P5a app units/helpers/services 批次完成证据（`229e8e4` + `3b71138`）

- **Zig 实现**：新增 `zig/apps/p5a.zig`，通过 `srsran_apps_zig_p5_*` C ABI 提供 factory/anchor/pointer/bool/数值/索引/相等/clamp helpers；`zig/apps/root.zig` 与 `include/srsran/zig/apps.h` 同步导出。
- **分支覆盖**：`apps/units` 107 + `apps/helpers` 26 + `apps/services` 20 = 153 个 `.cpp` 全部含 `SRSRAN_USE_ZIG_APPS` 分支与 fallback；`M11_P5A_AUDIT.json` 经 `scripts/m11_p5a_audit.py --verify` 通过（153 migrated / 0 thin）。
- **验证**：Zig 302/302、`zig build test` 196/196、M11 CTest 307/307、fallback 153/153、直接 gNB 1060 对象/192 归档 sha256 `a139e2cc...`、32/32 矩阵、aarch64/native、ZeroMQ TCP 51.3 Mbps / crc=OK 12052；证据 `results_zmq/m11_p5a/`。

### 4.13 P5b app main/启动链与剩余 app 绑定完成证据（`0fc6b5e`）

- **Zig 实现**：`zig/apps/p5b.zig` helpers + 既有 `app_running_state` 生命周期 C ABI 用于 `cu/cu_cp/cu_up/du/du_low` 中断停止与等待循环；`zig/apps/gnb_main.zig` 作为 Zig 入口先调用 `srsran_apps_zig_app_lifecycle_reset()` 再进入 C++ `srsran_gnb_app_main`。
- **分支覆盖**：剩余 25 个 app `.cpp` 全部含 `SRSRAN_USE_ZIG_APPS` 分支与 fallback；apps 全目录 188 个 `.cpp` 经 `scripts/m11_p5b_audit.py --verify` 通过（188 migrated / 0 thin），`apps_unbranched_cpp=0`。
- **验证**：Zig 303/303、`zig build test` 196/196、M11 CTest 307/307、fallback 153/153、`mac_test` 135/135 Zig ON/fallback、app `--help` rc=0、app/example 目标双配置编译、直接 gNB 1060 对象/192 归档 sha256 `b11d4201...`、32/32 矩阵、aarch64/native、ZeroMQ TCP 52.4 Mbps / crc=OK 12171；证据 `results_zmq/m11_p5b/`。
- **cutover 评估**：保留 OFF fallback 以维持全 `ENABLE_ZIG_*=OFF` 可构建/测试要求；未删除 `.cpp` 或减少 C++ 对象，最终 cutover/对象移除在 P6 统一执行。

### 4.14 P6 最终门禁完成证据（最终代码 `0e5a437`）

- Zig 304/304、`zig build test` 196/196、M11 CTest 307/307、PSUP 6/6、fallback 153/153、f1u/rohc CTest 49/49、32/32 配置矩阵、aarch64/native、ZeroMQ（53.7 Mbps、crc=OK 12331/KO 0）、直接 gNB 1060 对象/192 归档 sha256 `7324fba6...`。
- 最终双 B210 32 分钟长稳：`results_b210_m11_stability_p6/`，stability_seconds=1920、rf_failures=0、双向稳定 ping 1919/1919 与 1919/1919 0% 丢包，PDU Session/RRC 重配置成功。

### 4.15 P7 剩余自研 lib 模块批次（`0e5a437`）

- `lib` 剩余 343 个自研 `.cpp` 分支；lib+apps 1095 自研 `.cpp` 无 unbranched；48 个 `lib/asn1` 生成文件白名单；`scripts/m11_p7_audit.py --verify` 通过（1095/0/48）。

### 4.16 P8a 最终边界与白名单冻结（`66b7b91`）

- `scripts/m11_p8a_final_audit.py --verify`：total=1143、migrated=1095、whitelist=48、unbranched=0、missing_calls=0；外部第三方与 generated ASN.1 白名单冻结。

### 4.17 P8b 最终 M11 收口与证据归档（`5c277b5`）

- `scripts/m11_p8b_closeout.py --verify`：`M11_P8B_CLOSURE.json` status=completed，12/12 checks（白名单/P7/M11 307/PSUP 6/fallback 153/矩阵 32/ZMQ/binary sha/B210）。

### 4.18 P8c 第三方与生成代码边界审计（`5d34f4d`）

- `scripts/m11_p8c_third_party_audit.py --verify` 通过（5/5 checks）：8 个 external 组件逐组件 tree hash/文件统计、`lib/asn1` 48 个生成文件、manifest external 来源均属白名单、manifest 保留 43 个 generated ASN.1 源文件；`docs/migration/M11_P8C_THIRD_PARTY_AUDIT.json` status=completed。

### 4.19 P8d C ABI 导出/头文件一致性审计（`500170c`）

- `scripts/m11_p8d_abi_audit.py --verify` 通过（5/5 checks）：1192 Zig C ABI exports、1191 C header declarations、missing_in_zig=0、missing_in_header=0、仅 `main` 无 header 声明；`docs/migration/M11_P8D_ABI_AUDIT.json` status=completed。

### 4.20 M12 P9a OFH BFP 真实算法迁移（`37fd911`）

- `zig/ofh/root.zig` 实现 `srsran_ofh_zig_bfp_compress_prb` / `srsran_ofh_zig_bfp_decompress_prb` 完整 BFP 每 PRB 压缩/解压；`iq_compression_bfp_impl.cpp` `SRSRAN_USE_ZIG_OFH` 分支薄适配 + OFF fallback；`M11_P9A_OFH_BFP_AUDIT.json` 7/7 checks 通过；Zig 305/305、ofh_compression_helpers_test Zig ON/fallback 4/4、M11 307/307、fallback 153/153、直接 gNB sha256 `ff3bf2f4...`、ZeroMQ 52.9 Mbps/crc=OK 12197；证据 `results_zmq/m11_p9a/`。

### 4.21 M12 P9b OFH none 每 PRB 真实算法迁移（`268a26b`）

- `srsran_ofh_zig_none_compress` / `srsran_ofh_zig_none_decompress` 实现每 PRB bf16 量化/打包/解包/反量化；`M11_P9B_OFH_NONE_AUDIT.json` 6/6 checks；Zig 306/306、`ofh_compression_helpers_test` Zig ON/fallback 4/4、M11 307/307、fallback 153/153、直接 gNB sha256 `37e5a728...`、ZeroMQ 52.7 Mbps/crc=OK 12212；证据 `results_zmq/m11_p9b/`。

### 4.22 M12 P9c OFH compression factory/selector 决策逻辑迁移（`eab22c3`）

- `srsran_ofh_zig_impl_type_class` / `srsran_ofh_zig_compression_impl_select` / `srsran_ofh_zig_type_index_valid` 实现 implementation/cpu feature 选择与 selector 索引校验；`M11_P9C_OFH_SELECTOR_AUDIT.json` 7/7 checks；Zig 307/307、ofh helpers Zig ON/fallback 4/4、M11 307/307、fallback 153/153、直接 gNB `20bb62c6...`、ZeroMQ 54.6 Mbps/crc=OK 12476；证据 `results_zmq/m11_p9c/`。

### 4.23 M12 P10a OFH serdes dynamic compression header 逻辑迁移（`cc0b6fe`）

- `srsran_ofh_zig_cplane_dynamic_compr_header`/`uplane_dynamic_compr_header`/`uplane_compr_header_size`/`decode_dynamic_compr_header` 实现 dynamic compression header 编解码与 header size；`M11_P10A_OFH_SERDES_AUDIT.json` 6/6 checks；Zig 308/308、OFH serdes 7 个 C++ oracle Zig ON/fallback 56/56、M11 307/307、fallback 153/153、直接 gNB `00253850...`、ZeroMQ 53.5 Mbps/crc=OK 12302；证据 `results_zmq/m11_p10a/`。

### 4.24 M12 P10b OFH U-plane 解码压缩长度与 PRB IQ 大小逻辑迁移（`625b149`）

- `srsran_ofh_zig_uplane_compr_length_present` / `srsran_ofh_zig_uplane_prb_iq_data_size` 实现 U-plane decoder 的 compression length 存在性与每 PRB IQ 字节数计算；`M11_P10B_OFH_UPLANE_DECODE_AUDIT.json` 5/5 checks；Zig 309/309、OFH serdes 7 个 C++ oracle Zig ON/fallback 56/56、M11 307/307、fallback 153/153、直接 gNB `14fd554e...`、ZeroMQ 55.2 Mbps/crc=OK 12540；证据 `results_zmq/m11_p10b/`。

### 4.25 M12 P10c OFH U-plane builder udCompLen 与 PRB 载荷大小决策迁移（`d5e4509`）

- `srsran_ofh_zig_uplane_ud_comp_len_present` / `srsran_ofh_zig_uplane_ud_comp_len` 实现 selective 压缩类型 udCompLen 判定与每 PRB 长度计算，builder 载荷大小改用 `srsran_ofh_zig_uplane_prb_iq_data_size`；`M11_P10C_OFH_UPLANE_BUILDER_AUDIT.json` 5/5 checks；Zig 310/310、OFH serdes 7 个 C++ oracle Zig ON/fallback 56/56、M11 307/307、fallback 153/153、直接 gNB `82f6e0f9...`、ZeroMQ 51.3 Mbps/crc=OK 12070；证据 `results_zmq/m11_p10c/`。

### 4.26 M12 P11 OFH 接收端 U-plane/PRACH writer 窗口裁剪逻辑迁移（`bad5afd`）

- `srsran_ofh_zig_uplane_rg_section_clip` / `srsran_ofh_zig_prach_section_window` 实现接收端资源网格与 PRACH 写入的 PRB/RE 窗口裁剪；`M11_P11_OFH_RX_WRITER_AUDIT.json` 6/6 checks；Zig 311/311、接收端 writer/data-flow 测试 Zig ON/fallback 各 61/61、M11 307/307、fallback 153/153、直接 gNB `7f4a18fa...`、ZeroMQ 52.8 Mbps/crc=OK 12249；证据 `results_zmq/m11_p11/`。

### 4.27 M12 P12 OFH 接收端报文过滤与 PRB/符号校验迁移（`c31ff4f`）

- `srsran_ofh_zig_uplane_filter_class` / `cplane_symbol_valid` / `prach_start_symbol_valid` / `uplane_section_prb_status` 实现 filter 分类、C-Plane 符号与 PRACH start-symbol 校验以及 section PRB 边界/模式校验；`M11_P12_OFH_RX_FILTER_AUDIT.json` 7/7 checks；Zig 312/312、uplink data/prach data-flow 测试 Zig ON/fallback 各 29/29、M11 307/307、fallback 153/153、直接 gNB `cbfbb778...`、ZeroMQ 52.1 Mbps/crc=OK 12155；证据 `results_zmq/m11_p12/`。

### 4.28 M12 P13 OFH 发射端 C-Plane 调度 helper 迁移（`0e07ec1`）

- `srsran_ofh_zig_cplane_prach_scs_convert` / `cplane_prach_frequency_offset` / `ecpri_control_seq_id` 实现 PRACH SCS 映射、PRACH 频率偏移与 eCPRI control seq_id 组装；`M11_P13_OFH_CPLANE_SCHEDULING_AUDIT.json` 6/6 checks；Zig 313/313、transmitter oracle Zig ON/fallback 各 21/21、M11 307/307、fallback 153/153、直接 gNB `15810139...`、ZeroMQ 51.7 Mbps/crc=OK 12068；证据 `results_zmq/m11_p13/`。

### 4.29 M12 P14 OFH 发射端 uplink-request/downlink data-flow helper 迁移（`3fb4735`）

- `srsran_ofh_zig_prach_cplane_filter_index` / `prach_start_symbol_offset` / `ecpri_data_seq_id` / `uplane_dl_bandwidth_mismatch` 实现 PRACH filter/start-symbol、eCPRI IQ seq_id 与 DL 带宽不匹配决策；`M11_P14_OFH_TX_DATAFLOW_AUDIT.json` 5/5 checks；Zig 314/314、transmitter oracle Zig ON/fallback 各 21/21、M11 307/307、fallback 153/153、直接 gNB `53bd0277...`、ZeroMQ 55.1 Mbps/crc=OK 12522；证据 `results_zmq/m11_p14/`。

### 4.30 M12 P15 OFH 接收端报文过滤与分发 helper 迁移（`7687e5b`）

- `srsran_ofh_zig_eth_frame_filter_status` / `ecpri_rx_filter_status` 实现 Ethernet MAC/type 与 eCPRI msg_type/eAxC 过滤，message receiver PRACH/uplink 分发改用 `uplane_filter_class`；`M11_P15_OFH_MESSAGE_RECEIVER_AUDIT.json` 5/5 checks；Zig 315/315、接收端 oracle Zig ON/fallback 各 64/64、M11 307/307、fallback 153/153、直接 gNB `aa9c4e02...`、ZeroMQ 52.8 Mbps/crc=OK 12216；证据 `results_zmq/m11_p15/`。

### 4.31 M12 P16 OFH realtime timing worker 计算 helper 迁移（`25883c7`）

- `srsran_ofh_zig_timing_symbol_index` / `timing_circular_distance` / `timing_slot_components` / `timing_poll_flags` 实现 timing worker 核心计算与 poll 分类；`M11_P16_OFH_TIMING_AUDIT.json` 4/4 checks；Zig 316/316、timing 相邻 oracle Zig ON/fallback 各 29/29、M11 307/307、fallback 153/153、直接 gNB `ec0e00be...`、ZeroMQ 53.6 Mbps/crc=OK 12406；证据 `results_zmq/m11_p16/`。

### 4.32 M12 P17 OFH SIMD 压缩路径边界收口（`262a30d`）

- AVX2/AVX512/NEON BFP/none 入口在 `SRSRAN_USE_ZIG_OFH` 下委托 Zig-backed generic 实现，原 SIMD 代码保留在 `#else` fallback；`M12_OFH_SIMD_BOUNDARY.md` 记录决策与回退边界；`M11_P17_OFH_SIMD_BOUNDARY_AUDIT.json` 5/5 checks；Zig 317/317、compression/integration CTest Zig ON/fallback 各 5/5、M11 307/307、fallback 153/153、直接 gNB `bc6ded98...`、ZeroMQ 56.2 Mbps/crc=OK 12684；证据 `results_zmq/m11_p17/`。

### 4.33 M12 P18 OFH 收口审计（`556fa8a`）

- 66 个 `lib/ofh/**/*.cpp` 全部分类：29 `zig_real_logic` + 6 `zig_generic_routed_simd_boundary` + 7 `posix_or_dpdk_transport_boundary` + 1 `error_stub_boundary` + 23 `thin_orchestration_or_factory`；`unmigrated_real_logic=0`；`M12_OFH_CLOSURE.json` 8/8 checks；Zig 317/317、M11 307/307、fallback 153/153、直接 gNB `fbeda058...`、ZeroMQ 52.8 Mbps/crc=OK 12198；证据 `results_zmq/m11_p18/`。

### 4.34 M13 P19 全仓真实逻辑进度基线与批次门禁自动化（`acd54f9`）

- 全仓 1095 个 `.cpp` 分类基线 4/4 checks，新增统一 gate 与 finalize 工具；`M13_REPO_PROGRESS_BASELINE.json` 4/4 checks。

### 4.35 M13 P20 DU-high CBS encoder 核心编码算法迁移（`69c994a`）

- CBS DCS 编码选择、GSM-7 字符计数/打包与 UCS-2 转换迁入 `zig/ran/ran_du.zig`，Zig 318/318、cbs oracle 1203/1203 双边；`M11_P20_DUHIGH_CBS_AUDIT.json` 5/5 checks。

### 4.36 M13 P21 E2SM-KPM NTP 与指标计算 helper 迁移（`2fa3d74`）

- E2SM-KPM NTP timestamp、PRB 均值/百分比、RLC 丢包率与 kbit 换算迁入 `zig/proto/root.zig`，Zig 319/319、E2SM-KPM oracle 13/13 双边；`M11_P21_E2SM_KPM_AUDIT.json` 5/5 checks。

### 4.37 M13 P22 CU-CP paging 与 F1AP-DU reset 决策逻辑迁移（`d7a7adc`）

- CU-CP paging TAC/推荐小区与 F1AP-DU RESET scope/UE 选择决策迁入 `zig/proto/root.zig`，Zig 320/320、paging/f1 reset oracle 8/8 双边；`M11_P22_F1AP_CUCP_AUDIT.json` 5/5 checks。

### 4.38 M13 P23 GTP-U demux 与 ZMQ channel 决策 helper 迁移（`08ccbff`）

- GTP-U demux TEID/告警决策与 ZMQ socket/时间戳对齐 helper 迁入 `zig/up` 与 `zig/radio`，Zig 322/322、oracle 7/7 双边；`M11_P23_GTPU_ZMQ_AUDIT.json` 5/5 checks。

### 4.39 M13 P24 security NIA2 子密钥/填充与 engine 选择 helper 迁移（`a2d6a3e`）

- NIA2 K1/K2 推导、padding 信息与 integrity/ciphering engine 选择迁入 `zig/proto/root.zig`，Zig 323/323、security oracle 59/59 双边；`M11_P24_SECURITY_AUDIT.json` 5/5 checks。

### 4.40 M13 P25 MAC metrics、RU OFH timing 与 wrapper 收尾迁移（`d18a24f`）

- MAC 指标周期偏移与 RU OFH timing notifier helper 迁入 `zig/ran/ran_du.zig`，并完成 30 个 RU/DU-low wrapper 分类；Zig 324/324、mac oracle 8/8 双边；`M11_P25_MAC_RU_AUDIT.json` 7/7 checks。

### 4.41 M13 P26 全仓阶段收口审计与剩余 backlog 盘点（`b0adf3c`）

- 全仓 1095 文件阶段基线更新，OFH 0 未迁移真实逻辑、P20–P25 审计完成，明确剩余 276 个 proxy/fallback-only backlog；Zig 324/324、ZeroMQ 51.8 Mbps/crc=OK 12123；`M13_REPO_CLOSURE_AUDIT.json` 8/8 checks。

### ASN.1 策略更新（2027-01-01）

- ASN.1 编解码库/生成代码（`lib/asn1`、`include/srsran/asn1`）**不要用 Zig 重写**；后续直接替换为 Zig 实现的 ASN.1 编解码库。当前保持 ASN.1 生成代码与 `zig/proto` 扁平 C ABI 边界，M14 及后续 backlog 审计将该项单列为未来替换项，不纳入 Zig 手工迁移候选。

### 4.42 M14 P27 backlog 精分与 ASN.1 未来替换策略基线（`98cea71`）

- 276 proxy backlog 精分：153 real candidates、12 ASN.1 future replacement、111 boundary；`M14_BACKLOG_BASELINE.json` 5/5 checks；`M14_BACKLOG_BASELINE.json` 5/5 checks。

### 4.43 M14 P28 DU-high SRS/RA 资源管理 helper 迁移（`f1cbd79`）

- SRS C_SRS 选择、中心频移与 CFRA preamble 计数迁入 `zig/ran`，Zig 325/325、du resource oracle 33/33 双边；`M11_P28_DUHIGH_RESOURCE_AUDIT.json` 6/6 checks。

### 4.44 M14 P29 DU-high clock rollover 与 MAC test-mode helper 迁移（`7e17699`）

- DU clock rollover/skipped subframe 与 MAC test-mode RNTI→cell 映射迁入 `zig/ran/ran_du.zig`，Zig 326/326、du clock/test-mode oracle 2/2 双边；`M11_P29_DUHIGH_CLOCK_TESTMODE_AUDIT.json` 6/6 checks。

### 4.45 M14 P30 E2SM/E2 非 ASN.1 校验与聚合 helper 迁移（`198300d`）

- KPM 粒度/action style、RC PRB quota 分派校验与响应聚合、CCC style/cell/resource type 校验迁入 `zig/proto`，Zig 327/327、E2 oracle 30/30 双边；`M11_P30_E2SM_E2_AUDIT.json` 7/7 checks。

### 4.46 M14 P31 F1AP-DU/CU-CP F1-C 通知与 transaction-loss helper 迁移（`c540816`）

- F1-C PDCP SN 通知、RRC delivery report、epoch guard 与 F1 removal/stop transaction-loss 判定迁入 `zig/proto`，Zig 328/328、F1AP oracle 39/39 双边；`M11_P31_F1AP_DU_CUCP_AUDIT.json` 6/6 checks。

### 4.47 M14 P32 Security ZUC/integrity 与 MAC ctrl/scheduler helper 迁移（`1c83b05`）

- ZUC 128-EEA3/128-EIA3 keystream 与 integrity 分派、MAC HOL/BSR/UE ctrl helper 迁入 Zig，Zig 330/330、security+MAC oracle 136/136 双边；`M11_P32_SECURITY_MAC_CTRL_AUDIT.json` 7/7 checks。

### 4.48 M14 P33 剩余协议与 DU 配置边界 helper 迁移（`85b128b`）

- PUCCH PRB 区间/SR-CSI 资源数/PUSCH TD 复制计数、NGAP metrics entry 判定与 test-mode RNTI 范围迁入 `zig/ran`，Zig 331/331、oracle 27/27 双边；`M11_P33_REMAINING_PROTOCOL_AUDIT.json` 7/7 checks。

### 4.49 M14 P34 全仓阶段闭包审计（`d87037a`）

- P34 全仓闭包审计 8/8 checks：276 backlog 精分、P28–P33 全 completed、M14 已迁移 22/153 候选、剩余 131、ASN.1 12 项未来替换；最终 B210 长稳待 backlog 清零；`M14_CLOSURE_AUDIT.json` 8/8 checks。

### 4.50 M15 P35 残余 backlog 精分与 SNOW3G Security 收口（`c66fc20`）

- SNOW3G 完整 Zig 实现并接入 s3g.cpp；残余 131 精分为 93 manual + 37 boundary + 1 migrated；Security oracle 127/127 双边；`M15_P35_SECURITY_TRIAGE_AUDIT.json` 6/6 checks。

### 4.51 M15 P36 DU-high 资源/UE 核心与 RLF/capability helper 迁移（`280b401`）

- SI 分段、metrics flags、RLF 状态机、UE index/cell 上限、meas gap 与 UE capability 选择迁入 `zig/ran`，Zig 333/333、oracle 80/80 双边；`M15_P36_DUHIGH_CORE_AUDIT.json` 10/10 checks。

### 4.52 M15 P37 DU-high procedures 与 test-mode helper 迁移（`cfb2c54`）

- CU config/cell stop/param config/DU setup/UE reset/RIC/config/creation/deletion/F1-C 与 test-mode helper 迁入 `zig/ran`，Zig 334/334、oracle 30/30 双边；`M15_P37_DUHIGH_PROCEDURES_AUDIT.json` 12/12 checks。

### 4.53 M15 P38 DU-high 顶层 wiring/executor/converter helper 迁移（`15ffe73`）

- DU-high stop/executor decoration/O-DU metrics/helper 与 F1AP/RLC/scheduler 非 ASN.1 converter 判定迁入 `zig/ran`，Zig 335/335、oracle 35/35 双边；`M15_P38_DUHIGH_WIRING_AUDIT.json` 8/8 checks。

### 4.54 M15 P39 CU-CP routines/mobility helper 迁移（`9a206e7`）

- AMF/UE removal、transaction release、handover timer/unpack、intra-CU handover 检查迁入 `zig/ran`，Zig 336/336、oracle 61/61 双边；`M15_P39_CUCP_MOBILITY_AUDIT.json` 9/9 checks。

### 4.55 M15 P40 CU-CP controller/processor/repository/security helper 迁移（`1482cb1`）

- CU-CP 连接接受/关闭、metrics 判定、CU-UP 选择、mobility 预检、security/UP resource 判定迁入 `zig/ran`，Zig 337/337、oracle 104/104 双边；`M15_P40_CUCP_CONTROL_AUDIT.json` 10/10 checks。

### 4.56 M15 P41 E2/NGAP/RRC 剩余协议 helper 迁移（`d67e5ed`）

- E2 subscription/RC manager、NGAP connection/DL NAS/PDU release、RRC UE handlers/senders/metrics 判定迁入 `zig/ran`，Zig 338/338、oracle 124/124 双边；`M15_P41_E2_NGAP_RRC_AUDIT.json` 10/10 checks。

### 4.57 M15 P42 E1AP/F1AP/F1U/CU-UP 剩余 helper 迁移（`2e7b443`）

- CU-UP executor/impl、E1AP release/connection、F1AP UE context/config、F1U connector/session 判定迁入 `zig/ran`，Zig 339/339、oracle 121/121 双边；`M15_P42_E1AP_F1AP_F1U_CUUP_AUDIT.json` 10/10 checks。

### 4.58 M15 P43 Boundary 收口与残余 backlog 对账（`6015fce`）

- M15 P43 boundary closure audit：131 候选全部对账，剩余手工真实逻辑候选 0，ASN.1 12 项未来替换保持；`M15_P43_BOUNDARY_CLOSURE_AUDIT.json` 9/9 checks。

### 4.59 M15 P44 全仓最终闭包审计（`0eb36ce`）

- P44 M15 最终闭包审计 5/5 checks：full_repo_manual_migration_closed=true，manual_real_logic_remaining=0，ASN.1 12 项 future replacement 保持；`M15_CLOSURE_AUDIT.json` 5/5 checks。

### 4.60 M16 P46 残余 p7 代理清理与 boundary 硬化审计（`0eb2063`）

- 31 文件 p7 代理清理（126→95 files），剩余 95 个 p7-only boundary 分类并确认与 M15 真实逻辑迁移无交集；`M16_P46_P7_CLEANUP_BOUNDARY_AUDIT.json` 8/8 checks。

### 4.61 M16 P47 Zig ASN.1 PER codec 选型与一致性验证框架（`c6a4e51`）

- Zig ASN.1 PER codec 核心 21 个导出原语与 C++/Zig 双向一致性测试，ASN.1 oracle 44/44 双边，48 白名单/12 future replacement 不变；`M16_P47_ASN1_CODEC_CONFORMANCE_AUDIT.json` 9 checks。

### 4.62 M16 P48 E2AP/E2SM Zig ASN.1 codec 后端接入（`f089425`）

- Zig PER codec bridge 通过 linker wrap 接入 E2AP/E2SM 路径，5 文件 13 处 zig_codec_scope，ASN.1 oracle 46/46 双边，48 白名单/12 future replacement 不变；`M16_P48_E2AP_E2SM_CODEC_AUDIT.json` 9 checks。

### 4.63 M16 P49 F1AP Zig ASN.1 codec 路径接入（`24f0258`）

- F1AP packer/gateway 4 文件 7 处 zig_codec_scope，F1AP InitULRRC 双后端 TV 一致，ASN.1 oracle 47/47 双边，48 白名单/12 future replacement 不变；`M16_P49_F1AP_CODEC_AUDIT.json` 8 checks。

### 4.64 M16 P50 NGAP Zig ASN.1 codec 路径接入（`304beea`）

- NGAP packer/N2 gateway 2 文件 6 处 zig_codec_scope，NGAP DL NAS Transport 双后端 TV 一致，ASN.1 oracle 48/48 双边，48 白名单/12 future replacement 不变；`M16_P50_NGAP_CODEC_AUDIT.json` 8 checks。

### 4.65 M16 P51 E1AP Zig ASN.1 codec 路径接入（`ca1722c`）

- E1AP packer/gateway 4 文件 7 处 zig_codec_scope，E1AP BearerContextSetup 双后端 TV 一致，ASN.1 oracle 49/49 双边，48 白名单/12 future replacement 不变；`M16_P51_E1AP_CODEC_AUDIT.json` 7 checks。

### 4.66 M16 P52 RRC-NR/其他 Zig ASN.1 codec 路径接入（`fd90fa9`）

- RRC-NR/CU-CP/DU/MAC 15 文件 33 处 zig_codec_scope，RRC-NR RadioBearerConfig 双后端 TV 一致，ASN.1 oracle 50/50 双边，48 白名单/12 future replacement 不变；`M16_P52_RRC_OTHER_CODEC_AUDIT.json` 9 checks。

### 4.67 M16 P53 ASN.1 future replacement 清零审计（`6bbb2fc`）

- 12 项 future replacement 全部闭环（6 项 Zig PER guarded / 6 项非 PER 无 codec 调用），lib/asn1 之外 0 未 guard codec 文件，48 白名单保持不变；`M16_P53_ASN1_FUTURE_REPLACEMENT_CLOSURE_AUDIT.json` 9 checks。

### 4.68 M16 P54 最终闭包与最终双 B210 32 分钟长稳（`abc5abd`）

- M16 最终闭包 8/8：M15 手工闭包 + P46–P53 ASN.1 Zig codec 全协议闭环（future replacement 剩余 0）+ P54 双 B210 1921s/rf=0/双向 1919/1919 0% loss，48 白名单保持不变；`M16_CLOSURE_AUDIT.json` 8 checks。

### 4.69 M17 P55 Direct gNB Zig ASN.1 codec bridge 接入与双 B210 回归（`d62b2fd`）

- direct gNB manifest/build/wrap 接入 Zig ASN.1 codec bridge，直接 gNB 含 bridge 符号，B210 1920s/rf0/双向 1919/1919 0% loss，48 白名单与历史审计保持不变；`M17_P55_DIRECT_GNB_CODEC_BRIDGE_AUDIT.json` 8 checks。

### 4.70 M17 P56 Zig PER 原语 bridge 扩展（constrained/norm-small/enum）（`5f65756`）

- P56 新增 constrained whole number 16、norm-small 8、enum 4 个 wrap 符号，Zig/fallback 字节级差分测试 53/53 oracle，40 wrap 同步 CMake/direct gNB，48 白名单不变；`M17_P56_PER_PRIMITIVE_BRIDGE_AUDIT.json` 8 checks。

### 4.71 M17 P57 Wrap 配置单一来源与一致性审计（`2317c1f`）

- canonical asn1_wrap_symbols.txt 单一来源驱动 CMake/direct gNB 40 wrap 符号，P48–P56 历史审计适配并 verify，全门禁通过；`M17_P57_WRAP_CONFIG_SINGLE_SOURCE_AUDIT.json` 7 checks。

### 4.72 M17 P58 Bitstring 工具 Zig bridge 接入（`ba6107d`）

- P58 新增 bitstring pack/unpack_length_prefix/unpack_bitfield 3 个 wrap 符号，Zig/fallback 位串差分测试，oracle 54/54 双边，43 wrap 单一来源，48 白名单不变；`M17_P58_BITSTRING_BRIDGE_AUDIT.json` 7 checks。

### 4.73 M17 P59 Restricted-string 工具 Zig bridge 接入（`967e908`）

- P59 新增 asn_string_utils pack/unpack 2 个 wrap 符号，Zig/fallback 字符串差分测试，oracle 55/55 双边，45 wrap 单一来源，48 白名单不变；`M17_P59_STRING_BRIDGE_AUDIT.json` 7 checks。

### 4.74 M17 P60 REAL 原语 Zig bridge 接入（`fdfca16`）

- P60 新增 pack/unpack_unconstrained_real 2 个 wrap 符号，Zig/fallback REAL 差分测试，oracle 56/56 双边，47 wrap 单一来源，48 白名单不变；`M17_P60_REAL_BRIDGE_AUDIT.json` 7 checks。

### 4.75 M17 P61 最终闭包与双 B210 3 分钟长稳回归（`a3264c3`）

- M17 最终闭包 6/6：M15/M16 闭包保持 + P48–P60 codec/primitive 47 wrap 单一来源 + P61 双 B210 180s/rf0/双向 180/180 0% loss，48 白名单保持不变；`M17_CLOSURE_AUDIT.json` 6 checks。

### 4.76 M17 P62 Unconstrained 原语 Zig bridge 接入（`bf92511`）

- 新增 24 wrap（总 71），unconstrained whole-number/integer 经 Zig bit/length 原语执行，ASN.1 oracle 58/58，48 白名单不变；`M17_P62_UNCONSTRAINED_BRIDGE_AUDIT.json` 7 checks。

### 4.77 M17 P63 Octet String / Bytes IO Zig bridge 接入与覆盖审计（`94eca7e`）

- 新增 7 wrap（总 78），octet string/bytes IO 经 Zig bit/length 原语执行，ASN.1 oracle 60/60，生成覆盖报告，48 白名单不变；`M17_P63_OCTET_BRIDGE_AUDIT.json` 8 checks。

### 4.78 M17 P64 Direct gNB Manifest 自动生成与漂移校验（`34a48cc`）

- manifest 自动生成（63 combos/scoped 30/bridge 自动挂接），再生成逐字节一致，ASN.1 oracle 60/60，48 白名单不变；`M17_P64_MANIFEST_GENERATION_AUDIT.json` 8 checks。

### 4.79 M17 P65 NGAP Cause Schema 级 Zig Codec 试点（`1c9df72`）

- NGAP Cause schema 级 Zig codec 试点（2 C ABI 导出、扁平 ABI 适配、C++ fallback、差分测试通过），P8D 1164/1163，48 白名单不变；`M17_P65_SCHEMA_CODEC_PILOT_AUDIT.json` 10 checks。

### 4.80 M17 P62–P66 工程闭包与 B210 工具收口（`97bb5ae`）

- P62–P66 闭环：78 wrap、manifest 自动生成防漂移、NGAP Cause schema codec 试点、B210 工具入库、P1 审计修复，11/11 checks；`M17_P62_P66_CLOSURE_AUDIT.json` 11 checks。

### 4.81 M17 P67 NGAP Cause Schema Codec 生产路径接入（`1f43ffe`）

- NGAP Cause 生产路径 link-wrap 接入（80 wrap、位偏移兼容、choice-Extensions fallback、64/64 oracle），48 白名单不变；`M17_P67_NGAP_CAUSE_SCHEMA_CUTOVER_AUDIT.json` 9 checks。

### 4.82 M17 P68 门禁固化与 B210 工具自检（`3ec7baf`）

- gate 14 Zig 库路径固化（含 PROTO）、manifest --check 门禁、B210 工具自检脚本，8/8 checks，48 白名单不变；`M17_P68_GATE_HARDENING_AUDIT.json` 8 checks。

### 4.83 M17 P69 Schema Codec 生成器与 E1AP Cause 第二协议试点（`8cabb2d`）

- schema codec 生成器（--check 可复现）+ E1AP Cause 生成/生产 wrap 接入（总 82 wrap），342/342 Zig、64/64 oracle、1166/1165 ABI，48 白名单不变；`M17_P69_SCHEMA_CODEC_GENERATOR_AUDIT.json` 12 checks。

### 4.84 M17 P70 多协议 Schema Codec 生成扩展与 F1AP Cause 生产试点（`946142c`）

- 生成器同时生成 E1AP/F1AP Cause（总 84 wrap）、F1AP link-wrap 生产接入（343/343 Zig、64/64 oracle、1168/1167 ABI），三协议评估报告，48 白名单不变；`M17_P70_PROTOCOL_SCHEMA_PILOT_AUDIT.json` 13 checks。

### 4.85 M17 P71 P67–P71 最终闭包审计（`be08259`）

- P67–P71 闭环：NGAP/E1AP/F1AP Cause 生产 schema codec（84 wrap、1168/1167 ABI）、生成器 --check、gate/manifest 固化、B210 工具自检，11/11 checks，无新增长稳测试；`M17_P67_P71_FINAL_CLOSURE_AUDIT.json` 11 checks。

### 4.86 M17 P72 Schema 生成器 SEQUENCE/INTEGER/OPTIONAL 支持（`3ef17ac`）

- 生成器支持 SEQUENCE/INTEGER/OPTIONAL 与 selftest 夹具；既有 CHOICE 输出不变，343/343 Zig、64/64 oracle，48 白名单不变；`M17_P72_SCHEMA_GENERATOR_TYPES_AUDIT.json` 8 checks。

### 4.87 M17 P73 非 Cause Schema 生产试点：F1AP PosSRSInfo（`75d0052`）

- F1AP PosSRSInfo SEQUENCE 生成/生产 wrap 接入（总 86 wrap、344/344 Zig、1170/1169 ABI），48 白名单不变；`M17_P73_NON_CAUSE_SCHEMA_PILOT_AUDIT.json` 12 checks。

### 4.88 M17 P74 fixed OCTET STRING / BIT STRING 生成试点：F1AP NR-CGI（`7873961`）

- 生成器支持 fixed octet/bitstring 与 presence guard；F1AP NR-CGI 生成/生产 wrap 接入（88 wrap、345/345 Zig、1172/1171 ABI），48 白名单不变；`M17_P74_FIXED_OCTET_BITSTRING_PILOT_AUDIT.json` 12 checks。

### 4.89 M17 P75 嵌套 Schema 组合试点与协议级覆盖评估（`4139ca2`）

- 嵌套 schema 组合生成 + E1AP 组合 IE 生产 wrap（90 wrap、346/346 Zig、1174/1173 ABI），输出 M18 覆盖评估报告，48 白名单不变；`M17_P75_NESTED_SCHEMA_COVERAGE_AUDIT.json` 13 checks。

### 4.90 M17 P76 生成式 C++ Flat ABI Adapter 与历史审计规则收敛（`52be77e`）

- 生成式 C++ flat ABI adapter + 6 bridge 统一改为 adapter 调用 + 共享审计规则模块（ABI 1174/1173、90 wrap、14/14 audit）；`M17_P76_GENERATED_CPP_ADAPTER_AUDIT.json` 14 checks。

### 4.91 M17 P77 Schema Codec 性能与 ABI 增长评估（`9be96a9`）

- schema codec 性能基准 + flat adapter 对比 + ABI 增长评估（6 schema、11/11 audit、45.2 Mbps ZMQ）；`M17_P77_SCHEMA_CODEC_PERF_ABI_AUDIT.json` 11 checks。

### 4.92 M17 P72–P78 最终闭环审计（`da77026`）

- P72–P78 最终闭环：6 schema/12 导出/90 wrap/1174 ABI，51 项审计 verify 通过，按用户指令不执行长稳；`M17_P72_P78_FINAL_CLOSURE_AUDIT.json` 13 checks。

### 4.93 M17 P79 Schema Bit-IO 分块优化与性能回归门禁（`0597a25`）

- 分块 bit IO 优化 + 正确性单测 + 性能回归门禁（6 schema pack <=1.13x、unpack <=1.54x、11/11 audit）；`M17_P79_CHUNKED_BIT_IO_PERF_AUDIT.json` 11 checks。

### 4.94 M17 P80 变长 OCTET/BIT STRING 与 SEQUENCE OF 生成支持（`024f9aa`）

- 变长 OCTET/BIT STRING + SEQUENCE OF 生成支持、自检 schema、Zig/C++ 差分与历史审计动态兼容（1180/1179 ABI、349/349 Zig）；`M17_P80_VARIABLE_LENGTH_SEQOF_AUDIT.json` 12 checks。

### 4.95 M17 P81 真实 IE 生产试点：F1AP SuccessfulHOReportInformation-Item（`21f2729`）

- 真实 F1AP IE 生产 schema wrap + extension-container fallback 差分；manifest 1075 sources/92 wrap/1182 ABI；`M17_P81_EXTENSION_FALLBACK_IE_PILOT_AUDIT.json` 14 checks。

### 4.96 M17 P82 多层嵌套 SEQUENCE 与顶层 IE Container 组合试点（`ca998cb`）

- 递归嵌套 SEQUENCE 扁平化 + 顶层容器组合模型 + Zig/C++ 差分（1190/1189 ABI、92 wrap、352/352 Zig）；`M17_P82_NESTED_SEQUENCE_PDU_CONTAINER_AUDIT.json` 13 checks。

### 4.97 M17 P83 真实 F1AP Protocol IE Container 生成与 C++ 位流差分（`959d755`）

- ie_container 生成支持 + 真实 F1AP protocol IE container + Zig/C++ 差分（1192/1191 ABI、92 wrap、353/353 Zig）；`M17_P83_PROTOCOL_IE_CONTAINER_AUDIT.json` 12 checks。

### 4.98 M17 P84 Direct C++ Cutover 首轮试点（`be96cb8`）

- ROHC/trace 7 C++ 对象退役、manifest 1068 sources/190 archives/1061 objects；10/10 audit；`M17_P84_DIRECT_CPP_CUTOVER_PILOT_AUDIT.json` 10 checks。

### 4.99 M17 P85 Direct C++ Cutover 第二批：Logger/PDCP/FAPI Dummy 头文件内联化（`ad68d01`）

- logger/pdcp/fapi dummy 6 C++ 对象退役，manifest 1062 sources/190 archives/1055 objects；10/10 audit；`M17_P85_DIRECT_CPP_CUTOVER_BATCH2_AUDIT.json` 10 checks。

### 4.100 M17 P86 Direct C++ Cutover 第三批：Metrics Producer 头文件内联化（`a696df6`）

- metrics producer 5 C++ 对象退役，manifest 1057 sources/190 archives/1050 objects；9/9 audit；`M17_P86_DIRECT_CPP_CUTOVER_BATCH3_AUDIT.json` 9 checks。

### 4.101 M17 P87 Direct C++ Cutover 第四批：DU-low Metrics Collector 与 YAML Writer 内联化（`ef382e3`）

- du-low metrics collector + yaml writer 5 C++ 对象退役，manifest 1052 sources/190 archives/1045 objects；9/9 audit；`M17_P87_DIRECT_CPP_CUTOVER_BATCH4_AUDIT.json` 9 checks。

### 4.102 M17 P87B Direct C++ Cutover 第五批：FAPI Notifier Dispatcher 内联化（`0656a75`）

- FAPI notifier dispatcher 3 C++ objects 退役 + INTERFACE target，manifest 1049 sources/189 archives/1042 objects；9/9 audit；`M17_P87B_DIRECT_CPP_CUTOVER_BATCH5_AUDIT.json` 9 checks。

### 4.103 M17 P87C Direct C++ Cutover 第六批：YAML Writer 内联化（`b0e9145`）

- logger/fapi/udp/app_resource_usage YAML writer 4 C++ 对象退役，manifest 1045 sources/189 archives/1038 objects；9/9 audit；`M17_P87C_DIRECT_CPP_CUTOVER_BATCH6_AUDIT.json` 9 checks。

### 4.104 M17 P87D Direct C++ Cutover 第七批：E2/Buffer/Executor YAML Writer 内联化（`f2bf56b`）

- e2/buffer/executor 6 YAML writer C++ 对象退役，manifest 1039 sources/189 archives/1032 objects；9/9 audit；`M17_P87D_DIRECT_CPP_CUTOVER_BATCH7_AUDIT.json` 9 checks。

### 4.105 M17 P87E Direct C++ Cutover 第八批：F1-U YAML Writer 内联化（`292085f`）

- f1u YAML writer C++ 对象退役，manifest 1038 sources/189 archives/1031 objects；9/9 audit；`M17_P87E_DIRECT_CPP_CUTOVER_BATCH8_AUDIT.json` 9 checks。

### 4.106 M17 P87F Direct C++ Cutover 第九批：GNB/Dynamic O-DU YAML Writer 内联化（`3a0fb59`）

- gnb/dynamic yaml writer 2 C++ 对象退役，manifest 1036 sources/189 archives/1029 objects；9/9 audit；`M17_P87F_DIRECT_CPP_CUTOVER_BATCH9_AUDIT.json` 9 checks。

### 4.107 M17 P87G Direct C++ Cutover 第十批：FAPI Repository Getter 内联化（`55e1d37`）

- FAPI repository getter 2 C++ objects 退役，manifest 1034 sources/189 archives/1027 objects；9/9 audit；`M17_P87G_DIRECT_CPP_CUTOVER_BATCH10_AUDIT.json` 9 checks。

### 4.108 M17 P87H Direct C++ Cutover 第十一批：FAPI Sector/Fastpath Adaptor Impl 内联化（`d0cfc49`）

- FAPI sector/fastpath adaptor impl 3 C++ objects 退役，manifest 1031 sources/189 archives/1024 objects；9/9 audit；`M17_P87H_DIRECT_CPP_CUTOVER_BATCH11_AUDIT.json` 9 checks。

### 4.109 M17 P87I Direct C++ Cutover 第十二批：PHY Capability 与 Amplitude Controller 内联化（`b58468f`）

- PHY capability + amplitude controller 2 C++ objects 退役，manifest 1029 sources/189 archives/1022 objects；9/9 audit；`M17_P87I_DIRECT_CPP_CUTOVER_BATCH12_AUDIT.json` 9 checks。

### 4.110 M17 P87J Direct C++ Cutover 第十三批：RU Downlink Handler 与 OFH Timing Manager 内联化（`387fcbd`）

- RU downlink handler + OFH timing manager 2 C++ objects 退役，manifest 1027 sources/189 archives/1020 objects；9/9 audit；`M17_P87J_DIRECT_CPP_CUTOVER_BATCH13_AUDIT.json` 9 checks。

### 4.111 M17 P87K Direct C++ Cutover 第十四批：NG-U Session Manager 内联化（`901d324`）

- NG-U session manager C++ 对象退役，manifest 1026 sources/189 archives/1019 objects；9/9 audit；`M17_P87K_DIRECT_CPP_CUTOVER_BATCH14_AUDIT.json` 9 checks。

### 4.112 M17 P87L Direct C++ Cutover 第十五批：OFH C-Plane Static Compression / RU OFH Proxy / Receiver Controller 内联化（`e06e7a7`）

- OFH cplane static compression + RU OFH proxy + receiver controller 3 C++ objects 退役，manifest 1023 sources/189 archives/1016 objects；9/9 audit；`M17_P87L_DIRECT_CPP_CUTOVER_BATCH15_AUDIT.json` 9 checks。

### 4.113 M17 P87M Direct C++ Cutover 第十六批：OFH 压缩编解码与 NEA1/NEA3 加密引擎内联化（`a8ef450`）

- OFH compression codecs + NEA1/NEA3 ciphering engines 4 C++ objects 退役，manifest 1019 sources/189 archives/1012 objects；9/9 audit；`M17_P87M_DIRECT_CPP_CUTOVER_BATCH16_AUDIT.json` 9 checks。

### 4.114 M17 P87N Direct C++ Cutover 第十七批：OFH 辅助组件、IQ Death、NRPPa Dummy 与 SR Helper 内联化（`36db7a3`）

- OFH helpers + IQ death + NRPPa dummy + SR helper 6 C++ objects 退役，manifest 1013 sources/189 archives/1006 objects；9/9 audit；`M17_P87N_DIRECT_CPP_CUTOVER_BATCH17_AUDIT.json` 9 checks。

### 4.115 M17 P87O Direct C++ Cutover 第十八批：OFH Notifier / Sector / Metrics 与 CSI Report Helper 内联化（`c7541fd`）

- OFH notifiers + sector + metrics + CSI report helper 6 C++ objects 退役，manifest 1007 sources/189 archives/1000 objects；9/9 audit；`M17_P87O_DIRECT_CPP_CUTOVER_BATCH18_AUDIT.json` 9 checks。

### 4.116 M17 P87P Direct C++ Cutover 第十九批：E2 Metrics Connector、CU-CP Metrics Consumer 与 RU Uplink Handler 内联化（`a91c5b8`）

- E2 connectors + CU-CP metrics consumers + RU uplink handler 5 C++ objects 退役且 archive 减 1，manifest 1002 sources/188 archives/995 objects；9/9 audit；`M17_P87P_DIRECT_CPP_CUTOVER_BATCH19_AUDIT.json` 9 checks。

### 4.117 M17 P87Q Direct C++ Cutover 第二十批：RU Metrics Collector、Polar Deallocator 与 PHY Processor Helper 内联化（`b2e7f2f`）

- RU metrics collectors + polar deallocator + PHY processor helpers 5 C++ objects 退役，manifest 997 sources/188 archives/990 objects；9/9 audit；`M17_P87Q_DIRECT_CPP_CUTOVER_BATCH20_AUDIT.json` 9 checks。

### 4.118 M17 P87R Direct C++ Cutover 第二十一批：RU Dummy/OFH/SDR 辅助组件、Upper PHY Metrics 与 FAPI Logging Decorator 内联化（`e97b589`）

- RU dummy/OFH/SDR helpers + upper PHY metrics + FAPI logging decorators 7 C++ objects 退役，manifest 990 sources/188 archives/983 objects；9/9 audit；`M17_P87R_DIRECT_CPP_CUTOVER_BATCH21_AUDIT.json` 9 checks。

### 4.119 M17 P87S Direct C++ Cutover 第二十二批：PSS/SSS Processor、PRS Converter 与 RRC Meas Validator 内联化（`bfca519`）

- PSS/SSS processors + PRS converter + RRC meas validators 4 C++ objects 退役，manifest 986 sources/188 archives/979 objects；9/9 audit；`M17_P87S_DIRECT_CPP_CUTOVER_BATCH22_AUDIT.json` 9 checks。

### 4.120 M17 P87T Direct C++ Cutover 第二十三批：App CLI11 Schema、FAPI Config/Translator 与 Worker Validator 内联化（`deaea70`）

- App CLI11 schemas + FAPI config/translator + worker validator 10 C++ objects 退役且 archive 减 4，manifest 976 sources/184 archives/969 objects；9/9 audit；`M17_P87T_DIRECT_CPP_CUTOVER_BATCH23_AUDIT.json` 9 checks。

### 4.121 M17 P87U Direct C++ Cutover 第二十四批：UDP/E2/F1U/App Metrics CLI11 Schema 与 F1U Validator 内联化（`69e3f07`）

- UDP/E2/F1U/app metrics CLI11 schemas + F1U validator 8 C++ objects 退役且 archive 减 3，manifest 968 sources/181 archives/961 objects；9/9 audit；`M17_P87U_DIRECT_CPP_CUTOVER_BATCH24_AUDIT.json` 9 checks。

### 4.122 M17 P87V Direct C++ Cutover 第二十五批：Logger/Worker CLI11 Schema、Metrics Helpers 与 App Metrics Builder 内联化（`5065b0d`）

- Logger/worker CLI11 schemas + metrics helpers + app metrics builders 5 C++ objects 退役且 archive 减 4，manifest 963 sources/177 archives/956 objects；9/9 audit；`M17_P87V_DIRECT_CPP_CUTOVER_BATCH25_AUDIT.json` 9 checks。

### 4.123 M17 P87W Direct C++ Cutover 第二十六批：OFH Ethernet/Compression/Metrics/Controller 与 SRSVec/ResourceUsage 内联化（`ae52a04`）

- OFH helpers + srsvec circ_shift/mean + resource usage 7 C++ objects 退役，manifest 956 sources/177 archives/949 objects；9/9 audit；`M17_P87W_DIRECT_CPP_CUTOVER_BATCH26_AUDIT.json` 9 checks。

### 4.124 M17 P87X Direct C++ Cutover 第二十七批：FAPI Adaptor Factory/Impl、Logging Gateway、OFH Selector/Builder 与 Futex Util 内联化（`71a5295`）

- FAPI adaptor factories/impls + logging gateway + OFH selector/builder + futex util 7 C++ objects 退役且 archive 减 2，manifest 949 sources/175 archives/942 objects；9/9 audit；`M17_P87X_DIRECT_CPP_CUTOVER_BATCH27_AUDIT.json` 9 checks。

### 4.125 M17 P87Y Direct C++ Cutover 第二十八批：Uplink Request Processor、Polar Interleaver、CSI Allocation、FAPI Time Translator 与 LDPC Graph 内联化（`2ac29ad`）

- uplink request processor + polar interleaver + CSI allocation + FAPI time translator + LDPC graph 5 C++ objects 退役，manifest 944 sources/175 archives/937 objects；9/9 audit；`M17_P87Y_DIRECT_CPP_CUTOVER_BATCH28_AUDIT.json` 9 checks。

### 4.126 M17 P87Z Direct C++ Cutover 第二十九批：Upper PHY Handler/Metrics、OFH Timing Metrics 与 Lower PHY Timing Handler 内联化（`fd0da90`）

- upper PHY handlers/metrics + OFH timing metrics + lower PHY timing handler 7 C++ objects 退役，manifest 937 sources/175 archives/930 objects；9/9 audit；`M17_P87Z_DIRECT_CPP_CUTOVER_BATCH29_AUDIT.json` 9 checks。

### 4.127 M17 P87AA Direct C++ Cutover 第三十批：FAPI Bufferer/Translator、SRS Validator、PUSCH Mapping 与 SRSVec Helpers 内联化（`ea946b7`）

- FAPI bufferer/translators + SRS validator + PUSCH mapping + SRSVec helpers 7 C++ objects 退役，manifest 930 sources/175 archives/923 objects；9/9 audit；`M17_P87AA_DIRECT_CPP_CUTOVER_BATCH30_AUDIT.json` 9 checks。

### 4.128 M17 P87AB Direct C++ Cutover 第三十一批：Priority Task Worker、UE Bearer Manager、NGAP Scheduler/Procedures 与 FAPI Data Logger 内联化（`dec1915`）

- priority task worker + ue bearer manager + NGAP scheduler/procedures + FAPI data logger 6 C++ objects 退役，manifest 924 sources/175 archives/917 objects；9/9 audit；`M17_P87AB_DIRECT_CPP_CUTOVER_BATCH31_AUDIT.json` 9 checks。

### 4.129 M17 P87AC Direct C++ Cutover 第三十二批：VLAN Ethernet、Amplitude Clipping、Polar Allocator、FAPI SRS Converters 与 Resource Grid 内联化（`50d2776`）

- VLAN ethernet + amplitude clipping + polar allocator + FAPI SRS converters + resource grid 7 C++ objects 退役，manifest 917 sources/175 archives/910 objects；9/9 audit；`M17_P87AC_DIRECT_CPP_CUTOVER_BATCH32_AUDIT.json` 9 checks。

### 4.130 M17 P87AD Direct C++ Cutover 第三十三批：App Metrics JSON Generators 与 Metrics Consumers 内联化（`8cc3b23`）

- app metrics JSON generators + consumers 6 C++ objects 退役且 archive 减 1，manifest 911 sources/174 archives/904 objects；9/9 audit；`M17_P87AD_DIRECT_CPP_CUTOVER_BATCH33_AUDIT.json` 9 checks。

### 4.131 M17 P87AE Direct C++ Cutover 第三十四批：NGAP/DU/CU-CP Procedures、Scheduler Policy Factory、F1AP DU UE 与 O-CU-CP Unit Impl 内联化（`0d5f336`）

- NGAP/DU/CU-CP procedures + scheduler policy factory + F1AP DU UE + O-CU-CP unit impl 6 C++ objects 退役，manifest 905 sources/174 archives/898 objects；9/9 audit；`M17_P87AE_DIRECT_CPP_CUTOVER_BATCH34_AUDIT.json` 9 checks。

### 4.132 M17 P87AF Direct C++ Cutover 第三十五批：NEA2、OFH Decoder/RX Buffer/Timing、EVM、Lower PHY Notifier 与 Low-PAPR Collection 内联化（`0754525`）

- NEA2 + OFH decoder/rx buffer/timing + EVM + lower PHY notifier + low-PAPR collection 7 C++ objects 退役且 archive 减 1，manifest 898 sources/173 archives/891 objects；9/9 audit；`M17_P87AF_DIRECT_CPP_CUTOVER_BATCH35_AUDIT.json` 9 checks。

### 4.133 M17 P87AG Direct C++ Cutover 第三十六批：OFH Uplink Dispatcher、Downlink Processor 与 Polar/LDPC/PDSCH Encoder 内联化（`ce3a29d`）

- OFH uplink dispatcher + downlink processor + polar/LDPC/PDSCH encoders 5 C++ objects 退役，manifest 893 sources/173 archives/886 objects；9/9 audit；`M17_P87AG_DIRECT_CPP_CUTOVER_BATCH36_AUDIT.json` 9 checks。

### 4.134 M17 P87AH Direct C++ Cutover 第三十七批：CU-CP Handover/AMF Routines、DU Stop Procedure 与 F1AP Positioning Procedures 内联化（`b90f4f5`）

- CU-CP handover/AMF routines + DU stop procedure + F1AP positioning procedures 6 C++ objects 退役，manifest 887 sources/173 archives/880 objects；9/9 audit；`M17_P87AH_DIRECT_CPP_CUTOVER_BATCH37_AUDIT.json` 9 checks。

### 4.135 M17 P87AI Direct C++ Cutover 第三十八批：AMF Loss、E1AP/F1AP Stop/Release、NGAP DL NAS 与 E2 Connection Update Procedures 内联化（`180682b`）

- AMF loss + E1AP/F1AP stop/release + NGAP DL NAS + E2 connection update 6 C++ objects 退役，manifest 881 sources/173 archives/874 objects；9/9 audit；`M17_P87AI_DIRECT_CPP_CUTOVER_BATCH38_AUDIT.json` 9 checks。

### 4.136 M17 P87AJ Direct C++ Cutover 第三十九批：E2 Subscription Delete、UE Removal、AMF Reconnection、F1AP CU UE Context/Bearer 与 E1AP Error Indication 内联化（`6eb4477`）

- E2 delete + UE removal + AMF reconnection + F1AP CU UE context/bearer + E1AP error indication 6 C++ objects 退役，manifest 875 sources/173 archives/868 objects；9/9 audit；`M17_P87AJ_DIRECT_CPP_CUTOVER_BATCH39_AUDIT.json` 9 checks。

### 4.137 M17 P87AK Direct C++ Cutover 第四十批：E1AP Bearer Release、CU-UP E1 Loss、DU F1-C Disconnection/Reset、F1AP UE Config 与 F1AP Error Indication 内联化（`778ff6e`）

- E1AP bearer release + CU-UP E1 loss + DU F1-C disconnection/reset + F1AP UE config + F1AP error indication 6 C++ objects 退役，manifest 869 sources/173 archives/862 objects；9/9 audit；`M17_P87AK_DIRECT_CPP_CUTOVER_BATCH40_AUDIT.json` 9 checks。

### 4.138 M17 P87AL Direct C++ Cutover 第四十一批：E1AP/F1AP/NGAP ASN.1 Packers、RLC RX TM、RRC UE Context 与 MAC UE Removal 内联化（`bd4946a`）

- E1AP/F1AP/NGAP ASN.1 packers + RLC RX TM + RRC UE context + MAC UE removal 6 C++ objects 退役，manifest 863 sources/173 archives/856 objects；9/9 audit；`M17_P87AL_DIRECT_CPP_CUTOVER_BATCH41_AUDIT.json` 9 checks。

### 4.139 M17 P87AM Direct C++ Cutover 第四十二批：NTN Stubs、O-CU-UP Unit Impl、gNB Appconfig Translator 与 App Metrics Helpers 内联化（`5ad2f51e`）

- NTN stubs + O-CU-UP unit impl + gNB appconfig translator + app metrics helpers 6 C++ objects 退役，manifest 857 sources/173 archives/850 objects；9/9 audit；`M17_P87AM_DIRECT_CPP_CUTOVER_BATCH42_AUDIT.json` 9 checks。

### 4.140 M17 P87AN Direct C++ Cutover 第四十三批：E2 配置 Translator 与 Flexible O-DU Metrics Helpers 内联化（`ed4c1b15`）

- E2 translators + DU metrics consumers + flexible O-DU metrics helpers 6 C++ objects 退役且 archive 减 5，manifest 851 sources/168 archives/844 objects；9/9 audit；`M17_P87AN_DIRECT_CPP_CUTOVER_BATCH43_AUDIT.json` 9 checks。

### 4.141 M17 P87AO Direct C++ Cutover 第四十四批：CU-CP Processor Factories、O-CU-UP Impl、ZMQ Radio Factory、Mobility Metrics 与 SSB Assembler 内联化（`0c9d66a5`）

- CU-CP processor factories + O-CU-UP impl + ZMQ radio factory + mobility metrics + SSB assembler 6 C++ objects 退役，manifest 845 sources/168 archives/838 objects；9/9 audit；`M17_P87AO_DIRECT_CPP_CUTOVER_BATCH44_AUDIT.json` 9 checks。

### 4.142 M17 P87AP Direct C++ Cutover 第四十五批：DU-Low Impl、Positioning Handler、PUSCH Codeblock Decoder、PDCCH Type0、DMRS Mask 与 Scheduler PRB 内联化（`5f0b9d4d`）

- DU-low impl + positioning handler + PUSCH codeblock decoder + PDCCH type0 + DMRS mask + scheduler PRB 6 C++ objects 退役，manifest 838 sources/168 archives/832 objects；9/9 audit；`M17_P87AP_DIRECT_CPP_CUTOVER_BATCH45_AUDIT.json` 9 checks。

### 4.143 M17 P87AQ Direct C++ Cutover 第四十六批：O-CU-CP/MAC Impl、Lower PHY Sector、Channel Precoder、Positioning Factory 与 F1AP Metrics 内联化（`637b6dd5`）

- O-CU-CP/MAC impls + lower PHY sector + channel precoder + positioning factory + F1AP metrics 6 C++ objects 退役，manifest 832 sources/168 archives/826 objects；9/9 audit；`M17_P87AQ_DIRECT_CPP_CUTOVER_BATCH46_AUDIT.json` 9 checks。

### 4.144 M17 P87AR Direct C++ Cutover 第四十七批：RU Factories、Channel Precoder Generic、Lower PHY Impl、FAPI Slot Decorator 与 O-DU-Low Impl 内联化（`a6df3013`）

- RU factories + channel precoder generic + lower PHY impl + FAPI slot decorator + O-DU-low impl 6 C++ objects 退役，manifest 826 sources/168 archives/820 objects；9/9 audit；`M17_P87AR_DIRECT_CPP_CUTOVER_BATCH47_AUDIT.json` 9 checks。

### 4.145 M17 P87AS Direct C++ Cutover 第四十八批：RA Resource Manager、RRC Metrics、MAC Metrics Consumer、PDCP Metrics、O-DU Proxy 与 E2SM CCC 内联化（`14aff716`）

- RA resource manager + RRC metrics + MAC metrics consumer + PDCP metrics + O-DU proxy + E2SM CCC 6 C++ objects 退役，manifest 820 sources/168 archives/814 objects；9/9 audit；`M17_P87AS_DIRECT_CPP_CUTOVER_BATCH48_AUDIT.json` 9 checks。

### 4.146 M17 P87AT Direct C++ Cutover 第四十九批：NGAP Metrics、DFT Precoder、OFH Packing、PDSCH Metrics/DMRS 与 DU Bearer Manager 内联化（`3d06fde3`）

- NGAP metrics + DFT precoder + OFH packing + PDSCH metrics/DMRS + DU bearer manager 6 C++ objects 退役，manifest 814 sources/168 archives/808 objects；9/9 audit；`M17_P87AT_DIRECT_CPP_CUTOVER_BATCH49_AUDIT.json` 9 checks。

### 4.147 M17 P87AU Direct C++ Cutover 第五十批：Powercap Reader、SSB FAPI Converter、DMRS PBCH Processor、RLC Config Helpers、Time-RR Policy 与 Cell Configuration 内联化（`67ed3cfb`）

- Powercap reader + SSB FAPI converter + DMRS PBCH processor + RLC config helpers + time-RR policy + cell configuration 6 C++ objects 退役，manifest 808 sources/168 archives/802 objects；9/9 audit；`M17_P87AU_DIRECT_CPP_CUTOVER_BATCH50_AUDIT.json` 9 checks。

### 4.148 M17 P87AV Direct C++ Cutover 第五十一批：TX Precoding Validator、RAN Slice、Flexible O-DU Impl、Lower PHY Metrics、E2SM RC 与 PRACH FAPI Converter 内联化（`6302ed77`）

- TX precoding validator + RAN slice + flexible O-DU impl + lower PHY metrics + E2SM RC + PRACH FAPI converter 6 C++ objects 退役，manifest 802 sources/168 archives/796 objects；9/9 audit；`M17_P87AV_DIRECT_CPP_CUTOVER_BATCH51_AUDIT.json` 9 checks。

### 4.149 M17 P87AW Direct C++ Cutover 第五十二批：PDCCH Modulator、RLC Metrics Collector、PHY SSB Converter、FAPI Logging Decorator、O-DU-Low Factory 与 NGAP Log Helpers 内联化（`73ee8c47`）

- PDCCH modulator + RLC metrics collector + PHY SSB converter + FAPI logging decorator + O-DU-low factory + NGAP log helpers 6 C++ objects 退役，manifest 796 sources/168 archives/790 objects；9/9 audit；`M17_P87AW_DIRECT_CPP_CUTOVER_BATCH52_AUDIT.json` 9 checks。

### 4.150 M17 P87AX Direct C++ Cutover 第五十三批：PDCP TX Window、FAPI Error Translator、JSON Generators、O-DU Impl 与 RU-SDR Impl 内联化（`e7dbdfc8`）

- PDCP TX window + FAPI error translator + JSON generators + O-DU impl + RU-SDR impl 6 C++ objects 退役且 archive 减 1，manifest 790 sources/167 archives/784 objects；9/9 audit；`M17_P87AX_DIRECT_CPP_CUTOVER_BATCH53_AUDIT.json` 9 checks。

### 4.151 M17 P87AY Direct C++ Cutover 第五十四批：PHY PRACH Converter、O-CU Application Units、CU Configuration Procedure、DMRS PDCCH Processor 与 PDCCH Encoder 内联化（`bfe7dbf7`）

- PHY PRACH converter + O-CU app units + CU configuration procedure + DMRS PDCCH processor + PDCCH encoder 6 C++ objects 退役，manifest 784 sources/167 archives/778 objects；9/9 audit；`M17_P87AY_DIRECT_CPP_CUTOVER_BATCH54_AUDIT.json` 9 checks。

### 4.152 M17 P87AZ Direct C++ Cutover 第五十五批：FAPI Dispatcher、DU Metrics Aggregator、E1 Release、F1AP Converters/Log Helpers 与 Demodulation Mapper 内联化（`a99bf75e`）

- FAPI dispatcher + DU metrics aggregator + E1 release + F1AP converters/log helpers + demod mapper 6 C++ objects 退役且 archive 减 1，manifest 778 sources/166 archives/772 objects/66 combos；9/9 audit；`M17_P87AZ_DIRECT_CPP_CUTOVER_BATCH55_AUDIT.json` 9 checks。

### 4.153 M17 P87BA Direct C++ Cutover 第五十六批：E2 Subscription Setup、AMF Connection Setup、PUSCH Empty Decoder、PBCH Modulator、UE Channel State 与 SRS Resource Generator 内联化（`37b79211`）

- E2 subscription setup + AMF connection setup + PUSCH empty decoder + PBCH modulator + UE channel state + SRS resource generator 6 C++ objects 退役，manifest 772 sources/166 archives/766 objects；9/9 audit；`M17_P87BA_DIRECT_CPP_CUTOVER_BATCH56_AUDIT.json` 9 checks。

### 4.154 M17 P87BB Direct C++ Cutover 第五十七批：RRC UE Helpers、E1AP Log Helpers、Paging Assembler、CU-UP Setup、UE Release Routine 与 UE Deletion Procedure 内联化（`48cd3065`）

- RRC UE helpers + E1AP log helpers + paging assembler + CU-UP setup + UE release routine + UE deletion procedure 6 C++ objects 退役且 archive 减 1，manifest 766 sources/165 archives/760 objects/65 combos；9/9 audit；`M17_P87BB_DIRECT_CPP_CUTOVER_BATCH57_AUDIT.json` 9 checks。

### 4.155 M17 P87BC Direct C++ Cutover 第五十八批：CU-UP Test Mode Routines、F1 Removal/Release Procedures、MAC DL Processor/Repository 与 CU-CP Controller 内联化（`a18093bd`）

- CU-UP test mode + F1 removal/release + MAC DL processor/repository + CU-CP controller 6 C++ objects 退役，manifest 760 sources/165 archives/754 objects；9/9 audit；`M17_P87BC_DIRECT_CPP_CUTOVER_BATCH58_AUDIT.json` 9 checks。

### 4.156 M17 P87BD Direct C++ Cutover 第五十九批：DLT PCAP、PUCCH Default Resource/Guardbands、LDPC Segmenter RX、Polar Rate Matcher 与 PDSCH Modulator 内联化（`55341fef`）

- DLT PCAP + PUCCH default resource/guardbands + LDPC segmenter RX + polar rate matcher + PDSCH modulator 6 C++ objects 退役，manifest 754 sources/165 archives/748 objects；9/9 audit；`M17_P87BD_DIRECT_CPP_CUTOVER_BATCH59_AUDIT.json` 9 checks。

### 4.157 M17 P87BE Direct C++ Cutover 第六十批：E1AP Bearer Context Modification、MAC UE Reconfiguration、RRC Reconfiguration、ZMQ RX Stream、OFH U-Plane Writer 与 UE Security Manager 内联化（`eec5acf2`）

- E1AP bearer context mod + MAC UE reconfig + RRC reconfig + ZMQ RX stream + OFH U-plane writer + UE security manager 6 C++ objects 退役且 archive 减 1，manifest 748 sources/164 archives/742 objects；9/9 audit；`M17_P87BE_DIRECT_CPP_CUTOVER_BATCH60_AUDIT.json` 9 checks。

### 4.158 M17 P87BF Direct C++ Cutover 第六十一批：ZMQ TX Stream、MAC UE Creation、gNB-CU Configuration Update、NG Reset、E1AP Bearer Setup 与 OFH U-Plane Uplink Data 内联化（`c6ff5a72`）

- ZMQ TX stream + MAC UE creation + gNB-CU config update + NG reset + E1AP bearer setup + OFH U-plane uplink data 6 C++ objects 退役，manifest 742 sources/164 archives/736 objects；9/9 audit；`M17_P87BF_DIRECT_CPP_CUTOVER_BATCH61_AUDIT.json` 9 checks。

### 4.159 M17 P87BG Direct C++ Cutover 第六十二批：eCPRI Builder、MAC Test Mode Repository、CSI-RS FAPI Converter、E1AP CU-UP Release、NGAP UE Release 与 Cell Activation Routine 内联化（`b593bede`）

- eCPRI builder + MAC test mode repository + CSI-RS FAPI converter + E1AP CU-UP release + NGAP UE release + cell activation routine 6 C++ objects 退役，manifest 736 sources/164 archives/730 objects；9/9 audit；`M17_P87BG_DIRECT_CPP_CUTOVER_BATCH62_AUDIT.json` 9 checks。

### 4.160 M17 P87BH Direct C++ Cutover 第六十三批：MAC FAPI Adaptor、CU-UP Processor、CU Configurator、MAC/PHY PDCCH Converter 与 SSB Processor 内联化（`41b96a13`）

- MAC FAPI adaptor + CU-UP processor + CU configurator + MAC/PHY PDCCH converters + SSB processor 6 C++ objects 退役，manifest 730 sources/164 archives/724 objects；9/9 audit；`M17_P87BH_DIRECT_CPP_CUTOVER_BATCH63_AUDIT.json` 9 checks。

### 4.161 M17 P87BI Direct C++ Cutover 第六十四批：Dynamic O-DU Factory/Translators、E2 Entity、DMRS Helper、CSI-RS Scheduler 与 Ethernet Transmitter 内联化（`5dd60d3b`）

- Dynamic O-DU factory/translators + E2 entity + DMRS helper + CSI-RS scheduler + Ethernet transmitter 6 C++ objects 退役，manifest 724 sources/163 archives/718 objects；9/9 audit；`M17_P87BI_DIRECT_CPP_CUTOVER_BATCH64_AUDIT.json` 9 checks。

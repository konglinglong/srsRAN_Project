# M11 覆盖率与缺口人工评审

- 日期：2026-12-31
- 范围：`zig/apps`（CPU affinity 解析、RU OFH 应用配置校验/时序转换/MAC 解析、DU low/SDR RU/CU-UP/Split 6 O-DU low/CU-CP AMF/mobility/QoS(PDCP/RLC)、DU-high cell/SRB/QoS RLC/TDD/SIB/slicing/test-mode/PRACH/NTN/cell aggregation/base-cell/ARFCN-band/PDCCH/PUCCH early/resource computation/CORESET#0 配置校验、gNB slice 自动推导、应用资源指标、信号处理状态机及注册、生命周期/cmdline）、`zig build gnb` 无 CMake 直接构建驱动
- 结论：应用层可独立迁移的纯逻辑、校验决策、指标计算、信号处理、进程生命周期 stop 循环与 cmdline 列表切分已迁入 Zig；`zig build gnb` 已不调用 CMake。**但自研 C++ 应用装配、CLI11/YAML 配置框架、核心 C++ 模块、第三方库适配、实时执行器与事件循环边界仍保留（约 1137 个自研 `.cpp`，已物理删除 6 个 RAN `.cpp` 单元），M11 退出条件尚未满足，不能视为完成**。按 2026-12-31 策略，中间迭代不跑双 B210 长稳，最终长稳待全部自研代码迁移到 Zig 后执行。

## 1. 已有验证（提交 `13669a3`、`7f92e59`、`0b6d964`、`1d4a537`、`d2765a2`、`5463fef`、`9d539f4`、`5968a0b`、`53d0ec9`、`87f9690`、`686dd24`、`f54f536`、`9faf8a8`、`7d871bb`、`9d1a411`、`d553b1a`、`ebea6de`、`9db3f1b`、`5d2217d`、`dbc67cd`、`805f624`、`3438b16`、`725e124`、`3a1e3f3`、`b99c76d`、`152449e`、`6598314`、`9b03a6e`、`d0d1407`、`6d9e7e7`、`550bde2`、`355ce8a`、`ef4a80b`、`535ad45`、`6889893`、`52e4b71`、`9917d51`、`ee3fe6c`、`1bc2ebc`、`fb4e9f2`、`1d01536`、`549be2a`、`5f0d1a1`）

- Zig 测试声明 **253/253**（原有 208 + `apps_tests.zig` 29 个测试组覆盖 57 个 apps 导出 + `config_tests.zig` 安全算法偏好列转换测试 + `up_tests.zig` PSUP/GTP-U header/IE 编解码测试 + `ran_tests.zig` TDD/PDCCH/SCH/SRS/VRB/PTRS/Type0-CSS/CORESET/SRS-info/SearchSpace0/CSI-report/PUSCH-antenna 测试）；
- `./scripts/zig-fast.sh build test-fast`：Debug 与 ReleaseSafe 均 exit 0；
- `./scripts/zig-fast.sh build test`：196/196 通过；
- M11 CTest（Zig ON）：**252/252** 通过（含既有 affinity/RU OFH app oracle 6 项、`du_low_and_ru_sdr_config_validator_test` 14 项（含 `du_low_config_translator_app_test` 2 项）、`cu_up_and_split6_config_validator_test` 5 项、`cu_cp_config_validator_app_test` 11 项、`du_high_config_validator_app_test` 15 项、`du_high_config_translator_app_test` 5 项、`tdd_ul_dl_config_test` 3 项、`cce_to_prb_mapping_test` 3 项、`gtpu_test` 3 项、`sch_segmentation_test` 1 项、`srs_bandwidth_configuration_test` 1 项、`gtpu_ie_test` 4 项、`vrb_to_prb_test` 1 项、`ptrs_pattern_test` 2 项、`pdcch_type0_css_occasions_test` 3 项、`pdcch_type0_css_coreset_config_test` 1 项、`srs_information_test` 2 项、`search_space_test` 2 项、`csi_report_config_helpers_test` 3 项、`pusch_antenna_port_mapping_test` 2 项、`prach_frequency_mapping_test` 1 项、`pusch_uci_beta_offset_test` 2 项、`prach_cyclic_shifts_test` 1 项、`frequency_allocation_type_test` 1 项；另有 `psup_packing_test` 6/6 在 Zig ON/fallback 均通过、`du_high_scheduler_cell_metrics_consumer_stdout_test` 及 M10 159 项回归）；
- fallback（全 `ENABLE_ZIG_*=OFF` 含 `ENABLE_ZIG_APPS=OFF`）：受影响目标（含新增 `srsran_o_du_low_unit_helpers`、`srsran_split_8_app_unit_helpers`、`srsran_cu_up_app_unit`、`srsran_flexible_o_du_low_split_6`、`srsran_cu_cp_app_unit`、`srsran_du_high_unit_helpers`、`gnb` 与新测试）构建通过，app 相关测试 **56/56** 通过（合计 PSUP/TDD/CCE/GTP-U/GTP-IE/SCH/SRS/VRB/PTRS/Type0-CSS/CORESET/SRS-info/SearchSpace0/CSI-report/PUSCH-antenna/PRACH-frequency/PUSCH-UCI-beta/PRACH-cyclic/CSI-RS-freq fallback **98/98**）；
- 配置兼容：直接构建 `zig-out/bin/gnb` 与 fallback 的 `gnb` 对 32 个配置文件 `--dryrun` 的退出码与输出完全一致（32/32，`results_zmq/m11_final43/config_matrix.txt`）；
- 信号分发驱动测试：SIGTERM 回调分发成功；GCC/ASAN 早期 app 测试 2/2 rc=0（未重跑本轮新增纯标量 oracle 的 sanitizer）；
- `zig build gnb`：不调用 CMake，直接编译 1055 个 C++ 对象（192 个归档）并链接 Zig 库，exit 0；二进制 sha256 `c8e033fd...`；
- `./scripts/zig-fast.sh build -Dcmake=false -Dtarget=aarch64-linux-gnu`：exit 0；
- ZeroMQ `results_zmq/m11_final43/zmq/` 通过（crc=OK 12287、KO 0、TCP 52.7 Mbps、三向 ping 0% 丢包）；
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
| RAN PUSCH antenna port mapping（`ee3fe6c`） | 低 | 两个 row index helper 迁入 `zig/ran` 并由头文件 inline 适配；物理删除 `lib/ran/pusch/pusch_antenna_port_mapping.cpp`，CMake/manifest 同步移除，C++ 对象 1061→1060、自研 `.cpp` 1143→1142；新增 2 项 oracle 通过。 |
| RAN PRACH frequency mapping（`1bc2ebc`） | 低 | 复用既有 Zig 导出，将 C++ 适配/fallback 内联进头文件；物理删除 `lib/ran/prach/prach_frequency_mapping.cpp` 并同步 CMake/manifest，C++ 对象 1060→1059、自研 `.cpp` 1142→1141；既有全组合 oracle 通过。 |
| RAN PUSCH UCI beta offset（`fb4e9f2`） | 低 | 复用既有 Zig 表导出，将适配/fallback 内联并统一 `uci_mapping.h` 声明；物理删除 `lib/ran/pusch/pusch_uci_beta_offset.cpp`，C++ 对象 1059→1058、自研 `.cpp` 1141→1140；新增 2 项全表 oracle 通过。 |
| RAN PRACH cyclic shifts（`1d01536`） | 低 | 复用既有 Zig 表导出，将适配/7 表 fallback 内联进头文件；物理删除 `lib/ran/prach/prach_cyclic_shifts.cpp` 并同步 CMake/manifest，C++ 对象 1058→1057、自研 `.cpp` 1140→1139；既有全表 oracle 通过。 |
| RAN CSI-RS frequency allocation（`549be2a`） | 低 | 复用既有 Zig bitpos scale 导出，将适配/fallback 内联进头文件；物理删除 `lib/ran/csi_rs/frequency_allocation_type.cpp`，C++ 对象 1057→1056、自研 `.cpp` 1139→1138；新增 1 项 oracle 通过。 |
| RAN SRS bandwidth configuration（`5f0d1a1`） | 低 | 复用既有 Zig 表导出，将适配/4×64 表 fallback 内联进头文件；物理删除 `lib/ran/srs/srs_bandwidth_configuration.cpp`，C++ 对象 1056→1055、自研 `.cpp` 1138→1137；既有全表 oracle 通过。 |
| gNB slice 自动推导 | 低 | DU slice 去重与 CU-CP slice 缺失补齐迁入 Zig；`slicing.yml` dryrun 输出与 fallback 完全一致；Zig 单测覆盖重复/已有 slice。 |
| 应用资源指标 | 低 | CPU 利用率、内存 MB 与能耗环形差值/功率计算迁入 Zig，保留原浮点公式；能耗与功率由 Zig 单测覆盖；`du_high_scheduler_cell_metrics_consumer_stdout_test` 通过；能耗算法保留 CPU 端真实读取 `getrusage`/powercap 边界。 |
| 信号处理与生命周期/cmdline | 低 | 注册、SIGINT/SIGTERM/SIGHUP/SIGALRM 状态机与 5 秒 alarm 清理逻辑、stop 循环、命令列表切分迁入 Zig；独立驱动测试验证 SIGTERM 分发；C++ 接口 ABI 未变；信号处理使用原子 handler 指针与 `write(2)`。 |
| 应用 `main`/CLI11/YAML/进程装配 | **未下线（阻塞 M11 退出）** | `apps/gnb`、`cu`、`cu_cp`、`cu_up`、`du`、`du_low` 的 `main`、CLI11 schema、YAML writer、component factory/executor/timer 编排仍由 C++ 承担；通过 32/32 配置矩阵与 ZeroMQ 覆盖；不宣称已完成物理删除 C++。 |
| 第三方 C/C++ 边界 | 保留 | CLI11、yaml-cpp、nlohmann::json、fmt、UHD、DPDK、ZeroMQ、ASN.1 生成代码及系统 C API 保留在既有目录与构建选项下；DPDK 仍可选且默认关闭。 |
| `zig build` 独立生成最终 `gnb` | **构建编排已通过；物理 C++ 未删除** | `1d4a537` 起 `zig build gnb` 不调用 CMake：`gen_cpp_build_manifest.py` 生成 70 组 flags/192 归档 manifest，`build_gnb_direct.py` 调用系统 `ccache`/`g++`/`ar` 编译 1055 个剩余 C++ 对象并链接 Zig 静态库，Zig `main` 调用 `srsran_gnb_app_main`；产物复制到 `build/apps/gnb/gnb`。仍编译自研 C++，因此不满足“无自研 C++”退出条件。 |
| 真实 aarch64 运行 | 保留 | 仅完成 Zig aarch64 交叉构建；无真实 aarch64 硬件。 |
| 双 B210 长稳 | 策略更新 | 历史 `results_b210_m11_stability_13669a3`：32 分钟连续双向 ping 0% 丢包、PDU Session、RF failure=0。2026-12-31 起中间迭代不跑双 B210 长稳，仅保留 ZeroMQ；最终双 B210 长稳在全部自研代码迁移到 Zig 后执行。 |

## 3. 结论

M11 应用层迁移切片（affinity 解析、RU OFH/DU low/SDR RU/CU-UP/Split 6/CU-CP AMF 与 mobility/QoS 与 QoS 配置翻译、DU-high RLC AM/NTN t-poll 配置翻译、安全算法偏好列/event-trigger report 转换、PSUP DL header 编解码与 GTP-U 基础/可选头编解码与 IE/error indication 解析、RAN TDD symbol 计算、PDCCH CCE→PRB 映射、SCH segmentation、SRS bandwidth 表、VRB→PRB 交织映射、PT-RS pattern、Type0-PDCCH CSS occasion/n0、Type0-PDCCH CSS CORESET 配置、SRS information、SearchSpace#0 配置派生、CSI report 配置 helper、PUSCH antenna port mapping、PRACH frequency mapping、PUSCH UCI beta offset、PRACH cyclic shifts、CSI-RS frequency allocation、SRS bandwidth configuration（均含 `.cpp` 物理删除）、DU-low 配置翻译流水线与并发覆盖、DU-high cell/SRB/QoS/TDD/SIB/slicing/test-mode/PRACH/cell aggregation/base-cell/ARFCN-band/PDCCH/PUCCH early/resource computation/CORESET#0 应用校验、RU OFH 转换、MAC 解析、gNB slice 推导、资源/能耗指标、信号处理、生命周期 stop 循环、cmdline 列表切分）与无 CMake 直接构建入口的切片级验证通过；最新 ZeroMQ 回归 `results_zmq/m11_final43/` 通过。自研 C++ 薄/装配层与第三方/CLI11/YAML 依赖以及核心 C++ 模块仍保留，物理下线 C++ 与最终全量 Zig 迁移未完成，M11 退出条件未满足。

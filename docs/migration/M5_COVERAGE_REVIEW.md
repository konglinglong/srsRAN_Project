# M5 覆盖率缺口人工评审

- 日期：2026-12-30
- 范围：`zig/ran/root.zig`、`zig/fapi/root.zig`、C ABI 头文件及现有 ran/FAPI 测试
- 结论：Zig 0.17.1 无覆盖率 CLI 插桩选项，采用人工分支评审 + 全量 ran/FAPI oracle 测试 + 跨架构构建验证；未发现高风险未覆盖业务分支，接受并跟踪下列缺口。

## 1. 已有验证

- Zig 单测 86/86；
- `zig build test` 121/121；
- ran/FAPI 全量 CTest：**2167/2167 通过**；
- aarch64-linux-gnu 全 Zig 静态库交叉编译通过；
- ZeroMQ 回归：RACH/PDU/ping/CRC 全部通过。

## 2. 分支评审表

| 范围 / 未覆盖或部分覆盖分支 | 风险 | 原因与处置 |
|---|---|---|
| `tbs_calculator` step3/step4 极值/非法输入断言 | 低 | C++ oracle `tbs_calculator_test` 覆盖大量向量与完整 LUT 查表；Zig 单测覆盖 scaling/table 基础。非法 input 在 C++ 断言处终止，未构造 Zig 越界调用。 |
| `ra_frequency_type1_special_get_riv` K=1/2/4/8 组合 | 低 | Zig 单测覆盖 K=2 与 roundtrip；C++ `resource_allocation_frequency_test` 覆盖 N_bwp_initial {24,48,96} 与 active {25,52,104,272} 全组合。 |
| `prach_frequency_mapping` 非法/保留 SCS 组合 | 低 | C++ 参数化测试遍历全部 `(prach_scs, pusch_scs)` 组合；Zig 单测覆盖有效与 invalid=保留值。 |
| `prach_cyclic_shifts` 无效 restricted_set/zone 越界 | 低 | Zig 单测覆盖 unrestricted/type-A 与越界返回 430；C++ 全表参数化测试通过。 |
| `pdcch_candidates` 非法 L/nof_cce/候选截断 | 低 | C++ 断言保留在封装层；Zig 向量测试覆盖 common/UE 结果；C++ golden vector 测试全量通过。 |
| `five_qi_qos_mapping` 未定义 5QI 查询 | 低 | Zig 单测覆盖 5QI=255 返回未找到与典型 GBR/delay-critical 条目；C++/scheduler 测试间接覆盖有效表项。 |
| `pucch_format2` 空 payload/零符号/极大容量分支 | 低 | Zig 单测覆盖基础与边界；C++ `pucch_info_test` 全部参数通过。 |
| `fapi dl_ssb` `phy_full` 关闭时 DMRS 不校验分支 | 低 | Zig 单测覆盖 phy_full=1；C++ `dl_ssb_pdu_validator_test` 40 项含 death test 全部通过。 |
| 其他 FAPI validator（CSI/PDSCH/PUSCH/PUCCH/SRS/PRACH 等） | 保留 | 仍为 C++ 薄字段检查适配层，未改变行为；现有 1848 项 FAPI 测试全部作为 oracle 通过，后续随 M6/M8/M9 领域迁移逐步下沉。 |
| 跨平台非 Linux / 非 x86_64 运行时 | 保留 | 本轮仅完成 aarch64-linux-gnu 交叉编译验证；未在真实 aarch64 硬件运行测试，保留 C++ 回退路径。 |

## 3. 评审结论

- 核心 RAN 计算与 FAPI ABI/校验已有 Zig 单测与全量 C++ oracle 双重保护；
- 未覆盖项主要是非法输入断言、未迁移的 FAPI validator 适配层与真实 aarch64 执行环境；
- M5 评审通过，后续在 M6/M8/M9 继续推进深层领域模块迁移。

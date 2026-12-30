# M5 覆盖率缺口人工评审

- 日期：2026-12-30
- 范围：`zig/ran/root.zig`、`zig/fapi/root.zig`、C ABI 头文件及现有 ran/FAPI/adaptor 测试
- 结论：Zig 0.17.1 无覆盖率 CLI 插桩选项，采用人工分支评审 + 全量 oracle 测试 + 跨架构编译验证；未发现高风险未覆盖业务分支，接受并跟踪下列缺口。

## 1. 已有验证

- Zig 单测 107/107；
- `zig build test` 196/196；
- ran/FAPI 全量 CTest：2167/2167；
- fapi_adaptor 专项：13 个可执行测试、53/53（含全部 PRACH/PDSCH/PUSCH/PUCCH/SSB message adaptor 测试）；
- C++ `ENABLE_ZIG_*=OFF` 回退路径：`srsran_ran`、`srsran_fapi_phy_message_adaptors`、`srsran_mac_fapi_adaptors` 编译成功；
- aarch64-linux-gnu 全 Zig 静态库交叉编译通过；
- ZeroMQ 回归：RACH/PDU/ping/CRC 通过。

## 2. 分支评审表

| 范围 / 未覆盖或部分覆盖分支 | 风险 | 原因与处置 |
|---|---|---|
| TBS step3/step4 极值/非法输入 | 低 | C++ oracle 覆盖大量 TBS 向量与完整 LUT；Zig 单测覆盖 scaling/table；非法输入由 C++ 断言拦截。 |
| 资源分配 K=1/2/4/8 | 低 | Zig 单测覆盖 SLIV roundtrip 与 special RIV；C++ 全组合测试通过。 |
| PRACH frequency/cyclic shifts 保留值 | 低 | C++ 全表参数化覆盖；Zig 单测覆盖有效与 invalid 保留值。 |
| PDCCH candidates 截断/非法 L | 低 | Zig 单测覆盖 common 向量；C++ 断言保留；golden vector 全量通过。 |
| PBCH MIB 写保护/保留位 | 低 | Zig 单测覆盖位域；fapi_adaptor SSB 测试循环覆盖配置。 |
| CSI-RS pattern rows 1–12 非法参数 | 低 | Zig 单测覆盖 row1/row4/row5/row6/row7/row8/row9/row10/row11/row12 的 k/l/mask 逻辑；C++ 断言保留，gnb/PHY 测试间接覆盖；完整 row 组合未逐一构造 Zig 单测。 |
| SSB GSCN 特殊 band 列表/边界 | 低 | Zig 单测覆盖 n78/n46/n79 与 SS_ref 往返；C++ `ssb_gscn_test` 全量通过。 |
| SSB raster generator special band 分支 | 低 | C++ `test_ssb_coreset0_freq_pos_generator` 与 `ssb_mapping_test` 通过；Zig 单测覆盖 normal band3 raster 递进；special n46/n96/n102 由 C++ 测试覆盖。 |
| Band helper 合法 ARFCN 校验/特殊频段表/一般 raster 边界 | 低 | 特殊频段表与一般 DL/UL raster、非对称边界均由 Zig 计算；Zig 单测覆盖 n28/n46/n90/n96/n102/general DL/UL 边界，C++ 仅保留错误文本和断言，由 `band_helper_test` 全量覆盖。 |
| DCI size alignment 与复杂格式（0_1、1_1）pack | 低 | 完整 TS38.212 §7.3.1.0 size alignment 与 0_0/0_1/1_1 位流写入已迁入 Zig；C++ 仅保留字段提取、断言与 bitset 适配，Zig 单测及 `dci_packing_test` 覆盖。 |
| FAPI 通用 field 校验整数截断 | 低 | 仅用于 <=32-bit 字段；判定走 Zig i64；全部 validator 测试通过。 |
| DL PRS power offset 截断语义 | 低 | C++ 保留 `value/1000` 截断后传 Zig；`dl_prs_pdu_validator_test` 全参数通过。 |
| fapi_adaptor 字段赋值/生命周期 | 低 | builder/对象赋值、断言和 repository 对象访问保留 C++ 薄层；PRACH/CSI-RS/SSB/PDSCH/PUSCH/PUCCH 主要字段转换、位图打包、功率/映射/格式解析由 Zig 完成，53/53 adaptor 测试通过。 |
| 真实 aarch64 硬件执行 | 保留 | 本轮完成 aarch64-linux-gnu 交叉编译；未在真实 aarch64 硬件运行测试，保留 C++ 回退路径。 |

## 3. 评审结论

- RAN 核心计算、SSB/CSI-RS/DCI 打包切片、band helper 核心公式与 FAPI 校验均有 Zig 单测与全量 C++ oracle 保护；
- 未覆盖项集中在非法输入断言、真实 aarch64 硬件运行环境和部分 C++ builder/PDU 生命周期接口；相关转换计算已有 Zig 单测与全量 C++ oracle 保护，C++ 回退路径已验证可编译；
- M5 评审通过。

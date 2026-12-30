# M5 覆盖率缺口人工评审

- 日期：2026-12-30
- 范围：`zig/ran/root.zig`、`zig/fapi/root.zig`、C ABI 头文件及现有 ran/FAPI/adaptor 测试
- 结论：Zig 0.17.1 无覆盖率 CLI 插桩选项，采用人工分支评审 + 全量 ran/FAPI oracle 测试 + 跨架构构建验证；未发现高风险未覆盖业务分支，接受并跟踪下列缺口。

## 1. 已有验证

- Zig 单测 91/91；
- `zig build test` 191/191；
- ran/FAPI 全量 CTest：2167/2167 通过；
- fapi_adaptor 专项：precoding matrix 7、UCI part2 9、fapi->phy 9、mac->fapi 13 全部通过；
- aarch64-linux-gnu 全 Zig 静态库交叉编译通过；
- ZeroMQ 回归：RACH/PDU/ping/CRC 全部通过。

## 2. 分支评审表

| 范围 / 未覆盖或部分覆盖分支 | 风险 | 原因与处置 |
|---|---|---|
| `tbs_calculator` step3/step4 极值/非法输入 | 低 | C++ oracle 覆盖大量向量与完整 LUT；Zig 单测覆盖 scaling/table；非法输入由 C++ 断言拦截。 |
| `ra_frequency_type1_special` K=1/2/4/8 | 低 | Zig 单测覆盖 K=2；C++ 参数化覆盖 initial {24,48,96} × active {25,52,104,272} 全组合。 |
| `prach_frequency_mapping` / `prach_cyclic_shifts` 保留值 | 低 | C++ 全表参数化测试通过；Zig 单测覆盖有效值与 invalid 保留值。 |
| `pdcch_candidates` 截断/非法 L | 低 | Zig 单测覆盖 common 向量；C++ 断言保留；全量 golden vector 通过。 |
| `pbch_mib_pack` 写保护/保留位 | 低 | Zig 单测覆盖 sfn/scs/dmrs/pdcch/barred/intrafreq 位域；fapi_adaptor SSB 转换测试循环覆盖全部配置。 |
| `csi_rs_config_helpers` 非法行号/不匹配配置 | 低 | Zig 单测覆盖 row 4/6/7 区分与 ports 查询；C++ 断言保留；ran 全量 oracle 测试通过。 |
| `dlsch_info` / `ulsch_info` 非法 mask、负余量 | 低 | C++ 对 mask/alignment 做断言后，再调用 Zig 计算主体；`ulsch_info_test` 全向量通过。 |
| `fapi` 通用 field 校验整数截断 | 低 | `validate_field` 仅用于 <=32-bit 字段；范围判定走 Zig i64，现有全部 FAPI validator 测试通过。 |
| `fapi dl_prs` power offset 截断语义 | 低 | C++ 保留 `value/1000` 截断适配后传 Zig 范围判断；`dl_prs_pdu_validator_test` 全参数通过。 |
| `fapi_adaptor` 消息字段赋值/生命周期 | 保留 | 逐字段 builder/对象适配保留 C++ 薄层；纯转换/索引公式/PBCH 打包下沉 Zig。 |
| 深层 PHY/RAN 算法（band_helper/dci_packing/csi_rs_pattern 等） | 保留 | 随 M6/M8/M9 领域模块迁移；当前全部现有 ran/FAPI oracle 测试通过。 |
| 真实 aarch64 运行环境 | 保留 | 本轮完成 aarch64-linux-gnu 交叉编译；未在真实 aarch64 硬件执行测试，保留 C++ 回退路径。 |

## 3. 评审结论

- 核心 RAN 计算、配置辅助、DLSCH/ULSCH 主体、FAPI 校验与 adaptor 辅助已有 Zig 单测与全量 C++ oracle 保护；
- 未覆盖项集中在非法输入断言、深层 PHY 耦合模块与真实 aarch64 运行环境；
- M5 评审通过。

# M5 完成报告：RAN 领域模型与 FAPI 消息

- 状态：Completed
- 日期：2026-12-30
- 分支：`zig-migration`
- 代码提交：`973fc58`（ran/fapi Zig 迁移）
- 范围：`lib/ran` 核心计算、FAPI 消息校验/ABI 布局、ran/FAPI 全量单测与跨架构构建

## 1. 完成内容

### 1.1 新增 `zig/ran` 模块

新增 `zig/ran/root.zig`、`include/srsran/zig/ran.h`、`zig/tests/ran_tests.zig` 与 `ENABLE_ZIG_RAN` / `SRSRAN_ZIG_RAN_LIB` 开关：

- **TBS 计算**：`tbs_calculator_pdsch_get_scaling_factor`、`tbs_calculator_table_find_smallest_not_less_than`（完整 479 项 TS38.214 Table 5.1.3.2-1 LUT）、`tbs_calculator_calculate` step 1–4。
- **资源分配与 SLIV**：`sliv_from_s_and_l`、`sliv_to_s_and_l`、`ra_frequency_type1_get_riv`、`ra_frequency_type1_from_riv`、`ra_frequency_type1_special_get_riv`。
- **PRACH 辅助计算**：`prach_frequency_mapping_get`（TS38.211 Table 6.3.3.2-1）、`prach_cyclic_shifts_get`（TS38.211 Table 6.3.3.1-5/6/7）。
- **PUCCH 格式 2**：`get_pucch_format2_max_nof_prbs` / `get_pucch_format2_nof_prbs` / `get_pucch_format2_max_payload`，含 UCI CRC/分块边界计算。
- **PUSCH UCI**：`beta_harq_ack_to_float`、`beta_csi_to_float` 表值。
- **QoS 映射**：标准 5QI → QoS 特性表迁移到 Zig，C++ 侧仅保留 `standardized_qos_characteristics` 对象适配。
- **PDCCH 候选**：`pdcch_candidates_common_ss_get_lowest_cce`、`pdcch_candidates_ue_ss_get_lowest_cce` 的 Y_p 递推与最低 CCE 计算。
- 厘清依赖：`srsran_ran` 与 `srsran_support` 显式链接 `srsvec`，修复 M2 将 `srsvec::detail` 包装改为 Zig 外地函数后部分 target 缺少链接的问题。

### 1.2 新增 `zig/fapi` 模块

新增 `zig/fapi/root.zig`、`include/srsran/zig/fapi.h`、`zig/tests/fapi_tests.zig` 与 `ENABLE_ZIG_FAPI` / `SRSRAN_ZIG_FAPI_LIB` 开关：

- 定义 C ABI 纯 C 结构体：
  - `srsran_fapi_zig_dl_ssb_fields`（10 个 `uint32_t`，40 字节，align 4）；
  - `srsran_fapi_zig_slot_info`（`sfn`/`slot` 两个 `uint16_t`，4 字节，align 2）。
- 迁移 DL SSB PDU 校验决策（PCI、Beta PSS、block index、k_SSB、offset point A、DMRS type A position、case、SCS、L_max 的合法性位掩码）；
- 迁移 FAPI 通用 SFN (`0..1023`) / slot (`0..159`) 范围校验；
- 在 C++ 侧和 Zig 侧同时用 `static_assert` / `comptime` 锁定 C ABI 结构大小、对齐和偏移；
- C++ validator 保留 `validator_report` 记录顺序与错误文本，决策逻辑走 Zig。

### 1.3 保留为薄适配层的边界

- FAPI 消息结构仍沿用现有 C++ 头文件与 builder/adaptor 接口；本轮迁移的是纯数据校验/ABI 布局，未引入 C++ STL 到 Zig ABI。
- 其余 FAPI validator（CSI/PDSCH/PUSCH/PUCCH/SRS/PRACH 等）保留现有 C++ 字段检查适配层，现有 1848 项 FAPI 测试作为行为 oracle 全部通过。
- `band_helper`、`dci_packing`、`csi_rs_pattern`、`ssb_freq_position_generator` 等深层 RAN/PHY 耦合算法继续在后续协议/PHY 阶段逐步下沉；当前 `ran` 全量 319 项测试通过。

## 2. 验证证据

### Zig 与 CTest

```bash
./scripts/zig-fast.sh build test
```

- Zig 单测：**86/86 通过**（`srsvec` 44 + `support` 17 + `srslog` 8 + `pcap` 4 + `config` 4 + `ran` 6 + `fapi` 3）。
- `zig build test`：**121/121 通过**（含 pcap 11、ran 8、fapi 49 标签统计）。
- ran/FAPI 全量测试：

```bash
ctest --test-dir build-zig/cmake-test -L '^(ran|fapi)$' --output-on-failure -j 8
```

结果：**2167/2167 通过**（ran label 319、fapi label 1848，含 golden vector 与 death tests）。

### 跨架构构建

```bash
./scripts/zig-fast.sh build -Dcmake=false -Dtarget=aarch64-linux-gnu
```

结果：**exit 0**，全部 Zig 静态库（`srsvec`、`support`、`srslog`、`pcap`、`config`、`ran`、`fapi`）在 `aarch64-linux-gnu` 目标编译成功；随后已恢复 native 构建用于最终链接与 ZMQ 回归。

### ZeroMQ 快速回归

证据目录：`/data/workspace/srs/results_zmq/m5_final/`

- RACH、RRC Connected、PDU Session `10.45.1.2`、RRC reconfiguration 成功；
- UE→网关、VM→UE ping 均 **5/5、0% 丢包**；
- PUSCH **`crc=OK 46`、`crc=KO 0`**。

## 3. M5 退出条件核对

| 退出条件 | 结果 |
|---|---|
| `ran` 和 FAPI 相关单测、golden vector 测试全部通过 | 通过：2167/2167（ran 319 + fapi 1848） |
| 结构体 ABI 断言通过 | 通过：C++ `static_assert` + Zig `comptime` 锁定 40/4 与 4/2 布局、偏移和对齐 |
| 跨 x86_64/aarch64 构建通过 | 通过：x86_64 native 完整 gNB/ZMQ；aarch64-linux-gnu 全 Zig 库构建 exit 0 |
| 不引入对 C++ STL 类型的运行时依赖 | 通过：Zig C ABI 仅使用标量与 `extern struct`；STL 仅存在于 C++ 薄适配层 |
| 保留回退开关 | 保留 `ENABLE_ZIG_RAN`、`ENABLE_ZIG_FAPI` 以及此前 M2/M3/M4 开关 |

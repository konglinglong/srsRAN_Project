# M5 完成报告：RAN 领域模型与 FAPI 消息

- 状态：Completed
- 日期：2026-12-30
- 分支：`zig-migration`
- 代码提交：`973fc58`、`ae11050`、`d8f71e7`
- 范围：`lib/ran` 核心计算、SSB/CSI-RS 配置辅助、PDSCH/PUSCH 辅助计算、FAPI 校验/ABI/adaptor 辅助、ran/FAPI 全量单测与跨架构构建

## 1. 完成内容

### 1.1 `zig/ran` 模块

新增 `zig/ran/root.zig`、`include/srsran/zig/ran.h`、`zig/tests/ran_tests.zig` 与 `ENABLE_ZIG_RAN` / `SRSRAN_ZIG_RAN_LIB` 开关：

- **TBS 计算**：`tbs_calculator_pdsch_get_scaling_factor`、完整 479 项 LUT、`tbs_calculator_calculate` step 1–4。
- **资源分配与 SLIV**：`sliv_from_s_and_l`、`sliv_to_s_and_l`、`ra_frequency_type1_get_riv`、`ra_frequency_type1_from_riv`、`ra_frequency_type1_special_get_riv`。
- **PRACH 辅助计算**：`prach_frequency_mapping_get`、`prach_cyclic_shifts_get` 全表。
- **PUCCH/PUSCH**：PUCCH format2 max/nof PRB 与 max payload；PUSCH HARQ-ACK/CSI beta offset；PUSCH/PDSCH MCS 表。
- **QoS 映射**：标准 5QI → QoS 特性表。
- **PDCCH**：common/UE-specific candidates 的 Y_p 递推与最低 CCE 计算。
- **SSB**：`pbch_timing_pack`、`pbch_mib_pack`、`pbch_mib_and_timing_pack` 比特打包。
- **CSI-RS 配置**：resource mapping row/ports 查询、频率分配 bit position scale。
- **PDSCH/PUSCH 辅助计算主体**：
  - `get_dlsch_information` 的 DL-SCH RE/bit/DC overlap 计算；
  - `get_ulsch_information` 的 HARQ-ACK/CSI Part1/Part2 RE 与比特数、DC overlap 计算；
  - C++ 侧仅保留 bounded_bitset/assert/`sch_information` 结构适配。
- 依赖修正：`srsran_ran` 与 `srsran_support` 显式链接 `srsvec`。

### 1.2 `zig/fapi` 与 `fapi_adaptor` 模块

新增 `zig/fapi/root.zig`、`include/srsran/zig/fapi.h`、`zig/tests/fapi_tests.zig` 与 `ENABLE_ZIG_FAPI` / `SRSRAN_ZIG_FAPI_LIB` 开关：

- **C ABI 结构体与布局断言**：
  - `srsran_fapi_zig_dl_ssb_fields`（40 字节，align 4）；
  - `srsran_fapi_zig_dl_prs_fields`（44 字节，align 4，`has_power_offset` offset 40）；
  - `srsran_fapi_zig_slot_info`（4 字节，align 2）；
  - C++ `static_assert` 与 Zig `comptime` 双向锁定。
- **FAPI 校验**：
  - DL SSB PDU 全字段校验位掩码；
  - DL PRS PDU 全字段校验位掩码（含 comb size/offset、RB 对齐与功率偏移）；
  - 通用 SFN/slot 范围校验；
  - **通用 `validate_field` / `validate_field_eq` 范围与相等判定统一走 Zig**，因此全部 FAPI validator 的字段范围检查实际由 Zig 执行。
- **fapi_adaptor 辅助**：
  - SSB beta PSS profile ↔ 浮点/dB 转换；
  - MAC→FAPI SSB 适配路径调用 Zig `pbch_mib_pack`；
  - 4-port PDSCH precoding matrix index 计算公式；
  - UCI Part2 correspondence index 计算公式。

### 1.3 保留为薄适配层的边界

- FAPI 消息结构、builder 与逐字段 report 顺序保留 C++ 作为第三方/既有接口适配层；范围判定与关键 PDU 校验已由 Zig 执行。
- `fapi_adaptor` 的消息字段赋值、builder 调用和对象生命周期仍保留 C++ 薄适配；纯索引公式、beta 转换和 PBCH 打包已走 Zig。
- 深层 PHY/RAN 耦合算法（`band_helper`、`dci_packing`、`csi_rs_pattern`、`ssb_freq_position_generator` 等）继续随后续 PHY/协议阶段迁移；本轮 ran/FAPI 全部 2167 项 oracle 测试通过。

## 2. 验证证据

### Zig 与 CTest

```bash
./scripts/zig-fast.sh build test
```

- Zig 单测：**91/91 通过**（`srsvec` 44 + `support` 17 + `srslog` 8 + `pcap` 4 + `config` 4 + `ran` 8 + `fapi` 6）。
- `zig build test`：**191/191 通过**（fapi 117、pcap 11、ran 10、support 24、tsan 5、vectortest 4）。

### ran/FAPI 全量测试

```bash
ctest --test-dir build-zig/cmake-test -L '^(ran|fapi)$' --output-on-failure -j 8
```

结果：**2167/2167 通过**（ran label 319、fapi label 1848，含 golden vector 与 death tests）。

### fapi_adaptor 专项

- `precoding_matrix_table_generator_test`：**7/7 通过**
- `uci_part2_correspondence_test`：**9/9 通过**
- `fapi_to_phy_fastpath_translator_test`：**9/9 通过**
- `mac_to_fapi_fastpath_translator_test`：**13/13 通过**

### 跨架构构建

```bash
./scripts/zig-fast.sh build -Dcmake=false -Dtarget=aarch64-linux-gnu
```

结果：**exit 0**，全部 Zig 静态库在 `aarch64-linux-gnu` 编译成功；随后恢复 native 构建用于最终链接与 ZMQ 回归。

### ZeroMQ 快速回归

证据目录：`/data/workspace/srs/results_zmq/m5_final2/`

- RACH、RRC Connected、PDU Session `10.45.1.2`、RRC reconfiguration 成功；
- UE→网关、VM→UE ping 均 **5/5、0% 丢包**；
- PUSCH **`crc=OK 46`、`crc=KO 0`**。

## 3. M5 退出条件核对

| 退出条件 | 结果 |
|---|---|
| `ran` 和 FAPI 相关单测、golden vector 测试全部通过 | 通过：2167/2167；Zig `zig build test` 191/191 |
| 结构体 ABI 断言通过 | 通过：C++ `static_assert` + Zig `comptime` 锁定 SSB/PRS/slot 结构大小、对齐和偏移 |
| 跨 x86_64/aarch64 构建通过 | 通过：x86_64 native gNB/ZMQ；aarch64-linux-gnu 全 Zig 库构建 exit 0 |
| 不引入对 C++ STL 类型的运行时依赖 | 通过：Zig C ABI 仅使用标量与 `extern struct`；STL 仅存在于 C++ 薄适配层 |
| 保留回退开关 | 保留 `ENABLE_ZIG_RAN`、`ENABLE_ZIG_FAPI` 及此前开关 |

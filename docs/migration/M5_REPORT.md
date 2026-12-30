# M5 完成报告：RAN 领域模型与 FAPI 消息

- 状态：Completed
- 日期：2026-12-30
- 分支：`zig-migration`
- 代码提交：`a049e74`、`f5f7214`、`89c7d5c`、`fd4e5d7`、`8484a69`、`1b98ae5`、`f31ee03`、`47cd97f`
- 范围：`lib/ran` 领域计算/配置/SSB/CSI-RS/PDCCH DCI 打包、`lib/fapi` 校验、`lib/fapi_adaptor` 辅助、ran/FAPI 全量测试、ABI 断言与跨架构构建

## 1. RAN 迁移内容

### 1.1 `zig/ran` 模块

新增 `zig/ran/root.zig`、`include/srsran/zig/ran.h`、`zig/tests/ran_tests.zig` 与 `ENABLE_ZIG_RAN` / `SRSRAN_ZIG_RAN_LIB` 开关：

- **TBS**：scaling factor、479 项 TS38.214 TBS LUT、TBS step 1–4。
- **资源分配**：SLIV 编解码、type1 RIV、special RIV。
- **PRACH**：frequency mapping 表、cyclic shifts 表。
- **PUCCH/PUSCH**：PUCCH format2 max/nof PRB 与 max payload；PUSCH HARQ-ACK/CSI beta offset；PDSCH/PUSCH MCS 表。
- **QoS**：标准 5QI → QoS 特性表。
- **PDCCH candidates**：common/UE-specific 搜索空间 Y_p 递推和最低 CCE。
- **PDCCH DCI 打包**：SI-RNTI、RA-RNTI、TC-RNTI、C-RNTI 1_0、P-RNTI、RAR、格式 0_0（C-RNTI/TC-RNTI）及 0_1/1_1 通用字段 bit packing 的 Zig 位流写入（MSB-first，最多 32 字节）。
- **SSB**：
  - `pbch_timing_pack` / `pbch_mib_pack` / `pbch_mib_and_timing_pack`；
  - `ssb_get_L_max`、`get_ssb_crbs` 起始计算；
  - `ssb_gscn` 常规/不规则 GSCN 表、band 校验、`SS_ref ↔ GSCN`、special raster 列表；
  - `ssb_freq_position_generator` 的 N/M raster 搜索、special raster 遍历、offsetToPointA / k_SSB 计算。
- **CSI-RS**：mapping row/ports 查询、bitpos scale、完整 pattern 生成（rows 1–12 的 k_bar/l_bar、CDM RE/symbol masks、PRB stride/offset）。
- **CSI-RS/SSB 配置辅助**：频率分配索引 scale、SSB 映射辅助。
- **PDSCH/PUSCH 辅助计算主体**：
  - `get_dlsch_information` 的 DL-SCH RE/bits/DC overlap；
  - `get_ulsch_information` 的 HARQ-ACK/CSI Part1/Part2 RE 与 bits、DC overlap；
  - C++ 侧仅保留 bounded_bitset/assert/`sch_information` 结构适配。
- **Band helper**：特殊 ARFCN 校验（n28/n46/n90/n96/n102 列表与带宽条件）及一般 DL/UL ARFCN raster 选择、非对称 UL/DL 边界与合法区间判定；duplex mode、is_paired_spectrum、freq range、SSB pattern/L_max、ARFCN ↔ frequency、PointA ↔ f_ref、N_RB from BW、DL ARFCN → band、FDD UL ARFCN 推算、shared spectrum / 40MHz / NTN 查询。

### 1.2 `zig/fapi` 与 `fapi_adaptor`

- **ABI 布局**：
  - `srsran_fapi_zig_dl_ssb_fields`（40 字节，align 4）；
  - `srsran_fapi_zig_dl_prs_fields`（44 字节，align 4，offset 40 断言）；
  - `srsran_fapi_zig_slot_info`（4 字节，align 2）；
  - C++ `static_assert` + Zig `comptime` 双向锁定。
- **FAPI 校验**：
  - DL SSB / DL PRS 全字段校验位掩码；
  - 通用 SFN/slot 范围校验；
  - 所有 FAPI validator 共用的 `validate_field` / `validate_field_eq` 判定统一走 Zig。
- **DCI size alignment**：TS38.212 §7.3.1.0 完整步骤迁入 Zig。
- **fapi_adaptor 转换**：PRACH FAPI↔PHY/MAC 字段转换与 occasion 规则、CSI-RS FAPI→PHY 字段与频率分配索引、SSB FAPI→PHY 字段与 beta-PSS profile 转换、PDSCH FAPI→PHY 标量/DM-RS/功率/RB 位图与 VRB 映射/码字转换、PDSCH MAC→FAPI 传输类型/coreset/VRB/RBG 位图/LDPC/MCS 转换、PUSCH FAPI→PHY 标量/DM-RS/功率/RB 位图/码字/UCI 转换、PUSCH MAC→FAPI RBG 位图/LDPC/UCI scope 转换、PUCCH FAPI→PHY 全格式字段解析/hopping/SR/CSI 转换与 PUCCH MAC→FAPI hopping/SR bits/Format4 m0 转换迁入 Zig。
- **fapi_adaptor 辅助**：
  - SSB beta PSS profile ↔ float/dB 转换；
  - MAC→FAPI SSB 路径调用 Zig `pbch_mib_pack`；
  - 4-port PDSCH precoding matrix index 公式；
  - UCI Part2 correspondence index 公式；
  - CSI-RS/PRACH/SSB 等 adaptor 使用 Zig `get_csi_rs_pattern` / `convert_freq_domain` / `get_nof_csi_rs_ports`。

### 1.3 保留的薄适配边界

- FAPI builder、`validator_report` 记录顺序、消息字段赋值和对象生命周期保留 C++ 作为第三方/既有接口适配层；范围判定、SSB/PRS 校验、DCI size alignment 与 bit packing、SSB/CSI-RS/RAN 计算已走 Zig。
- `fapi_adaptor` 保留 C++ 薄适配层负责从消息/PDU 提取标量输入、调用 Zig、将输出写回 builder/PDU，以及对象生命周期、断言和 `precoding_matrix_repository` 访问；PRACH/CSI-RS/SSB/PDSCH/PUSCH/PUCCH 主要字段转换、位图打包、功率/映射/格式解析及索引公式由 Zig 完成。
- `band_helper` 的 DL/UL ARFCN 合法性（特殊频段表与一般 raster/边界）及核心查询/公式由 Zig 计算，C++ 保留错误文本格式化与查询适配；当前全部 ran/FAPI oracle 测试通过。

## 2. 验证证据

### Zig 与 CTest

```bash
./scripts/zig-fast.sh build test
```

- Zig 单测：**107/107 通过**（`srsvec` 44 + `support` 17 + `srslog` 8 + `pcap` 4 + `config` 4 + `ran` 17 + `fapi` 13）。
- `zig build test`：**196/196 通过**（fapi 117、pcap 11、ran 15、support 24、tsan 5、vectortest 4）。

### ran/FAPI 全量测试

```bash
ctest --test-dir build-zig/cmake-test -L '^(ran|fapi)$' --output-on-failure -j 8
```

结果：**2167/2167 通过**（fapi 1848、ran 319，含 golden vector 和 death tests）。

### fapi_adaptor 专项

全部 13 个 `fapi_adaptor` 可执行测试：**53/53 通过**，包括：

- `precoding_matrix_table_generator_test`：**7/7**
- `uci_part2_correspondence_test`：**9/9**
- `fapi_to_phy_fastpath_translator_test`：**9/9**
- `mac_to_fapi_fastpath_translator_test`：**13/13**
- PHY/MAC P7 PRACH、PDSCH、PUSCH、PUCCH、SSB message adaptor 测试全部通过。

### C++ 回退路径

关闭全部 `ENABLE_ZIG_*` 后，`srsran_ran`、`srsran_fapi_phy_message_adaptors`、`srsran_mac_fapi_adaptors` 三个目标均编译链接成功。

### 跨架构构建

```bash
./scripts/zig-fast.sh build -Dcmake=false -Dtarget=aarch64-linux-gnu
```

结果：**exit 0**，全部 Zig 静态库交叉编译成功。

### ZeroMQ 快速回归

证据目录：`/data/workspace/srs/results_zmq/m5_final6/`

- RACH、RRC Connected、PDU Session `10.45.1.2`、RRC reconfiguration 成功；
- UE→网关、VM→UE ping 均 **5/5、0% 丢包**；
- PUSCH **`crc=OK 44`、`crc=KO 0`**；证据记录代码提交 `47cd97f`。

## 3. M5 退出条件核对

| 退出条件 | 结果 |
|---|---|
| `ran` 和 FAPI 相关单测、golden vector 测试全部通过 | 通过：2167/2167；`zig build test` 196/196；Zig 107/107 |
| 结构体 ABI 断言通过 | 通过：C++ `static_assert` + Zig `comptime` 锁定 SSB/PRS/CSI-RS pattern/slot 结构 |
| 跨 x86_64/aarch64 构建通过 | 通过：x86_64 native gNB/ZMQ；aarch64-linux-gnu 全 Zig 库构建 exit 0 |
| 不引入对 C++ STL 类型的运行时依赖 | 通过：Zig C ABI 仅使用标量与 `extern struct`；STL 仅保留于 C++ 薄适配层 |
| 保留回退开关 | 保留 `ENABLE_ZIG_RAN`、`ENABLE_ZIG_FAPI` 及此前 M2/M3/M4 开关 |

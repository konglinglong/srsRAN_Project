# M4 完成报告：应用配置、工具与 `pcap`

- 状态：Completed
- 日期：2026-12-30
- 分支：`zig-migration`
- 最终代码提交：`e399264`、`f6f6ff0`、`437782a`
- 范围：`config_yaml`、appconfig 校验/自动推导、`pcap` 基础与写入格式、配置矩阵回归

## 1. 完成内容

### 1.1 `config_yaml` 双向适配迁移到 Zig

- `from_config`：由 `srsran_support_zig_yaml_flatten`（M3 引入）驱动 yaml-cpp 树展平；M4 修复 sequence 多元素 dump 缓冲区复用导致后续元素丢失的问题，并增加回归测试。
- `to_config`：新增 `srsran_support_zig_yaml_to_config`，Zig 遍历 CLI11 app/option/subcommand，通过 C ABI 回调驱动 YAML builder：
  - long-name/configurable 选项过滤；
  - scalar / 多结果 sequence / 默认值 YAML load；
  - bool flag / 多次 flag count / 默认 false；
  - 子命令递归构建与 Dump/Load 挂接。
- C++ 仅保留 CLI11/yaml-cpp 回调适配层；关闭 `ENABLE_ZIG_SUPPORT` 可回退旧 C++ 实现。
- 回归：当前 gNB + ZMQ 配置的 `Input configuration (only non-default values)` 输出与 M3 基线逐字节一致。

### 1.2 appconfig 校验与自动推导迁移到 Zig

新增 `zig/config/root.zig`、`include/srsran/zig/config.h`、`zig/tests/config_tests.zig` 与 `ENABLE_ZIG_CONFIG` 开关，接入 app 目标：

- `validate_security_appconfig`：NEA/NIA 偏好列表去空白、小写化、逗号拆分、合法算法判断、NIA0 禁用判断；
- `validate_f1u_sockets_appconfig`：S-NSSAI / 5QI 成对校验决策；
- `validate_plmn_and_tacs`：CU-CP supported TAs / extra AMFs 与 DU cells 的 PLMN/TAC 匹配遍历，保持原语义；
- `validate_logger_appconfig`：日志文件名非空判定；
- `validate_expert_execution_appconfig`：main pool 线程数不超过 host CPU 数判定；
- `apps/du` 的 CU-CP F1-C 地址非空判定；
- `autoderive_supported_tas_for_amf_from_du_cells`：从 DU cell 配置自动生成 CU-CP supported TAs（PLMN/TAC、SST=1）的回调驱动遍历。

### 1.3 `pcap` 迁移到 Zig

新增 `zig/pcap/root.zig`、`include/srsran/zig/pcap.h`、`zig/tests/pcap_tests.zig` 与 `ENABLE_ZIG_PCAP` 开关：

- classic PCAP 24 字节全局头 little-endian 布局；
- 16 字节 packet record 头（含 exported-PDU metadata 长度）；
- dissector name option 4 字节对齐长度、exported-PDU metadata 总长度；
- 通过回调写出完整 exported-PDU header（tag、网络序长度、dissector、padding、end-of-opt）；
- UDP context PDU 总长度计算与 8 字节网络序 UDP header 构建；
- C++ `pcap_file_writer` / `backend_pcap_writer` 保留 fstream 写入与调度适配，格式生成由 Zig 完成。

### 1.4 保留为薄适配层的边界

- CLI11 选项注册（`*_cli11_schema.cpp`）与 yaml-cpp `YAML::Node` 字段赋值（`*_yaml_writer.cpp`）保留为声明式第三方库适配层；对应的选项遍历、自动推导、校验和配置解析/序列化核心已走 Zig。
- app unit 内依赖 RAN/PHY 领域算法的校验器（如 `du_high_config_validator`、`cu_cp_unit_config_validator` 的 QoS/RLC/PDCP/mobility 主体）仍随领域模块在 M5/M8 迁移，本次 M4 已完成 app 级配置入口与通用校验决策。
- `pcap` 的 `ofstream`/执行器提交适配保留 C++；`utils/trx_srsran` 属于实时 TRX/radio 驱动，按计划归入后续 radio/TRX 阶段，不属于 M4 的非实时工具代码。

## 2. 测试与回归证据

```bash
./scripts/zig-fast.sh build test
```

- Zig 单测：**77/77 通过**（`srsvec` 44 + `support` 17 + `srslog` 8 + `pcap` 4 + `config` 4）。
- CTest（Zig 配置）：**64/64 通过**，其中 `pcap` 标签 **11/11 通过**。
- `./scripts/zig-fast.sh build gnb`：成功。

### 配置解析/校验等价对比

- 使用旧基线 `build/apps/gnb/gnb` 与当前 Zig 配置路径 `build-zig/cmake/apps/gnb/gnb` 对 `configs/*.yml|yaml` 全量样例 + `gnb_b210_n3.yaml`、ZMQ 配置与非法安全配置做 `--dryrun` 解析退出码对比：**34/34 一致**（详见 `docs/migration/M4_CONFIG_MATRIX.txt`）。
- 非法配置诊断（不带 `--dryrun`）：
  - `nea_pref_list: "NEA0, NEA9"`：新旧均退出码 1，输出 `Invalid ciphering algorithm ... algo=nea9`；
  - `nia_pref_list: "NIA1, NIA0"`：新旧均退出码 1，输出 `NIA0 cannot be selected in the algorithm preferences.`；
  - 详见 `docs/migration/M4_INVALID_CONFIG_DIAGNOSTICS.txt`。

### ZeroMQ 接入回归

证据目录：`/data/workspace/srs/results_zmq/m4_final/`

- RACH、RRC Connected、PDU Session `10.45.1.2`、RRC reconfiguration 成功；
- UE→网关、VM→UE ping 均 **5/5、0% 丢包**；
- PUSCH **`crc=OK 46`、`crc=KO 0`**。

### B210 配置检查

- `gnb_b210_n3.yaml` 在旧/新 gNB 下 `--dryrun` 解析退出码均为 0，已纳入 34/34 配置矩阵；
- 对应 ZeroMQ 配置完成启动与接入验证（见上）。

## 3. M4 退出条件核对

| 退出条件 | 结果 |
|---|---|
| 全量示例配置可解析、校验并生成等价结果 | 通过：34/34 解析退出码与基线一致；ZMQ 配置序列化输出逐字节一致；非法配置诊断与退出码一致 |
| 非法配置诊断信息与退出码通过基线对比 | 通过：NEA/NIA 非法配置新旧输出与退出码一致 |
| B210 配置在 Zig 配置路径下解析/校验结果与基线一致；ZeroMQ 启动接入验证 | 通过：`gnb_b210_n3.yaml` 解析一致；ZMQ 接入、ping、PUSCH CRC 通过 |
| 保留回退开关 | 保留 `ENABLE_ZIG_SUPPORT`、`ENABLE_ZIG_SRSLOG`、`ENABLE_ZIG_SRSVEC`、`ENABLE_ZIG_PCAP`、`ENABLE_ZIG_CONFIG` |

## 4. 后续

- 进入 M5：迁移 `ran` 领域模型与 FAPI 消息，先补充 ABI 布局断言与 golden vector，随后逐步下沉依赖 RAN/PHY 算法的 app unit 校验器。

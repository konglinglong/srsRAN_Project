> 本文件为 M4 过程记录；最终完成报告与退出核对见 `docs/migration/M4_REPORT.md`。

# M4 进展记录：应用配置、工具与 pcap

- 状态：In Progress（首批切片已完成）
- 日期：2026-12-30
- 分支：`zig-migration`
- 当前范围：`config_yaml` 配置序列化/反序列化 + `pcap` 基础模块

## 1. 已完成切片

### 1.1 `config_yaml` 双向适配迁移到 Zig

- 新增 `zig/support/root.zig` 中的 `srsran_support_zig_yaml_to_config`，通过 C ABI 回调遍历 CLI11 app/option/subcommand 树并驱动 yaml-cpp builder：
  - long-name/configurable 选项过滤；
  - 单结果 scalar、多结果 flow/block sequence、默认值 YAML load；
  - bool flag / 多次 flag count / 默认 false；
  - 子命令递归构建、Dump/Load 后挂接，保持原 CLI11 `to_config` 语义。
- 新增 `include/srsran/zig/support.h` 的 `srsran_support_zig_cli_api` 与 `srsran_support_zig_yaml_builder_api`。
- `lib/support/config_yaml.cpp` 在 `SRSRAN_USE_ZIG_SUPPORT` 下走 Zig 路径，C++ 仅保留 CLI11/yaml-cpp 回调适配。
- 校验：以当前 gNB + ZMQ 配置输出的 `Input configuration (only non-default values)` 与 M3 基线逐字节对比，`MATCH=True`。
- Zig 单测新增 `yaml to_config traverses options, flags, defaults and subcommands`。

### 1.2 `pcap` 基础模块迁移到 Zig

- 新增 `zig/pcap/root.zig`、`include/srsran/zig/pcap.h`、`zig/tests/pcap_tests.zig`。
- 迁移内容：
  - classic PCAP 24 字节全局头 little-endian 布局生成；
  - 16 字节 packet record 头生成（含 exported-PDU metadata 长度）；
  - dissector name option 4 字节对齐长度计算；
  - exported-PDU metadata 总长度计算。
- 新增 CMake 开关 `ENABLE_ZIG_PCAP` / `SRSRAN_ZIG_PCAP_LIB`；`pcap_file_writer.cpp` 在开关开启时调用 Zig 路径，关闭时保留原 C++ 实现。
- `build.zig` 增加 `libsrsran_pcap_zig.a`、`pcap_zig_tests`，并将 11 个 C++ pcap gtest 用例纳入 `zig build test`。
- 验证：既有 `pcap_mac_test` / `pcap_rlc_test` / `pcap_ngap_test` 共 11/11 通过。

### 1.3 `apps` 配置校验器迁移到 Zig（首批）

- 新增 `zig/config/root.zig`、`include/srsran/zig/config.h`、`zig/tests/config_tests.zig`。
- 新增 CMake 开关 `ENABLE_ZIG_CONFIG` / `SRSRAN_ZIG_CONFIG_LIB`，并链接到受影响的 app 目标。
- 迁移内容：
  - `validate_security_appconfig`：NEA/NIA 偏好列表去空白、大小写归一化、逗号拆分、合法算法判定与 NIA0 禁用判定由 Zig 完成；
  - `validate_f1u_sockets_appconfig`：S-NSSAI 与 5QI 成对校验决策由 Zig 完成；
  - `validate_plmn_and_tacs`：跨 CU-CP supported TAs / extra AMFs 与 DU cells 的 PLMN/TAC 匹配遍历由 Zig 回调驱动，保持原 first-cell/empty-cell 语义。
- 诊断回归：使用非法 `nea_pref_list` 与非法 `nia_pref_list` 配置启动 gNB，退出码均为 1，并输出与原 C++ 一致的错误文本；证据保存于 `/data/workspace/srs/results_zmq/m4_validators/`。

## 2. 当前验证证据

```bash
./scripts/zig-fast.sh build test
```

- Zig 单测：**74/74 通过**（`srsvec` 44 + `support` 16 + `srslog` 8 + `pcap` 3 + `config` 3）。
- CTest（Zig 配置）：**64/64 通过**，其中 pcap 标签 **11/11 通过**。
- `./scripts/zig-fast.sh build gnb`：成功。
- ZeroMQ 快速回归（证据 `/data/workspace/srs/results_zmq/m4_validators/`）：
  - RACH、RRC Connected、PDU Session `10.45.1.2`、RRC reconfiguration 成功；
  - UE→网关、VM→UE ping 均 **5/5、0% 丢包**；
  - PUSCH `crc=OK 46`、`crc=KO 0`。
- 非法配置诊断：
  - `nea_pref_list: "NEA0, NEA9"` → `Invalid ciphering algorithm ... algo=nea9`；
  - `nia_pref_list: "NIA1, NIA0"` → `NIA0 cannot be selected in the algorithm preferences.`。

## 3. M4 剩余工作

1. 继续迁移 `apps/gnb` / `apps/cu` / `apps/du` 的 CLI schema、YAML writer 与 translator 主体；补充现有配置行为 golden 测试。
2. 扩展示例配置矩阵与非法配置诊断/退出码 golden 对比（含 F1U S-NSSAI/5QI、PLMN/TAC 等路径）。
3. 迁移 `utils` 中无实时依赖的配置/工具代码（`pcap` IO 主体可继续逐步下沉）。
4. 完成 M4 全量配置矩阵验证与阶段报告。

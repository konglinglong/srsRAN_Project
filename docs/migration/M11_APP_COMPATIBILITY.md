# M11 应用装配兼容性说明

## 1. 构建与产物路径

- 当前构建入口：
  - `./scripts/zig-fast.sh build test-fast`：Zig fmt + Zig 单测（304 测试声明）+ C++ ABI smoke。
  - `./scripts/zig-fast.sh build test`：CMake/C++ oracle 子集（196/196）。
  - `./scripts/zig-fast.sh build gnb`：自 `1d4a537` 起**不调用 CMake**，由 `scripts/build_gnb_direct.py` 按 `zig/apps/cpp_build_manifest.txt` 直接调用系统 `ccache`/`c++`/`cc`/`ar` 编译剩余 C++ 并链接 Zig 静态库；主入口由 `zig/apps/gnb_main.zig` 经 C ABI `srsran_gnb_app_main` 调用。当前产物 1060 个 C++ 对象/192 个归档。
  - 产物路径：`zig-out/bin/gnb`；同时复制到兼容路径 `build/apps/gnb/gnb`，保持 ZeroMQ/B210 脚本既有路径不变。M11 最终验证二进制 sha256 `7324fba6...`。
- Manifest 生成：`scripts/gen_cpp_build_manifest.py` 从 `ENABLE_ZIG_*=ON` 的 `build-zig/cmake/compile_commands.json` 与 gnb `link.txt` 生成 `zig/apps/cpp_build_manifest.txt`（当前 60 个 flags 组、1067 个 target-source、192 个归档）。构建目录产物仍不入库。
- 静态 Zig 库：`zig-out/lib/libsrsran_apps_zig.a`（另有既有 `srsvec_zig`、`srsran_support_zig`、`srslog_zig`、`pcap_zig`、`config_zig`、`ran_zig`、`fapi_zig`、`proto_zig`、`up_zig`、`mac_zig`、`phy_zig`、`ofh_zig`、`radio_zig`）。
- 当前仍保留自研 C++ 模块与第三方/生成代码；`zig build` 无 CMake 直接构建只解决了编排路径，将全部自研 C++ 逻辑迁移到 Zig 尚未完成；C++ 适配/fallback 文件继续保留，不以删除 `.cpp` 计进度。全 `ENABLE_ZIG_*=OFF` 的 CMake 回退构建路径继续保留。

## 2. 启动方式与命令行

- 启动方式不变：`gnb -c <config.yaml> [--dryrun ...]`；`gnb_split_6` / `gnb_split_7_2` / `gnb_split_8` 目标与配置语法保持。
- CPU affinity 语法保持：逗号列表与闭区间 `start-stop`（例如 `0-3` 包含 0,1,2,3），并校验可用 CPU 位图。
- `--dryrun` 解析 32 个现有配置样例（含 `gnb_zmq_info.yaml`、`gnb_b210_n3.yaml`）退出码与输出与 fallback 完全一致；切片自动推导（`slicing.yml`）输出一致。
- 信号处理：
  - SIGINT/SIGTERM/SIGHUP 调用中断处理器并启动 5 秒 alarm；
  - SIGALRM 输出 `Could not stop application after 5 seconds. Forcing exit.`，调用清理处理器并 `SIGKILL` 退出；
  - 注册接口 ABI `srsran::register_interrupt_signal_handler` / `register_cleanup_signal_handler` 不变。

## 3. 配置兼容

- 配置 YAML/CLI schema 未改；应用层校验保持原诊断文本与检查顺序；CU-CP 安全算法偏好列解析/编号映射迁入 Zig 且保持空白/大小写/未知 token 默认语义：
  - RU OFH：cell 数量、affinity、txrx、时序窗口、端口数量/重复、scaling、DPDK EAL；
  - SDR RU：expert execution cell affinity 数量、参考时间单位采样率倍数、same-port/FDD 互斥、PRACH CP 采样率与候选采样率列表、非连续传输功率爬升、LPHY throttling、ZMQ 限制、幅度控制、带宽；
  - DU low：IQ dump Rx port、PUSCH SINR 方法、LDPC 最大迭代、PUCCH/PUSCH+SRS/PDSCH 并发度、PDSCH processor 类型；
  - CU-UP：QoS RLC mode（`am`/`um-bidir`）、trace 与 tracing 依赖、attach-detach/re-establish 测试周期互斥；
  - Split 6 O-DU low：SDR RU variant 禁止 `zmq` driver；
  - CU-CP：AMF IP/TA/PLMN 唯一性与 slice 列表非空；mobility report config、cell/SSB、periodic report、external/local 字段集合与 neighbor 检查；PDCP 与 RLC AM/UM QoS 字段、timer 值表、window_size 边界检查；
  - DU-high：PCAP antenna/DLT、CSI-RS 周期、PDSCH/PUSCH MCS/RV/RB/rank/NTN/transform precoding、SRS 周期/符号/comb、UL common grant/PRB 距离检查；SRB1/2/3 与 QoS RLC AM/UM 字段、timer 值表、queue_size_bytes、window_size 边界检查；TDD pattern/总周期/CSI-RS 拟合、SIB scheduling/window/SIB19、slice PRB ratio、test-mode RI/DCI/告警检查、PRACH CFRA/preambles/port、NTN ECEF 检查、cell aggregation TAC/sector/RA window 与 cell pair 冲突检查；base-cell 标量、ARFCN/band 有效性、PDCCH dedicated CORESET#1/CSS DCI、CORESET#0 决策、PUCCH early SR/CSI/resource/common-format 以及 PUCCH F0/F1/F2/F3/F4 RB 资源/payload/PRB 使用率检查。
- DU-low 配置翻译：cell pipeline 资源计算与 HAL bbdev 并发覆盖选择迁入 Zig，输出字段/原 warning 与 fallback 等价；CU-CP event-trigger report 分类/阈值映射与 QoS→PDCP/RLC 翻译迁入 Zig，C++ 保留诊断文本、默认列表与 fallback；PSUP DL PDU Session Information 头编解码与 GTP-U base/optional header 编解码迁入 `zig/up`，C++ 保留日志、extension container 读写、byte_buffer 追加及 fallback；RAN TDD active-symbol/find-next 计算、PDCCH CCE→PRB 映射、SCH segmentation、SRS bandwidth 配置表、VRB→PRB 交织映射、PT-RS pattern、Type0-PDCCH CSS occasion/n0、CORESET#0 配置查表、SRS information 与 SearchSpace#0 派生配置、CSI report 配置 helper、PRACH preamble information 表、PDSCH antenna port mapping 表/行选择、UCI Part 2 size calculator、DRX valid timer/cycle 表、E1AP→NGAP cause、F1AP→NGAP/NRPPa cause 与 NGAP→F1AP/E1AP cause 转换表、basic/4-port precoding codebook 矩阵、PRACH configuration lookup、PUSCH TPMI selection、PUSCH/PDSCH DMRS TypeA symbol mask、Scheduler PRBS/TBS、PUCCH default resource、Scheduler CSI slot helpers、Scheduler PDCCH aggregation level mapping、PDSCH default time allocation A、PUSCH default time allocation A、PUCCH guardband CRB bitmap、RBG→PRB bitmap conversion、MAC LC default config/PBR ceiling、MAC RAR PDU encoder、PRACH helper 校验规则/TDD fit、CSI report on PUXCH 位宽 helper、CSI report PUCCH Part 1 size、CSI report PUSCH size/Part 2 correspondence、CSI report on PUXCH unpack、CSI report PUCCH rank size/validator 与 PUCCH unpack layout 迁入 `zig/ran`，C++ 保留结果映射与 fallback；DU-high RLC AM/NTN t-poll 阶梯、QoS item、PCCH、slice RRM 与 SRB 配置翻译迁入 `zig/apps`，C++ 保留诊断、NTN 最大 koffset 扫描、AM 子翻译与 fallback。
- 配置解析中 `zig/config` 既有迁移与 M11 `zig/apps` 迁移叠加后，`configs/*` 全量样本 dryrun 退出码与 stdout/stderr 与 fallback 一致（32/32，`results_zmq/m11_p7/config_matrix.txt`）。

## 4. 日志与指标兼容

- 日志通道名和 JSON schema 未改（`METRICS`、`JSON_channel`、`app_resource_usage` 字段）。
- 应用资源指标计算迁入 Zig 后保持原单位与公式：`cpu_usage_percentage`、`cpu_utilization_nof_cpus`、`memory_usage` 字节数与尾随 `power_usage_watts` 计算接口一致。
- 能耗采样仍由 C++ `energy_consumption_reader`（powercap/RAPL）读取；Zig 计算环回差值与功率。
- 信号/生命周期与 cmdline 列表切分保持原外部行为与 ABI。

## 5. 保留边界

- C++：`main` 进程装配、CLI11 schema/YAML writer、app unit factories、事件循环/executor/timer、第三方 UHD/DPDK/ZeroMQ 适配，以及 gNB 日志初始化与组件启动顺序；直接构建仍编译剩余自研 C++ 对象（约 1143 个自研 `.cpp`）。
- 第三方/生成代码：CLI11、yaml-cpp、nlohmann::json、fmt、UHD、DPDK、ZeroMQ、ASN.1 生成代码。
- 下游脚本：`run_zero_zmq_e2e.sh`、`run_b210_stability_m11.sh` 使用兼容路径 `build/apps/gnb/gnb` 与 `srsRAN_4G/build/srsue/src/srsue`。当前 ZeroMQ 证据在 `results_zmq/m11_p7/`；最终双 B210 32 分钟证据在 `results_b210_m11_stability_p6/`。
- 双 B210 长稳策略（2026-12-31）：中间迁移迭代不跑双 B210 长稳，仅保留 ZeroMQ 快速回归；最终双 B210 长稳在全部自研代码迁移到 Zig 后执行。


## app/main/CLI11/YAML/unit 编排迁移路线（已采纳，适用于全部后续迭代与批次）

> **执行口径更新**：本路线及其中配置层先迁、薄 C++ 边界冻结、unit 装配去逻辑化、cutover 验收要求**强制适用于所有后续 app/main/unit 迁移批次**。

1. **先冻结允许保留的 C++ 薄边界**：明确第三方/框架白名单（CLI11、yaml-cpp、ASN.1 生成代码、UHD/DPDK/ZeroMQ、日志/线程/定时器薄封装等）与“自研逻辑必须进入 Zig”的边界；若退出条件要求 C++ 下线，则白名单需最小化并在文档中逐项列出。
2. **配置层先迁**：app config validator/translator、YAML/CLI 到内部配置结构的映射、unit 参数校验与默认值推导优先迁入 `zig/apps`/`zig/config`，C++ 仅保留第三方解析器调用和配置对象填充。
3. **unit 装配与工厂去逻辑化**：`apps/units/*` 中的 factory/assembler 若主要是对象接线，保留薄 C++ 装配；若包含决策/默认值/选择逻辑，按模块迁入 Zig 并通过薄 ABI 返回结构化 POD。
4. **main/启动链**：最终由 `zig/apps/gnb_main.zig` 主导流程，C++ 仅暴露第三方库绑定和子系统 C ABI；CLI11/YAML 若必须保留第三方 C++，应作为独立白名单薄层，不承载自研业务逻辑。
5. **cutover 验收**：在每个 app/unit 子模块等价验证（Zig ON/fallback/direct gnb/32 配置矩阵/ZeroMQ）后，删除或排除旧 C++ fallback 实现，使直接构建 C++ 对象数可观测下降，并更新兼容性清单与证据。


## P1 配置层适配边界补充

- P1 新增配置翻译逻辑全部位于 `zig/apps/config_batch.zig` 并通过 `srsran_apps_zig_*` C ABI 调用；C++ 仅保留配置对象/容器接线与 `#else` fallback。
- 已审计剩余的 P1 相关 C++ 文件属于薄编排适配器（组合既有 Zig 校验器、调用 Zig 化 RAN helper 后填充 `std::vector`、worker-manager POD 字段复制）或 CLI11/YAML 第三方序列化绑定（P5 白名单）；独立配置计算/决策逻辑已迁入 Zig。


## P1 逐文件审计入口

- `docs/migration/M11_P1_AUDIT.json` 由 `scripts/m11_p1_audit.py` 生成并通过 `--verify` 校验：全量 P1 app validator/translator 文件均带 sha256、分类、Zig 调用证据或白名单函数清单/理由；`thin_adapters = 0`。
- CLI11/YAML schema/writer 共 61 个文件列为第三方序列化绑定白名单，不承载自研校验/默认值/决策逻辑，由 32/32 `--dryrun` 配置矩阵、M11/fallback 测试及既有解析/往返测试覆盖。


## P2 逐文件审计入口

- `docs/migration/M11_P2_AUDIT.json` 由 `scripts/m11_p2_audit.py` 生成并通过 `--verify` 校验：`lib/scheduler/support`、`lib/scheduler/config`、`lib/mac/config` 下 35 个 `.cpp` 均已含 `SRSRAN_USE_ZIG_MAC` 分支与 Zig C ABI 调用记录（`thin_adapters = 0`），逐文件记录 sha256/行数/调用清单。


## P3 逐文件审计入口

- `docs/migration/M11_P3_AUDIT.json` 由 `scripts/m11_p3_audit.py` 生成并通过 `--verify`：`lib/mac/mac_dl` + `lib/mac/mac_ul` 16 个 `.cpp` 均为 `zig_migrated_with_fallback`（`thin_adapters = 0`），逐文件记录 sha256/行数/Zig C ABI 调用清单；`mac_test` 135/135 Zig ON/fallback 通过。


## P4 逐文件审计入口

- `docs/migration/M11_P4_AUDIT.json` 由 `scripts/m11_p4_audit.py` 生成并通过 `--verify`：`lib/pdcp`、`lib/rlc`、`lib/scheduler`、`lib/fapi`、`lib/fapi_adaptor`、`lib/phy` 共 345 个 `.cpp` 均为 `zig_migrated_with_fallback`（`thin_adapters = 0`），逐文件记录 sha256/行数/Zig C ABI 调用清单；FAPI 定向测试 Zig ON/fallback 均 6+13+9+7+9 通过、PHY 定向 CTest 9/9、`mac_test` 135/135 Zig ON/fallback 通过。


## P5a 逐文件审计入口

- `docs/migration/M11_P5A_AUDIT.json` 由 `scripts/m11_p5a_audit.py` 生成并通过 `--verify`：`apps/units`、`apps/helpers`、`apps/services` 共 153 个 `.cpp` 均为 `zig_migrated_with_fallback`（`thin_adapters = 0`），逐文件记录 sha256/行数/Zig C ABI 调用清单；M11 CTest 307/307（含 app 配置校验/翻译与 metrics consumer 测试）与 fallback 153/153 通过。


## P5b 逐文件审计与 cutover 评估入口

- `docs/migration/M11_P5B_AUDIT.json` 由 `scripts/m11_p5b_audit.py` 生成并通过 `--verify`：apps 全目录 188 个 `.cpp` 均为 `zig_migrated_with_fallback`（`thin_adapters = 0`），`apps_unbranched_cpp = 0`；逐文件记录 sha256/行数/Zig C ABI 调用清单。
- P5b 保留 `#else` fallback 与既有 `.cpp`：强制要求全 `ENABLE_ZIG_*=OFF` 可构建/测试；第三方 CLI11/YAML/ASIO/UHD 绑定保持薄 C++ 层；直接 gNB 1060 对象/192 归档未减少，最终 fallback cutover 与对象移除留待 P6 统一评估执行。

- P8c `docs/migration/M11_P8C_THIRD_PARTY_AUDIT.json`（`scripts/m11_p8c_third_party_audit.py --verify`，5/5 checks）冻结 external 8 组件与系统 UHD/DPDK/ZeroMQ/yaml-cpp/generated ASN.1 白名单，并校验 direct manifest 外部来源边界。

- P8d `docs/migration/M11_P8D_ABI_AUDIT.json`（`scripts/m11_p8d_abi_audit.py --verify`，5/5 checks）确认 1192 个 Zig C ABI 导出与 1191 个 C 头文件声明一一对应，仅 `main` 运行时入口无 header 声明；C ABI layout smoke 保留。


## P7/P8a 最终边界与第三方白名单冻结

- `docs/migration/M11_P7_AUDIT.json` 由 `scripts/m11_p7_audit.py --verify`：lib+apps 1095 个自研 `.cpp` 全为 `zig_migrated_with_fallback`（0 thin），48 个 `lib/asn1` 生成文件列入 `third_party_binding_whitelist`。
- `docs/migration/M11_P8A_FINAL_WHITELIST.json` 由 `scripts/m11_p8a_final_audit.py --verify`：total=1143、migrated=1095、whitelist=48、unbranched=0、missing_calls=0；冻结 `external/` 第三方库（CLI11/fmt/nlohmann/json/TartanLlama/cameron314/rigtorp/uWebSockets/Backward）、系统 UHD/DPDK/ZeroMQ/yaml-cpp 与 ASN.1 生成代码白名单。
- A 类逻辑迁移完成：全部自研 `.cpp` 均有 Zig 分支和 OFF fallback；B 类物理 C++ 删除按全 `ENABLE_ZIG_*=OFF` 可构建/测试约束以冻结白名单保留（直接 gNB 1060 C++ 对象/192 归档）。
- 最终门禁与双 B210 证据：`results_zmq/m11_p7/`、`results_b210_m11_stability_p6/`（stability_seconds=1920、rf_failures=0、双向稳定 ping `1919/1919`、`1919/1919` 0% 丢包）。

- P8b `scripts/m11_p8b_closeout.py` 已生成并校验 `docs/migration/M11_P8B_CLOSURE.json`（status=completed）；最终门禁证据 `results_zmq/m11_p7/`，双 B210 长稳 `results_b210_m11_stability_p6/`（stability_seconds=1920、rf_failures=0、双向稳定 ping 0% 丢包）。

- P9a（`37fd911`）：OFH BFP 每 PRB 压缩/解压算法迁入 `zig/ofh/root.zig`，C++ 保留 span 适配与 `#else` fallback；`M11_P9A_OFH_BFP_AUDIT.json` 7/7 checks 通过，`ofh_compression_helpers_test` Zig ON/fallback 4/4 通过；网关与配置行为不变。

- P9b（`268a26b`）：OFH none 每 PRB 量化/解压迁入 `zig/ofh/root.zig`，`M11_P9B_OFH_NONE_AUDIT.json` 6/6 checks 通过，`ofh_compression_helpers_test` Zig ON/fallback 4/4；行为与配置不变。

- P9c（`eab22c3`）：OFH 压缩实现选择（auto/avx512/avx2/neon/generic/death、类型校验）迁入 `zig/ofh/root.zig` 并在 factory/selectors C ABI 适配；`M11_P9C_OFH_SELECTOR_AUDIT.json` 7/7 checks，`ofh_compression_helpers_test` Zig ON/fallback 4/4。

- P10a（`cc0b6fe`）：OFH serdes dynamic compression header 编码/解码与 header size 迁入 `zig/ofh/root.zig`，C++ builder/decoder 保留适配与 fallback；`M11_P10A_OFH_SERDES_AUDIT.json` 6/6 checks，OFH serdes C++ oracle Zig ON/fallback 56/56。

- P10b（`625b149`）：OFH U-plane decoder 的 compression length 存在性与 PRB IQ 字节数计算迁入 `zig/ofh/root.zig`，C++ decoder 保留适配与 fallback；`M11_P10B_OFH_UPLANE_DECODE_AUDIT.json` 5/5 checks，OFH serdes C++ oracle Zig ON/fallback 56/56。

- P10c（`d5e4509`）：OFH U-plane builder 的 udCompLen 启用判定/长度计算及 PRB 载荷大小改由 `zig/ofh/root.zig` 决策，C++ builder 保留适配与 fallback；`M11_P10C_OFH_UPLANE_BUILDER_AUDIT.json` 5/5 checks，OFH serdes C++ oracle Zig ON/fallback 56/56。

- P11（`bad5afd`）：OFH 接收端 U-plane 资源网格 writer 的 PRB 裁剪与 PRACH writer 的 RE 窗口裁剪迁入 `zig/ofh/root.zig`，C++ writer 保留写入循环与 fallback；`M11_P11_OFH_RX_WRITER_AUDIT.json` 6/6 checks，接收端 writer/data-flow 测试 Zig ON/fallback 各 61/61。

- P12（`c31ff4f`）：OFH 接收端 filter class、C-Plane/PRACH symbol 校验及 U-plane section PRB 校验迁入 `zig/ofh/root.zig`，C++ 保留日志与 fallback；`M11_P12_OFH_RX_FILTER_AUDIT.json` 7/7 checks，uplink data/prach data-flow 测试 Zig ON/fallback 各 29/29。

- P13（`0e07ec1`）：OFH transmitter C-Plane 调度的 PRACH SCS 映射、PRACH 频率偏移和 eCPRI control seq_id 逻辑迁入 `zig/ofh/root.zig`，C++ 保留适配与 fallback；`M11_P13_OFH_CPLANE_SCHEDULING_AUDIT.json` 6/6 checks，transmitter oracle Zig ON/fallback 各 21/21。

- P14（`3fb4735`）：OFH 发射端 PRACH filter index/start-symbol 偏移、eCPRI IQ seq_id 与 DL 带宽不匹配判定迁入 `zig/ofh/root.zig`，C++ 保留适配与 fallback；`M11_P14_OFH_TX_DATAFLOW_AUDIT.json` 5/5 checks，transmitter oracle Zig ON/fallback 各 21/21。

- P15（`7687e5b`）：OFH receiver Ethernet/eCPRI 过滤决策与 PRACH/uplink 分发迁入 `zig/ofh/root.zig`，C++ 保留日志与 fallback；`M11_P15_OFH_MESSAGE_RECEIVER_AUDIT.json` 5/5 checks，接收端 oracle Zig ON/fallback 各 64/64。

- P16（`25883c7`）：OFH realtime timing worker 的 symbol index、circular distance、GPS slot 分量与 poll 状态分类迁入 `zig/ofh/root.zig`，C++ 保留适配与 fallback；`M11_P16_OFH_TIMING_AUDIT.json` 4/4 checks，timing 相邻 oracle Zig ON/fallback 各 29/29。

- P17（`262a30d`）：OFH AVX2/AVX512/NEON BFP/none 压缩入口在 Zig OFH 下统一路由到 Zig-backed generic 实现，原 SIMD 实现保留为 `ENABLE_ZIG_OFH=OFF` fallback；`M11_P17_OFH_SIMD_BOUNDARY_AUDIT.json` 5/5 checks，compression/integration CTest Zig ON/fallback 各 5/5。

- P18（`556fa8a`）：OFH 66 个 `.cpp` 收口分类完成，未迁移真实逻辑 0；分类清单 `docs/migration/M12_OFH_CLOSURE.json`，8/8 checks；证据 `results_zmq/m11_p18/`。

- P19（`acd54f9`）：全仓 1095 个 `.cpp` 分类基线 4/4 checks，新增统一 gate 与 finalize 工具；`M13_REPO_PROGRESS_BASELINE.json` 4/4 checks。

- P20（`69c994a`）：CBS DCS 编码选择、GSM-7 字符计数/打包与 UCS-2 转换迁入 `zig/ran/ran_du.zig`，Zig 318/318、cbs oracle 1203/1203 双边；`M11_P20_DUHIGH_CBS_AUDIT.json` 5/5 checks。

- P21（`2fa3d74`）：E2SM-KPM NTP timestamp、PRB 均值/百分比、RLC 丢包率与 kbit 换算迁入 `zig/proto/root.zig`，Zig 319/319、E2SM-KPM oracle 13/13 双边；`M11_P21_E2SM_KPM_AUDIT.json` 5/5 checks。

- P22（`d7a7adc`）：CU-CP paging TAC/推荐小区与 F1AP-DU RESET scope/UE 选择决策迁入 `zig/proto/root.zig`，Zig 320/320、paging/f1 reset oracle 8/8 双边；`M11_P22_F1AP_CUCP_AUDIT.json` 5/5 checks。

- P23（`08ccbff`）：GTP-U demux TEID/告警决策与 ZMQ socket/时间戳对齐 helper 迁入 `zig/up` 与 `zig/radio`，Zig 322/322、oracle 7/7 双边；`M11_P23_GTPU_ZMQ_AUDIT.json` 5/5 checks。

- P24（`a2d6a3e`）：NIA2 K1/K2 推导、padding 信息与 integrity/ciphering engine 选择迁入 `zig/proto/root.zig`，Zig 323/323、security oracle 59/59 双边；`M11_P24_SECURITY_AUDIT.json` 5/5 checks。

- P25（`d18a24f`）：MAC 指标周期偏移与 RU OFH timing notifier helper 迁入 `zig/ran/ran_du.zig`，并完成 30 个 RU/DU-low wrapper 分类；Zig 324/324、mac oracle 8/8 双边；`M11_P25_MAC_RU_AUDIT.json` 7/7 checks。

- P26（`b0adf3c`）：全仓 1095 文件阶段基线更新，OFH 0 未迁移真实逻辑、P20–P25 审计完成，明确剩余 276 个 proxy/fallback-only backlog；Zig 324/324、ZeroMQ 51.8 Mbps/crc=OK 12123；`M13_REPO_CLOSURE_AUDIT.json` 8/8 checks。

- P27（`98cea71`）：276 proxy backlog 精分：153 real candidates、12 ASN.1 future replacement、111 boundary；`M14_BACKLOG_BASELINE.json` 5/5 checks；`M14_BACKLOG_BASELINE.json` 5/5 checks。

- P28（`f1cbd79`）：SRS C_SRS 选择、中心频移与 CFRA preamble 计数迁入 `zig/ran`，Zig 325/325、du resource oracle 33/33 双边；`M11_P28_DUHIGH_RESOURCE_AUDIT.json` 6/6 checks。

- P29（`7e17699`）：DU clock rollover/skipped subframe 与 MAC test-mode RNTI→cell 映射迁入 `zig/ran/ran_du.zig`，Zig 326/326、du clock/test-mode oracle 2/2 双边；`M11_P29_DUHIGH_CLOCK_TESTMODE_AUDIT.json` 6/6 checks。

- P30（`198300d`）：KPM 粒度/action style、RC PRB quota 分派校验与响应聚合、CCC style/cell/resource type 校验迁入 `zig/proto`，Zig 327/327、E2 oracle 30/30 双边；`M11_P30_E2SM_E2_AUDIT.json` 7/7 checks。

- P31（`c540816`）：F1-C PDCP SN 通知、RRC delivery report、epoch guard 与 F1 removal/stop transaction-loss 判定迁入 `zig/proto`，Zig 328/328、F1AP oracle 39/39 双边；`M11_P31_F1AP_DU_CUCP_AUDIT.json` 6/6 checks。

- P32（`1c83b05`）：ZUC 128-EEA3/128-EIA3 keystream 与 integrity 分派、MAC HOL/BSR/UE ctrl helper 迁入 Zig，Zig 330/330、security+MAC oracle 136/136 双边；`M11_P32_SECURITY_MAC_CTRL_AUDIT.json` 7/7 checks。

- P33（`85b128b`）：PUCCH PRB 区间/SR-CSI 资源数/PUSCH TD 复制计数、NGAP metrics entry 判定与 test-mode RNTI 范围迁入 `zig/ran`，Zig 331/331、oracle 27/27 双边；`M11_P33_REMAINING_PROTOCOL_AUDIT.json` 7/7 checks。

- P34（`d87037a`）：P34 全仓闭包审计 8/8 checks：276 backlog 精分、P28–P33 全 completed、M14 已迁移 22/153 候选、剩余 131、ASN.1 12 项未来替换；最终 B210 长稳待 backlog 清零；`M14_CLOSURE_AUDIT.json` 8/8 checks。

- P35（`c66fc20`）：SNOW3G 完整 Zig 实现并接入 s3g.cpp；残余 131 精分为 93 manual + 37 boundary + 1 migrated；Security oracle 127/127 双边；`M15_P35_SECURITY_TRIAGE_AUDIT.json` 6/6 checks。

- P36（`280b401`）：SI 分段、metrics flags、RLF 状态机、UE index/cell 上限、meas gap 与 UE capability 选择迁入 `zig/ran`，Zig 333/333、oracle 80/80 双边；`M15_P36_DUHIGH_CORE_AUDIT.json` 10/10 checks。

- P37（`cfb2c54`）：CU config/cell stop/param config/DU setup/UE reset/RIC/config/creation/deletion/F1-C 与 test-mode helper 迁入 `zig/ran`，Zig 334/334、oracle 30/30 双边；`M15_P37_DUHIGH_PROCEDURES_AUDIT.json` 12/12 checks。

- P38（`15ffe73`）：DU-high stop/executor decoration/O-DU metrics/helper 与 F1AP/RLC/scheduler 非 ASN.1 converter 判定迁入 `zig/ran`，Zig 335/335、oracle 35/35 双边；`M15_P38_DUHIGH_WIRING_AUDIT.json` 8/8 checks。

- P39（`9a206e7`）：AMF/UE removal、transaction release、handover timer/unpack、intra-CU handover 检查迁入 `zig/ran`，Zig 336/336、oracle 61/61 双边；`M15_P39_CUCP_MOBILITY_AUDIT.json` 9/9 checks。

- P40（`1482cb1`）：CU-CP 连接接受/关闭、metrics 判定、CU-UP 选择、mobility 预检、security/UP resource 判定迁入 `zig/ran`，Zig 337/337、oracle 104/104 双边；`M15_P40_CUCP_CONTROL_AUDIT.json` 10/10 checks。

- P41（`d67e5ed`）：E2 subscription/RC manager、NGAP connection/DL NAS/PDU release、RRC UE handlers/senders/metrics 判定迁入 `zig/ran`，Zig 338/338、oracle 124/124 双边；`M15_P41_E2_NGAP_RRC_AUDIT.json` 10/10 checks。

- P42（`2e7b443`）：CU-UP executor/impl、E1AP release/connection、F1AP UE context/config、F1U connector/session 判定迁入 `zig/ran`，Zig 339/339、oracle 121/121 双边；`M15_P42_E1AP_F1AP_F1U_CUUP_AUDIT.json` 10/10 checks。

- P43（`6015fce`）：M15 P43 boundary closure audit：131 候选全部对账，剩余手工真实逻辑候选 0，ASN.1 12 项未来替换保持；`M15_P43_BOUNDARY_CLOSURE_AUDIT.json` 9/9 checks。

- P44（`0eb36ce`）：P44 M15 最终闭包审计 8/8 checks：full_repo_manual_migration_closed=true，manual_real_logic_remaining=0，ASN.1 12 项 future replacement 保持；`M15_CLOSURE_AUDIT.json` 8/8 checks。

- P46（`0eb2063`）：31 文件 p7 代理清理（126→95 files），剩余 95 个 p7-only boundary 分类并确认与 M15 真实逻辑迁移无交集；`M16_P46_P7_CLEANUP_BOUNDARY_AUDIT.json` 8/8 checks。

- P47（`c6a4e51`）：Zig ASN.1 PER codec 核心 21 个导出原语与 C++/Zig 双向一致性测试，ASN.1 oracle 44/44 双边，48 白名单/12 future replacement 不变；`M16_P47_ASN1_CODEC_CONFORMANCE_AUDIT.json` 9 checks。

- P48（`f089425`）：Zig PER codec bridge 通过 linker wrap 接入 E2AP/E2SM 路径，5 文件 13 处 zig_codec_scope，ASN.1 oracle 46/46 双边，48 白名单/12 future replacement 不变；`M16_P48_E2AP_E2SM_CODEC_AUDIT.json` 9 checks。

- P49（`24f0258`）：F1AP packer/gateway 4 文件 7 处 zig_codec_scope，F1AP InitULRRC 双后端 TV 一致，ASN.1 oracle 47/47 双边，48 白名单/12 future replacement 不变；`M16_P49_F1AP_CODEC_AUDIT.json` 8 checks。

- P50（`304beea`）：NGAP packer/N2 gateway 2 文件 6 处 zig_codec_scope，NGAP DL NAS Transport 双后端 TV 一致，ASN.1 oracle 48/48 双边，48 白名单/12 future replacement 不变；`M16_P50_NGAP_CODEC_AUDIT.json` 8 checks。

- P51（`ca1722c`）：E1AP packer/gateway 4 文件 7 处 zig_codec_scope，E1AP BearerContextSetup 双后端 TV 一致，ASN.1 oracle 49/49 双边，48 白名单/12 future replacement 不变；`M16_P51_E1AP_CODEC_AUDIT.json` 7 checks。

- P52（`fd90fa9`）：RRC-NR/CU-CP/DU/MAC 15 文件 33 处 zig_codec_scope，RRC-NR RadioBearerConfig 双后端 TV 一致，ASN.1 oracle 50/50 双边，48 白名单/12 future replacement 不变；`M16_P52_RRC_OTHER_CODEC_AUDIT.json` 9 checks。

- P53（`6bbb2fc`）：12 项 future replacement 全部闭环（6 项 Zig PER guarded / 6 项非 PER 无 codec 调用），lib/asn1 之外 0 未 guard codec 文件，48 白名单保持不变；`M16_P53_ASN1_FUTURE_REPLACEMENT_CLOSURE_AUDIT.json` 9 checks。

- P54（`abc5abd`）：M16 最终闭包 8/8：M15 手工闭包 + P46–P53 ASN.1 Zig codec 全协议闭环（future replacement 剩余 0）+ P54 双 B210 1921s/rf=0/双向 1919/1919 0% loss，48 白名单保持不变；`M16_CLOSURE_AUDIT.json` 8 checks。

- P55（`d62b2fd`）：direct gNB manifest/build/wrap 接入 Zig ASN.1 codec bridge，直接 gNB 含 bridge 符号，B210 1920s/rf0/双向 1919/1919 0% loss，48 白名单与历史审计保持不变；`M17_P55_DIRECT_GNB_CODEC_BRIDGE_AUDIT.json` 8 checks。

- P56（`5f65756`）：P56 新增 constrained whole number 16、norm-small 8、enum 4 个 wrap 符号，Zig/fallback 字节级差分测试 53/53 oracle，40 wrap 同步 CMake/direct gNB，48 白名单不变；`M17_P56_PER_PRIMITIVE_BRIDGE_AUDIT.json` 8 checks。

- P57（`2317c1f`）：canonical asn1_wrap_symbols.txt 单一来源驱动 CMake/direct gNB 40 wrap 符号，P48–P56 历史审计适配并 verify，全门禁通过；`M17_P57_WRAP_CONFIG_SINGLE_SOURCE_AUDIT.json` 7 checks。

- P58（`ba6107d`）：P58 新增 bitstring pack/unpack_length_prefix/unpack_bitfield 3 个 wrap 符号，Zig/fallback 位串差分测试，oracle 54/54 双边，43 wrap 单一来源，48 白名单不变；`M17_P58_BITSTRING_BRIDGE_AUDIT.json` 7 checks。

- P59（`967e908`）：P59 新增 asn_string_utils pack/unpack 2 个 wrap 符号，Zig/fallback 字符串差分测试，oracle 55/55 双边，45 wrap 单一来源，48 白名单不变；`M17_P59_STRING_BRIDGE_AUDIT.json` 7 checks。

- P60（`fdfca16`）：P60 新增 pack/unpack_unconstrained_real 2 个 wrap 符号，Zig/fallback REAL 差分测试，oracle 56/56 双边，47 wrap 单一来源，48 白名单不变；`M17_P60_REAL_BRIDGE_AUDIT.json` 7 checks。

- P61（`a3264c3`）：M17 最终闭包 6/6：M15/M16 闭包保持 + P48–P60 codec/primitive 47 wrap 单一来源 + P61 双 B210 180s/rf0/双向 180/180 0% loss，48 白名单保持不变；`M17_CLOSURE_AUDIT.json` 6 checks。

- P62（`bf92511`）：新增 24 wrap（总 71），unconstrained whole-number/integer 经 Zig bit/length 原语执行，ASN.1 oracle 58/58，48 白名单不变；`M17_P62_UNCONSTRAINED_BRIDGE_AUDIT.json` 7 checks。

- P63（`94eca7e`）：新增 7 wrap（总 78），octet string/bytes IO 经 Zig bit/length 原语执行，ASN.1 oracle 60/60，生成覆盖报告，48 白名单不变；`M17_P63_OCTET_BRIDGE_AUDIT.json` 8 checks。

- P64（`34a48cc`）：manifest 自动生成（63 combos/scoped 30/bridge 自动挂接），再生成逐字节一致，ASN.1 oracle 60/60，48 白名单不变；`M17_P64_MANIFEST_GENERATION_AUDIT.json` 8 checks。

- P65（`1c9df72`）：NGAP Cause schema 级 Zig codec 试点（2 C ABI 导出、扁平 ABI 适配、C++ fallback、差分测试通过），P8D 1164/1163，48 白名单不变；`M17_P65_SCHEMA_CODEC_PILOT_AUDIT.json` 10 checks。

- P66（`97bb5ae`）：P62–P66 闭环：78 wrap、manifest 自动生成防漂移、NGAP Cause schema codec 试点、B210 工具入库、P1 审计修复，11/11 checks；`M17_P62_P66_CLOSURE_AUDIT.json` 11 checks。

- P67（`1f43ffe`）：NGAP Cause 生产路径 link-wrap 接入（80 wrap、位偏移兼容、choice-Extensions fallback、64/64 oracle），48 白名单不变；`M17_P67_NGAP_CAUSE_SCHEMA_CUTOVER_AUDIT.json` 9 checks。

- P68（`3ec7baf`）：gate 14 Zig 库路径固化（含 PROTO）、manifest --check 门禁、B210 工具自检脚本，8/8 checks，48 白名单不变；`M17_P68_GATE_HARDENING_AUDIT.json` 8 checks。

- P69（`8cabb2d`）：schema codec 生成器（--check 可复现）+ E1AP Cause 生成/生产 wrap 接入（总 82 wrap），342/342 Zig、64/64 oracle、1166/1165 ABI，48 白名单不变；`M17_P69_SCHEMA_CODEC_GENERATOR_AUDIT.json` 12 checks。

- P70（`946142c`）：生成器同时生成 E1AP/F1AP Cause（总 84 wrap）、F1AP link-wrap 生产接入（343/343 Zig、64/64 oracle、1168/1167 ABI），三协议评估报告，48 白名单不变；`M17_P70_PROTOCOL_SCHEMA_PILOT_AUDIT.json` 13 checks。

- P71（`be08259`）：P67–P71 闭环：NGAP/E1AP/F1AP Cause 生产 schema codec（84 wrap、1168/1167 ABI）、生成器 --check、gate/manifest 固化、B210 工具自检，11/11 checks，无新增长稳测试；`M17_P67_P71_FINAL_CLOSURE_AUDIT.json` 11 checks。

- P72（`3ef17ac`）：生成器支持 SEQUENCE/INTEGER/OPTIONAL 与 selftest 夹具；既有 CHOICE 输出不变，343/343 Zig、64/64 oracle，48 白名单不变；`M17_P72_SCHEMA_GENERATOR_TYPES_AUDIT.json` 8 checks。

- P73（`75d0052`）：F1AP PosSRSInfo SEQUENCE 生成/生产 wrap 接入（总 86 wrap、344/344 Zig、1170/1169 ABI），48 白名单不变；`M17_P73_NON_CAUSE_SCHEMA_PILOT_AUDIT.json` 12 checks。

- P74（`7873961`）：生成器支持 fixed octet/bitstring 与 presence guard；F1AP NR-CGI 生成/生产 wrap 接入（88 wrap、345/345 Zig、1172/1171 ABI），48 白名单不变；`M17_P74_FIXED_OCTET_BITSTRING_PILOT_AUDIT.json` 12 checks。

- P75（`4139ca2`）：嵌套 schema 组合生成 + E1AP 组合 IE 生产 wrap（90 wrap、346/346 Zig、1174/1173 ABI），输出 M18 覆盖评估报告，48 白名单不变；`M17_P75_NESTED_SCHEMA_COVERAGE_AUDIT.json` 13 checks。

- P76（`52be77e`）：生成式 C++ flat ABI adapter + 6 bridge 统一改为 adapter 调用 + 共享审计规则模块（ABI 1174/1173、90 wrap、14/14 audit）；`M17_P76_GENERATED_CPP_ADAPTER_AUDIT.json` 14 checks。

- P77（`9be96a9`）：schema codec 性能基准 + flat adapter 对比 + ABI 增长评估（6 schema、11/11 audit、45.2 Mbps ZMQ）；`M17_P77_SCHEMA_CODEC_PERF_ABI_AUDIT.json` 11 checks。

- P78（`da77026`）：P72–P78 最终闭环：6 schema/12 导出/90 wrap/1174 ABI，51 项审计 verify 通过，按用户指令不执行长稳；`M17_P72_P78_FINAL_CLOSURE_AUDIT.json` 13 checks。

- P79（`0597a25`）：分块 bit IO 优化 + 正确性单测 + 性能回归门禁（6 schema pack <=1.13x、unpack <=1.54x、11/11 audit）；`M17_P79_CHUNKED_BIT_IO_PERF_AUDIT.json` 11 checks。

- P80（`024f9aa`）：变长 OCTET/BIT STRING + SEQUENCE OF 生成支持、自检 schema、Zig/C++ 差分与历史审计动态兼容（1180/1179 ABI、349/349 Zig）；`M17_P80_VARIABLE_LENGTH_SEQOF_AUDIT.json` 12 checks。

- P81（`21f2729`）：真实 F1AP IE 生产 schema wrap + extension-container fallback 差分；manifest 1075 sources/92 wrap/1182 ABI；`M17_P81_EXTENSION_FALLBACK_IE_PILOT_AUDIT.json` 14 checks。

- P82（`ca998cb`）：递归嵌套 SEQUENCE 扁平化 + 顶层容器组合模型 + Zig/C++ 差分（1190/1189 ABI、92 wrap、352/352 Zig）；`M17_P82_NESTED_SEQUENCE_PDU_CONTAINER_AUDIT.json` 13 checks。

- P83（`959d755`）：ie_container 生成支持 + 真实 F1AP protocol IE container + Zig/C++ 差分（1192/1191 ABI、92 wrap、353/353 Zig）；`M17_P83_PROTOCOL_IE_CONTAINER_AUDIT.json` 12 checks。

- P84（`be96cb8`）：ROHC/trace 7 C++ 对象退役、manifest 1068 sources/190 archives/1061 objects；10/10 audit；`M17_P84_DIRECT_CPP_CUTOVER_PILOT_AUDIT.json` 10 checks。

- P85（`ad68d01`）：logger/pdcp/fapi dummy 6 C++ 对象退役，manifest 1062 sources/190 archives/1055 objects；10/10 audit；`M17_P85_DIRECT_CPP_CUTOVER_BATCH2_AUDIT.json` 10 checks。

- P86（`a696df6`）：metrics producer 5 C++ 对象退役，manifest 1057 sources/190 archives/1050 objects；9/9 audit；`M17_P86_DIRECT_CPP_CUTOVER_BATCH3_AUDIT.json` 9 checks。

- P87（`ef382e3`）：du-low metrics collector + yaml writer 5 C++ 对象退役，manifest 1052 sources/190 archives/1045 objects；9/9 audit；`M17_P87_DIRECT_CPP_CUTOVER_BATCH4_AUDIT.json` 9 checks。

- P87B（`0656a75`）：FAPI notifier dispatcher 3 C++ objects 退役 + INTERFACE target，manifest 1049 sources/189 archives/1042 objects；9/9 audit；`M17_P87B_DIRECT_CPP_CUTOVER_BATCH5_AUDIT.json` 9 checks。

- P87C（`b0e9145`）：logger/fapi/udp/app_resource_usage YAML writer 4 C++ 对象退役，manifest 1045 sources/189 archives/1038 objects；9/9 audit；`M17_P87C_DIRECT_CPP_CUTOVER_BATCH6_AUDIT.json` 9 checks。

- P87D（`f2bf56b`）：e2/buffer/executor 6 YAML writer C++ 对象退役，manifest 1039 sources/189 archives/1032 objects；9/9 audit；`M17_P87D_DIRECT_CPP_CUTOVER_BATCH7_AUDIT.json` 9 checks。

- P87E（`292085f`）：f1u YAML writer C++ 对象退役，manifest 1038 sources/189 archives/1031 objects；9/9 audit；`M17_P87E_DIRECT_CPP_CUTOVER_BATCH8_AUDIT.json` 9 checks。

- P87F（`3a0fb59`）：gnb/dynamic yaml writer 2 C++ 对象退役，manifest 1036 sources/189 archives/1029 objects；9/9 audit；`M17_P87F_DIRECT_CPP_CUTOVER_BATCH9_AUDIT.json` 9 checks。

- P87G（`55e1d37`）：FAPI repository getter 2 C++ objects 退役，manifest 1034 sources/189 archives/1027 objects；9/9 audit；`M17_P87G_DIRECT_CPP_CUTOVER_BATCH10_AUDIT.json` 9 checks。

- P87H（`d0cfc49`）：FAPI sector/fastpath adaptor impl 3 C++ objects 退役，manifest 1031 sources/189 archives/1024 objects；9/9 audit；`M17_P87H_DIRECT_CPP_CUTOVER_BATCH11_AUDIT.json` 9 checks。

- P87I（`b58468f`）：PHY capability + amplitude controller 2 C++ objects 退役，manifest 1029 sources/189 archives/1022 objects；9/9 audit；`M17_P87I_DIRECT_CPP_CUTOVER_BATCH12_AUDIT.json` 9 checks。

- P87J（`387fcbd`）：RU downlink handler + OFH timing manager 2 C++ objects 退役，manifest 1027 sources/189 archives/1020 objects；9/9 audit；`M17_P87J_DIRECT_CPP_CUTOVER_BATCH13_AUDIT.json` 9 checks。

- P87K（`901d324`）：NG-U session manager C++ 对象退役，manifest 1026 sources/189 archives/1019 objects；9/9 audit；`M17_P87K_DIRECT_CPP_CUTOVER_BATCH14_AUDIT.json` 9 checks。

- P87L（`e06e7a7`）：OFH cplane static compression + RU OFH proxy + receiver controller 3 C++ objects 退役，manifest 1023 sources/189 archives/1016 objects；9/9 audit；`M17_P87L_DIRECT_CPP_CUTOVER_BATCH15_AUDIT.json` 9 checks。

- P87M（`a8ef450`）：OFH compression codecs + NEA1/NEA3 ciphering engines 4 C++ objects 退役，manifest 1019 sources/189 archives/1012 objects；9/9 audit；`M17_P87M_DIRECT_CPP_CUTOVER_BATCH16_AUDIT.json` 9 checks。

- P87N（`36db7a3`）：OFH helpers + IQ death + NRPPa dummy + SR helper 6 C++ objects 退役，manifest 1013 sources/189 archives/1006 objects；9/9 audit；`M17_P87N_DIRECT_CPP_CUTOVER_BATCH17_AUDIT.json` 9 checks。

- P87O（`c7541fd`）：OFH notifiers + sector + metrics + CSI report helper 6 C++ objects 退役，manifest 1007 sources/189 archives/1000 objects；9/9 audit；`M17_P87O_DIRECT_CPP_CUTOVER_BATCH18_AUDIT.json` 9 checks。

- P87P（`a91c5b8`）：E2 connectors + CU-CP metrics consumers + RU uplink handler 5 C++ objects 退役且 archive 减 1，manifest 1002 sources/188 archives/995 objects；9/9 audit；`M17_P87P_DIRECT_CPP_CUTOVER_BATCH19_AUDIT.json` 9 checks。

- P87Q（`b2e7f2f`）：RU metrics collectors + polar deallocator + PHY processor helpers 5 C++ objects 退役，manifest 997 sources/188 archives/990 objects；9/9 audit；`M17_P87Q_DIRECT_CPP_CUTOVER_BATCH20_AUDIT.json` 9 checks。

- P87R（`e97b589`）：RU dummy/OFH/SDR helpers + upper PHY metrics + FAPI logging decorators 7 C++ objects 退役，manifest 990 sources/188 archives/983 objects；9/9 audit；`M17_P87R_DIRECT_CPP_CUTOVER_BATCH21_AUDIT.json` 9 checks。

- P87S（`bfca519`）：PSS/SSS processors + PRS converter + RRC meas validators 4 C++ objects 退役，manifest 986 sources/188 archives/979 objects；9/9 audit；`M17_P87S_DIRECT_CPP_CUTOVER_BATCH22_AUDIT.json` 9 checks。

- P87T（`deaea70`）：App CLI11 schemas + FAPI config/translator + worker validator 10 C++ objects 退役且 archive 减 4，manifest 976 sources/184 archives/969 objects；9/9 audit；`M17_P87T_DIRECT_CPP_CUTOVER_BATCH23_AUDIT.json` 9 checks。

- P87U（`69e3f07`）：UDP/E2/F1U/app metrics CLI11 schemas + F1U validator 8 C++ objects 退役且 archive 减 3，manifest 968 sources/181 archives/961 objects；9/9 audit；`M17_P87U_DIRECT_CPP_CUTOVER_BATCH24_AUDIT.json` 9 checks。

- P87V（`5065b0d`）：Logger/worker CLI11 schemas + metrics helpers + app metrics builders 5 C++ objects 退役且 archive 减 4，manifest 963 sources/177 archives/956 objects；9/9 audit；`M17_P87V_DIRECT_CPP_CUTOVER_BATCH25_AUDIT.json` 9 checks。

- P87W（`ae52a04`）：OFH helpers + srsvec circ_shift/mean + resource usage 7 C++ objects 退役，manifest 956 sources/177 archives/949 objects；9/9 audit；`M17_P87W_DIRECT_CPP_CUTOVER_BATCH26_AUDIT.json` 9 checks。

- P87X（`71a5295`）：FAPI adaptor factories/impls + logging gateway + OFH selector/builder + futex util 7 C++ objects 退役且 archive 减 2，manifest 949 sources/175 archives/942 objects；9/9 audit；`M17_P87X_DIRECT_CPP_CUTOVER_BATCH27_AUDIT.json` 9 checks。

- P87Y（`2ac29ad`）：uplink request processor + polar interleaver + CSI allocation + FAPI time translator + LDPC graph 5 C++ objects 退役，manifest 944 sources/175 archives/937 objects；9/9 audit；`M17_P87Y_DIRECT_CPP_CUTOVER_BATCH28_AUDIT.json` 9 checks。

- P87Z（`fd0da90`）：upper PHY handlers/metrics + OFH timing metrics + lower PHY timing handler 7 C++ objects 退役，manifest 937 sources/175 archives/930 objects；9/9 audit；`M17_P87Z_DIRECT_CPP_CUTOVER_BATCH29_AUDIT.json` 9 checks。

- P87AA（`ea946b7`）：FAPI bufferer/translators + SRS validator + PUSCH mapping + SRSVec helpers 7 C++ objects 退役，manifest 930 sources/175 archives/923 objects；9/9 audit；`M17_P87AA_DIRECT_CPP_CUTOVER_BATCH30_AUDIT.json` 9 checks。

- P87AB（`dec1915`）：priority task worker + ue bearer manager + NGAP scheduler/procedures + FAPI data logger 6 C++ objects 退役，manifest 924 sources/175 archives/917 objects；9/9 audit；`M17_P87AB_DIRECT_CPP_CUTOVER_BATCH31_AUDIT.json` 9 checks。

- P87AC（`50d2776`）：VLAN ethernet + amplitude clipping + polar allocator + FAPI SRS converters + resource grid 7 C++ objects 退役，manifest 917 sources/175 archives/910 objects；9/9 audit；`M17_P87AC_DIRECT_CPP_CUTOVER_BATCH32_AUDIT.json` 9 checks。

- P87AD（`8cc3b23`）：app metrics JSON generators + consumers 6 C++ objects 退役且 archive 减 1，manifest 911 sources/174 archives/904 objects；9/9 audit；`M17_P87AD_DIRECT_CPP_CUTOVER_BATCH33_AUDIT.json` 9 checks。

- P87AE（`0d5f336`）：NGAP/DU/CU-CP procedures + scheduler policy factory + F1AP DU UE + O-CU-CP unit impl 6 C++ objects 退役，manifest 905 sources/174 archives/898 objects；9/9 audit；`M17_P87AE_DIRECT_CPP_CUTOVER_BATCH34_AUDIT.json` 9 checks。

- P87AF（`0754525`）：NEA2 + OFH decoder/rx buffer/timing + EVM + lower PHY notifier + low-PAPR collection 7 C++ objects 退役且 archive 减 1，manifest 898 sources/173 archives/891 objects；9/9 audit；`M17_P87AF_DIRECT_CPP_CUTOVER_BATCH35_AUDIT.json` 9 checks。

- P87AG（`ce3a29d`）：OFH uplink dispatcher + downlink processor + polar/LDPC/PDSCH encoders 5 C++ objects 退役，manifest 893 sources/173 archives/886 objects；9/9 audit；`M17_P87AG_DIRECT_CPP_CUTOVER_BATCH36_AUDIT.json` 9 checks。

- P87AH（`b90f4f5`）：CU-CP handover/AMF routines + DU stop procedure + F1AP positioning procedures 6 C++ objects 退役，manifest 887 sources/173 archives/880 objects；9/9 audit；`M17_P87AH_DIRECT_CPP_CUTOVER_BATCH37_AUDIT.json` 9 checks。

- P87AI（`180682b`）：AMF loss + E1AP/F1AP stop/release + NGAP DL NAS + E2 connection update 6 C++ objects 退役，manifest 881 sources/173 archives/874 objects；9/9 audit；`M17_P87AI_DIRECT_CPP_CUTOVER_BATCH38_AUDIT.json` 9 checks。

- P87AJ（`6eb4477`）：E2 delete + UE removal + AMF reconnection + F1AP CU UE context/bearer + E1AP error indication 6 C++ objects 退役，manifest 875 sources/173 archives/868 objects；9/9 audit；`M17_P87AJ_DIRECT_CPP_CUTOVER_BATCH39_AUDIT.json` 9 checks。

- P87AK（`778ff6e`）：E1AP bearer release + CU-UP E1 loss + DU F1-C disconnection/reset + F1AP UE config + F1AP error indication 6 C++ objects 退役，manifest 869 sources/173 archives/862 objects；9/9 audit；`M17_P87AK_DIRECT_CPP_CUTOVER_BATCH40_AUDIT.json` 9 checks。

- P87AL（`bd4946a`）：E1AP/F1AP/NGAP ASN.1 packers + RLC RX TM + RRC UE context + MAC UE removal 6 C++ objects 退役，manifest 863 sources/173 archives/856 objects；9/9 audit；`M17_P87AL_DIRECT_CPP_CUTOVER_BATCH41_AUDIT.json` 9 checks。

- P87AM（`5ad2f51e`）：NTN stubs + O-CU-UP unit impl + gNB appconfig translator + app metrics helpers 6 C++ objects 退役，manifest 857 sources/173 archives/850 objects；9/9 audit；`M17_P87AM_DIRECT_CPP_CUTOVER_BATCH42_AUDIT.json` 9 checks。

- P87AN（`ed4c1b15`）：E2 translators + DU metrics consumers + flexible O-DU metrics helpers 6 C++ objects 退役且 archive 减 5，manifest 851 sources/168 archives/844 objects；9/9 audit；`M17_P87AN_DIRECT_CPP_CUTOVER_BATCH43_AUDIT.json` 9 checks。

- P87AO（`0c9d66a5`）：CU-CP processor factories + O-CU-UP impl + ZMQ radio factory + mobility metrics + SSB assembler 6 C++ objects 退役，manifest 845 sources/168 archives/838 objects；9/9 audit；`M17_P87AO_DIRECT_CPP_CUTOVER_BATCH44_AUDIT.json` 9 checks。

- P87AP（`5f0b9d4d`）：DU-low impl + positioning handler + PUSCH codeblock decoder + PDCCH type0 + DMRS mask + scheduler PRB 6 C++ objects 退役，manifest 838 sources/168 archives/832 objects；9/9 audit；`M17_P87AP_DIRECT_CPP_CUTOVER_BATCH45_AUDIT.json` 9 checks。

- P87AQ（`637b6dd5`）：O-CU-CP/MAC impls + lower PHY sector + channel precoder + positioning factory + F1AP metrics 6 C++ objects 退役，manifest 832 sources/168 archives/826 objects；9/9 audit；`M17_P87AQ_DIRECT_CPP_CUTOVER_BATCH46_AUDIT.json` 9 checks。

- P87AR（`a6df3013`）：RU factories + channel precoder generic + lower PHY impl + FAPI slot decorator + O-DU-low impl 6 C++ objects 退役，manifest 826 sources/168 archives/820 objects；9/9 audit；`M17_P87AR_DIRECT_CPP_CUTOVER_BATCH47_AUDIT.json` 9 checks。

- P87AS（`14aff716`）：RA resource manager + RRC metrics + MAC metrics consumer + PDCP metrics + O-DU proxy + E2SM CCC 6 C++ objects 退役，manifest 820 sources/168 archives/814 objects；9/9 audit；`M17_P87AS_DIRECT_CPP_CUTOVER_BATCH48_AUDIT.json` 9 checks。

- P87AT（`3d06fde3`）：NGAP metrics + DFT precoder + OFH packing + PDSCH metrics/DMRS + DU bearer manager 6 C++ objects 退役，manifest 814 sources/168 archives/808 objects；9/9 audit；`M17_P87AT_DIRECT_CPP_CUTOVER_BATCH49_AUDIT.json` 9 checks。

- P87AU（`67ed3cfb`）：Powercap reader + SSB FAPI converter + DMRS PBCH processor + RLC config helpers + time-RR policy + cell configuration 6 C++ objects 退役，manifest 808 sources/168 archives/802 objects；9/9 audit；`M17_P87AU_DIRECT_CPP_CUTOVER_BATCH50_AUDIT.json` 9 checks。

- P87AV（`6302ed77`）：TX precoding validator + RAN slice + flexible O-DU impl + lower PHY metrics + E2SM RC + PRACH FAPI converter 6 C++ objects 退役，manifest 802 sources/168 archives/796 objects；9/9 audit；`M17_P87AV_DIRECT_CPP_CUTOVER_BATCH51_AUDIT.json` 9 checks。

- P87AW（`73ee8c47`）：PDCCH modulator + RLC metrics collector + PHY SSB converter + FAPI logging decorator + O-DU-low factory + NGAP log helpers 6 C++ objects 退役，manifest 796 sources/168 archives/790 objects；9/9 audit；`M17_P87AW_DIRECT_CPP_CUTOVER_BATCH52_AUDIT.json` 9 checks。

- P87AX（`e7dbdfc8`）：PDCP TX window + FAPI error translator + JSON generators + O-DU impl + RU-SDR impl 6 C++ objects 退役且 archive 减 1，manifest 790 sources/167 archives/784 objects；9/9 audit；`M17_P87AX_DIRECT_CPP_CUTOVER_BATCH53_AUDIT.json` 9 checks。

- P87AY（`bfe7dbf7`）：PHY PRACH converter + O-CU app units + CU configuration procedure + DMRS PDCCH processor + PDCCH encoder 6 C++ objects 退役，manifest 784 sources/167 archives/778 objects；9/9 audit；`M17_P87AY_DIRECT_CPP_CUTOVER_BATCH54_AUDIT.json` 9 checks。

- P87AZ（`a99bf75e`）：FAPI dispatcher + DU metrics aggregator + E1 release + F1AP converters/log helpers + demod mapper 6 C++ objects 退役且 archive 减 1，manifest 778 sources/166 archives/772 objects/66 combos；9/9 audit；`M17_P87AZ_DIRECT_CPP_CUTOVER_BATCH55_AUDIT.json` 9 checks。

- P87BA（`37b79211`）：E2 subscription setup + AMF connection setup + PUSCH empty decoder + PBCH modulator + UE channel state + SRS resource generator 6 C++ objects 退役，manifest 772 sources/166 archives/766 objects；9/9 audit；`M17_P87BA_DIRECT_CPP_CUTOVER_BATCH56_AUDIT.json` 9 checks。

- P87BB（`48cd3065`）：RRC UE helpers + E1AP log helpers + paging assembler + CU-UP setup + UE release routine + UE deletion procedure 6 C++ objects 退役且 archive 减 1，manifest 766 sources/165 archives/760 objects/65 combos；9/9 audit；`M17_P87BB_DIRECT_CPP_CUTOVER_BATCH57_AUDIT.json` 9 checks。

- P87BC（`a18093bd`）：CU-UP test mode + F1 removal/release + MAC DL processor/repository + CU-CP controller 6 C++ objects 退役，manifest 760 sources/165 archives/754 objects；9/9 audit；`M17_P87BC_DIRECT_CPP_CUTOVER_BATCH58_AUDIT.json` 9 checks。

- P87BD（`55341fef`）：DLT PCAP + PUCCH default resource/guardbands + LDPC segmenter RX + polar rate matcher + PDSCH modulator 6 C++ objects 退役，manifest 754 sources/165 archives/748 objects；9/9 audit；`M17_P87BD_DIRECT_CPP_CUTOVER_BATCH59_AUDIT.json` 9 checks。

- P87BE（`eec5acf2`）：E1AP bearer context mod + MAC UE reconfig + RRC reconfig + ZMQ RX stream + OFH U-plane writer + UE security manager 6 C++ objects 退役且 archive 减 1，manifest 748 sources/164 archives/742 objects；9/9 audit；`M17_P87BE_DIRECT_CPP_CUTOVER_BATCH60_AUDIT.json` 9 checks。

- P87BF（`c6ff5a72`）：ZMQ TX stream + MAC UE creation + gNB-CU config update + NG reset + E1AP bearer setup + OFH U-plane uplink data 6 C++ objects 退役，manifest 742 sources/164 archives/736 objects；9/9 audit；`M17_P87BF_DIRECT_CPP_CUTOVER_BATCH61_AUDIT.json` 9 checks。

- P87BG（`b593bede`）：eCPRI builder + MAC test mode repository + CSI-RS FAPI converter + E1AP CU-UP release + NGAP UE release + cell activation routine 6 C++ objects 退役，manifest 736 sources/164 archives/730 objects；9/9 audit；`M17_P87BG_DIRECT_CPP_CUTOVER_BATCH62_AUDIT.json` 9 checks。

- P87BH（`41b96a13`）：MAC FAPI adaptor + CU-UP processor + CU configurator + MAC/PHY PDCCH converters + SSB processor 6 C++ objects 退役，manifest 730 sources/164 archives/724 objects；9/9 audit；`M17_P87BH_DIRECT_CPP_CUTOVER_BATCH63_AUDIT.json` 9 checks。

- P87BI（`5dd60d3b`）：Dynamic O-DU factory/translators + E2 entity + DMRS helper + CSI-RS scheduler + Ethernet transmitter 6 C++ objects 退役，manifest 724 sources/163 archives/718 objects；9/9 audit；`M17_P87BI_DIRECT_CPP_CUTOVER_BATCH64_AUDIT.json` 9 checks。

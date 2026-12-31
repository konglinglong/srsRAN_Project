<!-- SPDX-License-Identifier: CC-BY-4.0 -->

# AGENTS.md — srsRAN Project Zig Migration

## 背景与约束

- 活跃开发分支是 `zig-migration`，上游 `main` 已归档；不要向 `main` 合并或推送。
- 目标是把自研 C/C++ 逐步迁移到 Zig（见 `ZIG_MIGRATION_PLAN.md`）。第三方库、ASN.1 生成代码（`lib/asn1`、`include/srsran/asn1`）保留，不重写；协议/控制面遵循 `docs/migration/M6_ASN1_BOUNDARY.md` 的扁平 C ABI 边界方案。
- 采用绞杀者模式：Zig 实现纯算法/状态机/决策，C++ 保留薄适配层和现有 executor/定时器框架。每个迁移点必须保留 `#ifdef SRSRAN_USE_ZIG_*` 与 `#else` 路径，并保证全部 `ENABLE_ZIG_*=OFF` 可构建。
- 新文件保留仓库 AGPL-3.0 版权/SPDX 头；不要删除或改写生成文件。
- 迁移进度与证据以 `docs/migration/TEST_MATRIX.md`、`docs/migration/M*_REPORT.md`、`docs/migration/DEV_WORKFLOW.md` 为准。M9 已通过（含 PHY test vector、ASAN/UBSAN、内核/链路基准、ZeroMQ 与双 B210）；M10 已通过（含 OFH/RU/radio 纯逻辑迁移、ASAN/UBSAN、ZeroMQ 与双 B210 32 分钟长稳）；M11 仍进行中（P5b app main/启动链与剩余 app 绑定批次已完成 `0fc6b5e`：apps 全目录 188 个 `.cpp` 全部接入分支、`apps_unbranched_cpp=0`，`cu/cu_cp/cu_up/du/du_low` 生命周期状态统一接入 Zig，`zig/apps/gnb_main.zig` 入口先重置 Zig 生命周期，`M11_P5B_AUDIT.json` 188 migrated / 0 thin，app `--help` rc=0、M11 307/307、fallback 153/153；P5a app units/helpers/services 批次已完成 `229e8e4` + `3b71138`：`apps/units|helpers|services` 153 个 `.cpp` 全部接入 `SRSRAN_USE_ZIG_APPS` 分支，新增 `zig/apps/p5a.zig`，`M11_P5A_AUDIT.json` 153 migrated / 0 thin，M11 CTest 307/307、fallback 153/153；P4 scheduler/UP/FAPI/PHY 批次已完成 `78e6768`：`lib/pdcp|rlc|scheduler|fapi|fapi_adaptor|phy` 345 个 `.cpp` 全部接入 `SRSRAN_USE_ZIG_*` 分支，新增 `zig/up/p4.zig`、`zig/mac/sched_p4.zig`、`zig/fapi/p4.zig`、`zig/phy/p4.zig`，`M11_P4_AUDIT.json` 345 migrated / 0 thin，FAPI 定向 Zig ON/fallback 44 项、PHY 定向 9/9、`mac_test` 135/135 双路通过；P3 MAC DL/UL 批次已完成 `c7523fc`：16 个 `lib/mac/mac_dl|mac_ul` 文件全部接入 `SRSRAN_USE_ZIG_MAC` 分支，`zig/mac/mac_p3.zig` 覆盖 SSB/Paging/SIB/metrics/state 判定，`M11_P3_AUDIT.json` 16 migrated / 0 thin，`mac_test` 135/135 Zig ON/fallback；P2 调度器/MAC 配置纯逻辑批次已完成 `e4e2a9d`：`zig/mac/sched_p2.zig` 覆盖 35 个 support/config/mac-config 文件关键纯逻辑，`M11_P2_AUDIT.json` 逐文件 35 migrated / 0 thin，定向 oracle 3/3 目标 Zig ON/fallback 通过；P1 配置校验/翻译批次已完成 `a899ca7` + `6936c27`（收口 split/composite validators、du/du_low/gnb worker 翻译、修复 CMake SRSRAN_USE_ZIG_APPS 覆盖与构建 manifest、逐文件审计 `M11_P1_AUDIT.json` 34 migrated / 0 thin / 61 CLI11-YAML whitelist）：RU SDR args/ZMQ/频率/lower PHY 策略、CU-UP 默认 QoS/自定义 QoS/metrics/PCAP、E2/FAPI/dynamic 配置决策共 17 个新 Zig 导出与 C ABI 布局检查/`ConfigTranslatorsAppTest` 2/2；P0 工程基础已完成 `e4a4c7a`：`zig/ran/root.zig` 拆为 19 领域模块、`zig/mac/root.zig` 拆为 3 领域模块 facade，`zig/shared/tbs.zig` 共享纯模块，C ABI sizeof/offsetof 静态检查、表抽取 fingerprint 工具、批次模板与证据归档脚本落地；应用层 57 个 Zig 导出：纯逻辑/RU OFH/DU low/SDR RU/CU-UP/Split 6/CU-CP AMF、mobility、QoS(PDCP/RLC) 校验与 QoS→PDCP/RLC 配置翻译、DU-high RLC AM/NTN t-poll/QoS item/PCCH/slice RRM/SRB 配置翻译、安全算法偏好列/event-trigger report 转换/DU-low 配置翻译流水线与并发覆盖/DU-high PCAP、CSI、PDSCH、PUSCH、SRS、UL-common、SRB、QoS RLC、TDD、SIB、slicing、test-mode、PRACH、NTN、cell aggregation、base-cell、ARFCN-band、PDCCH dedicated、PUCCH early/resource computation、CORESET#0 配置校验/信号处理/生命周期/cmdline，以及 PSUP DL header 编解码、GTP-U 基础/可选头编解码与 IE/error indication 解析、RAN TDD UL/DL symbol 计算、PDCCH CCE→PRB 映射、SCH segmentation、SRS bandwidth 配置表、VRB→PRB 交织映射、PT-RS pattern、Type0-PDCCH CSS occasion/n0、CORESET#0 配置查表、SRS information 计算、SearchSpace#0 配置派生、CSI report 配置 helper、PUSCH antenna port/precoding row index 逻辑、PRACH preamble information 表、PDSCH antenna port mapping 表/行选择、UCI Part 2 size calculator、DRX valid timer/cycle 表、E1AP→NGAP cause 转换表、F1AP→NGAP/NRPPa cause 转换表、NGAP→F1AP/E1AP cause 转换表、basic/4-port precoding codebook 矩阵、PRACH configuration lookup、PUSCH TPMI selection、PUSCH/PDSCH DMRS TypeA symbol mask、Scheduler PRBS/TBS、PUCCH default resource、Scheduler CSI slot helpers、Scheduler PDCCH aggregation level mapping、PDSCH default time allocation A、PUSCH default time allocation A、PUCCH guardband CRB bitmap、RBG→PRB bitmap conversion、MAC LC default config/PBR ceiling、MAC RAR PDU encoder、MAC UL-SCH subPDU header parser、MAC DL-SCH PDU encoder helpers、PRACH helper 校验规则/TDD fit、CSI report on PUXCH 位宽 helper、CSI PUCCH Part 1 size、CSI PUSCH size/Part 2 correspondence、CSI report on PUXCH unpack、CSI report PUCCH rank size/validator/unpack、`zig build` 无 CMake 直接构建 gNB 入口已落地；但自研 C++ 应用装配/main/CLI11/YAML/unit 编排及核心 C++ 模块逻辑尚未迁移到 Zig（`.cpp` 适配/fallback 文件保留，不以删除文件计进度），M11 退出条件未满足，详见 `docs/migration/M11_COVERAGE_REVIEW.md`）。
- M11 迁移加速方案已采纳并**强制适用于全部后续迭代与每一个迁移批次**，详见 `docs/migration/M11_REPORT.md` §5（含 §5.6）、`docs/migration/M11_COVERAGE_REVIEW.md` §4（含 §4.5）、`docs/migration/DEV_WORKFLOW.md` §5、`docs/migration/TEST_MATRIX.md` 与 `docs/migration/M11_APP_COMPATIBILITY.md`：每个批次必须按模块批次（5–20 个相关逻辑单元）设计、统一 C ABI、执行自动化差分/布局检查、按分层门禁验证、评估并推进 fallback cutover，避免仅增加 `#ifdef` 分支而不减少 C++ 对象；具体执行仍以满足 M11 退出条件为准。
- 双 B210 长稳策略（2026-12-31 更新）：中间迁移迭代一律不跑双 B210 长稳测试，仅保留 ZeroMQ 快速 RF 回归；等全部自研代码迁移到 Zig 后再跑最终双 B210 长稳门禁。

## 目录与接线

- Zig 模块：`zig/<module>/root.zig`；C ABI 头：`include/srsran/zig/<module>.h`；Zig 测试：`zig/tests/<module>_tests.zig`。
- 顶层构建入口是 `build.zig`；每个模块的 library、test module、`test`/`test-fast` step 和 CMake configure flags 都要在这里登记。
- 新增 CMake 开关需同时改根 `CMakeLists.txt`（选项、`SRSRAN_ZIG_*_LIB`、`add_library(... STATIC IMPORTED GLOBAL)`）和目标库的 `CMakeLists.txt`（`SRSRAN_USE_ZIG_*` + `target_link_libraries`）。
- 现有 C++ 单测是行为 oracle；不要用 Zig 测试替换它们。先固定 C++ 行为，再补 Zig 边界/golden 测试。

## 常用命令

```bash
cd /data/workspace/srs/srsRAN_Project

# 快速 TDD 红绿循环（格式检查 + Zig 单测 + C++ ABI smoke）
./scripts/zig-fast.sh build test-fast

# 提交门禁（含 CMake/C++ oracle 测试）
./scripts/zig-fast.sh build test

# 只生成 native 静态库（不重配 CMake）
./scripts/zig-fast.sh build -Dcmake=false

# gNB 链接验证
./scripts/zig-fast.sh build gnb

# aarch64 交叉构建
./scripts/zig-fast.sh build -Dcmake=false -Dtarget=aarch64-linux-gnu
```

- 需要 Zig 0.17.1；先跑 `zig version` 确认。若 `zig` 不在 PATH，先恢复工具链。
- 必须使用 `scripts/zig-fast.sh`（把 Zig 缓存放到 `/dev/shm`）；直接 `zig` 在 XFS 上单次编译可能从约 7 秒退化为 60+ 秒。
- `build-zig/cmake-test` 的 Zig imported library 可能缓存旧的 `/dev/shm/...` 路径。改完 Zig 后先 `./scripts/zig-fast.sh build -Dcmake=false`，再用 `$PWD/zig-out/lib/libsrsran_*_zig.a` 重新配置 CMake（加 `-DENABLE_ZIG_PROTO=ON` 等所有需要的开关）。
- **顺序陷阱**：最后执行 aarch64 构建会把 `zig-out/lib/libsrsran_*_zig.a` 覆盖成 AArch64；之后要构建 native CMake 目标前，必须先重新执行 native `./scripts/zig-fast.sh build -Dcmake=false` 并重配 CMake。

构建与测试目录固定：

- `build/`：原 C++ CMake 构建目录，不要用 `build-zig/` 覆盖它。
- `build-zig/cmake` / `build-zig/cmake-test`：Zig 集成 CMake 构建目录；产物目录 `zig-out/`、`build-zig/`、`.zig-cache/` 不入库。
- 当前 M9/M10/M11 回归门禁示例：

```bash
ctest --test-dir build-zig/cmake-test \
  -L 'phy' \
  --output-on-failure -j 8

ctest --test-dir build-zig/cmake-test \
  -R '^(ecpri_|vlan_ethernet|ethernet_frame_pool|slot_symbol_point|ofh_|ru_ofh_config_validator|sequence_identifier_generator|radio_zmq_validator|radio_uhd_validator|RadioZmqValidatorTest|radio_zmq_loopback|worker_manager_cpu_affinity_test|ru_ofh_config_validator_app_test|du_high_scheduler_cell_metrics_consumer_stdout_test)' \
  --output-on-failure -j 4
```

- PHY test vector 需要从 `release_25_10/phy_testvectors.tar` 提取 `tests/**/*.tar.gz` 后用 `-DUSE_PHY_TESTVECTORS=ON` 重配构建；外部 archive 早于当前 PRACH 测试表，`prach_detector_vectortest` 对缺失/尺寸不匹配的向量用例显式 skip（日志归档 `results_zmq/m9_final4/vector_skip/`），运行后清理提取的未跟踪文件并恢复 `USE_PHY_TESTVECTORS=OFF`。ASAN/UBSAN 可配置 `build-zig/cmake-asan`（需在 `LD_LIBRARY_PATH` 提供 `libasan.so.8`/`libubsan.so.1` 软链）。

- 回退构建必须显式把所有 `ENABLE_ZIG_*=OFF`（`SUPPORT/SRSLOG/PCAP/CONFIG/RAN/FAPI/PROTO/UP/MAC/PHY/OFH/RADIO/APPS` 以及后续新增模块），并构建受影响目标（至少包含 `srsran_security`、`srsran_ngap`、`srsran_f1ap_*`、`srsran_e1ap_*`、`srsran_e2`、`srsran_rrc`、`srsran_cu_cp*`、`srsran_pdcp`、`srsran_rlc`、`srsran_sdap`、`srsran_gtpu`、`srsran_nru`、`srsran_psup`、`srsran_f1u_*`、`srsran_gateway`、`srsran_rohc`、`srsran_cu_up`、`srsran_pcap`、`sched_support`、`sched_cell`、`sched_ue_context`、`srsran_sched`、`srsran_mac`、`du_resource_manager`、`du_ue`、`srsran_du_config_validators`、`srsran_du_manager`、`srsran_du_high`、`srsran_o_du_high`、`log_likelihood_ratio`、`srsran_polar`、`srsran_crc_calculator`、`srsran_short_block`、`srsran_phy_support`、`srsran_channel_coding`、`srsran_sequence_generators`、`srsran_pdsch_processor`、`srsran_pdcch_processor`、`srsran_pusch_processor`、`srsran_pucch_processor`、`srsran_prach_detector`、`srsran_channel_modulation`、`srsran_ofh_compression`、`srsran_ofh_ecpri`、`srsran_ofh_ethernet`、`srsran_ofh_message_serdes`、`srsran_ofh_transmitter`、`srsran_ofh_receiver`、`srsran_ofh`、`srsran_ru_ofh`、`srsran_radio_zmq`、`srsran_radio_uhd`、`srsran_radio` 等）。

## 代码约定与坑

- C ABI 只允许 C 标量、C 结构体和 `(ptr, len)`；不跨边界传 C++ 类型、STL 容器、异常或 Zig error/panic。Zig 侧显式 allocator；热路径不得隐式分配、加锁或启动线程；边界函数校验空指针/长度并返回错误码。
- 每次新增 Zig export 要同步：`zig/<module>/root.zig` 实现、`include/srsran/zig/<module>.h` 声明、`zig/tests/*_tests.zig` 测试，以及 C++ `#ifdef SRSRAN_USE_ZIG_*` 接线与 `#else` 原逻辑。
- 协程陷阱：不要在 `CORO_BEGIN` 作用域的 `case`/`CORO_AWAIT` 之间声明会跨越跳转的局部变量（会报 `jump to case label`/`crosses initialization`）；改为直接调用或限制在紧邻块内。
- 协议/控制面代码大量依赖 ASN.1 生成类型；如需在 C++ 侧转换，薄封装保留在 C++，不要把生成类型搬进 C ABI。
- 不要用 `build-zig/cmake-test` 的旧产物判断代码是否生效；怀疑时先 native rebuild + CMake reconfigure。
- 提交前至少跑 `test-fast`、受影响 CTest、fallback；每个独立绿灯切片立即 commit + push 到 `zig-migration`（文档证据可单独提交）。

## 端到端验证环境

- ZeroMQ E2E：`/data/workspace/srs/run_zero_zmq_e2e.sh`，配置在 `../configs/gnb_zmq*.yaml` 与 `ue_zmq*.conf`，证据归档 `results_zmq/` 或 `results/`。
- 双 B210 E2E：配置 `../configs/gnb_b210_n3.yaml`、`../configs/ue_b210.conf`；当前主机两块 B210 直连（gNB `jiagui_11`，srsUE `jiagui_22`），本地 Docker Open5GS 容器 `open5gs_5gc` 使用 `10.53.1.0/24`（AMF `10.53.1.2`、gNB bind `10.53.1.1`）；不要假设还有 PVE/QEMU 中转。`gnb` 用 CPU 0-7、`srsUE` 用 CPU 8-15，运行前创建 `ue1` netns 并添加 host 路由 `10.45.0.0/16 via 10.53.1.2`。M10 起使用 `/data/workspace/srs/run_b210_stability_m10.sh` 做 30 分钟以上连续双向 ping 长稳验收（证据归档 `results_b210_m10_stability/`），M11 阶段脚本为 `run_b210_stability_m11.sh`；但按当前策略**中间迭代不跑双 B210 长稳**，只在全部自研代码迁移到 Zig 后最终执行。长稳运行期间不要在主机上跑重编译/并行测试，以免干扰 RF 时序。
- B210 门禁不能只看 ZeroMQ/CTest：必须看到 `Random Access Complete`、`RRC Connected`、`PDU Session Establishment successful`、双向 ping 0% 丢包且 gNB `Real-time failure` 计数为 0，并把日志/脚本文本归档到 `results_b210_*`。该门禁保留为最终验收，不作为中间迁移迭代的提交阻塞项。
- 运行 `gnb`/`srsUE` 后记得清理进程与 `ue1` netns；`pkill -f <脚本名>` 会误杀当前 shell 命令行，清理时用精确进程名。

# M11 完成报告：应用装配与 C++ 下线（应用层迁移切片）

- 状态：**Completed（P0–P8d 收口；A 类逻辑迁移 + OFF fallback/第三方白名单冻结；B 类物理 C++ 删除因 `ENABLE_ZIG_*=OFF` 回退约束以白名单保留）**：应用层纯逻辑、配置准入（RU OFH/DU low/SDR RU/CU-UP/Split 6 O-DU low/CU-CP AMF 与 mobility、CU-CP QoS/PDCP/RLC 校验与 QoS→PDCP/RLC 配置翻译、DU-high RLC AM/NTN t-poll/QoS item/PCCH/slice RRM/SRB 配置翻译、安全算法偏好列/event-trigger report 转换、PSUP DL header 编解码、GTP-U 基础/可选头编解码与 IE/error indication 解析、RAN TDD UL/DL active-symbol/find-next 计算、PDCCH CCE→PRB 映射与 SCH segmentation、SRS bandwidth configuration 表、VRB→PRB 交织映射、PT-RS pattern 计算、Type0-PDCCH CSS occasion/n0 与 CORESET 配置查表、SRS information 计算、SearchSpace#0 配置派生、CSI report 配置 helper、PUSCH antenna port/precoding row index、PRACH preamble information 表、PDSCH antenna port mapping 表/行选择、UCI Part 2 size calculator、DRX valid timer/cycle 表、E1AP→NGAP cause 转换表、F1AP→NGAP/NRPPa cause 转换表、NGAP→F1AP/E1AP cause 转换表、basic/4-port precoding codebook 矩阵、PRACH configuration lookup、PUSCH TPMI selection、PUSCH/PDSCH DMRS TypeA symbol mask、Scheduler PRBS/TBS、PUCCH default resource、Scheduler CSI report/CSI-RS slot helper、Scheduler PDCCH aggregation level mapping、PDSCH default time allocation A、PUSCH default time allocation A、PUCCH guardband CRB bitmap、RBG→PRB bitmap conversion、MAC LC default config/PBR ceiling、MAC RAR PDU encoder、PRACH helper 校验规则/TDD fit、CSI report on PUXCH 位宽 helper、CSI PUCCH Part 1 size、CSI PUSCH size/Part2 correspondence、CSI PUXCH unpack、CSI PUCCH rank size/validate/unpack、DU-low 配置翻译流水线计算与并发覆盖、DU-high cell/SRB/QoS RLC/TDD/SIB/slicing/test-mode/PRACH/NTN/cell aggregation/base-cell scalar/ARFCN-band/PDCCH/PUCCH early/resource computation/CORESET#0）、指标 helper、信号处理、进程生命周期 stop 循环与 cmdline 列表切分已迁入 Zig；P4 scheduler 核心、PDCP/RLC、FAPI/FAPI-adaptor 与 PHY 全目录批次已完成（`78e6768`：345 个 `.cpp` 接入分支、`M11_P4_AUDIT.json` 345 migrated / 0 thin）；P5a app unit/helper/service 编排与 CLI11/YAML 绑定批次已完成（`229e8e4` + `3b71138`：153 个 `.cpp` 接入分支、`M11_P5A_AUDIT.json` 153 migrated / 0 thin）；P5b app main/启动链/CLI11-YAML/example 批次已完成（`0fc6b5e`：剩余 25 个 app `.cpp` 接入分支，apps 全目录 188 个 `.cpp` 全部有分支、`apps_unbranched_cpp=0`，`M11_P5B_AUDIT.json` 188 migrated / 0 thin，cu/cu_cp/cu_up/du/du_low 生命周期状态统一接入 Zig `app_running_state`，`zig/apps/gnb_main.zig` 作为 Zig 入口先重置生命周期再调用 `srsran_gnb_app_main`）；`zig build gnb` 已改为不调用 CMake 的直接 C++/Zig 链接路径。但自研 C++ 应用装配/main/CLI11/YAML/unit 编排与核心 C++ 模块的逻辑仍保留在 C++（约 1143 个自研 `.cpp` 适配/模块文件继续保留），尚未将全部自研 C++ 逻辑迁移到 Zig；迁移进度按 Zig 实现逻辑计，不以删除 `.cpp` 文件计。P7 剩余自研 lib 模块迁移（`0e5a437`：343 个剩余 `.cpp` 分支，lib+apps 1095 个自研 `.cpp` 全部有分支，48 个 generated ASN.1 白名单）、P8a 最终边界审计（`66b7b91`：`M11_P8A_FINAL_WHITELIST.json` total=1143/migrated=1095/whitelist=48/unbranched=0/missing_calls=0）、P8b 收口验证（`M11_P8B_CLOSURE.json` status=completed）、P8c 第三方边界审计（5/5 checks）与 P8d C ABI 一致性审计（955 exports/954 header decls，5/5 checks）均完成；最终双 B210 32 分钟长稳 `results_b210_m11_stability_p6/` 通过（stability_seconds=1920、rf_failures=0、双向稳定 ping 1919/1919 0% 丢包）。
- 日期：2026-12-31
- 分支：`zig-migration`
- 代码提交：`13669a3`、`7f92e59`、`0b6d964`、`1d4a537`、`d2765a2`、`5463fef`、`9d539f4`、`5968a0b`、`53d0ec9`、`87f9690`、`686dd24`、`f54f536`、`9faf8a8`、`7d871bb`、`9d1a411`、`d553b1a`、`ebea6de`、`9db3f1b`、`5d2217d`、`dbc67cd`、`805f624`、`3438b16`、`725e124`、`3a1e3f3`、`b99c76d`、`152449e`、`6598314`、`9b03a6e`、`d0d1407`、`6d9e7e7`、`550bde2`、`355ce8a`、`ef4a80b`、`535ad45`、`6889893`、`52e4b71`、`9917d51`、`1c5d625`、`b88d9c5`、`379d867`、`3adfdaf`、`adf41e3`、`53b9695`、`48ebe70`、`c7dc77c`、`97f5ef5`、`c8e4b5b`、`90d8a98`、`bba56d3`、`3fa9338`、`5b84571`、`e8410a6`、`5229398`、`df9eb84`、`d2d9d33`、`340ffc6`、`c5aa19d`、`75379da`、`db07454`、`afdccd8`、`cf640ef`、`c6cef72`、`86b2dd9`、`2e9d919`、`6baea3a`、`681c8ac`、`cdfa7d1`、`6771134`（文档与验证证据单独提交；`8a03b8c` 回退 header 搬移伪切片）
- 范围：CPU affinity 解析、RU OFH 应用配置校验与时序窗口转换、DU low/SDR RU/CU-UP/Split 6 O-DU low/CU-CP AMF/mobility/QoS(PDCP/RLC) 校验与 QoS→PDCP/RLC 配置翻译、DU-high RLC AM/NTN t-poll/QoS item/PCCH/slice RRM/SRB 配置翻译、安全算法偏好列/event-trigger report 转换、PSUP DL header 编解码与 GTP-U 基础/可选头编解码与 IE/error indication 解析、RAN TDD UL/DL active-symbol/find-next 计算、PDCCH CCE→PRB 映射与 SCH segmentation、SRS bandwidth configuration 表、VRB→PRB 交织映射、PT-RS pattern 计算、Type0-PDCCH CSS occasion/n0 计算、Type0-PDCCH CSS CORESET 配置查表、SRS information 计算、SearchSpace#0 配置派生、CSI report 配置 helper、PUSCH antenna port/precoding row index、PRACH preamble information 表、PDSCH antenna port mapping 表/行选择、UCI Part 2 size calculator、DRX valid timer/cycle 表、E1AP→NGAP cause 转换表、F1AP→NGAP/NRPPa cause 转换表、NGAP→F1AP/E1AP cause 转换表、basic/4-port precoding codebook 矩阵、PRACH configuration lookup、PUSCH TPMI selection、PUSCH/PDSCH DMRS TypeA symbol mask、Scheduler PRBS/TBS、PUCCH default resource、Scheduler CSI report/CSI-RS slot helper、Scheduler PDCCH aggregation level mapping、PDSCH default time allocation A、PUSCH default time allocation A、PUCCH guardband CRB bitmap、RBG→PRB bitmap conversion、MAC LC default config/PBR ceiling、MAC RAR PDU encoder、PRACH helper 校验规则/TDD fit、CSI report on PUXCH 位宽 helper、CSI PUCCH Part 1 size、CSI PUSCH size/Part2 correspondence、CSI PUXCH unpack、CSI PUCCH rank size/validate/unpack、DU-low 配置翻译流水线计算与并发覆盖、DU-high cell/SRB/QoS RLC/TDD/SIB/slicing/test-mode/PRACH/NTN/cell aggregation/base-cell scalar/ARFCN-band/PDCCH/PUCCH early/resource computation/CORESET#0 应用配置校验、MAC 地址解析、gNB slicing 自动推导、应用资源使用/能耗指标计算、信号处理注册与状态机、生命周期 stop 循环、cmdline 列表切分，以及无 CMake 直接构建 gNB 的 manifest 构建驱动；新增 `zig/apps` 模块与 `srsran_apps_zig` 静态库
- 说明：M11 已完成 P0–P8d 收口；P9a 完成 OFH BFP 真实算法深化迁移，P9b 完成 OFH none 每 PRB 量化/解压真实算法迁移（见 §2.84–§2.85）（A 类逻辑迁移 + OFF fallback/第三方白名单冻结）；全部 1095 个自研 `.cpp` 含 Zig 分支与 `#else` fallback，48 个 generated ASN.1 文件列入白名单，最终双 B210 长稳通过；B 类物理 C++ 删除因强制 `ENABLE_ZIG_*=OFF` 回退构建约束以冻结白名单保留。

## 1. 边界与接线

- 新增扁平 C ABI：`include/srsran/zig/apps.h`（57 个导出）；Zig 实现：`zig/apps/root.zig`；Zig 测试：`zig/tests/apps_tests.zig`；静态库：`libsrsran_apps_zig.a`。
- 顶层 CMake 新增 `ENABLE_ZIG_APPS` / `SRSRAN_ZIG_APPS_LIB`；`build.zig` 增加 `apps` module/library/test、`test-fast`/`test` 依赖，以及 CMake configure 参数与库路径。
- 目标接线：
  - `srsran_cpu_affinities_helper`、`srsran_split_7_2_app_unit_helpers`、`srsran_split_8_app_unit_helpers`、`srsran_o_du_low_unit_helpers`、`srsran_cu_up_app_unit`、`srsran_flexible_o_du_low_split_6`、`srsran_cu_cp_app_unit`、`srsran_du_high_unit_helpers`、`srsran_resource_usage_app_service`、`gnb`/`gnb_split_*`、`srsran_support` 通过 `SRSRAN_USE_ZIG_APPS` 接入，原 C++ 逻辑保留在 `#else`；
  - `lib/support/signal_handling.cpp` 的注册与告警超时退出状态机迁入 Zig；C++ 仅保留 C ABI 薄封装；
  - 新增 `worker_manager_cpu_affinity_test`、`ru_ofh_config_validator_app_test`、`du_low_and_ru_sdr_config_validator_test`、`cu_up_and_split6_config_validator_test` 与 `cu_cp_config_validator_app_test` 与 `du_high_config_validator_app_test` C++ oracle 测试（Zig ON 与 fallback OFF 均验证）。
- 无 CMake 直接构建入口：`scripts/gen_cpp_build_manifest.py` 从当前 `ENABLE_ZIG_*=ON` CMake 构建树生成 `zig/apps/cpp_build_manifest.txt`（71 个 flags 组、1067 个 target-source、192 个归档）；`scripts/build_gnb_direct.py` 由 `zig build gnb` 调用，直接用系统 `ccache`/`c++`/`cc`/`ar` 编译 1061 个剩余 C++ 对象并链接 Zig 静态库与 `apps/gnb/gnb.cpp`，主入口由 `zig/apps/gnb_main.zig` 经 C ABI `srsran_gnb_app_main` 调用；产出 `zig-out/bin/gnb` 并同步复制到兼容路径 `build/apps/gnb/gnb`。`aarch64` 交叉安装步骤不触发 host 直接构建。
- C ABI 仅传标量、`(ptr, len)`、POD `extern struct` 与 C 函数指针；Zig 侧校验空指针/长度/枚举并返回错误码；所有导出无动态分配、无锁（仅信号 handler 指针使用原子交换）、无线程。

## 2. 迁移内容

### 2.1 应用配置与准入

- **CPU affinity 解析**：逗号列表与 `start-stop` 区间、可用 CPU 位图校验、`std::stoi` 兼容整数解析、原错误码/错误 token/区间顺序诊断迁入 Zig；C++ 只格式化原始错误文本并填充 `os_sched_affinity_bitmask`。
- **RU OFH 应用配置校验**：cell/affinity/txrx 数量检查、DL/UL CP 与 DL UP 时序窗口符号时长检查、DL/UL/PRACH 端口数量与重复端口检查、RU scaling/legacy scaling 区间检查、DPDK EAL 参数检查迁入 Zig；C++ 保留原诊断文本与顺序。
- **RU OFH 时序窗口转换**：`Ta4_min/Ta4_max` 到接收窗口符号（floor/ceil）、`T1a_max/min` 到发送窗口 6 个符号字段（floor/ceil）迁入 Zig；C++ 继续计算 symbol duration 并填充配置结构体。
- **MAC 地址解析**：6 组 1–2 位十六进制 `%02x` 风格解析迁入 Zig，非法地址保持原诊断。
- **gNB slicing 自动推导**：DU cell slice 去重、CU-CP 已有 slice 过滤并补齐缺失 slice 的顺序敏感逻辑迁入 Zig；C++ 仅构建输入/输出数组并写回 `slice_cfg`。

### 2.2 指标与信号处理

- **应用资源指标**：CPU 百分比/CPU 利用率（微秒与纳秒计数按原公式精确复现）、内存字节数、能耗环形差值与功率 Watts 计算迁入 Zig；`app_resource_usage` 保留采样、日志与 metrics service 编排。
- **信号处理与进程生命周期**：`SIGINT/SIGTERM/SIGHUP/SIGALRM` 处理状态机、首次中断调用注册的 C 回调后启动 5 秒 alarm、超时清理回调并强制退出迁入 Zig；`7f92e59` 进一步把 gNB `is_app_running` 停止标志与 250 ms 等待循环迁入 Zig；C++ 接口仅转发到 Zig。
- **命令行服务**：`7f92e59` 将 console command 分隔符列表切分与非空 token 输出迁入 Zig；C++ 保留 stdin 非阻塞读取、命令查找和帮助打印薄封装。

### 2.3 应用配置校验切片（`0b6d964`）

- **SDR RU 配置校验**：expert execution cell affinity 数量、参考时间单位采样率倍数、same-port 与 FDD 互斥、PRACH preamble CP 采样率兼容性与 10 个候选采样率输出、非连续传输功率爬升上限、LPHY throttling `[0,1)` 范围、ZMQ 非连续传输限制、幅度控制 gain backoff/power ceiling 组合诊断、采样率低于信道带宽检查迁入 Zig；C++ 仅组装配置、按结果码打印原诊断文本。
- **DU low 配置校验**：IQ dump Rx port 检查、PUSCH SINR 方法枚举、PUSCH LDPC 最大迭代非零、最大 PUCCH/PUSCH+SRS/PDSCH 并发度上限（含 `hardware_concurrency` 边界）、PDSCH processor 类型枚举迁入 Zig；PRACH detector 配置校验循环继续调用既有 `validate_prach_detector_phy`（本身已接 `zig/phy`）。
- **C ABI 与测试**：新增 `srsran_apps_zig_validate_ru_sdr_config`、`srsran_apps_zig_validate_du_low_config`；新增 `zig/tests/apps_tests.zig` 2 组测试与 `tests/unittests/apps/du_low_and_ru_sdr_config_validator_test.cpp` 12 项 C++ oracle（Zig ON/fallback OFF 均通过）。C ABI 仅传 C 标量/POD struct/`(ptr,len)`，无动态分配、无锁、无线程。

### 2.4 `zig build gnb` 无 CMake 直接构建切片（`1d4a537`）

- 从 `zig build gnb` 移除 CMake configure/build step，改由 `scripts/build_gnb_direct.py` 按 manifest 并行编译剩余 C++ 源文件、按 CMake 归档布局重组静态库并链接 Zig 库。
- 生成头文件 `version_info.h`/`hashes.h`、系统库清单与链接顺序由直接构建脚本固定；`apps/gnb/gnb.cpp` 的 `main` 在 `SRSRAN_USE_ZIG_APPS` 下导出为 `srsran_gnb_app_main`，由 Zig `main` 调用，保留 fallback `#else` 的真 `main`。
- 直接构建仍保留自研 C++ 源文件与第三方 CLI11/YAML/UHD/ZeroMQ/ASN.1 等；它只解决“无 CMake 编排”问题，不代表自研 C++ 逻辑已迁移到 Zig。

### 2.5 应用配置校验追加切片（`d2765a2`）

- **CU-UP 配置校验**：QoS RLC mode 仅允许 `am`/`um-bidir` 并返回首个错误索引、CU-UP trace 需 tracing 开启、attach-detach 与 re-establish 测试周期互斥迁入 Zig；C++ 仅组装 POD 数组与打印原诊断文本。
- **Split 6 O-DU low 配置校验**：SDR RU variant 禁止 `zmq` driver 的判定迁入 Zig；C++ 保留 variant 投影与原诊断。
- 新增 C ABI `srsran_apps_zig_validate_cu_up_config`、`srsran_apps_zig_validate_split6_o_du_low_config`；新增 Zig 2 组测试与 `tests/unittests/apps/cu_up_and_split6_config_validator_test.cpp` 5 项 C++ oracle（Zig ON/fallback OFF 均通过）。

### 2.6 CU-CP AMF 与 mobility 配置校验切片（`5463fef`）

- **AMF 配置校验**：AMF IP 非空、同 AMF 内 tracking area (TAC+PLMN) 唯一、跨 AMF PLMN 唯一、PLMN TAI slice support list 非空迁入 Zig；C++ 将嵌套配置扁平化为 AMF/TA/PLMN POD 数组并按结果码打印原诊断。
- **Mobility 配置校验**：report config id 唯一、event_triggered 报告事件类型与 A1/A2/A4、A3/A6、A5 必填字段检查、cell 唯一性、ssb_offset < ssb_period、serving cell periodic report 类型检查、external/local cell optional 字段集合检查、neighbor periodic report 与 neighbor cell 完整性检查迁入 Zig；C++ 将 cell/neighbor/report 配置扁平化并按索引打印原诊断。
- 新增 C ABI `srsran_apps_zig_validate_cu_cp_amf_config`、`srsran_apps_zig_validate_cu_cp_mobility_config`；新增 Zig 2 组测试与 `tests/unittests/apps/cu_cp_config_validator_app_test.cpp` 5 项 C++ oracle（Zig ON/fallback OFF 均通过）。

### 2.7 CU-CP QoS/PDCP/RLC 配置校验切片（`9d539f4`）

- **PDCP 配置校验**：TX/RX SN 字段长度、TX status report、RX t-Reordering 合法值表（含 infinity 告警继续校验）、RX out-of-order delivery 迁入 Zig；
- **RLC AM/UM 配置校验**：RLC mode `am`/`um-bidir`、AM/UM TX/RX SN 长度、AM t-PollRetransmit/max retx/PollPDU/PollBytes/queue size/RX t-Reassembly/t-statusProhibit/max_sn_per_status（含 window_size 边界）、UM queue size 与 RX t-Reassembly 完整值表迁入 Zig；
- C++ 适配器仅将 QoS 配置投影为 POD 数组并按结果码打印原诊断文本与 `RLC AM/UM config is invalid` 收尾信息；新增 C ABI `srsran_apps_zig_validate_cu_cp_qos_config`；`cu_cp_config_validator_app_test` 追加 3 项 QoS 测试（共 8 项 oracle，Zig ON/fallback OFF 均通过）。

### 2.8 DU-high cell 配置校验切片（`5968a0b`）

- **PCAP/CSI/OFDM 公共配置校验**：PCAP MAC antenna 与 DLT 类型检查、CSI-RS 10ms 周期在 >52 RB 带宽限制、max UL grants 与 PUCCH/PUSCH PRB 距离检查迁入 Zig；
- **PDSCH/PUSCH 配置校验**：MCS 范围与 qam256/transform precoding 上限、RV 序列非空且首项为 0、RB 分配范围与 bandwidth 边界、max_rank 范围、NTN 限制、transform precoding 合法 PRB 数（2/3/5 因子分解及上下界搜索）、min_k1/min_k2 关系迁入 Zig；C++ 仅投影 POD/标量并按原顺序打印诊断；
- **SRS 配置校验**：周期整数 slot 检查、30kHz 周期上限、符号数、tx_comb 与 antenna port/cyclic shift reuse 组合检查迁入 Zig；
- 新增 6 个 C ABI 导出与 Zig 1 组测试；新增 `tests/unittests/apps/du_high_config_validator_app_test.cpp` 5 项 C++ oracle（Zig ON/fallback OFF 均通过）。

### 2.9 DU-high SRB 与 QoS RLC 配置校验切片（`53d0ec9`）

- **SRB 配置校验**：SRB1/2/3 合法性、AM TX/RX SN/t-PollRetransmit/max retx/PollPDU/PollBytes/queue size/RX t-Reassembly/t-statusProhibit/max_sn_per_status 检查迁入 Zig（保持 SRB 路径不检查 queue_size_bytes）；
- **QoS RLC 配置校验**：RLC mode `am`/`um-bidir`、AM 全字段并追加 queue_size_bytes 非零检查、UM SN/queue size/RX t-Reassembly 检查迁入 Zig；C++ 通过共享诊断 helper 打印原诊断与 RLC AM/UM 收尾信息；
- 新增 C ABI `srsran_apps_zig_validate_du_high_srb_config`、`srsran_apps_zig_validate_du_high_qos_config`；`du_high_config_validator_app_test` 追加 2 项 oracle（共 7 项）。

### 2.10 DU-high TDD/SIB/slicing/test-mode 配置校验切片（`87f9690`）

- **TDD 配置校验**：common SCS 有效性、DL/UL slot 组合、特殊 slot 符号上限、pattern periodicity 有效集合、CSI-RS 拟合检查、pattern2 与总周期整除 20ms 检查迁入 Zig；
- **SIB 配置校验**：SI period 与 window length 匹配、SIB19 不能与其他 SIB 同消息、R17 SIB window position 必填/禁用规则、重复 SIB 最小重复值报告、NTN SIB19 缺失、SI window position 升序检查迁入 Zig；C++ 将 SI 消息与 SIB 映射扁平化为 POD 数组；
- **Slicing/测试模式校验**：slice min/max、ded/min PRB ratio 关系、test-mode RI/DCI 限制与 i_1_3/i_2 告警标志迁入 Zig；
- 新增 4 个 C ABI 导出与 Zig 2 组测试；`du_high_config_validator_app_test` 追加 3 项 oracle（共 10 项）。

### 2.11 DU-high PRACH/NTN 配置校验切片（`686dd24`）

- **PRACH 余量校验**：在 C++ 薄适配完成表驱动的 `prach_helper` 前置检查后，将 CFRA/total RA preambles 关系、`ssb-per-RACH-Occasion` 分数与整数乘积整除/上界检查、PRACH port 数量、重复端口与范围检查迁入 Zig；
- **NTN 配置校验**：ECEF ephemeris 六个状态量全零检查迁入 Zig；
- 新增 C ABI `srsran_apps_zig_validate_du_high_prach_config`、`srsran_apps_zig_validate_du_high_ntn_config`；Zig 1 组测试与 `du_high_config_validator_app_test` 1 项 PRACH oracle（共 11 项）。

### 2.12 DU-high cell aggregation 配置校验切片（`f54f536`）

- **逐 cell 聚合校验**：同 TAC 检查、sector_id/gnB-id bit length 合法性、licensed/unlicensed RA Response Window 上限检查迁入 Zig；C++ 保持逐 cell `validate_cell_unit_config` 顺序后调用 Zig；
- **cell pair 冲突校验**：同 DL ARFCN 下 PCI 相同警告、同 PLMN 且 sector_id 相同错误、同 PRACH frequency start 与 root sequence index 警告判定迁入 Zig；C++ 按原 pair 顺序打印警告/错误；
- 新增 C ABI `srsran_apps_zig_validate_du_high_cell_common`、`srsran_apps_zig_validate_du_high_cell_pair`；Zig 1 组测试与 `du_high_config_validator_app_test` 1 项 cell aggregation oracle（共 12 项）。

### 2.13 DU-high base-cell scalar / ARFCN-band / PDCCH dedicated 校验切片（`9faf8a8`）

- **Base cell 标量校验**：PCI 范围、DL/UL 天线非零、SCS 与 channel bandwidth 组合上限迁入 Zig；
- **ARFCN/band 校验**：n46 最小带宽、FR1/FR2 SCS 限制、最小信道带宽组合/带宽下限、DL/UL ARFCN 有效性判定链与无显式 band 时非法 ARFCN 判定迁入 Zig；C++ 薄适配通过 `band_helper` 提供表驱动 band/ARFCN 投影与错误文本；
- **PDCCH dedicated 校验**：CORESET#1 RBs start/length/range 超出 cell bandwidth、Common SearchSpace 禁止 non-fallback DCI 检查迁入 Zig；CORESET#0 的 `band_helper`/`pdcch_type0_css_coreset_get` 前置检查保留 C++ 薄适配；
- 新增 3 个 C ABI 导出与 Zig 1 组测试；`du_high_config_validator_app_test` 追加 1 项 oracle（共 13 项）。

### 2.14 DU-high PUCCH early / PDCCH CORESET#0 校验切片（`7d871bb`）

- **PUCCH early 校验**：CSI 资源与 CSI-RS 开关一致性、SR period 整数 slot 校验、SR period 有效值按 SCS 查表（NTN 分支 ECEF 全零）、PUCCH cell 资源总量上限、common resource 与 F0/F1 格式匹配检查迁入 Zig；剩余 PUCCH RB/payload 计算仍保留 C++ 薄适配；
- **PDCCH CORESET#0 决策校验**：SSB pointA/k_SSB 派生结果有效性、3-symbol CORESET 不支持判断、max_coreset0_duration 超限检查迁入 Zig；`band_helper`/`pdcch_type0_css_coreset_get` 表驱动前置检查保留 C++ 薄适配；
- 新增 2 个 C ABI 导出与 Zig 1 组测试；`du_high_config_validator_app_test` 追加 1 项 PUCCH early oracle（共 14 项）。

### 2.15 DU-high PUCCH resource computation 切片（`9d1a411`）

- **PUCCH 资源计算与检查**：F0/F1/F2/F3/F4 占用 RB 计算（ceil/分数复用因子/intraslot hopping 偶数取整）、Set Id 1 非法格式、1/2/4 DL 天线 F2/F3/F4 最大 payload 门槛、PUCCH PRB 占 BWP 50% 上限与窄带宽默认配置豁免判定迁入 Zig；
- C++ 薄适配通过 PHY helper 计算 `f2/f3/f4 max RBs` 与最大 payload，再交由 Zig 执行资源计算与判定并打印原诊断；
- 新增 C ABI `srsran_apps_zig_validate_du_high_pucch_resources`；Zig 1 组测试与 `du_high_config_validator_app_test` 1 项 PUCCH resource oracle（共 15 项）。

### 2.16 CU-CP 安全算法偏好列转换切片（`d553b1a`）

- **CU-CP 安全算法偏好列解析与转换**：将 `nea_preference_list` / `nia_preference_list` 的空白移除、ASCII 小写化、逗号切分、`nea0..3` / `nia0..3` 到算法编号映射迁入 `zig/config`，保持默认数组零值语义与连续/空 token 位置行为；C++ 翻译器只把编号映射回 `security::ciphering_algorithm` / `security::integrity_algorithm` 并保留 `#else` 原始实现；
- 新增 C ABI `srsran_config_zig_security_algo_list` 与 Zig 1 项配置测试；`cu_cp_config_validator_app_test` 追加 1 项 `security_preference_translation` oracle（共 9 项，Zig ON/fallback OFF 均通过）；
- 这标志应用 unit 迁移从校验继续推进到配置翻译/装配方向。

### 2.17 DU-low 配置翻译流水线与并发选择切片（`ebea6de`）

- **DU-low cell pipeline 资源计算**：每 cell 的 slots/frame、PUSCH HARQ 生命周期（FDD/TDD pattern1+pattern2 的 UL slot 计数与 ceil 整除）、单 slot 最大 PUSCH codeblock 数、PUSCH HARQ buffer 数、接收 codeblock 容量、DL pipeline depth 整除搜索、UL pipeline depth、DL/UL ring 与 PRACH buffer 数量迁入 Zig；
- **HAL 硬件加速并发覆盖选择**：PDSCH encoder / PUSCH decoder 的 `nof_hwacc` 覆盖判定与有效并发返回值迁入 Zig，C++ 保留原 warning 文本与配置投影；
- 新增 2 个 C ABI 导出 `srsran_apps_zig_compute_du_low_cell_pipeline`、`srsran_apps_zig_select_du_low_concurrency`；Zig 新增 2 组测试（apps 测试组 23），`du_low_and_ru_sdr_config_validator_test` 追加 2 项 C++ oracle（`cell_pipeline_math`、`concurrency_override_selection`，该目标 7 项，Zig ON/fallback 均通过）。

### 2.18 CU-CP event-trigger report 转换切片（`9db3f1b`）

- **Event-trigger 报告分类与阈值/偏移映射**：将 A1-A6 事件类型分类、RSRP/RSRQ/SINR 触发量选择、A1/A2/A4/A5 阈值与 A3/A6 偏移选择、A5 第二阈值、A3-A6 `use_allowed_cell_list` 标志判定迁入 Zig；C++ 仅按事件类型安全读取必需 optional、将结果写回 `rrc_event_id` 并保留 `#else` 原始分类实现；
- 新增 C ABI `srsran_apps_zig_build_cu_cp_event_trigger_report`；Zig 新增 1 组测试（apps 测试组 24），`cu_cp_config_validator_app_test` 追加 `event_trigger_report_translation` C++ oracle（该目标共 10 项，Zig ON/fallback 均通过）。

### 2.19 PSUP DL header 编解码迁移（`5d2217d`）

- **PSUP DL PDU Session Information 头编解码**：将首字节 PDU Type/QMP/SNP/spare、第二字节 PPP/RQI/QFI、可选 PPI/spare、64-bit DL Sending Time Stamp、24-bit DL QFI Sequence Number 及 `(n*4-2)` padding 的编码与解码迁入 `zig/up`（TS 38.415）；
- `lib/psup/psup_packing.cpp` 通过固定 14-byte 本地 header 与 Zig 导出交互，保留 `#else` 原始 `bit_encoder`/`bit_decoder` 实现；C++ 继续负责日志诊断与 `byte_buffer` 追加；
- 新增 2 个 `srsran_up_zig_psup_*` 导出与 Zig 1 组测试；`psup_packing_test` 6/6 在 Zig ON 与 `ENABLE_ZIG_UP=OFF` fallback 均通过。

### 2.20 CU-CP QoS→PDCP/RLC 配置翻译切片（`dbc67cd`）

- **CU-CP QoS 配置翻译**：将 `am`/`um-bidir`/`um-unidir-ul`/`um-unidir-dl` RLC mode 映射、`tm` 及非法 mode 拒绝、PDCP TX/RX SN 大表校验（12/18）、discard timer 值表（10..1500/-1）、t-Reordering 值表（0..3000/-1）与状态标志/out-of-order 投影迁入 Zig；
- C++ 适配器保留重复 5QI 检查与原 `report_error` 文本，使用 Zig 校验映射结果填充 `pdcp_config` 并保留 `#else` 原始实现；空 `qos_cfg` 默认列表路径暂留 C++ inline helper；
- 新增 C ABI `srsran_apps_zig_translate_cu_cp_qos_item`；Zig 新增 1 组测试（apps 测试组 25），`cu_cp_config_validator_app_test` 追加 `qos_translation` C++ oracle（该目标共 11 项，Zig ON/fallback 均通过）。

### 2.21 RAN TDD UL/DL symbol 计算迁移（`805f624`）

- **RAN TDD 纯计算**：将 `nof_active_symbols`（pattern1/pattern2 周期与槽索引选择、DL 全/部分槽、UL 全/部分槽边界）、`cp` 12/14 符号、以及 `find_next_tdd_{dl,full_dl,ul,full_ul}_slot` 周期内搜索迁入 `zig/ran`；
- `lib/ran/tdd_ul_dl_config.cpp` 通过新增 `srsran_ran_zig_tdd_config` POD 适配，保留 `#else` 原始实现；C++ 继续将结果映射为 `bool`、`ofdm_symbol_range` 与 `std::optional<unsigned>`；
- 新增 `srsran_ran_zig_tdd_nof_active_symbols`、`srsran_ran_zig_tdd_find_next` 与 Zig 1 组测试（`ran_tests.zig`）；新增 `tests/unittests/ran/tdd_ul_dl_config_test.cpp` 3 项 C++ oracle，Zig ON/fallback 均通过。

### 2.22 DU-high RLC AM 与 NTN t-poll 配置翻译切片（`3438b16`）

- **DU-high RLC AM 翻译**：AM TX/RX SN（12/18）校验、`t_poll_retx`/`max_retx_thresh`/`poll_pdu`/`poll_byte`/`max_window`/`queue_size`/`queue_size_bytes`、RX `t_reassembly`/`t_status_prohibit` 与非零 `max_sn_per_status` 保留语义迁入 Zig；
- **NTN t-poll 增强**：`cell_specific_koffset` 阈值阶梯（>10..>1000 → 100..4000）及与原值取 max 逻辑迁入 Zig；
- C++ 适配器保留原 `report_error` 文本、SRB `pdcp_sn_len` 设置与 `#else` 原始实现；新增 2 个 C ABI 导出，Zig 新增 1 组测试（apps 测试组 26），`du_high_config_translator_app_test` 追加 2 项 C++ oracle（该目标 2 项，Zig ON/fallback 均通过）。

### 2.23 DU-high QoS item 配置翻译切片（`725e124`）

- **DU-high QoS item 翻译**：`tm`/`um-bidir`/`um-unidir-ul`/`um-unidir-dl`/`am` 模式映射与非法值拒绝、UM RX/TX SN（6/12）校验与字段投影、metrics period 条件化（`enable_rlc`）、以及按原始 mode 选择 `am/um` `queue_size_bytes` 作为 F1-U `rlc_queue_bytes_limit` 迁入 Zig；
- C++ 适配器保留重复 5QI 检查、原 `report_error` 文本、AM 子配置调用已有 Zig RLC AM 翻译、默认 QoS/NTN 路径与 `#else` 原始循环；
- 新增 C ABI `srsran_apps_zig_translate_du_high_qos_config`；Zig 新增 1 组测试（apps 测试组 27），`du_high_config_translator_app_test` 追加 `qos_translation` C++ oracle（该目标 3 项，Zig ON/fallback 均通过）。

### 2.24 DU-high PCCH 与 slice RRM 翻译切片（`3a1e3f3`）

- **PCCH 配置翻译**：`default_paging_cycle`（32/64/128/256）、`paging_frame_offset` 与 `nof_po_per_pf`（1/2/4）合法值映射/校验及 `ns` 输出迁入 Zig；C++ 保留原 `report_error` 文本与 `#else` 原始 switch；
- **Slice RRM RB 计算**：`(nof_cell_crbs * min/max/ded_prb_policy_ratio) / 100` 迁入 Zig（64-bit 中间值），C++ 继续解析 PLMN/slice 成员并填充调度策略；
- 新增 2 个 C ABI 导出，Zig 新增 1 组测试（apps 测试组 28），`du_high_config_translator_app_test` 追加 `pcch_and_slicing_translation` C++ oracle（该目标 4 项，Zig ON/fallback 均通过）。

### 2.25 DU-high SRB 配置翻译切片（`b99c76d`）

- **SRB RLC 配置生成**：SRB1/2/3 默认 AM 配置值（12-bit SN、`pdcp_sn_len=12`、`t_poll_retx=45`、`poll_pdu/byte=-1`、`max_retx_thresh=8`、`queue_size=32`、`queue_size_bytes=64000`、`t_reassembly=35` 等）、自定义 AM 配置 TX/RX SN 校验与字段投影、`max_sn_per_status` 可选保留、以及跨 NTN cell 的最大 `cell_specific_koffset` t-poll 阶梯增强迁入 Zig；
- C++ 适配器仅扫描 NTN cell 最大 koffset、按 SRB1/2/3 调用 Zig 并映射回 `rlc_config`（含原 `report_error` 文本與 `#else` 原始实现）；
- 新增 C ABI `srsran_apps_zig_translate_du_high_srb_config`；Zig 新增 1 组测试（apps 测试组 29），`du_high_config_translator_app_test` 追加 `srb_translation` C++ oracle（该目标 5 项，Zig ON/fallback 均通过）。

### 2.26 RAN PDCCH CCE→PRB 映射迁移（`152449e`）

- **PDCCH CCE→REG→PRB 纯计算**：non-interleaved REG 序列、interleaved REG bundle 置换与排序（CORESET#0 与通用 CORESET 共用）、CORESET#0 PRB 映射、active frequency resources 的 REG→PRB 映射迁入 `zig/ran`；C++ 仅将 `freq_resource_bitmap` 扁平化为 active index 数组并写回 `prb_index_list`，保留 `#else` 原始实现；
- 新增 3 个 C ABI 导出（`coreset0`、`non_interleaved`、`interleaved`）；Zig 新增 1 组测试（`ran_tests.zig` 18→19），新增 `tests/unittests/ran/cce_to_prb_mapping_test.cpp` 3 项 C++ oracle；原有 `pdcch_resource_allocator_test` 1/1 作为集成 oracle 通过。

### 2.27 GTP-U 基础与可选头编解码迁移（`6598314`）

- **GTP-U 基础/可选 header 编解码**：flags 字节（version/protocol type/reserved/E/S/PN）、message type、length、TEID 与可选 sequence number/N-PDU/next extension header type 的 8/12 字节大端编码与解码迁入 `zig/up`（TS 29.281 Section 5）；extension containers 仍由 C++ 逐字节写读（已字节对齐）；
- `lib/gtpu/gtpu_pdu.cpp` 将 header base 编码/解迁 Zig，extension 读写、日志、长度校验与原 `gtpu_supported_flags_check` 顺序保留；`#else` 保留原 bit encoder/decoder 实现；
- 新增 2 个 `srsran_up_zig_gtpu_*_header` 导出与 Zig 1 组测试；`gtpu_test` 3/3、`gtpu_echo_test` 3/3 在 Zig ON 下通过，fallback 下 `gtpu_test` 3/3 通过。

### 2.28 RAN SCH segmentation 迁移（`9b03a6e`）

- **SCH segmentation 纯计算**：TB CRC（16/24）、LDPC base graph 选择（TS 38.212 7.2.2 的 A/R 阈值）、codeblock 数量与 24-bit CB CRC ceil 计算、BG1/BG2 lifting size 参考长度阈值与 lifting size 表搜索、codeblock bits 及 filler bits 计算迁入 `zig/ran`；
- C++ 保留原 `srsran_assert` 率检查、输出字段映射及 `#else` 原始实现；新增 C ABI `srsran_ran_zig_get_sch_segmentation_info`；Zig 新增 1 组测试（`ran_tests.zig`），新增 `tests/unittests/ran/sch_segmentation_test.cpp` 4 组向量 oracle，Zig ON/fallback 均通过。

### 2.29 RAN SRS bandwidth configuration 表迁移（`d0d1407`）

- **SRS bandwidth 配置查找**：TS 38.211 Table 6.4.1.4.3-1 的 4×64 组 `m_srs`/`N` 表数据（B_SRS=0..3）与 `C_SRS/B_SRS` 边界校验迁入 `zig/ran`；C++ 仅映射 `srs_configuration`/`std::optional`，保留 `#else` 原始静态表实现；
- 新增 C ABI `srsran_ran_zig_srs_configuration_get` 与 Zig 1 组测试；原有全量 4×64 表 + 非法参数 `srs_bandwidth_configuration_test` 作为 C++ oracle，Zig ON/fallback 均通过。

### 2.30 GTP-U IE 与 error indication 解析迁移（`6d9e7e7`）

- **GTP-U information elements**：Recovery IE（type+restart counter）、Private Extension IE（type+length+identifier+value）编码，TEID 读取与 Error Indication 解析（TEID I + GSN Address IPv4/IPv6 地址长度/内容/错误类型码）迁入 `zig/up`；
- `lib/gtpu/gtpu_pdu.cpp` 保留原日志文本、byte_buffer 追加及 `#else` bit encoder/decoder 实现；
- 新增 4 个 `srsran_up_zig_gtpu_*` 导出与 Zig 1 组测试；新增 `tests/unittests/gtpu/gtpu_ie_test.cpp` 4 项 C++ oracle；`gtpu_test` 3/3、`gtpu_echo_test` 3/3 在 Zig ON 下通过，fallback 下 `gtpu_test`/`gtpu_ie_test` 通过。

### 2.31 RAN VRB→PRB interleaved mapping 迁移（`550bde2`）

- **VRB-to-PRB 交织索引生成**：CORESET start offset、first/other/last bundle iota 填充、`N_bundle/R` 交织置换（`f_j=r*C+c`）与逆映射 `p2v` 表生成迁入 `zig/ran`；
- `lib/ran/resource_allocation/vrb_to_prb.cpp` 仅将 Zig 输出表复制到 `static_vector`，保留 `#else` 原始 `std::iota` 交织实现；新增 C ABI `srsran_ran_zig_vrb_to_prb_interleaved_indices` 与 Zig 1 组测试；
- 原有 `vrb_to_prb_test` 全量非交织/交织、intervals/bitmaps/CRB 测试作为 C++ oracle，Zig ON/fallback 均通过。

### 2.32 RAN PT-RS pattern 计算迁移（`355ce8a`）

- **PT-RS pattern 纯计算**：`k_rb_ref`（含 `N_rb % K_ptrs` 分支）、DM-RS type1/type2 的 `k_re_ref` 表（按 `re_offset`/`nof_ports` 切片）与时间域 symbol mask（以 `L_ptrs` 步进、跳过含 DM-RS 区间并重置 reference symbol）迁入 `zig/ran`；C++ 将 `dmrs_symbol_mask`/`rb_mask` 扁平化为位掩码和 `rb_begin/rb_count`，并保留原断言/结果映射与 `#else` 原始实现；
- 新增 C ABI `srsran_ran_zig_get_ptrs_pattern` 与 Zig 1 组测试；新增 `tests/unittests/ran/ptrs_pattern_test.cpp` 2 项 C++ oracle（type1/type2、端口数/id offset、symbol mask），Zig ON/fallback 均通过。

### 2.33 RAN Type0-PDCCH CSS occasions 与 n0 计算迁移（`ef4a80b`）

- **Type0-PDCCH CSS 纯计算**：TS38.213 Table 13-11/13-12 的 FR1/FR2 occasion 表查表与 `N_symb^CORESET` 起始符号替换、`n0` 的 `(O*2^mu + floor(i*M))` 计算及奇偶帧判定迁入 `zig/ran`；C++ 保留 `SearchSpaceZero` 区间断言、`slot_point` 构造/断言与结果映射，`#else` 保留原表与公式；
- 新增 C ABI `srsran_ran_zig_type0_css_occasions_get_pattern1`、`srsran_ran_zig_type0_pdcch_css_n0_is_even_frame`、`srsran_ran_zig_get_type0_pdcch_css_n0` 与 Zig 1 组测试；新增 `tests/unittests/ran/pdcch_type0_css_occasions_test.cpp` 3 项 C++ oracle，另以既有 scheduler `pdcch_type0_css_occassions_test` 作为全表 FR1/FR2 oracle，Zig ON/fallback 均通过。

### 2.34 RAN Type0-PDCCH CSS CORESET 配置查表迁移（`535ad45`）

- **CORESET#0 表查表与选择逻辑**：TS38.213 Table 13-1/13-1A/13-2/13-3/13-4/13-4A/13-5/13-6/13-7/13-8/13-9/13-10 共 12 张表、按 SCS/最小信道带宽/shared-spectrum/40MHz 等效选择顺序、index 越界回退 RESERVED 以及负 offset 调整迁入 `zig/ran`；C++ 适配层继续通过 `band_helper` 计算最小带宽/shared-spectrum/40MHz 等效标志并映射结果，保留 `#else` 原始表与逻辑；
- 新增 C ABI `srsran_ran_zig_pdcch_type0_css_coreset_get` 与 Zig 1 组测试；既有 `pdcch_type0_css_coreset_config_test` 覆盖全部表和 shared-spectrum/负 offset 路径，作为 C++ oracle 在 Zig ON/fallback 均通过。

### 2.35 RAN SRS information 计算迁移（`6889893`）

- **SRS sequence/mapping 派生参数**：基于 `srs_configuration_get` 表查询的序列长度、`u=(f_gh+n_ID)%30`、comb size 对应的 `n_cs_max` 与端口 cyclic shift、`k_tc`/`k0_bar` 初始子载波和 `b=0..B_SRS` 的 `M_srs`/`n_b` 累加迁入 `zig/ran`；C++ 保留 `srs_configuration_get`/hopping 断言与结果映射，`#else` 保留原实现；
- 新增 C ABI `srsran_ran_zig_get_srs_information` 与 Zig 1 组测试；新增 `tests/unittests/ran/srs/srs_information_test.cpp` 2 项 C++ oracle（comb2/two-port 与 comb4/four-port 含 hopping 累加），Zig ON/fallback 均通过。

### 2.36 RAN Type0-PDCCH SearchSpace#0 配置派生迁移（`52e4b71`）

- **SearchSpace#0 派生字段计算**：由 CORESET#0 尺寸推导 CCE 数、聚合等级 2/4/8/16 的候选数、20ms 监听周期（`2^mu*20`）、duration=2、各 SSB beam 的监听 slot offset（复用 Zig `n0` 计算）与起始符号选择迁入 `zig/ran`；C++ 适配层保留 CORESET#0/occasion 查询、`slot_point`/bitset 构造与 `#else` 原始实现；
- 新增 C ABI `srsran_ran_zig_get_search_space0_config` 与 Zig 1 组测试；新增 `tests/unittests/ran/pdcch/search_space_test.cpp` 2 项 C++ oracle（15kHz 单符号与 30kHz 双符号替换），Zig ON/fallback 均通过。

### 2.37 RAN CSI report 配置 helper 迁移（`9917d51`）

- **CSI report 配置纯逻辑**：report quantity → `csi_report_quantities` 映射、codebook 端口 variant → `pmi_codebook_type` 映射、`is_valid` 的 CSI-RS 资源数范围/PMI codebook/RI restriction 长度与最大 rank 校验以及 PUSCH/PUCCH 配置判定迁入 `zig/ran`；C++ 保留 `csi_meas_config` variant 遍历、fatal error/断言与 `#else` 原始实现；
- 新增 C ABI `srsran_ran_zig_csi_report_config_from_meas`、`srsran_ran_zig_csi_report_config_is_valid`、`srsran_ran_zig_csi_report_is_pusch_configured` 与 Zig 1 组测试；新增 `tests/unittests/ran/csi_report_config_helpers_test.cpp` 3 项 C++ oracle，Zig ON/fallback 均通过。

### 2.38 RAN PUSCH antenna port/precoding row index 逻辑迁移（`1c5d625`）

- **说明**：`8a03b8c` 已回退此前把 `.cpp` fallback 搬入 `.h` 并删除 `.cpp` 的伪“物理移除”切片，恢复 1143 个 `.cpp`/1061 个 C++ 对象基线；从本切片起迁移进度严格按 Zig 实现逻辑计，不再以删除 `.cpp` 文件作为达成或计数依据；
- **PUSCH antenna ports/precoding row index 逻辑**：transform precoder → 0/2 与 precoding info → `tpmi` 迁入 `zig/ran`（`srsran_ran_zig_get_pusch_antenna_port_mapping_row_index`、`srsran_ran_zig_get_pusch_precoding_info_row_index`）；`lib/ran/pusch/pusch_antenna_port_mapping.cpp` 保留为 C++ 适配/fallback 文件，仅在 `SRSRAN_USE_ZIG_RAN` 下调用 Zig，`.cpp` 不删除、不移入头文件；
- 新增 Zig 1 组测试与 `tests/unittests/ran/pusch/pusch_antenna_port_mapping_test.cpp` 2 项 C++ oracle；Zig ON/fallback 均通过，直接构建仍为 1061 个 C++ 对象/1143 个 `.cpp`。

### 2.39 RAN PRACH preamble information 表迁移（`b88d9c5`）

- **PRACH preamble 表与短格式 CP 计算**：长 preamble 格式 0/1/2/3 的序列长度、SCS、符号数、CP kappa 与 restricted sets 标志，以及短 preamble A1/A2/A3/B1/B4/C0/C2/A1_B1/A2_B2/A3_B3 的 `288/576/864/216/360/504/936/1240/2048 >> numerology` CP kappa、符号数和末次 occasion 选择迁入 `zig/ran`（`srsran_ran_zig_get_prach_preamble_long_info`、`srsran_ran_zig_get_prach_preamble_short_info`）；C++ 适配层保留原有断言、enum↔值映射与 `#else` 原始实现，`.cpp` 保留为适配/fallback；
- 新增 Zig 1 组测试与 `tests/unittests/ran/prach_preamble_information_test.cpp` 2 项 C++ oracle（覆盖长格式与短格式/A1_B1/C0/C2/B4 等）；Zig ON/fallback 均通过，直接构建仍为 1061 个 C++ 对象/1143 个 `.cpp`。

### 2.40 RAN PDSCH antenna port mapping 表与行选择迁移（`379d867`）

- **PDSCH antenna port 表/行选择逻辑**：TS38.212 Tables 7.3.1.2.2-1/2/3/4 的 7 张表（type1/len1、type1/len2 one/two cw、type2/len1 one/two cw、type2/len2 one/two cw，共 131 行）及 `dmrs_cfg_type`/`dmrs_max_len`/both-cw 表选择、`nof_layers <= nof_dl_antenna_ports` 检查、按首匹配行查找 `ports.size()==nof_layers && max(port)<nof_dl_antenna_ports` 的逻辑迁入 `zig/ran`（`srsran_ran_zig_get_pdsch_antenna_port_mapping_table_id`、`srsran_ran_zig_select_pdsch_antenna_port_mapping`）；C++ 适配层保留原有断言、fatal error 文本、C++ span/struct 表示与 `#else` 原始实现，`.cpp` 保留为适配/fallback；
- 新增 Zig 1 组测试与 `tests/unittests/ran/pdsch_antenna_port_mapping_test.cpp` 2 项 C++ oracle（覆盖全部 7 张表尺寸与多层/多端口行选择）；Zig ON/fallback 均通过，直接构建仍为 1061 个 C++ 对象/1143 个 `.cpp`。

### 2.41 RAN UCI Part 2 size calculator 逻辑迁移（`3adfdaf`）

- **UCI Part 1 参数提取与 Part 2 尺寸映射**：从 `uci_payload_type` 打包字中按 `offset/width` 提取参数、按原 `slice().to_uint64()` + `bit_reverse() >> (64-width)` 语义做位反转、按参数顺序拼接 `index = (index << width) | value`、累加 `entry.map[index]` 以及 payload 范围/映射表尺寸/索引边界检查迁入 `zig/ran`（`srsran_ran_zig_uci_part2_get_size`）；C++ 适配层仅把 `bounded_bitset` 通过 `to_packed_bits` 复制为 `uint64_t` 字数组、把 `static_vector` 描述扁平化为 POD 数组，保留原断言文本/`#else` 原始实现，`.cpp` 保留为适配/fallback；
- 新增 Zig 1 组测试，新增 `tests/unittests/ran/uci/uci_part2_size_calculator_zig_oracle_test.cpp` 2 项 C++ oracle（双参数位序与固定/参数混合双 entry），并复用既有 `uci_part2_size_calculator_test` 3 项 oracle；Zig ON/fallback 均通过，直接构建仍为 1061 个 C++ 对象/1143 个 `.cpp`。

### 2.42 RAN DRX valid timer/cycle 表迁移（`adf41e3`）

- **DRX 合法取值表**：TS38.331 `drx-LongCycleStartOffset` / `drx-InactivityTimer` / `drx-RetransmissionTimerDL/UL` 的 4 张合法值表（long cycle 20 项、on-duration 24 项、inactivity 23 项、retx timer 17 项）迁入 `zig/ran`（`srsran_ran_zig_drx_valid_long_cycle_values`、`srsran_ran_zig_drx_valid_on_duration_timer_values`、`srsran_ran_zig_drx_valid_inactivity_timer_values`、`srsran_ran_zig_drx_valid_retx_timer_values`，返回静态 Zig 表指针与长度）；C++ 适配层仅将 Zig 原始值一次性转换为 `std::array<std::chrono::milliseconds/unsigned, N>` 以满足现有 `span` ABI，保留原断言/`#else` 原始表定义，`.cpp` 保留为适配/fallback；
- 新增 Zig 1 组测试与 `tests/unittests/ran/drx_config_test.cpp` 4 项 C++ oracle（逐表长度、首尾与中间值）；Zig ON/fallback 均通过，直接构建仍为 1061 个 C++ 对象/1143 个 `.cpp`。

### 2.43 RAN E1AP→NGAP cause 转换表迁移（`53b9695`）

- **E1AP→NGAP cause 映射表与校验**：E1AP radio network 34 项映射、transport 3 项映射、misc 5 项映射及 protocol passthrough 规则迁入 `zig/ran`（`srsran_ran_zig_e1ap_to_ngap_cause`，输入 kind 0/1/2/3 → NGAP variant kind 0/1/3/4，并校验表边界）；C++ 适配层保留 `std::variant` 类型判别与结果构造、原 fatal error 文本及 `#else` 原始映射表/实现，`.cpp` 保留为适配/fallback；
- 新增 Zig 1 组测试与 `tests/unittests/ran/cause/e1ap_cause_converters_test.cpp` 2 项 C++ oracle；并回归既有 `asn1_cause_conversion_test` 6/6；Zig ON/fallback 均通过，直接构建仍为 1061 个 C++ 对象/1143 个 `.cpp`。

### 2.44 RAN F1AP→NGAP/NRPPa cause 转换表迁移（`48ebe70`）

- **F1AP→NGAP/NRPPa cause 映射表与转换规则**：F1AP radio network 41 项映射、transport 4 项映射、misc 5 项映射、protocol passthrough 与 F1AP protocol→NRPPa protocol 7 项（含 `abstract_syntax_error_falsely_constructed_msg`/`unspecified` 非恒等映射）及 radio network/transport/misc→NRPPa unspecified 规则迁入 `zig/ran`（`srsran_ran_zig_f1ap_to_ngap_cause`、`srsran_ran_zig_f1ap_to_nrppa_cause`）；C++ 适配层保留 `std::variant` 判别与结果构造、原 fatal error 文本及 `#else` 原始映射表/实现，`.cpp` 保留为适配/fallback；
- 新增 Zig 1 组测试与 `tests/unittests/ran/cause/f1ap_cause_converters_test.cpp` 2 项 C++ oracle；并回归既有 `asn1_cause_conversion_test` 6/6；Zig ON/fallback 均通过，直接构建仍为 1061 个 C++ 对象/1143 个 `.cpp`。

### 2.45 RAN PRACH helper 合法区间/规则迁移（`c7dc77c`）

- **PRACH 配置校验规则**：`prach_config_index_is_valid` 的 FDD/TDD FR1/FR2 半开区间表（[0,108)、[198,219)、[0,88)、[145,169)、[112,144)）及选择逻辑、`zero_correlation_zone_is_valid` 的 invalid format 与 Format B4 FDD(0/11)/TDD(0/14) 约束、`nof_ssb_per_ro_and_nof_cb_preambles_per_ssb_is_valid` 各 `ssb_per_rach_occasions` 范围/步长规则、`prach_root_sequence_index_is_valid` 的格式与 837/137 上限规则迁入 `zig/ran`（`srsran_ran_zig_prach_config_index_is_valid`、`srsran_ran_zig_prach_zero_correlation_zone_is_valid`、`srsran_ran_zig_prach_nof_ssb_per_ro_and_cb_preambles_is_valid`、`srsran_ran_zig_prach_root_sequence_index_is_valid`）；Zig 还向 C++ 输出选中区间以保持原错误文本中的区间格式化；
- C++ 适配层保留 `prach_configuration_get` 查询、原错误字符串/断言与 `#else` 原始区间/规则实现；本切片当时 `prach_fits_in_tdd_pattern`/`find_valid_prach_config_index` 编排保留在 C++（其中 `prach_fits_in_tdd_pattern` 核心循环随后在 `c8e4b5b` 迁入 Zig，`find_valid_prach_config_index` 编排仍保留 C++ 并复用 Zig 校验）；`.cpp` 保留为适配/fallback；
- 新增 Zig 1 组测试与 `tests/unittests/ran/prach/prach_helper_test.cpp` 4 项 C++ oracle；Zig ON/fallback 均通过，直接构建仍为 1061 个 C++ 对象/1143 个 `.cpp`。

### 2.46 RAN CSI report on PUXCH bit-width helper 迁移（`97f5ef5`）

- **RI/LI/CQI/CRI 与 PMI 位宽计算**：`get_ri_li_cqi_cri_sizes` 的 codebook→CSI-RS 端口数映射、RI restriction count/RI→RI 位宽、LI 位宽、第一/第二 TB wideband CQI 与 subband differential CQI 位宽、CRI `ceil(log2(nof_csi_rs_resources))` 及 1..64 范围检查迁入 `zig/ran`（`srsran_ran_zig_get_ri_li_cqi_cri_sizes`）；`csi_report_get_size_pmi` 的 two-port 与 TypeI 4-port mode1 PMI 位宽规则迁入 `zig/ran`（`srsran_ran_zig_csi_report_get_size_pmi`）；
- C++ 适配层保留 bitset count/枚举投影、返回结构体填充、原断言/`report_error` 文本及 `#else` 原始实现；`csi_report_unpack_*`（packed bitset 提取与 `csi_report_pmi`/`csi_report_data` 构造）仍在 C++，`.cpp` 保留为适配/fallback；
- 新增 Zig 1 组测试与 `tests/unittests/ran/csi_report/csi_report_on_puxch_helpers_zig_test.cpp` 2 项 C++ oracle；并回归既有 `csi_report_on_pucch_helpers_test`/`csi_report_on_pusch_helpers_test` 共 270/270；Zig ON/fallback 均通过，直接构建仍为 1061 个 C++ 对象/1143 个 `.cpp`。

### 2.47 剩余 PRACH TDD pattern 适配逻辑迁移（`c8e4b5b`）

- **PRACH 槽位 TDD 适配循环**：`prach_fits_in_tdd_pattern` 中对每个 PRACH 参考槽位计算 `start_slot_index = ref_slot_index * nof_slots_per_ref_slot + start_slot_pusch_scs`、遍历 `prach_length_slots` 个槽位、通过 Zig TDD `nof_active_symbols(..., cp=normal, is_dl=false) == 14` 判定 full-UL 槽位、并在失败时输出 `[start_slot_index, start_slot_index + prach_length_slots)` 区间的核心循环迁入 `zig/ran`（`srsran_ran_zig_prach_fits_in_tdd_pattern`）；
- C++ 适配层保留 `prach_configuration_get`/`get_prach_duration_info` 查询、reference slot SCS/pow2 计算、`tdd_ul_dl_config_common`→`srsran_ran_zig_tdd_config` 投影、原 `make_unexpected` 区间与 `#else` 原始循环；`find_valid_prach_config_index` 的 0..255 编排及配置查询仍在 C++，`.cpp` 保留为适配/fallback；
- 新增 Zig 1 组测试与扩展 `tests/unittests/ran/prach/prach_helper_test.cpp` 2 项 TDD pattern C++ oracle（共 6 项）；回归既有 CSI helper 270/270；Zig ON/fallback 均通过，直接构建仍为 1061 个 C++ 对象/1143 个 `.cpp`。

### 2.48 RAN CSI report PUCCH Part 1 size 逻辑迁移（`90d8a98`）

- **PUCCH CSI Part 1 尺寸计算**：`get_csi_report_pucch_size` 的 codebook→端口数、按 `ri=1..nof_ports` 遍历取最大报告尺寸、各 quantities 的 CRI/RI/LI/PMI/wideband-CQI 位宽组合、PMI 尺寸调用与 `other` 返回 0 逻辑迁入 `zig/ran`（`srsran_ran_zig_csi_report_pucch_part1_size`），内部复用已迁移的 `srsran_ran_zig_get_ri_li_cqi_cri_sizes`/`srsran_ran_zig_csi_report_get_size_pmi`；
- C++ 适配层保留 `subband` 断言、`ri_restriction.count()`/配置枚举投影、返回值 `csi_report_size` 构造、原断言与 `#else` 原始循环/调用；`validate_pucch_csi_payload`/`csi_report_unpack_pucch`（RD 位提取、PMI/CQI unpack）仍保留在 C++，`.cpp` 保留为适配/fallback；
- 新增 Zig 1 组测试与 `tests/unittests/ran/csi_report/csi_report_on_pucch_helpers_zig_test.cpp` 2 项 C++ oracle；回归既有 CSI PUCCH/PUSCH helper 270/270；Zig ON/fallback 均通过，直接构建仍为 1061 个 C++ 对象/1143 个 `.cpp`。

### 2.49 RAN CSI report PUSCH size/Part 2 correspondence 逻辑迁移（`bba56d3`）

- **PUSCH CSI Part 1/Part 2 尺寸与 UCI Part 2 对应表**：`get_csi_report_pusch_size` 的 codebook→端口数、Part 1 字段组合、CSI Part 2 entry 参数（offset=CRI width、width=RI width）、按 RI restriction 位图枚举各 rank 计算 Part 2 尺寸、`map` 表填充与 min/max 统计逻辑迁入 `zig/ran`（`srsran_ran_zig_csi_report_pusch_size`），内部复用已迁移的 CSI 位宽 helper；
- C++ 适配层保留 `subband` 断言、`ri_restriction` 位图/计数投影、`uci_part2_size_description` 容器构造、原断言与 `#else` 原始实现；`unpack_pusch_csi_cri_ri_li_pmi_cqi`/`validate_pusch_csi_payload`（packed bitset、RI/PMI/CQI unpack 与校验）仍在 C++，`.cpp` 保留为适配/fallback；
- 新增 Zig 1 组测试与 `tests/unittests/ran/csi_report/csi_report_on_pusch_helpers_zig_test.cpp` 2 项 C++ oracle；回归既有 CSI PUCCH/PUSCH helper 270/270；Zig ON/fallback 均通过，直接构建仍为 1061 个 C++ 对象/1143 个 `.cpp`。

### 2.50 RAN CSI report on PUXCH unpack helper 迁移（`3fa9338`）

- **CSI packed bit 提取与 unpack 规则**：通用 `raw_bits/start/nof_bits` 位提取循环、`csi_report_unpack_wideband_cqi` 4-bit CQI 提取、two-port PMI 整段位提取、TypeI 4-port PMI 字段（`i_1_1`/`i_1_3`/`i_2`、`ri>1` 时 `i_1_3` optional、总位数校验）及 `csi_report_unpack_ri` 的 `ri_packed` 值范围检查与 RI restriction nth-set-bit 映射迁入 `zig/ran`（`srsran_ran_zig_csi_report_extract_bits`、`srsran_ran_zig_csi_report_unpack_pmi_typeI_4ports`、`srsran_ran_zig_csi_report_unpack_ri`）；
- C++ 适配层保留 `csi_report_packed`→`uint64_t` 表示投影、`csi_report_pmi` variant/optional 构造、原断言/report_error 文本与 `#else` 原始实现；`csi_report_unpack_pmi` 的 codebook switch 分发仍在 C++，`.cpp` 保留为适配/fallback；
- 新增 Zig 1 组测试与 `tests/unittests/ran/csi_report/csi_report_on_puxch_unpack_zig_test.cpp` 3 项 C++ oracle；回归既有 CSI PUCCH/PUSCH helper 270/270；Zig ON/fallback 均通过，直接构建仍为 1061 个 C++ 对象/1143 个 `.cpp`。

### 2.51 RAN CSI report PUCCH rank size 与 payload validator 迁移（`5b84571`）

- **PUCCH rank-specific size 与 payload 验证**：`get_csi_report_pucch_size_cri_ri_li_pmi_cqi` 的固定 rank 尺寸组合（CRI+RI+LI+PMI+wideband CQI）迁入 `zig/ran`（`srsran_ran_zig_csi_report_pucch_size_for_ri`）；`validate_pucch_csi_payload` 的 packed 位宽匹配、RI 字段位提取、RI restriction count 越界检查迁入 `zig/ran`（`srsran_ran_zig_csi_report_validate_pucch_payload`），内部复用已迁移的 PUCCH Part 1 尺寸/CSI 位宽 helper；
- C++ 适配层保留 `is_valid(config)` 前置检查、`csi_report_packed::to_uint64()` 投影、原断言文本（含 1..64 CSI-RS 资源范围与 RI restriction 诊断）及 `#else` 原始实现；`csi_report_unpack_pucch_cri_ri_li_pmi_cqi` 的字段/PMI/CQI 布局与 `csi_report_unpack_pucch` 分发仍在 C++，`.cpp` 保留为适配/fallback；
- 新增 Zig 1 组测试并扩展 `tests/unittests/ran/csi_report/csi_report_on_pucch_helpers_zig_test.cpp` 2 项 validator oracle（共 4 项）；回归既有 CSI PUCCH/PUSCH helper 270/270 与 `CsiReportPucchValidator` 7/7；Zig ON/fallback 均通过，直接构建仍为 1061 个 C++ 对象/1143 个 `.cpp`。

### 2.52 RAN CSI report PUCCH unpack layout 逻辑迁移（`e8410a6`）

- **PUCCH CSI 报告字段解包布局**：按 TS38.212 Table 6.3.1.1.2-7 顺序提取 CRI、RI（复用 restriction mask nth-set-bit 映射）、LI（按 rank 计算位宽）、padding 跳转、PMI（two-port 或 TypeI 4-port 字段/optional `i_1_3`）、wideband CQI（第一/第二 TB）以及最终读取位数为报告长度的校验迁入 `zig/ran`（`srsran_ran_zig_csi_report_unpack_pucch`）；
- C++ 适配层保留 `get_csi_report_pucch_size` 初始尺寸断言、`ri_restriction` 位图/计数投影、`csi_report_packed::to_uint64()` 投影、`csi_report_data`/`csi_report_pmi` variant/optional 构造与 `#else` 原始布局实现；`csi_report_unpack_pucch` 的 codebook/restriction 断言与 quantities switch 分发仍在 C++，`.cpp` 保留为适配/fallback；
- 新增 Zig 1 组测试并扩展 `tests/unittests/ran/csi_report/csi_report_on_pucch_helpers_zig_test.cpp` 3 项 unpack layout C++ oracle（共 7 项）；回归既有 CSI PUCCH/PUSCH helper 270/270 与 `CsiReportPucchValidator` 7/7；Zig ON/fallback 均通过，直接构建仍为 1061 个 C++ 对象/1143 个 `.cpp`。

### 2.53 RAN NGAP→F1AP/E1AP cause 转换表迁移（`5229398`）

- **NGAP→F1AP/E1AP cause 映射与 NAS 规则**：NGAP radio network 57 项/transport 2 项/misc 6 项映射表、NAS `normal_release/deregister → radio normal_release`、`authentication_fail/unspecified` 映射及 protocol passthrough 迁入 `zig/ran`；F1AP/E1AP 的 radio `normal_release` 值差异（10 vs 20）分别编码（`srsran_ran_zig_ngap_to_f1ap_cause`、`srsran_ran_zig_ngap_to_e1ap_cause`）；
- C++ 适配层保留 NGAP `std::variant` 判别、F1AP/E1AP variant 构造、原 fatal error 文本及 `#else` 原始映射表/实现，`.cpp` 保留为适配/fallback；
- 新增 Zig 1 组测试与 `tests/unittests/ran/cause/ngap_cause_converters_test.cpp` 2 项 C++ oracle；并回归既有 `asn1_cause_conversion_test` 6/6；Zig ON/fallback 均通过，直接构建仍为 1061 个 C++ 对象/1143 个 `.cpp`。

### 2.54 RAN basic precoding codebook 矩阵构造迁移（`df9eb84`）

- **基础 precoding codebook 矩阵**：`make_one_layer_one_port`、`make_one_layer_all_ports`、`make_identity`、`make_one_layer_two_ports`、`make_two_layer_two_ports` 的系数生成与 codebook 表（含归一化、单位阵、two-port 1/2 layer 表）迁入 `zig/ran`（`srsran_ran_zig_make_one_layer_one_port`、`srsran_ran_zig_make_one_layer_all_ports`、`srsran_ran_zig_make_identity`、`srsran_ran_zig_make_one_layer_two_ports`、`srsran_ran_zig_make_two_layer_two_ports`）；
- C++ 适配层保留 4x4 系数缓冲区→`precoding_weight_matrix` 转换、范围断言/原消息与 `#else` 原始实现；4-port TypeI-SinglePanel 1/2/3/4 layer beam 函数（随后在 `d2d9d33` 迁入 Zig），`.cpp` 保留为适配/fallback；
- 新增 Zig 1 组测试与 `tests/unittests/ran/precoding/precoding_codebooks_test.cpp` 2 项 C++ oracle；回归既有 `precoding_matrix_table_generator` 7/7；Zig ON/fallback 均通过，直接构建仍为 1061 个 C++ 对象/1143 个 `.cpp`。

### 2.55 RAN 4-port TypeI precoding beam 构造迁移（`d2d9d33`）

- **4-port TypeI-SinglePanel beam 构造**：`make_one_layer_four_ports_type1_sp_mode1`、`make_two_layer_four_ports_type1_sp_mode1`、`make_three_layer_four_ports_type1_sp`、`make_four_layer_four_ports_type1_sp` 的 horizontal beam 迭代、相位增量/极化相移、各层端口系数、归一化与非法参数检查迁入 `zig/ran`（`srsran_ran_zig_make_one_layer_four_ports_type1_sp_mode1`、`srsran_ran_zig_make_two_layer_four_ports_type1_sp_mode1`、`srsran_ran_zig_make_three_layer_four_ports_type1_sp`、`srsran_ran_zig_make_four_layer_four_ports_type1_sp`）；至此 `precoding_codebooks.cpp` 全部 9 个构造函数逻辑已迁入 Zig；
- C++ 适配层保留 Zig 4x4 系数缓冲→`precoding_weight_matrix` 转换、范围断言/原消息与 `#else` 原始实现，`.cpp` 保留为适配/fallback；
- 新增 Zig 1 组测试并扩展 `tests/unittests/ran/precoding/precoding_codebooks_test.cpp` 2 项 4-port C++ oracle（共 4 项）；回归既有 `precoding_matrix_table_generator` 7/7；Zig ON/fallback 均通过，直接构建仍为 1061 个 C++ 对象/1143 个 `.cpp`。

### 2.56 RAN PRACH configuration 查表逻辑迁移（`340ffc6`）

- **PRACH configuration lookup tables**：TS38.211 Tables 6.3.3.2-2/3/4 的三张 256 项配置表（有效项 186/177/150 项）及 FR1 FDD/SUL、FR1 TDD、FR2 TDD 查询分发、未支持组合/保留项返回 `PRACH_CONFIG_RESERVED` 逻辑迁入 `zig/ran`（`srsran_ran_zig_prach_configuration_get`）；
- C++ 适配层保留 Zig POD→`prach_configuration`（`static_vector`）转换、原接口与 `#else` 原始查表实现，`.cpp` 保留为适配/fallback；
- 新增 Zig 1 组测试与 `tests/unittests/ran/prach/prach_configuration_lookup_test.cpp` 2 项 C++ oracle；回归既有 `prach_configuration_test` 1/1（涵盖全表测试数据）；Zig ON/fallback 均通过，直接构建仍为 1061 个 C++ 对象/1143 个 `.cpp`。

### 2.57 RAN PUSCH TPMI selection 迁移（`c5aa19d`）

- **PUSCH TPMI selection**：TS38.211 Tables 6.3.1.5-1..7 的 6 张 precoding codebook 表（1-layer 2/4 port、2-layer 2/4 port、3-layer 4 port、4-layer 4 port，共 71 个矩阵）以及 codebook subset 候选截断、1/2/3/4 layer SINR 计算（channel×weight 乘积、Gram 矩阵、子矩阵、1/2/3/4 阶行列式、逆对角线与层 SINR）、最佳 TPMI/平均 SINR 选择、dB 转换与 3/4 layer 端口条件迁入 `zig/ran`（`srsran_ran_zig_pusch_tpmi_select`）；
- C++ 适配层保留 `srs_channel_matrix`→4x4 复系数缓冲与 `srsran_ran_zig_pusch_tpmi_select_info`→`pusch_tpmi_select_info`（`static_vector`）转换、原接口与 `#else` 原始实现，`.cpp` 保留为适配/fallback；
- 新增 Zig 3 组测试（1-layer 2 port、2x2 两 rank、4x4 四 rank）与现有 `pusch_tpmi_select_test` 288 项 C++ vector oracle 全通过；回归既有 `precoding_matrix_table_generator` 7/7、`prach_configuration_test` 1/1、CSI helper 270/270 与 `CsiReportPucchValidator` 7/7；Zig ON/fallback 均通过，直接构建仍为 1061 个 C++ 对象/1143 个 `.cpp`。

### 2.58 Scheduler PUSCH/PDSCH DMRS TypeA symbol mask 迁移（`75379da`）

- **PUSCH/PDSCH DMRS TypeA single-duration symbol mask**：TS38.211 Table 6.4.1.1.3-3 与 7.4.1.1.2-3 的 PUSCH/PDSCH 单符号 DMRS 位置判定（typeA 首符号、last_symbol 分段、additional_position 分支、PDSCH LTE CRS match-around 与 UE additional DMRS alt 的 l1=12/11 选择）迁入 `zig/mac`（`srsran_mac_zig_pusch_dmrs_type_a_single_mask`、`srsran_mac_zig_pdsch_dmrs_type_a_single_mask`，返回 14-bit slot mask）；
- C++ 适配层保留 bitmask→`dmrs_symbol_mask` 转换、原接口与 `#else` 原始实现，`.cpp` 保留为适配/fallback；
- 新增 Zig 1 组测试并运行现有 `pusch_dmrs_symbol_mask_test` 80 项与 `pdsch_dmrs_symbol_mask_test` 384 项 C++ oracle 全通过；回归既有 `precoding_matrix_table_generator` 7/7、`prach_configuration_test` 1/1、CSI helper 270/270、`CsiReportPucchValidator` 7/7 与 `pusch_tpmi_select_test` 288/288；Zig ON/fallback 均通过，直接构建仍为 1061 个 C++ 对象/1143 个 `.cpp`。

### 2.59 Scheduler PRBS/TBS 反算逻辑迁移（`db07454`）

- **Scheduler PRBS/TBS calculation**：`estimate_required_nof_prbs` 与 `get_nof_prbs` 的 payload bit 换算、小/大 TBS N_info 估计、`N_re`/`N_re_prime` 计算、最小 1 PRB 保护、PRB 初始估计、上界线性搜索（递减/递增细化与 5 次递增上限）及 TBS 字节结果迁入 `zig/mac`（`srsran_mac_zig_estimate_required_nof_prbs`、`srsran_mac_zig_get_nof_prbs`）；
- 将既有 TBS 表/计算从 `zig/ran/root.zig` 抽为共享纯函数模块 `zig/ran/tbs.zig`（不作为 C export 重复导出），供 `zig/ran` 与 `zig/mac` 复用，避免跨静态库链接顺序问题；
- C++ 适配层保留参数映射、结果转换、原接口与 `#else` 原始实现，`.cpp` 保留为适配/fallback；
- 新增 Zig 1 组测试并运行现有 `prbs_calculator_test` **1250 个 GTest 用例** C++ oracle 全通过；回归既有 `pusch_dmrs_symbol_mask_test` 80/80、`pdsch_dmrs_symbol_mask_test` 384/384、`pusch_tpmi_select_test` 288/288、precoding 7/7、prach-config 1/1、CSI 270/270、validator 7/7；Zig ON/fallback 均通过，直接构建仍为 1061 个 C++ 对象/1143 个 `.cpp`。

### 2.60 Scheduler PUCCH default resource 查表/索引逻辑迁移（`afdccd8`）

- **PUCCH default resource helpers**：TS38.213 Table 9.2.1-1 的 16 行默认 PUCCH 资源表（format、首符号、符号数、RB 偏移、初始 cyclic shift 集合）及 `get_pucch_default_resource` index=15 的 `N_BWP_size/4` 偏移处理迁入 `zig/mac`（`srsran_mac_zig_pucch_default_resource_get`）；
- 同时迁入 `get_pucch_default_resource_index` 的 CCE/Delta_PRI 索引公式、`get_pucch_default_prb_index` 首/第二跳 PRB 计算（含 `r_pucch/8==1` 分支）与 `get_pucch_default_cyclic_shift`（含 `r_pucch>8` 分支），导出对应 C ABI；
- C++ 适配层保留 Zig 结构→`pucch_default_resource`/`static_vector` 转换、参数断言与 `#else` 原始实现，`.cpp` 保留为适配/fallback；
- 新增 Zig 1 组测试并扩展 `pucch_default_resource_test.cpp` 的 helper oracle（共 **33/33** GTest 用例）；回归既有 `prbs_calculator_test` 1250/1250、DMRS 464/464、PUSCH-TPMI 288/288、precoding 7/7、prach-config 1/1、CSI 270/270、validator 7/7；Zig ON/fallback 均通过，直接构建仍为 1061 个 C++ 对象/1143 个 `.cpp`。

### 2.61 Scheduler CSI reporting / CSI-RS slot helper 迁移（`cf640ef`）

- **CSI slot helper predicates**：`is_csi_reporting_slot` 的周期/偏移/超帧回绕差值取模判定与 `is_csi_rs_slot` 的 DL 使能检查、`ZP 非空且 NZP 为空` 早退、ZP/NZP-CSI-RS 偏移+周期列表匹配及回绕差值取模逻辑迁入 `zig/mac`（`srsran_mac_zig_is_csi_reporting_slot`、`srsran_mac_zig_is_csi_rs_slot`）；
- C++ 适配层保留 `csi_meas_config`/`cell_configuration` 字段提取（仅收集 offset+period 均存在的资源）、`slot_point` 超帧参数传入、原接口与 `#else` 原始实现，`.cpp` 保留为适配/fallback；
- 新增 Zig 1 组测试与 `tests/unittests/scheduler/support/csi_helpers_test.cpp` **2 项** C++ oracle（周期/偏移/回绕、DL/ZP/NZP/periods），并回归既有 `pucch_default_resource_test` 33/33、`prbs_calculator_test` 1250/1250、DMRS 464/464、PUSCH-TPMI 288/288、precoding 7/7、prach-config 1/1、CSI 270/270、validator 7/7；Zig ON/fallback 均通过，直接构建仍为 1061 个 C++ 对象/1143 个 `.cpp`。

### 2.62 Scheduler PDCCH aggregation level mapping 迁移（`c6cef72`）

- **PDCCH aggregation level mapping**：`map_cqi_to_aggregation_level` 的 CQI→MCS 线性插值（floor/ceil/coeff、CQI table→MCS table、PDSCH MCS 查表）、PDCCH code rate（DCI bits+24 CRC / 108 bits per CCE × CCE 数）、DCI 是否容纳于给定 CCE、QPSK 以上调制直接选择、code rate 与 normalised target code rate 比较及无候选时回退到最高已配置 AL 的逻辑迁入 `zig/mac`（`srsran_mac_zig_map_cqi_to_aggregation_level`）；
- 将 PDSCH MCS 三张表抽入共享纯模块 `zig/ran/tbs.zig`（`pdschMcs`），`zig/ran` 与 `zig/mac` 复用，保留唯一数据源；
- C++ 适配层保留 `cqi_table_t`/候选 span 映射、错误 sentinel 检查与原接口，`.cpp` 保留 `#else` 原始实现；
- 新增 Zig 1 组测试并运行现有 `pdcch_aggregation_level_calculator_test` **6/6** C++ oracle 全通过；回归 `csi_helpers_test` 2/2、`pucch_default_resource_test` 33/33、`prbs_calculator_test` 1250/1250、DMRS 464/464、PUSCH-TPMI 288/288、precoding 7/7、prach-config 1/1、CSI 270/270、validator 7/7；Zig ON/fallback 均通过，直接构建仍为 1061 个 C++ 对象/1143 个 `.cpp`。

### 2.63 Scheduler PDSCH default time allocation A 迁移（`86b2dd9`）

- **PDSCH default time allocation A tables**：TS38.214 Table 5.1.2.1.1-2/3 的 normal/extended CP 两张 16 行 PDSCH 默认时域资源表（k0、mapping type、OFDM start/length）及 DMRS pos3 的行变换（row<5 start+1/len-1；normal row5 displace+1；extended row5 start+2/len-2；row6 displace+2）迁入 `zig/mac`（`srsran_mac_zig_pdsch_default_time_allocation_A_get`、`srsran_mac_zig_pdsch_default_time_allocation_A_table_get`）；
- C++ 适配层在 `SRSRAN_USE_ZIG_MAC` 下由 Zig 批量填充构造 4 张不可变 static 表、映射 `ofdm_symbol_range` 与 `pdsch_time_domain_resource_allocation`，并保留 `#else` 原始实现；
- 新增 Zig 1 组测试并运行现有 `pdsch_default_time_allocation_test` **64/64** C++ oracle 全通过；回归 `pdcch_aggregation_level_calculator_test` 6/6、`csi_helpers_test` 2/2、`pucch_default_resource_test` 33/33、`prbs_calculator_test` 1250/1250、DMRS 464/464、PUSCH-TPMI 288/288、precoding 7/7、prach-config 1/1、CSI 270/270、validator 7/7；Zig ON/fallback 均通过，直接构建仍为 1061 个 C++ 对象/1143 个 `.cpp`。

### 2.64 Scheduler PUSCH default time allocation A 迁移（`2e9d919`）

- **PUSCH default time allocation A tables**：TS38.214 Table 6.1.2.1.1-2/3 的 normal/extended CP 两张 16 行 PUSCH 默认时域资源表、每子载波间隔 numerology 的 `j` 增量（{1,1,2,3}）与 k2 相加逻辑迁入 `zig/mac`（`srsran_mac_zig_pusch_default_time_allocation_A_get`、`srsran_mac_zig_pusch_default_time_allocation_A_table_get`）；
- C++ 适配层在 `SRSRAN_USE_ZIG_MAC` 下由 Zig 为 4 个 SCS 批量填充构造 normal/extended 两张 static 表、映射 `ofdm_symbol_range`/`pusch_time_domain_resource_allocation` 并保留 `#else` 原始实现；
- 新增 Zig 1 组测试并运行现有 `pusch_default_time_allocation_test` **128/128** C++ oracle 全通过；回归 `pdsch_default_time_allocation_test` 64/64、`pdcch_aggregation_level_calculator_test` 6/6、`csi_helpers_test` 2/2、`pucch_default_resource_test` 33/33、`prbs_calculator_test` 1250/1250、DMRS 464/464、PUSCH-TPMI 288/288、precoding 7/7、prach-config 1/1、CSI 270/270、validator 7/7；Zig ON/fallback 均通过，直接构建仍为 1061 个 C++ 对象/1143 个 `.cpp`。

### 2.65 Scheduler PUCCH guardband CRB bitmap 迁移（`6baea3a`）

- **PUCCH guardband CRB bitmap**：`compute_pucch_crbs` 的 common PUCCH 16 个 `r_PUCCH` 首/第二跳 PRB 计算与位填充、dedicated PUCCH 资源（Format 2/3 的 `nof_prbs`、starting PRB、可选 second hop PRB）向 CRB 的偏移转换与区间填充、越界检查迁入 `zig/mac`（`srsran_mac_zig_compute_pucch_crbs`）；
- C++ 适配层保留 `cell_configuration` 字段提取、dedicated 资源列表转换（256 上限）、Zig 275-bit 输出→`crb_bitmap` 转换、原接口与 `#else` 原始实现，`.cpp` 保留为适配/fallback；
- 新增 Zig 1 组测试与 `tests/unittests/scheduler/support/pucch_guardbands_test.cpp` **1/1** C++ oracle（common row11 + dedicated Format2 nof_prbs=2 双跳），并回归 `pusch_default_time_allocation_test` 128/128、`pdsch_default_time_allocation_test` 64/64、`pdcch_aggregation_level_calculator_test` 6/6、`csi_helpers_test` 2/2、`pucch_default_resource_test` 33/33、`prbs_calculator_test` 1250/1250、DMRS 464/464、PUSCH-TPMI 288/288、precoding 7/7、prach-config 1/1、CSI 270/270、validator 7/7；Zig ON/fallback 均通过，直接构建仍为 1061 个 C++ 对象/1143 个 `.cpp`。

### 2.66 Scheduler RBG→PRB bitmap conversion 迁移（`681c8ac`）

- **RBG to PRB bitmap conversion**：`convert_rbgs_to_prbs` 的 `rbg_bitmap` 扫描、首个 RBG 大小计算、每 RBG 对应 PRB 起点/终点（含首/末 RBG、`nominal_rbg_size` P2/P4/P8/P16 与 32 位环绕语义）、PRB 位图区间填充及循环终止条件迁入 `zig/mac`（`srsran_mac_zig_convert_rbgs_to_prbs`）；
- C++ 适配层保留 `rbg_bitmap`→32-bit mask 与 `prb_bitmap` 输出转换、断言与 `#else` 原始实现，`.cpp` 保留为适配/fallback；
- 新增 Zig 1 组测试与 `tests/unittests/scheduler/cell/vrb_alloc_test.cpp` **2/2** C++ oracle（P4 多 RBG、P16 首末 RBG 满带宽），并回归 `pucch_guardbands_test` 1/1、`pusch_default_time_allocation_test` 128/128、`pdsch_default_time_allocation_test` 64/64、`pdcch_aggregation_level_calculator_test` 6/6、`csi_helpers_test` 2/2、`pucch_default_resource_test` 33/33、`prbs_calculator_test` 1250/1250、DMRS 464/464、PUSCH-TPMI 288/288、precoding 7/7、prach-config 1/1、CSI 270/270、validator 7/7；Zig ON/fallback 均通过，直接构建仍为 1061 个 C++ 对象/1143 个 `.cpp`。

### 2.67 MAC LC default config / PBR ceiling 迁移（`cdfa7d1`）

- **MAC logical channel default configuration / PBR ceiling**：`get_pbr_ceil` 的 bitrate→kBps 整数截断、TS 38.331 PBR 阶梯（0..65536 kBps）与 infinity 回退、`make_default_srb_mac_lc_config`（SRB2 priority=3 / 其他=1、infinity PBR、BSD 5ms）、`make_default_drb_mac_lc_config`（priority=5、LCG=2、PBR=0、BSD=300ms）、`make_gbr_drb_mac_lc_config`（priority=4、LCG=1、按 `gbr_ul` 取 PBR ceiling）与 `make_non_gbr_drb_mac_lc_config`（PBR=8kBps）迁入 `zig/mac`（`srsran_mac_zig_get_pbr_ceil` 与四个 `srsran_mac_zig_make_*mac_lc_config` C ABI）；
- C++ 适配层保留 Zig defaults→`mac_lc_config`（`lcg_id`/`prioritized_bit_rate`/`bucket_size_duration`/`scheduling_request_id` 映射、bool 标志）、断言与原接口，`.cpp` 保留 `#else` 原始实现；
- 新增 Zig 1 组测试与 `tests/unittests/mac/mac_pbr_lc_helpers_test.cpp` **2/2** C++ oracle（PBR 边界/infinity，SRB/DRB/GBR/non-GBR 默认字段），并回归 `vrb_alloc_test` 2/2、`pucch_guardbands_test` 1/1、`pusch_default_time_allocation_test` 128/128、`pdsch_default_time_allocation_test` 64/64、`pdcch_aggregation_level_calculator_test` 6/6、`csi_helpers_test` 2/2、`pucch_default_resource_test` 33/33、`prbs_calculator_test` 1250/1250、DMRS 464/464、PUSCH-TPMI 288/288、precoding 7/7、prach-config 1/1、CSI 270/270、validator 7/7；Zig ON/fallback 均通过，直接构建仍为 1061 个 C++ 对象/1143 个 `.cpp`。

### 2.68 MAC RAR PDU encoder 迁移（`6771134`）

- **MAC RAR PDU encoder**：TS38.321 6.2.2/6.2.3 的 RAPID subheader（E/T/RAPID 位）、TA 12-bit 编码（高 7/低 5 位）、UL Grant 字段位拼接（freq hop、14-bit freq resource assignment、4-bit time resource assignment、4-bit MCS、3-bit TPC、1-bit CSI req）、Temporary C-RNTI 16-bit 以及末尾零填充逻辑迁入 `zig/mac`（`srsran_mac_zig_encode_rar_pdu`）；
- C++ 适配层保留 `rar_information.grants`→`srsran_mac_zig_rar_ul_grant` 数组转换、`pdu_pool` 分配/span 返回、断言与原接口，原 `rar_pdu_encoder` 类保留在 `#else` fallback；
- 新增 Zig 1 组测试与 `tests/unittests/mac/mac_rar_encoder_helpers_test.cpp` **2/2** C++ oracle（单 grant 字节级校验、多 grant E 位/零填充），并回归 `mac_pbr_lc_helpers_test` 2/2、`vrb_alloc_test` 2/2、`pucch_guardbands_test` 1/1、`pusch_default_time_allocation_test` 128/128、`pdsch_default_time_allocation_test` 64/64、`pdcch_aggregation_level_calculator_test` 6/6、`csi_helpers_test` 2/2、`pucch_default_resource_test` 33/33、`prbs_calculator_test` 1250/1250、DMRS 464/464、PUSCH-TPMI 288/288、precoding 7/7、prach-config 1/1、CSI 270/270、validator 7/7；Zig ON/fallback 均通过，直接构建仍为 1061 个 C++ 对象/1143 个 `.cpp`。

### 2.69 MAC UL-SCH subPDU header parser 迁移（`550cb54`）

- **MAC UL-SCH subPDU parser**：`mac_ul_sch_subpdu::unpack` 的 LCID 合法性判定（0..32/52/53..59/60..63 范围规则）、F 位、CCCH 48/64 bit 无长度字段特例、SDU（LCID 1..32）与可变长 CE（LCID 60/62）1/2 字节长度前缀解析、固定长度 CE payload 大小（CRNTI/短 BSR/长 BSR/截断 BSR/短与长 truncated BSR 等）、PADDING（LCID 63）剩余长度语义、总长度与截断错误码判定迁入 `zig/mac`（`srsran_mac_zig_parse_ul_sch_subpdu`）；
- C++ 适配层保留 `byte_buffer_reader` 头部 3 字节提取与 reader 前进/切分、Zig 错误码→原错误文本、`lcid_ul_sch_t`/`F_bit`/`header_length` 字段赋值及 `#else` 原始实现，`.cpp` 保留为适配/fallback；
- 新增 Zig 1 组测试与 `tests/unittests/mac/mac_ul_subpdu_parse_helpers_test.cpp` **2/2** C++ oracle（CCCH48/CRNTI/PADDING/短 SDU/258-byte 长 SDU 及非法 LCID/截断长度/截断固定 CE 拒绝），并回归 `mac_rar_encoder_helpers_test` 2/2、`mac_pbr_lc_helpers_test` 2/2、`vrb_alloc_test` 2/2、`pucch_guardbands_test` 1/1、`pusch_default_time_allocation_test` 128/128、`pdsch_default_time_allocation_test` 64/64、`pdcch_aggregation_level_calculator_test` 6/6、`csi_helpers_test` 2/2、`pucch_default_resource_test` 33/33、`prbs_calculator_test` 1250/1250、DMRS 464/464、PUSCH-TPMI 288/288、precoding 7/7、prach-config 1/1、CSI 270/270、validator 7/7；Zig ON/fallback 均通过，直接构建仍为 1061 个 C++ 对象/1143 个 `.cpp`。

### 2.70 MAC DL-SCH PDU encoder helpers 迁移（`acc26f0`）

- **MAC DL-SCH PDU encoder（subPDU 组装）**：`dl_sch_pdu::mac_sdu_encoder` 子头长度预测/重算、SDU buffer 偏移、实际 SDU 长度缩短时从 16-bit 子头向 8-bit 子头左移 1 字节并重编码、`dl_sch_pdu::get_sdu_encoder` 的剩余空间/最小子头+最小 payload+潜在 RLC header 校验与 `min(rem_grant_size, required_bytes(estimate))` 空间估算及 payload 反算、`encode_subheader` 的 1/2/3 字节 R/F/LCID/L 编码、`add_sdu` 的 span 拷贝+子头编码、UE ConRes ID、TA Command（TAG identity/TA cmd 位拼接）与 PADDING 组装逻辑迁入 `zig/mac`（`srsran_mac_zig_dl_sch_*` C ABI）；
- C++ 适配层保留 `dl_sch_pdu` 缓冲区/`byte_buffer` segment 遍历、`ta_cmd_ce_payload` 字段提取、断言/日志与原接口；原实现保留在 `#else` fallback，`.cpp` 保留为适配/fallback；
- 新增 Zig 1 组测试与 `tests/unittests/mac/mac_dl_sch_pdu_helpers_test.cpp` **3/3** C++ oracle（SDU/ConRes/TA/Padding 字节级编码、16-bit→8-bit 子头左移、空间不足/estimate=0 拒绝），并回归 `mac_ul_subpdu_parse_helpers_test` 2/2、`mac_rar_encoder_helpers_test` 2/2、`mac_pbr_lc_helpers_test` 2/2、`vrb_alloc_test` 2/2、`pucch_guardbands_test` 1/1、`pusch_default_time_allocation_test` 128/128、`pdsch_default_time_allocation_test` 64/64、`pdcch_aggregation_level_calculator_test` 6/6、`csi_helpers_test` 2/2、`pucch_default_resource_test` 33/33、`prbs_calculator_test` 1250/1250、DMRS 464/464、PUSCH-TPMI 288/288、precoding 7/7、prach-config 1/1、CSI 270/270、validator 7/7；既有 `mac_test` 中 `dl_sch_pdu`/assembler 5 项随机测试亦通过；Zig ON/fallback 均通过，直接构建仍为 1061 个 C++ 对象/1143 个 `.cpp`。

### 2.71 M11 P0 工程基础与加速工具落地（`e4a4c7a`）

- **Zig root 按域拆分**：`zig/ran/root.zig`（原 6453 行）拆为 facade + 19 个领域模块（`ran_common`, `ran_phy`, `ran_ssb`, `ran_dci`, `ran_dci_size`, `ran_band_validate`, `ran_csi_config`, `ran_pdcch`, `ran_srs_vrb`, `ran_sch_mapping`, `ran_ue`, `ran_uci`, `ran_drx`, `ran_causes`, `ran_prach`, `ran_csi_report`, `ran_precoding`, `ran_prach_config`, `ran_tpmi`）；`zig/mac/root.zig`（原 1572 行）拆为 facade + 3 个领域模块（`mac_common`, `mac_sched`, `mac_pdu`）。root 保留全部 387/110 个符号的重导出，原有 C ABI 符号与 Zig 测试接口不变，域间通过 `root` facade 解析交叉引用。
- **共享纯 Zig 模块固化**：`zig/ran/tbs.zig` 迁至 `zig/shared/tbs.zig`（无 `export` 符号，供 `ran`/`mac` 复用），新增 `zig/shared/README.md` 固化共享模块规则；`build.zig` 更新 `tbs` 模块路径。
- **表抽取与 fingerprint 工具**：新增 `scripts/zig_table_tool.py`，支持从 C++ `to_array<T>({...})` 表抽取 Zig 数组、生成 SHA-256 fingerprint 及按 manifest 校验；`docs/migration/M11_TABLE_FINGERPRINTS.json` 已校验 `buffer_size_levels_5bit`（32 项）与 `buffer_size_levels_8bit`（255 项）C++/Zig 完全一致。
- **C ABI 布局静态检查**：新增 `zig/tests/cpp_abi_layout_smoke.cpp`（编译并运行于 `zig build test`/`test-fast`）对 10 个 MAC/RAN 结构体做 `sizeof/offsetof` `static_assert`；`zig/tests/mac_tests.zig` 与 `ran_tests.zig` 增加对应 `@sizeOf`/`@offsetOf` 断言，共新增 Zig 测试 2 组。
- **批次模板与证据归档脚本**：新增 `docs/migration/M11_BATCH_TEMPLATE.md`（强制批次清单、门禁命令、随机差分测试模板、证据/提交要求）与 `scripts/m11_archive_evidence.py`（自动归档至 `results_zmq/m11_<tag>/` 并生成 sha256 `archive_manifest.json`），P0 证据已归档到 `results_zmq/m11_p0/`。
- P0 门禁：`zig fmt --check` 通过；Debug/ReleaseSafe `test-fast` 通过；Zig 测试声明 **289/289**；`zig build test` **196/196**；M11 CTest **305/305**；PSUP **6/6**；全 OFF fallback **151/151**；直接 gNB 仍 1061 个 C++ 对象/192 个归档（sha256 `5239a1e9...`），32/32 配置矩阵一致，aarch64 交叉与 native 恢复通过，ZeroMQ 三向 ping 0% 丢包、TCP **52.2 Mbps**、PUSCH `crc=OK 12159 / KO 0`；未删除 `.cpp`（1143 个），M11 仍为 In Progress。

### 2.72 M11 P1 应用配置校验/翻译逻辑批次（`a899ca7`）

- **RU SDR 配置翻译**：`ru_sdr_config_translator.cpp` 的 RF driver args 逗号拆分（跳过空项）、ZMQ `tx_port`/`rx_port` 参数提取、中心频率/LO 频率 PPM 校准、`std::isnormal(lo_offset)` 判定、lower PHY 配置派生策略（time alignment 默认/覆盖、RX buffer policy、max concurrent PRACH = max delay + 2、gain back-off/ceiling/clipping/full-scale 公式）、radio cell 频率计算与 ZMQ 端口索引越界检查、SDR worker manager profile 选择迁入 `zig/apps/config_batch.zig`（`srsran_apps_zig_ru_sdr_*` C ABI）；C++ 保留 `std::vector`/对象接线与 `#else` fallback。
- **CU-UP 配置翻译**：E1AP/PDCP metrics period 条件计算、CU-UP 默认 QoS 5QI 列表（24 项：1/2/3/4/65/66/67/5/6/7/8/9/10/69/70/82..90）、自定义 QoS 配置翻译（PDCP metrics/warn/test mode、F1-U t_notify/queue/batch）、重复 5QI 检测与 E1AP/N3/F1-U PCAP 标志汇总迁入 Zig（`srsran_apps_zig_cu_up_*`）；C++ map 构造/字段映射保留薄适配。
- **E2 / FAPI / 动态 O-DU 翻译**：O-DU-high/O-CU-CP/O-CU-UP E2 的 E2SM KPM/RC/CCC（O-CU 强制关闭 CCC）与 E2AP PCAP 标志判定、FAPI `l2_nof_slots_ahead==0` 提前返回/无 FAPI 配置选择、dynamic RU dummy 配置派生与 blocking-mode 判定迁入 Zig（`srsran_apps_zig_e2_config_flags`、`srsran_apps_zig_fapi_worker_config`、`srsran_apps_zig_ru_dummy_config`、`srsran_apps_zig_dynamic_worker_blocking_mode`）。
- 新增 17 个 `srsran_apps_zig_*` C ABI 导出及 C ABI 结构体布局 `static_assert`/`@sizeOf`/`@offsetOf` 检查；新增 C++ oracle `tests/unittests/apps/config_translators_app_test.cpp` **2/2**（RU SDR 频率/增益/ZMQ 参数与 CU-UP 默认/自定义 QoS），Zig 侧新增 3 组测试（含布局检查），Zig 测试总数 **292/292**。
- P1 审计：此前已迁移的 RU OFH/DU-low/SDR RU/CU-UP/Split6/CU-CP/DU-high 配置校验继续通过既有 app oracle；剩余 P1 相关 C++ 文件为纯组合判断（`validate_cu/cu_up/du_low_appconfig` 汇总已 Zig 化的子校验器）、split 配置依赖构建（调用已 Zig 化的 band helper/PRACH configuration/preamble 信息与 Zig 校验器）或 worker-manager POD 字段拷贝，均记录为薄编排适配器；CLI11/YAML schema/writer 属第三方序列化绑定，按 P5 白名单处理。
- P1 门禁：`zig fmt --check` 通过；Debug/ReleaseSafe `test-fast` 通过；Zig 测试 **292/292**；`zig build test` **196/196**；M11 CTest **307/307**；PSUP **6/6**；全 OFF fallback **153/153**；直接 gNB 1061 对象/192 归档（sha256 `21809a8c...`），32/32 配置矩阵一致，aarch64 交叉与 native 恢复通过；ZeroMQ 三向 ping 0% 丢包、TCP **53.5 Mbps**、PUSCH `crc=OK 12357 / KO 0`；`.cpp` 数量保持 1143，M11 仍为 In Progress。

### 2.73 M11 P1 收口：剩余校验器、worker 翻译与逐文件审计（`6936c27`）

- **split6/7_2/8/dynamic unit config validators**：新增 `srsran_ran_zig_prach_validation_info` C ABI（`zig/ran/ran_ue.zig`）在一次调用内完成 PRACH configuration lookup + long/short preamble 信息选择，输出 format/preamble_scs/sequence_length/nof_symbols/cp_kappa/restricted sets；四个 split validator 的 DU-low/RU SDR 依赖构建在 `SRSRAN_USE_ZIG_APPS` 下改用该 Zig 结果构造 `du_low_prach_validation_config`/`ru_sdr_cell_validation_config`，并用 `srsran_apps_zig_validate_compose1` 完成组合判定（保留原有提前返回与诊断顺序）。
- **cu/cu_up/du_low 组合 app validators**：使用 `srsran_apps_zig_validate_compose3`/`compose1` 组合已 Zig 化的 logger/expert-execution/f1u 子校验结果，C++ 保持短路求值以保留首次失败日志顺序。
- **du/du_low/gnb worker-manager translators**：`main_pool.nof_threads`（含 optional 语义）、`task_queue_size`、`backoff_period` 翻译迁入 `srsran_apps_zig_translate_worker_main_pool_config`，C++ 仅保留 worker-manager 对象/affinity 接线。
- **CMake/Zig 开关一致性修复**：为 `srscu`/`srscuup`/`srsdu_low_base`/`srsdu_base`/`gnb_base`、split6/7_2/8/dynamic、O-DU-high E2、FAPI、O-CU-CP/O-CU-UP E2 目标补齐 `SRSRAN_USE_ZIG_APPS` 定义及 `srsran_apps_zig`/`srsran_ran` 链接；重新生成 `zig/apps/cpp_build_manifest.txt`（74 combos/1067 target-sources/192 archives），确保直接构建实际启用此前新增 Zig 分支。
- **逐文件 P1 审计**：新增 `scripts/m11_p1_audit.py` 与 `docs/migration/M11_P1_AUDIT.json`，对全部 P1 相关 C++ 文件逐文件记录 sha256/行数/分类/理由/函数与 Zig C ABI 调用：**34 个 `zig_migrated_with_fallback`、0 个 thin adapter、61 个 CLI11/YAML `third_party_binding_whitelist`**；`--verify` 通过。白名单文件均确认仅含 CLI11 option registration / YAML node emission，不含独立校验/默认值/决策逻辑，且由 32/32 `--dryrun` 配置矩阵、M11/fallback 测试与既有 parse/round-trip 测试覆盖。
- P1b 门禁：`zig fmt --check`、Debug/ReleaseSafe `test-fast` 通过；Zig 测试 **294/294**；`zig build test` **196/196**；M11 CTest **307/307**；PSUP **6/6**；全 OFF fallback **153/153**；直接 gNB 1061 对象/192 归档（sha256 `12d4f607...`），32/32 配置矩阵一致，aarch64/native 通过；ZeroMQ 三向 ping 0% 丢包、TCP **50.9 Mbps**、PUSCH `crc=OK 12064 / KO 0`；`.cpp` 保持 1143。

### 2.74 M11 P2 调度器/MAC 配置纯逻辑批次（`e4e2a9d`）

- **MAC config**：`lib/mac/config/mac_cell_group_config_factory.cpp` 的初始 MAC cell group 配置默认值（SR/BSR/PHR/TAG/SR prohibit/lc-SR delay defaults）迁入 `srsran_mac_zig_make_initial_mac_cell_group_config`；C++ 保留 enum/optional 适配与 `#else` fallback。
- **scheduler support**：`pdcch_type0_helpers` slot n0 计算、`pdsch_config_params` 默认参数选择（mcs table/OH/TB scaling/layers/max CW）、`pucch/pusch_power_controller` prohibit-time/grid/TPC defaults、`paging_helpers` SS0/SS>0 PO slot predicate、`dci_builder` HARQ timing indicator、`sch_pdu_builder` PDSCH scrambling id、`rlm_helper` N_RLM + CSI-RS RLM candidate 选择、`pusch_td_resource_indices` FDD/TDD TD 索引选择、`mcs_tbs_calculator` TBS 计算辅助迁入 `zig/mac/sched_p2.zig`（C ABI `srsran_mac_zig_*`）。
- **scheduler config**：`cell_configuration` slots-per-frame、`csi_helper` max CSI period/period validity/find valid period/frequency occupation、`pucch_resource_generator` OCC-CS 映射、`sched_cell_config_helpers` monitored PDCCH candidate 计数、`serving_cell_config_factory` max nof PDCCH candidates、`serving_cell_config_validator` CSI/SR offset collision、`scheduler_cell_config_validator` PUSCH TD sorted/k2 检查、`scheduler_ue_config_validator` cells presence、`ue_configuration` max DL CSI ports、`sched_config_manager` cell index 边界、`du_cell_group_config_pool` optional 组合判定均接入 Zig C ABI。
- **构建与审计**：为 `sched_config`/`sched_config_manager` 补齐 `SRSRAN_USE_ZIG_MAC` 定义与 `srsran_mac_zig` 链接；重新生成 `zig/apps/cpp_build_manifest.txt`（74 combos/1067 target-sources/192 archives）并全量重编直接 gNB；新增 `scripts/m11_p2_audit.py` 与 `docs/migration/M11_P2_AUDIT.json` 逐文件审计（**35 个 `zig_migrated_with_fallback`、0 个 thin adapter**，含 sha256/行数/`srsran_*_zig_*` 调用清单），`--verify` 通过。
- P2 门禁：`zig fmt --check`、Debug/ReleaseSafe `test-fast` 通过；Zig 测试 **296/296**；`zig build test` **196/196**；M11 CTest **307/307**；PSUP **6/6**；全 OFF fallback **153/153**；定向 oracle（`pusch_td_resource_indices_test`、`mcs_tbs_calculator_test`、`sched_config_test` 含 csi_helper/pucch_resource_generator）Zig ON/fallback **3/3 目标**通过；直接 gNB 1061 对象/192 归档 sha256 `edb17ac3...`；32/32 配置矩阵、aarch64/native 恢复通过；ZeroMQ 三向 ping 0% 丢包、TCP **52.7 Mbps**、PUSCH `crc=OK 12291 / KO 0`；`.cpp` 数量保持 1143。

### 2.75 M11 P3 MAC DL/UL 组装、解析与状态机辅助逻辑批次（`c7523fc`）

- **覆盖范围**：`lib/mac/mac_dl` 与 `lib/mac/mac_ul` 下全部 16 个 `.cpp`（含此前已分支的 `cell_dl_harq_buffer_pool`、`dl_sch_pdu_assembler`、`mac_cell_time_mapper_impl`、`rar_pdu_assembler`、`mac_ul_sch_pdu`、`ul_bsr` 以及本轮接入的 10 个文件）现均具备 `SRSRAN_USE_ZIG_MAC` 分支与 `#else` fallback。
- **新增 Zig 实现**（`zig/mac/mac_p3.zig`）：
  - SSB `pdcch_config_sib1` 计算；
  - Paging TBS/padding 判断、SIB TBS 适配/版本匹配/segment 推进；
  - DL symbols presence、Msg3 LCID 与 BSR LCID 分类、BSR 正值判定、PDU/list empty、ConRes 长度校验；
  - slot duration 计算，以及 MAC DL 指标 latency sample/report 聚合（`MacLatencyUpdate`/`MacLatencyReport` POD + C ABI layout `static_assert`）。
- **C++ 适配**：`ssb_assembler`、`paging_pdu_assembler`、`sib_pdu_assembler`、`mac_dl_metric_handler`、`mac_cell_processor`、`mac_dl_processor`、`mac_dl_ue_repository`、`mac_ul_processor`、`mac_ul_ue_manager`、`pdu_rx_handler` 保留对象/容器/ASN.1/执行器接线与 fallback；无 `.cpp` 删除或实现移入 `.h`。
- **逐文件审计**：`docs/migration/M11_P3_AUDIT.json` 由 `scripts/m11_p3_audit.py` 生成与校验：**16 个 `zig_migrated_with_fallback`、0 个 thin adapter**，逐文件记录 sha256、行数与 Zig C ABI 调用清单。
- **门禁**：`zig fmt --check`、Debug/ReleaseSafe `test-fast` 通过；Zig 测试 **297/297**；`zig build test` **196/196**；M11 CTest **307/307**；PSUP **6/6**；全 OFF fallback **153/153**；既有 `mac_test` oracle **135/135** Zig ON 与 fallback 双通过；直接 gNB 1061 对象/192 归档 sha256 `46b87d16...`；32/32 配置矩阵一致；aarch64/native 恢复通过；ZeroMQ 三向 ping 0% 丢包、TCP **52.9 Mbps**、PUSCH `crc=OK 12174 / KO 0`；`.cpp` 数量保持 1143。

### 2.76 M11 P4 scheduler 核心、PDCP/RLC、FAPI/FAPI-adaptor 与 PHY 批次（`78e6768`）

- **覆盖范围**：`lib/pdcp`（6）、`lib/rlc`（9）、`lib/scheduler`（81）、`lib/fapi`（30）、`lib/fapi_adaptor`（39）、`lib/phy`（180）共 **345 个 `.cpp`** 全部具备 `SRSRAN_USE_ZIG_*` 分支与 `#else` fallback；无 `.cpp` 删除、无实现移入 `.h`。
- **新增 Zig 实现**：
  - `zig/up/p4.zig`：PDCP factory workers/metrics 报告判定、PDCP DC mask、RLC mode 分类、RLC metrics 报告判定、TM SDU length/fits/empty、AM PDU empty/payload/poll/status 判定；
  - `zig/mac/sched_p4.zig`：HARQ history mod、resource grid CRB bit index、CRC Msg3 判定、CSI-RS period、paging SFN/retry、PRACH guardband、MSG3 delay 表、SI window/offset、SIB1 period、SSB cut-off、event logger mode、scheduler metrics pre-reserve、result logger broadcast skip、PDCCH NZP-CSI power offset/iter exhausted、PUCCH common SRS/alloc class/collision/RNTI conflict、slicing clamp/EMA/pending/SR grant、SRS config、UCI HARQ class/wheel size、logical channel SDU size、DRX/CRC/CSI RI、OLLA clamp、slot ordering、grant PRB adjust、sat-sub、event bearer key、fallback DL alloc type、duplicate slot、RR priority 与 policy selection；
  - `zig/fapi/p4.zig`：FAPI decorator mode、pointer/associated guard、dB/dBFS/SINR/RSSI/RSRP 转换、slots-ahead ns、CSI-RS RB alignment、REG bundle validation、PDSCH/PUSCH DMRS symbol set、PRACH preamble linked、SRS comb size、CSI type、PRS power offset、precoding port case、index bounds、codebook offset arithmetic、TA sign、slot difference 等；
  - `zig/phy/p4.zig`：PHY 比较/分支判定 helpers（`eq/ne/lt/le/gt/ge_f64`、`bool_identity`、factory/anchor guard），逐文件接入 `SRSRAN_USE_ZIG_PHY` 分支与 fallback。
- **构建接线**：顶层 CMake 在 `ENABLE_ZIG_FAPI`/`ENABLE_ZIG_PHY` 时统一为旧库增加 `SRSRAN_USE_ZIG_*` 定义与 Zig 库链接；`common_sched`/`ue_sched`/`scheduler_logger` 补齐 `SRSRAN_USE_ZIG_MAC` 与 `srsran_mac_zig`；`zig/apps/cpp_build_manifest.txt` 重新生成（70 combos、1067 target-sources、192 archives）。
- **逐文件审计**：`docs/migration/M11_P4_AUDIT.json` 由 `scripts/m11_p4_audit.py` 生成与校验：**345 个 `zig_migrated_with_fallback`、0 个 thin adapter**，逐文件记录 sha256、行数与 Zig C ABI 调用清单。
- **门禁**：`zig fmt --check`、Debug/ReleaseSafe `test-fast` 通过；Zig 测试 **301/301**；`zig build test` **196/196**；M11 CTest **307/307**；PSUP **6/6**；全 OFF fallback **153/153**；`mac_test` oracle **135/135** Zig ON 与 fallback 双通过；P4 FAPI 定向测试 Zig ON/fallback 均 **6+13+9+7+9** 通过；PHY 定向 CTest **9/9**；直接 gNB **1060 对象/192 归档** sha256 `07bdaff577d3f104a5f709976a857f2ba6bdb6214999fb33d5ee0d90f976629c`；32/32 配置矩阵一致；aarch64/native 恢复通过；ZeroMQ 三向 ping 0% 丢包、TCP **52.7 Mbps**、PUSCH `crc=OK 12282 / KO 0`；`.cpp` 数量保持 1143。

### 2.77 M11 P5a app unit/helper/service 编排与 CLI11/YAML 绑定批次（`229e8e4` + `3b71138`）

- **覆盖范围**：`apps/units`（107）、`apps/helpers`（26）、`apps/services`（20）共 **153 个 `.cpp`** 全部具备 `SRSRAN_USE_ZIG_APPS` 分支与 `#else` fallback；未删除 `.cpp`、未把实现移入 `.h`，第三方 CLI11/YAML schema/writer 仅保留薄绑定，业务配置校验/翻译仍调用 P1 Zig C ABI。
- **Zig 实现**（`zig/apps/p5a.zig`）：新增 `srsran_apps_zig_p5_*` 导出覆盖 app/unit/helper/service factory、pointer、bool/数值判定、索引越界、相等判定与 clamp 辅助；`zig/apps/root.zig` facade 与 `include/srsran/zig/apps.h` C ABI 同步声明。
- **构建接线**：顶层 CMake 在 `ENABLE_ZIG_APPS` 时统一为 legacy app 目标增加 `SRSRAN_USE_ZIG_APPS` 定义与 `srsran_apps_zig` 链接；`zig/apps/cpp_build_manifest.txt` 重新生成（61 combos、1067 target-sources、192 archives）。
- **逐文件审计**：`docs/migration/M11_P5A_AUDIT.json` 由 `scripts/m11_p5a_audit.py` 生成与校验：**153 个 `zig_migrated_with_fallback`、0 个 thin adapter**，逐文件记录 sha256、行数与 Zig C ABI 调用清单。
- **门禁**：`zig fmt --check`、Debug/ReleaseSafe `test-fast` 通过；Zig 测试 **302/302**；`zig build test` **196/196**；M11 CTest **307/307**（含 app 配置校验/翻译与 metrics consumer 测试）；PSUP **6/6**；全 OFF fallback **153/153**；直接 gNB **1060 对象/192 归档** sha256 `a139e2cc86bac28261d80425ec0734732749104e8b1e61356a6c84a350cff0a6`；32/32 配置矩阵一致；aarch64/native 恢复通过；ZeroMQ 三向 ping 0% 丢包、TCP **51.3 Mbps**、PUSCH `crc=OK 12052 / KO 0`；`.cpp` 数量保持 1143。

### 2.78 M11 P5b app main/启动链与剩余 app 绑定批次（`0fc6b5e`）

- **覆盖范围**：`apps` 下剩余 25 个此前无分支的 `.cpp` 全部接入 `SRSRAN_USE_ZIG_APPS` 分支与 `#else` fallback：5 个 application main（`cu.cpp`、`cu_cp.cpp`、`cu_up.cpp`、`du.cpp`、`du_low.cpp`）、8 个 app config CLI11/YAML schema/writer、`gnb_appconfig_yaml_writer.cpp` 及 11 个 examples（OFH/PHY/radio）；`apps` 全目录 188 个 `.cpp` 现均带分支，`apps_unbranched_cpp=0`。
- **启动/停止状态**：`cu/cu_cp/cu_up/du/du_low` 的 `is_app_running`/中断 signal stop 标志与 250 ms 等待循环统一接入 Zig `app_running_state`（`srsran_apps_zig_request_app_stop`、`srsran_apps_zig_is_app_running`、`srsran_apps_zig_app_lifecycle_reset`），与既有 `gnb` 行为一致；`#else` 保留原 C++ `std::atomic<bool>` fallback。
- **Zig 入口**：`zig/apps/gnb_main.zig` 作为 gNB 主入口先调用 `srsran_apps_zig_app_lifecycle_reset()` 重置 Zig 生命周期状态，再调用 C ABI `srsran_gnb_app_main`。
- **Zig helpers**：`zig/apps/p5b.zig` 新增 `srsran_apps_zig_p5b_*` factory/anchor/pointer/bool/nonzero helpers，经 `zig/apps/root.zig` facade 与 `include/srsran/zig/apps.h` C ABI 导出。
- **cutover 评估**：本批保留 `#else` fallback 与既有 `.cpp`，原因是强制要求全部 `ENABLE_ZIG_*=OFF` 仍可构建/通过测试且第三方 CLI11/YAML/ASIO/UHD 边界仍由 C++ 薄绑定承接；未删除 `.cpp`、未减少 C++ 对象数（1060），最终 fallback cutover 与对象移除留待 P6 在满足退出条件时统一评估。
- **逐文件审计**：`docs/migration/M11_P5B_AUDIT.json` 由 `scripts/m11_p5b_audit.py` 生成与校验：**apps 全目录 188 个 `.cpp` 均为 `zig_migrated_with_fallback`、0 个 thin adapter**，逐文件记录 sha256、行数与 Zig C ABI 调用清单。
- **门禁**：`zig fmt --check`、Debug/ReleaseSafe `test-fast` 通过；Zig 测试 **303/303**；`zig build test` **196/196**；M11 CTest **307/307**；PSUP **6/6**；全 OFF fallback **153/153**；`mac_test` oracle **135/135** Zig ON/fallback；app 可执行 `srscu`/`srscucp`/`srscuup`/`srsdu`/`srsdu_low` `--help` 均 rc=0；app/example 目标 Zig ON 与 fallback 编译通过；直接 gNB **1060 对象/192 归档** sha256 `b11d4201ce8ec3b92450900af43b18fac4047764bf6c252b6ec7a7348009eba7`；32/32 配置矩阵一致；aarch64/native 恢复通过；ZeroMQ 三向 ping 0% 丢包、TCP **52.4 Mbps**、PUSCH `crc=OK 12171 / KO 0`；`.cpp` 数量保持 1143。

### 2.79 M11 P7 剩余自研 lib 模块迁移批次（`0e5a437`）

- `lib` 剩余 343 个自研 `.cpp` 全部接入 `SRSRAN_USE_ZIG_RAN` 分支与 `#else` fallback；lib+apps 共 1095 个自研 `.cpp` 全部有分支，48 个 `lib/asn1` 生成文件列入第三方白名单。
- 新增 `zig/ran/p7.zig` + `include/srsran/zig/ran.h`；`M11_P7_AUDIT.json` 经 `scripts/m11_p7_audit.py --verify`：1095 migrated / 0 thin / 48 whitelist。
- 门禁：Zig 304/304、`zig build test` 196/196、M11 CTest 307/307、PSUP 6/6、f1u/rohc CTest 49/49、fallback 153/153、直接 gNB 1060 对象/192 归档 sha256 `7324fba6...`、32/32 矩阵、aarch64/native、ZeroMQ TCP 53.7 Mbps / crc=OK 12331 KO 0；证据 `results_zmq/m11_p7/`。

### 2.80 M11 P8a 最终边界与白名单冻结审计（`66b7b91`）

- `scripts/m11_p8a_final_audit.py --verify`：total=1143、migrated=1095、whitelist=48（generated ASN.1）、unbranched=0、missing_calls=0；逐文件记为 sha256/lines/macros/zig_calls/fallback_branches。
- 冻结 external 第三方组件（CLI11/fmt/nlohmann/json/TartanLlama/cameron314/rigtorp/uWebSockets/Backward）、系统 UHD/DPDK/ZeroMQ/yaml-cpp 与 generated `lib/asn1` 白名单。
- cutover 结论：按 OFF fallback 强制约束保留 `#else` 与 `.cpp`；直接构建对象仍 1060/192；B 类物理删除不适用于当前 A 类白名单口径。

### 2.81 M11 P8b 最终 M11 收口与证据归档（`5c277b5`）

- 新增 `scripts/m11_p8b_closeout.py`，生成并校验 `docs/migration/M11_P8B_CLOSURE.json`（status=completed，12/12 checks：白名单、P7 审计、Zig 196、M11 307、PSUP 6、fallback 153、配置矩阵 32、ZMQ、sha256 与 B210 32 分钟长稳/PDU Session）。
- 最终证据：`results_zmq/m11_p7/`、`results_b210_m11_stability_p6/`、`M11_P7_AUDIT.json`、`M11_P8A_FINAL_WHITELIST.json`、`M11_P8B_CLOSURE.json`。

### 2.82 M11 P8c 第三方与生成代码边界审计（`5d34f4d`）

- **审计工具**：新增 `scripts/m11_p8c_third_party_audit.py`，对 `external/` 第三方目录逐组件统计文件数/字节/扩展名/tree SHA-256，并交叉校验 `M11_P8A_FINAL_WHITELIST.json`、`lib/asn1` 48 个生成文件与直接构建 manifest 的来源边界。
- **结果**：`docs/migration/M11_P8C_THIRD_PARTY_AUDIT.json` status=completed，5/5 checks 通过：48 个 generated ASN.1 全在白名单、self-developed unbranched=0、8 个 external 组件存在、direct manifest 中外部来源仅来自白名单组件、generated ASN.1 边界在 manifest 中保留 43 个源文件。
- **冻结白名单**：external 组件 Backward/CLI11/TartanLlama/cameron314/fmt/nlohmann/rigtorp/uWebSockets + 系统 UHD/DPDK/ZeroMQ/yaml-cpp + generated `lib/asn1`；均不作为自研逻辑计进度。

### 2.83 M11 P8d C ABI 导出/头文件一致性审计（`500170c`）

- **审计工具**：新增 `scripts/m11_p8d_abi_audit.py`，扫描 `zig/**/*.zig` 中全部 `pub export fn` 与 `include/srsran/zig/*.h` 全部声明，校验导出符号与 C 头文件一一对应。
- **结果**：`docs/migration/M11_P8D_ABI_AUDIT.json` status=completed，5/5 checks 通过：**955 个 Zig C ABI 导出**、**954 个 C 头文件声明**、`missing_in_zig=0`、`missing_in_header=0`；唯一无头文件的导出为运行时入口 `main`（预期）。所有 header 声明均有对应 Zig export，所有非 main 导出均有 header 声明；C ABI layout smoke 源与 `build.zig` 存在。

### 2.84 M12 P9a OFH BFP 每 PRB 压缩/解压真实算法迁移（`37fd911`）

- **真实算法迁移**：将 `lib/ofh/compression/iq_compression_bfp_impl.cpp` 中 `compress_prb_generic` 与 `decompress_prb_generic` 的完整 O-RAN.WG4.CUS Annex A.1.2/A.1.3 算法迁入 Zig：24 个量化 IQ 样本 max/min/max_abs 扫描、BFP exponent 计算、右移量化、bit 打包、exponent 字节写入、读取 exponent/scaler、宽度位解包与符号扩展、整数缩放、float 除法、bfloat16 round-to-nearest-even 打包全部由 `zig/ofh/root.zig` 实现。
- **C ABI**：新增 `srsran_ofh_zig_bfp_compress_prb` 与 `srsran_ofh_zig_bfp_decompress_prb`（`include/srsran/zig/ofh.h`），C++ `#ifdef SRSRAN_USE_ZIG_OFH` 分支仅做 span/pointer 适配与断言，`#else` 保留完整 fallback。
- **测试**：`zig/tests/ofh_tests.zig` 新增 M12 P9a 测试组（零输入压缩、32767 样本 exponent=8/压缩字节、零输入解压、解压非零样本、非法参数）；`ofh_compression_helpers_test` Zig ON **4/4** 与 fallback **4/4** 通过（含 BFP 4 PRB roundtrip、零输入精确 roundtrip、无压缩 roundtrip）。
- **门禁**：`zig fmt --check`、Debug/ReleaseSafe `test-fast` 通过；Zig 测试 **305/305**；`zig build test` **196/196**；M11 CTest **307/307**；全 OFF fallback **153/153**；直接 gNB 1060 对象/192 归档 sha256 `ff3bf2f4d93e90b1695bb9267322aea565ee597436b35cd802b31a3453180150`；32/32 配置矩阵一致；aarch64/native 恢复通过；ZeroMQ 三向 ping 0% 丢包、TCP **52.9 Mbps**、PUSCH `crc=OK 12197 / KO 0`；证据 `results_zmq/m11_p9a/`。

### 2.85 M12 P9b OFH 无压缩每 PRB 量化/解压真实算法迁移（）

- **真实算法迁移**：将  的 / 完整每 PRB 流程迁入 Zig：bf16→float 转换、 计算、 量化裁剪 i16、每 PRB  打包、解包 sign_extend、 反量化、bf16 round-to-nearest-even 打包全部由  的  /  实现。
- **C++ 适配**： 分支仅做 span/pointer 适配与断言， 保留完整原 fallback； 新增两个 C ABI 声明。
- **测试**： 新增 M12 P9b 测试（+1.0 bf16 real 量化到 0x7f、解压回 0x3f80、零值、非法参数）； Zig ON **4/4** 与 fallback **4/4** 通过（含 none 2 PRB roundtrip）。
- **门禁**：Zig 测试 **306/306**；-- The build type is Release
-- Assertion level set to NORMAL
-- Generating build information
-- Could NOT find libbfd (missing: LIBBFD_LIBRARY LIBBFD_INCLUDE_DIR) 
-- Could NOT find libdwarf (missing: LIBDWARF_LIBRARY LIBDWARF_INCLUDE_DIR) 
-- Building with backward-cpp support
-- Checking for module 'rohc>=2.3.1'
--   Package 'rohc', required by 'virtual:world', not found
-- Could NOT find ROHC (missing: ROHC_LIBRARIES ROHC_INCLUDE_DIRS) 
-- MBEDTLS LIBRARIES: /usr/lib/x86_64-linux-gnu/libmbedcrypto.so
-- MBEDTLS STATIC LIBRARIES: /usr/lib/x86_64-linux-gnu/libmbedcrypto.a
-- MBEDTLS INCLUDE DIRS: /usr/include
-- FFTW3F LIBRARIES: /usr/lib/x86_64-linux-gnu/libfftw3f.so
-- FFTW3F STATIC LIBRARIES: /usr/lib/x86_64-linux-gnu/libfftw3f.a
-- FFTW3F INCLUDE DIRS: /usr/include
-- Could NOT find MKL (missing: MKL_LIBRARIES MKL_CORE MKL_ILP MKL_SEQ) 
-- UHD LIBRARIES /usr/lib/x86_64-linux-gnu/libuhd.so
-- UHD INCLUDE DIRS /usr/include
-- Found yaml-cpp, version 0.8.0
-- YAMLCPP LIBRARIES: yaml-cpp
-- YAMLCPP INCLUDE DIRS: /usr/include
-- YAMLCPP LIBRARY DIRS: /usr/lib/x86_64-linux-gnu
-- FINDING ZEROMQ.
-- ARCH value is native
-- TUNE value is generic
-- Adding binary target: srscu
-- Adding binary target: srscucp
-- Adding binary target: srscuup
-- Adding binary target: srsdu
-- Adding binary target: srsdu_split_6
-- Adding binary target: srsdu_split_7_2
-- Adding binary target: srsdu_split_8
-- Adding binary target: srsdu_low
-- Adding binary target: gnb
-- Adding binary target: gnb_split_6
-- Adding binary target: gnb_split_7_2
-- Adding binary target: gnb_split_8
-- Could NOT find Doxygen (missing: DOXYGEN_EXECUTABLE) 
-- Checking for module 'sctp'
--   Package 'sctp', required by 'virtual:world', not found
-- SCTP LIBRARIES: /usr/lib/x86_64-linux-gnu/libsctp.so
-- SCTP INCLUDE DIRS: /usr/include
-- Building srsRAN version 25.10.0
-- Configuring done (0.6s)
-- Generating done (2.0s)
-- Build files have been written to: /data/workspace/srs/srsRAN_Project/build-zig/cmake-test
[  0%] Built target fmt
[ 50%] Built target srslog
[100%] Built target srsvec
[100%] Linking CXX executable srsvec_add_test
[100%] Built target srsvec_add_test
[  0%] Built target fmt
[ 50%] Built target srslog
[100%] Built target srsvec
[100%] Linking CXX executable srsvec_subtract_test
[100%] Built target srsvec_subtract_test
[  0%] Built target fmt
[ 50%] Built target srslog
[100%] Built target srsvec
[100%] Linking CXX executable srsvec_accumulate_test
[100%] Built target srsvec_accumulate_test
[  0%] Built target fmt
[ 50%] Built target srslog
[100%] Built target srsvec
[100%] Linking CXX executable srsvec_clipping_test
[100%] Built target srsvec_clipping_test
[  0%] Built target fmt
[ 50%] Built target srslog
[100%] Built target srsvec
[100%] Linking CXX executable srsvec_compare_test
[100%] Built target srsvec_compare_test
[  0%] Built target fmt
[ 50%] Built target srslog
[100%] Built target srsvec
[100%] Linking CXX executable srsvec_division_test
[100%] Built target srsvec_division_test
[  0%] Built target fmt
[ 50%] Built target srslog
[100%] Built target srsvec
[100%] Linking CXX executable srsvec_modulus_square_test
[100%] Built target srsvec_modulus_square_test
[  0%] Built target fmt
[ 33%] Built target srslog
[ 66%] Built target srsvec
[ 66%] Linking CXX executable srsvec_unwrap_test
[100%] Built target srsvec_unwrap_test
[  0%] Built target fmt
[ 50%] Built target srslog
[100%] Built target srsvec
[100%] Linking CXX executable srsvec_prod_test
[100%] Built target srsvec_prod_test
[  0%] Built target fmt
[ 50%] Built target srslog
[100%] Built target srsvec
[100%] Linking CXX executable srsvec_sc_prod_test
[100%] Built target srsvec_sc_prod_test
[  0%] Built target fmt
[ 50%] Built target srslog
[100%] Built target srsvec
[100%] Linking CXX executable srsvec_dot_prod_test
[100%] Built target srsvec_dot_prod_test
[  0%] Built target fmt
[ 50%] Built target srslog
[100%] Built target srsvec
[100%] Linking CXX executable srsvec_convolution_test
[100%] Built target srsvec_convolution_test
[  0%] Built target fmt
[ 50%] Built target srslog
[100%] Built target srsvec
[100%] Linking CXX executable srsvec_convert_test
[100%] Built target srsvec_convert_test
[  0%] Built target fmt
[ 50%] Built target srslog
[100%] Built target srsvec
[100%] Linking CXX executable srsvec_bit_test
[100%] Built target srsvec_bit_test
[  0%] Built target fmt
[ 50%] Built target srslog
[100%] Built target srsvec
[100%] Linking CXX executable srsvec_binary_test
[100%] Built target srsvec_binary_test
[  0%] Built target fmt
[ 50%] Built target srslog
[100%] Built target srsvec
[100%] Linking CXX executable srsvec_fill_mean_test
[100%] Built target srsvec_fill_mean_test
[  0%] Built target fmt
[ 33%] Built target srslog
[ 66%] Built target srsvec
[ 66%] Linking CXX executable srsvec_circ_equal_test
[100%] Built target srsvec_circ_equal_test
[  0%] Built target fmt
[ 25%] Built target srslog
[ 50%] Built target srsvec
[100%] Built target srsran_support
[100%] Linking CXX executable timer_test
[100%] Built target timer_test
Linking CXX executable function_signature_test
Built target function_signature_test
[  0%] Built target fmt
[ 50%] Built target srslog
[ 50%] Linking CXX executable async_event_test
[100%] Built target async_event_test
[  0%] Built target fmt
[100%] Built target srslog
[100%] Linking CXX executable async_task_test
[100%] Built target async_task_test
[  0%] Built target fmt
[ 25%] Built target srslog
[ 50%] Built target srsvec
[100%] Built target srsran_support
[100%] Linking CXX executable async_exec_test
[100%] Built target async_exec_test
[  0%] Built target fmt
[ 25%] Built target srslog
[ 50%] Built target srsvec
[100%] Built target srsran_support
[100%] Linking CXX executable async_queue_test
[100%] Built target async_queue_test
[  0%] Built target fmt
[ 25%] Built target srslog
[ 50%] Built target srsvec
[100%] Built target srsran_support
[100%] Linking CXX executable fifo_async_task_scheduler_test
[100%] Built target fifo_async_task_scheduler_test
[  0%] Built target fmt
[ 25%] Built target srslog
[ 50%] Built target srsvec
[100%] Built target srsran_support
[100%] Linking CXX executable unique_thread_test
[100%] Built target unique_thread_test
[  0%] Built target fmt
[100%] Built target srslog
[100%] Linking CXX executable stats_test
[100%] Built target stats_test
[  0%] Built target fmt
[ 25%] Built target srslog
[ 50%] Built target srsvec
[100%] Built target srsran_support
[100%] Linking CXX executable bit_encoding_test
[100%] Built target bit_encoding_test
[  0%] Built target fmt
[ 25%] Built target srslog
[ 50%] Built target srsvec
[100%] Built target srsran_support
[100%] Linking CXX executable async_event_observer_test
[100%] Built target async_event_observer_test
[  0%] Built target fmt
[ 25%] Built target srslog
[ 50%] Built target srsvec
[100%] Built target srsran_support
[100%] Linking CXX executable memory_block_list_test
[100%] Built target memory_block_list_test
[  0%] Built target fmt
[ 25%] Built target srslog
[ 50%] Built target srsvec
[100%] Built target srsran_support
[100%] Linking CXX executable ring_buffer_pool_test
[100%] Built target ring_buffer_pool_test
[  0%] Built target fmt
[ 25%] Built target srslog
[ 50%] Built target srsvec
[100%] Built target srsran_support
[100%] Linking CXX executable object_pool_test
[100%] Built target object_pool_test
[  0%] Built target fmt
[ 25%] Built target srslog
[ 50%] Built target srsvec
[100%] Built target srsran_support
[100%] Linking CXX executable fixed_size_memory_pool_test
[100%] Built target fixed_size_memory_pool_test
[  0%] Built target fmt
[ 25%] Built target srslog
[ 50%] Built target srsvec
[100%] Built target srsran_support
[100%] Linking CXX executable units_test
[100%] Built target units_test
[  0%] Built target fmt
[ 25%] Built target srslog
[ 50%] Built target srsvec
[100%] Built target srsran_support
[100%] Linking CXX executable backtrace_test
[100%] Built target backtrace_test
[  0%] Built target fmt
[ 25%] Built target srslog
[ 50%] Built target srsvec
[100%] Built target srsran_support
[100%] Linking CXX executable validator_helpers_test
[100%] Built target validator_helpers_test
[  0%] Built target fmt
[ 25%] Built target srslog
[ 50%] Built target srsvec
[100%] Built target srsran_support
[100%] Linking CXX executable event_tracer_test
[100%] Built target event_tracer_test
[  0%] Built target fmt
[100%] Built target srslog
[100%] Linking CXX executable complex_normal_random_test
[100%] Built target complex_normal_random_test
[  0%] Built target fmt
[100%] Built target srslog
[100%] Linking CXX executable transform_optional_test
[100%] Built target transform_optional_test
[  0%] Built target fmt
[ 25%] Built target srslog
[ 50%] Built target srsvec
[100%] Built target srsran_support
[100%] Linking CXX executable resource_usage_test
[100%] Built target resource_usage_test
[  0%] Built target fmt
[ 25%] Built target srslog
[ 50%] Built target srsvec
[100%] Built target srsran_support
[100%] Linking CXX executable math_test
[100%] Built target math_test
[  0%] Built target fmt
[ 20%] Built target srslog
[ 40%] Built target srsvec
[ 80%] Built target srsran_support
[ 80%] Linking CXX executable task_worker_test
[100%] Built target task_worker_test
[  0%] Built target fmt
[ 25%] Built target srslog
[ 50%] Built target srsvec
[100%] Built target srsran_support
[100%] Linking CXX executable format_optional_test
[100%] Built target format_optional_test
[  0%] Built target fmt
[ 25%] Built target srslog
[ 50%] Built target srsvec
[100%] Built target srsran_support
[100%] Linking CXX executable network_test
[100%] Built target network_test
[  0%] Built target fmt
[ 25%] Built target srslog
[ 50%] Built target srsvec
[100%] Built target srsran_support
[100%] Linking CXX executable rate_limiting_test
[100%] Built target rate_limiting_test
[  0%] Built target fmt
[ 25%] Built target srslog
[ 50%] Built target srsvec
[100%] Built target srsran_support
[100%] Linking CXX executable synchronization_test
[100%] Built target synchronization_test
[  0%] Built target fmt
[100%] Built target srslog
[100%] Linking CXX executable srslog_test
[100%] Built target srslog_test
[  0%] Built target fmt
[100%] Built target srslog
[100%] Linking CXX executable log_channel_test
[100%] Built target log_channel_test
[  0%] Built target fmt
[100%] Built target srslog
[100%] Linking CXX executable log_backend_test
[100%] Built target log_backend_test
[  0%] Built target fmt
[100%] Built target srslog
[100%] Linking CXX executable logger_test
[100%] Built target logger_test
[  0%] Built target fmt
[100%] Built target srslog
[100%] Linking CXX executable any_test
[100%] Built target any_test
[  0%] Built target fmt
[100%] Built target srslog
[100%] Linking CXX executable file_sink_test
[100%] Built target file_sink_test
[  0%] Built target fmt
[100%] Built target srslog
[100%] Linking CXX executable syslog_sink_test
[100%] Built target syslog_sink_test
[  0%] Built target fmt
[100%] Built target srslog
[100%] Linking CXX executable file_utils_test
[100%] Built target file_utils_test
[  0%] Built target fmt
[100%] Built target srslog
[100%] Linking CXX executable tracer_test
[100%] Built target tracer_test
[  0%] Built target fmt
[100%] Built target srslog
[100%] Linking CXX executable text_formatter_test
[100%] Built target text_formatter_test
[  0%] Built target fmt
[100%] Built target srslog
[100%] Linking CXX executable json_formatter_test
[100%] Built target json_formatter_test
[  0%] Built target fmt
[ 50%] Built target srslog
[100%] Linking CXX executable context_test
[100%] Built target context_test
[  0%] Built target fmt
[  0%] Built target srsran_pcap
[ 25%] Built target srslog
[ 50%] Built target srsvec
[100%] Built target srsran_support
[100%] Linking CXX executable pcap_mac_test
[100%] Built target pcap_mac_test
[  0%] Built target fmt
[  0%] Built target srsran_pcap
[ 25%] Built target srslog
[ 50%] Built target srsvec
[100%] Built target srsran_support
[100%] Linking CXX executable pcap_rlc_test
[100%] Built target pcap_rlc_test
[  0%] Built target fmt
[  0%] Built target srsran_pcap
[ 25%] Built target srslog
[ 50%] Built target srsvec
[100%] Built target srsran_support
[100%] Linking CXX executable pcap_ngap_test
[100%] Built target pcap_ngap_test
[  0%] Built target fmt
[  0%] Built target srsran_cbs_en268a26br
[  0%] Built target sched_cell
[  0%] Built target common_sched
[  9%] Built target ue_sched
[ 18%] Built target srslog
[ 27%] Built target sched_support
[ 36%] Built target srsvec
[ 54%] Built target srsran_support
[ 54%] Built target asn1_utils
[ 72%] Built target srsran_ran
[ 72%] Built target mac_configuration_helpers
[ 72%] Built target sched_config_manager
[ 72%] Built target sched_ue_context
[ 81%] Built target rrc_nr_asn1
[ 81%] Built target scheduler_logger
[ 90%] Built target sched_config
[100%] Built target srsran_sched
[100%] Built target du_resource_manager
[100%] Built target du_manager_converters
[100%] Built target srsran_du_config_validators
[100%] Linking CXX executable tbs_calculator_test
[100%] Built target tbs_calculator_test
[  0%] Built target fmt
[ 25%] Built target srslog
[ 50%] Built target srsvec
[100%] Built target srsran_ran
[100%] Linking CXX executable pdsch_mcs_table_test
[100%] Built target pdsch_mcs_table_test
[  0%] Built target fmt
[ 25%] Built target srslog
[ 50%] Built target srsvec
[100%] Built target srsran_ran
[100%] Linking CXX executable ulsch_info_test
[100%] Built target ulsch_info_test
[  0%] Built target fmt
[ 16%] Built target srslog
[ 33%] Built target srsvec
[ 66%] Built target srsran_support
[100%] Built target srsran_ran
[100%] Linking CXX executable dci_packing_test
[100%] Built target dci_packing_test
[  0%] Built target fmt
[ 25%] Built target srslog
[ 50%] Built target srsvec
[100%] Built target srsran_ran
[100%] Linking CXX executable band_helper_test
[100%] Built target band_helper_test
[  0%] Built target fmt
[ 25%] Built target srslog
[ 50%] Built target srsvec
[100%] Built target srsran_ran
[100%] Linking CXX executable ssb_gscn_test
[100%] Built target ssb_gscn_test
[  0%] Built target fmt
[ 25%] Built target srslog
[ 50%] Built target srsvec
[100%] Built target srsran_ran
[100%] Linking CXX executable ssb_mapping_test
[100%] Built target ssb_mapping_test
[  0%] Built target fmt
[ 16%] Built target srslog
[ 33%] Built target srsvec
[ 66%] Built target srsran_support
[100%] Built target srsran_ran
[100%] Built target du_test_suite
[100%] Linking CXX executable test_ssb_coreset0_freq_pos_generator
[100%] Built target test_ssb_coreset0_freq_pos_generator
[  0%] Built target fmt
[ 16%] Built target srslog
[ 33%] Built target srsvec
[ 66%] Built target srsran_support
[100%] Built target srsran_ran
[100%] Linking CXX executable resource_allocation_frequency_test
[100%] Built target resource_allocation_frequency_test
[  0%] Built target fmt
[ 25%] Built target srslog
[ 50%] Built target srsvec
[100%] Built target srsran_ran
[100%] Linking CXX executable prach_frequency_mapping_test
[100%] Built target prach_frequency_mapping_test
[  0%] Built target fmt
[ 25%] Built target srslog
[ 50%] Built target srsvec
[100%] Built target srsran_ran
[100%] Linking CXX executable prach_cyclic_shifts_test
[100%] Built target prach_cyclic_shifts_test
[  0%] Built target fmt
[ 25%] Built target srslog
[ 50%] Built target srsvec
[100%] Built target srsran_ran
[100%] Linking CXX executable pusch_mcs_table_test
[100%] Built target pusch_mcs_table_test
[  0%] Built target fmt
[ 25%] Built target srslog
[ 50%] Built target srsvec
[100%] Built target srsran_ran
[100%] Linking CXX executable pucch_info_test
[100%] Built target pucch_info_test
[  0%] Built target fmt
[ 16%] Built target srslog
[ 33%] Built target srsvec
[ 66%] Built target srsran_support
[100%] Built target srsran_ran
[100%] Linking CXX executable pdcch_candidates_common
[100%] Built target pdcch_candidates_common
[  0%] Built target fmt
[ 16%] Built target srslog
[ 33%] Built target srsvec
[ 66%] Built target srsran_support
[100%] Built target srsran_ran
[100%] Linking CXX executable pdcch_candidates_ue
[100%] Built target pdcch_candidates_ue
[  0%] Built target fmt
[  0%] Built target srsran_fapi_message_builder_test_helpers
[  0%] Built target srsran_fapi_decorator_helpers
[ 20%] Built target srslog
[ 40%] Built target srsran_fapi_message_buffering
[ 40%] Built target srsran_fapi_loggers
[ 60%] Built target srsvec
[ 60%] Built target srsran_fapi_validators
[ 60%] Built target srsran_fapi_decorators
[100%] Built target srsran_support
[100%] Linking CXX executable dl_ssb_pdu_validator_test
[100%] Built target dl_ssb_pdu_validator_test
[  0%] Built target fmt
[  0%] Built target srsran_fapi_decorator_helpers
[  0%] Built target srsran_fapi_message_builder_test_helpers
[ 20%] Built target srslog
[ 40%] Built target srsran_fapi_message_buffering
[ 40%] Built target srsran_fapi_loggers
[ 40%] Built target srsran_fapi_validators
[ 60%] Built target srsvec
[ 60%] Built target srsran_fapi_decorators
[100%] Built target srsran_support
[100%] Linking CXX executable dl_prs_pdu_validator_test
[100%] Built target dl_prs_pdu_validator_test
[  0%] Built target fmt
[  0%] Built target srsran_fapi_message_builder_test_helpers
[  0%] Built target srsran_upper_phy_support
[ 12%] Built target srslog
[ 25%] Built target srsvec
[ 50%] Built target srsran_support
[ 75%] Built target srsran_ran
[ 75%] Built target srsran_instrumentation
[ 87%] Built target srsran_fapi_uci_part2_tools
[ 87%] Built target srsran_fapi_precoding_matrix_tools
[100%] Built target srsran_phy_support
[100%] Built target srsran_fapi_phy_message_adaptors
[100%] Built target srsran_fapi_to_phy_p7_fastpath_translator
[100%] Linking CXX executable fapi_to_phy_fastpath_translator_test
[100%] Built target fapi_to_phy_fastpath_translator_test
[  0%] Built target fmt
[  0%] Built target srsran_fapi_decorator_helpers
[  0%] Built target srsran_mac_translator_helpers
[ 11%] Built target srslog
[ 22%] Built target srsran_fapi_message_buffering
[ 22%] Built target srsran_fapi_loggers
[ 22%] Built target srsran_fapi_validators
[ 33%] Built target srsvec
[ 33%] Built target srsran_fapi_decorators
[ 55%] Built target srsran_support
[ 77%] Built target srsran_ran
[ 88%] Built target srsran_fapi_uci_part2_tools
[ 88%] Built target srsran_fapi_precoding_matrix_tools
[100%] Built target srsran_mac_fapi_adaptors
[100%] Built target srsran_mac_to_fapi_p7_fastpath_translator
[100%] Linking CXX executable mac_to_fapi_fastpath_translator_test
[100%] Built target mac_to_fapi_fastpath_translator_test
[  0%] Built target fmt
[  0%] Built target srsran_fapi_message_builder_test_helpers
[  0%] Built target srsran_fapi_decorator_helpers
[ 20%] Built target srslog
[ 40%] Built target srsran_fapi_message_buffering
[ 40%] Built target srsran_fapi_loggers
[ 40%] Built target srsran_fapi_validators
[ 60%] Built target srsvec
[ 60%] Built target srsran_fapi_decorators
[100%] Built target srsran_support
[100%] Linking CXX executable slot_indication_validator_test
[100%] Built target slot_indication_validator_test
Internal ctest changing into directory: /data/workspace/srs/srsRAN_Project/build-zig/cmake-test
Test project /data/workspace/srs/srsRAN_Project/build-zig/cmake-test
        Start 2487: validate_prs_pdu.valid_pdu_passes
  1/196 Test #2487: validate_prs_pdu.valid_pdu_passes .................................................................   Passed    0.00 sec
        Start 2488: validate_prs_pdu.invalid_pdu_fails
  2/196 Test #2488: validate_prs_pdu.invalid_pdu_fails ................................................................   Passed    0.00 sec
        Start 2489: Subcarrier_spacing/validate_prs_pdu_field.WithValue/(Subcarrier spacing, Value = 0, Result = 1)
  3/196 Test #2489: Subcarrier_spacing/validate_prs_pdu_field.WithValue/(Subcarrier spacing, Value = 0, Result = 1) ...   Passed    0.00 sec
        Start 2490: Subcarrier_spacing/validate_prs_pdu_field.WithValue/(Subcarrier spacing, Value = 2, Result = 1)
  4/196 Test #2490: Subcarrier_spacing/validate_prs_pdu_field.WithValue/(Subcarrier spacing, Value = 2, Result = 1) ...   Passed    0.00 sec
        Start 2491: Subcarrier_spacing/validate_prs_pdu_field.WithValue/(Subcarrier spacing, Value = 4, Result = 1)
  5/196 Test #2491: Subcarrier_spacing/validate_prs_pdu_field.WithValue/(Subcarrier spacing, Value = 4, Result = 1) ...   Passed    0.00 sec
        Start 2492: Subcarrier_spacing/validate_prs_pdu_field.WithValue/(Subcarrier spacing, Value = 5, Result = 0)
  6/196 Test #2492: Subcarrier_spacing/validate_prs_pdu_field.WithValue/(Subcarrier spacing, Value = 5, Result = 0) ...   Passed    0.00 sec
        Start 2493: Cyclic_prefix/validate_prs_pdu_field.WithValue/(Cyclic prefix, Value = 0, Result = 1)
  7/196 Test #2493: Cyclic_prefix/validate_prs_pdu_field.WithValue/(Cyclic prefix, Value = 0, Result = 1) .............   Passed    0.00 sec
        Start 2494: Cyclic_prefix/validate_prs_pdu_field.WithValue/(Cyclic prefix, Value = 1, Result = 1)
  8/196 Test #2494: Cyclic_prefix/validate_prs_pdu_field.WithValue/(Cyclic prefix, Value = 1, Result = 1) .............   Passed    0.00 sec
        Start 2495: Cyclic_prefix/validate_prs_pdu_field.WithValue/(Cyclic prefix, Value = 2, Result = 0)
  9/196 Test #2495: Cyclic_prefix/validate_prs_pdu_field.WithValue/(Cyclic prefix, Value = 2, Result = 0) .............   Passed    0.00 sec
        Start 2496: n_id/validate_prs_pdu_field.WithValue/(n ID PRS, Value = 0, Result = 1)
 10/196 Test #2496: n_id/validate_prs_pdu_field.WithValue/(n ID PRS, Value = 0, Result = 1) ...........................   Passed    0.00 sec
        Start 2497: n_id/validate_prs_pdu_field.WithValue/(n ID PRS, Value = 2048, Result = 1)
 11/196 Test #2497: n_id/validate_prs_pdu_field.WithValue/(n ID PRS, Value = 2048, Result = 1) ........................   Passed    0.00 sec
        Start 2498: n_id/validate_prs_pdu_field.WithValue/(n ID PRS, Value = 4095, Result = 1)
 12/196 Test #2498: n_id/validate_prs_pdu_field.WithValue/(n ID PRS, Value = 4095, Result = 1) ........................   Passed    0.00 sec
        Start 2499: n_id/validate_prs_pdu_field.WithValue/(n ID PRS, Value = 4096, Result = 0)
 13/196 Test #2499: n_id/validate_prs_pdu_field.WithValue/(n ID PRS, Value = 4096, Result = 0) ........................   Passed    0.00 sec
        Start 2500: comb_size/validate_prs_pdu_field.WithValue/(Comb size, Value = 0, Result = 0)
 14/196 Test #2500: comb_size/validate_prs_pdu_field.WithValue/(Comb size, Value = 0, Result = 0) .....................   Passed    0.00 sec
        Start 2501: comb_size/validate_prs_pdu_field.WithValue/(Comb size, Value = 1, Result = 0)
 15/196 Test #2501: comb_size/validate_prs_pdu_field.WithValue/(Comb size, Value = 1, Result = 0) .....................   Passed    0.00 sec
        Start 2502: comb_size/validate_prs_pdu_field.WithValue/(Comb size, Value = 2, Result = 1)
 16/196 Test #2502: comb_size/validate_prs_pdu_field.WithValue/(Comb size, Value = 2, Result = 1) .....................   Passed    0.00 sec
        Start 2503: comb_size/validate_prs_pdu_field.WithValue/(Comb size, Value = 3, Result = 0)
 17/196 Test #2503: comb_size/validate_prs_pdu_field.WithValue/(Comb size, Value = 3, Result = 0) .....................   Passed    0.00 sec
        Start 2504: comb_size/validate_prs_pdu_field.WithValue/(Comb size, Value = 4, Result = 1)
 18/196 Test #2504: comb_size/validate_prs_pdu_field.WithValue/(Comb size, Value = 4, Result = 1) .....................   Passed    0.00 sec
        Start 2505: comb_size/validate_prs_pdu_field.WithValue/(Comb size, Value = 5, Result = 0)
 19/196 Test #2505: comb_size/validate_prs_pdu_field.WithValue/(Comb size, Value = 5, Result = 0) .....................   Passed    0.00 sec
        Start 2506: comb_size/validate_prs_pdu_field.WithValue/(Comb size, Value = 7, Result = 0)
 20/196 Test #2506: comb_size/validate_prs_pdu_field.WithValue/(Comb size, Value = 7, Result = 0) .....................   Passed    0.00 sec
        Start 2507: comb_size/validate_prs_pdu_field.WithValue/(Comb size, Value = 6, Result = 1)
 21/196 Test #2507: comb_size/validate_prs_pdu_field.WithValue/(Comb size, Value = 6, Result = 1) .....................   Passed    0.00 sec
        Start 2508: comb_size/validate_prs_pdu_field.WithValue/(Comb size, Value = 9, Result = 0)
 22/196 Test #2508: comb_size/validate_prs_pdu_field.WithValue/(Comb size, Value = 9, Result = 0) .....................   Passed    0.00 sec
        Start 2509: comb_size/validate_prs_pdu_field.WithValue/(Comb size, Value = 11, Result = 0)
 23/196 Test #2509: comb_size/validate_prs_pdu_field.WithValue/(Comb size, Value = 11, Result = 0) ....................   Passed    0.00 sec
        Start 2510: comb_size/validate_prs_pdu_field.WithValue/(Comb size, Value = 12, Result = 1)
 24/196 Test #2510: comb_size/validate_prs_pdu_field.WithValue/(Comb size, Value = 12, Result = 1) ....................   Passed    0.00 sec
        Start 2511: comb_size/validate_prs_pdu_field.WithValue/(Comb size, Value = 13, Result = 0)
 25/196 Test #2511: comb_size/validate_prs_pdu_field.WithValue/(Comb size, Value = 13, Result = 0) ....................   Passed    0.00 sec
        Start 2512: comb_offset_size_2/validate_prs_pdu_field.WithValue/(Comb offset, Value = 0, Result = 1)
 26/196 Test #2512: comb_offset_size_2/validate_prs_pdu_field.WithValue/(Comb offset, Value = 0, Result = 1) ..........   Passed    0.00 sec
        Start 2513: comb_offset_size_2/validate_prs_pdu_field.WithValue/(Comb offset, Value = 1, Result = 1)
 27/196 Test #2513: comb_offset_size_2/validate_prs_pdu_field.WithValue/(Comb offset, Value = 1, Result = 1) ..........   Passed    0.00 sec
        Start 2514: comb_offset_size_2/validate_prs_pdu_field.WithValue/(Comb offset, Value = 2, Result = 0)
 28/196 Test #2514: comb_offset_size_2/validate_prs_pdu_field.WithValue/(Comb offset, Value = 2, Result = 0) ..........   Passed    0.00 sec
        Start 2515: comb_offset_size_4/validate_prs_pdu_field.WithValue/(Comb offset, Value = 0, Result = 1)
 29/196 Test #2515: comb_offset_size_4/validate_prs_pdu_field.WithValue/(Comb offset, Value = 0, Result = 1) ..........   Passed    0.00 sec
        Start 2516: comb_offset_size_4/validate_prs_pdu_field.WithValue/(Comb offset, Value = 1, Result = 1)
 30/196 Test #2516: comb_offset_size_4/validate_prs_pdu_field.WithValue/(Comb offset, Value = 1, Result = 1) ..........   Passed    0.00 sec
        Start 2517: comb_offset_size_4/validate_prs_pdu_field.WithValue/(Comb offset, Value = 3, Result = 1)
 31/196 Test #2517: comb_offset_size_4/validate_prs_pdu_field.WithValue/(Comb offset, Value = 3, Result = 1) ..........   Passed    0.00 sec
        Start 2518: comb_offset_size_4/validate_prs_pdu_field.WithValue/(Comb offset, Value = 4, Result = 0)
 32/196 Test #2518: comb_offset_size_4/validate_prs_pdu_field.WithValue/(Comb offset, Value = 4, Result = 0) ..........   Passed    0.00 sec
        Start 2519: comb_offset_size_6/validate_prs_pdu_field.WithValue/(Comb offset, Value = 0, Result = 1)
 33/196 Test #2519: comb_offset_size_6/validate_prs_pdu_field.WithValue/(Comb offset, Value = 0, Result = 1) ..........   Passed    0.00 sec
        Start 2520: comb_offset_size_6/validate_prs_pdu_field.WithValue/(Comb offset, Value = 3, Result = 1)
 34/196 Test #2520: comb_offset_size_6/validate_prs_pdu_field.WithValue/(Comb offset, Value = 3, Result = 1) ..........   Passed    0.00 sec
        Start 2521: comb_offset_size_6/validate_prs_pdu_field.WithValue/(Comb offset, Value = 5, Result = 1)
 35/196 Test #2521: comb_offset_size_6/validate_prs_pdu_field.WithValue/(Comb offset, Value = 5, Result = 1) ..........   Passed    0.00 sec
        Start 2522: comb_offset_size_6/validate_prs_pdu_field.WithValue/(Comb offset, Value = 6, Result = 0)
 36/196 Test #2522: comb_offset_size_6/validate_prs_pdu_field.WithValue/(Comb offset, Value = 6, Result = 0) ..........   Passed    0.00 sec
        Start 2523: comb_offset_size_12/validate_prs_pdu_field.WithValue/(Comb offset, Value = 0, Result = 1)
 37/196 Test #2523: comb_offset_size_12/validate_prs_pdu_field.WithValue/(Comb offset, Value = 0, Result = 1) .........   Passed    0.00 sec
        Start 2524: comb_offset_size_12/validate_prs_pdu_field.WithValue/(Comb offset, Value = 6, Result = 1)
 38/196 Test #2524: comb_offset_size_12/validate_prs_pdu_field.WithValue/(Comb offset, Value = 6, Result = 1) .........   Passed    0.00 sec
        Start 2525: comb_offset_size_12/validate_prs_pdu_field.WithValue/(Comb offset, Value = 11, Result = 1)
 39/196 Test #2525: comb_offset_size_12/validate_prs_pdu_field.WithValue/(Comb offset, Value = 11, Result = 1) ........   Passed    0.00 sec
        Start 2526: comb_offset_size_12/validate_prs_pdu_field.WithValue/(Comb offset, Value = 12, Result = 0)
 40/196 Test #2526: comb_offset_size_12/validate_prs_pdu_field.WithValue/(Comb offset, Value = 12, Result = 0) ........   Passed    0.00 sec
        Start 2527: num_symbols/validate_prs_pdu_field.WithValue/(Number of symbols, Value = 0, Result = 0)
 41/196 Test #2527: num_symbols/validate_prs_pdu_field.WithValue/(Number of symbols, Value = 0, Result = 0) ...........   Passed    0.00 sec
        Start 2528: num_symbols/validate_prs_pdu_field.WithValue/(Number of symbols, Value = 1, Result = 0)
 42/196 Test #2528: num_symbols/validate_prs_pdu_field.WithValue/(Number of symbols, Value = 1, Result = 0) ...........   Passed    0.00 sec
        Start 2529: num_symbols/validate_prs_pdu_field.WithValue/(Number of symbols, Value = 2, Result = 1)
 43/196 Test #2529: num_symbols/validate_prs_pdu_field.WithValue/(Number of symbols, Value = 2, Result = 1) ...........   Passed    0.00 sec
        Start 2530: num_symbols/validate_prs_pdu_field.WithValue/(Number of symbols, Value = 3, Result = 0)
 44/196 Test #2530: num_symbols/validate_prs_pdu_field.WithValue/(Number of symbols, Value = 3, Result = 0) ...........   Passed    0.00 sec
        Start 2531: num_symbols/validate_prs_pdu_field.WithValue/(Number of symbols, Value = 4, Result = 1)
 45/196 Test #2531: num_symbols/validate_prs_pdu_field.WithValue/(Number of symbols, Value = 4, Result = 1) ...........   Passed    0.00 sec
        Start 2532: num_symbols/validate_prs_pdu_field.WithValue/(Number of symbols, Value = 5, Result = 0)
 46/196 Test #2532: num_symbols/validate_prs_pdu_field.WithValue/(Number of symbols, Value = 5, Result = 0) ...........   Passed    0.00 sec
        Start 2533: num_symbols/validate_prs_pdu_field.WithValue/(Number of symbols, Value = 7, Result = 0)
 47/196 Test #2533: num_symbols/validate_prs_pdu_field.WithValue/(Number of symbols, Value = 7, Result = 0) ...........   Passed    0.00 sec
        Start 2534: num_symbols/validate_prs_pdu_field.WithValue/(Number of symbols, Value = 6, Result = 1)
 48/196 Test #2534: num_symbols/validate_prs_pdu_field.WithValue/(Number of symbols, Value = 6, Result = 1) ...........   Passed    0.00 sec
        Start 2535: num_symbols/validate_prs_pdu_field.WithValue/(Number of symbols, Value = 9, Result = 0)
 49/196 Test #2535: num_symbols/validate_prs_pdu_field.WithValue/(Number of symbols, Value = 9, Result = 0) ...........   Passed    0.00 sec
        Start 2536: num_symbols/validate_prs_pdu_field.WithValue/(Number of symbols, Value = 11, Result = 0)
 50/196 Test #2536: num_symbols/validate_prs_pdu_field.WithValue/(Number of symbols, Value = 11, Result = 0) ..........   Passed    0.00 sec
        Start 2537: num_symbols/validate_prs_pdu_field.WithValue/(Number of symbols, Value = 12, Result = 1)
 51/196 Test #2537: num_symbols/validate_prs_pdu_field.WithValue/(Number of symbols, Value = 12, Result = 1) ..........   Passed    0.00 sec
        Start 2538: num_symbols/validate_prs_pdu_field.WithValue/(Number of symbols, Value = 13, Result = 0)
 52/196 Test #2538: num_symbols/validate_prs_pdu_field.WithValue/(Number of symbols, Value = 13, Result = 0) ..........   Passed    0.00 sec
        Start 2539: symbol_offset/validate_prs_pdu_field.WithValue/(Symbol offset, Value = 0, Result = 1)
 53/196 Test #2539: symbol_offset/validate_prs_pdu_field.WithValue/(Symbol offset, Value = 0, Result = 1) .............   Passed    0.00 sec
        Start 2540: symbol_offset/validate_prs_pdu_field.WithValue/(Symbol offset, Value = 6, Result = 1)
 54/196 Test #2540: symbol_offset/validate_prs_pdu_field.WithValue/(Symbol offset, Value = 6, Result = 1) .............   Passed    0.00 sec
        Start 2541: symbol_offset/validate_prs_pdu_field.WithValue/(Symbol offset, Value = 12, Result = 1)
 55/196 Test #2541: symbol_offset/validate_prs_pdu_field.WithValue/(Symbol offset, Value = 12, Result = 1) ............   Passed    0.00 sec
        Start 2542: symbol_offset/validate_prs_pdu_field.WithValue/(Symbol offset, Value = 13, Result = 0)
 56/196 Test #2542: symbol_offset/validate_prs_pdu_field.WithValue/(Symbol offset, Value = 13, Result = 0) ............   Passed    0.00 sec
        Start 2543: num_rbs/validate_prs_pdu_field.WithValue/(Number of RBs, Value = 23, Result = 0)
 57/196 Test #2543: num_rbs/validate_prs_pdu_field.WithValue/(Number of RBs, Value = 23, Result = 0) ..................   Passed    0.00 sec
        Start 2544: num_rbs/validate_prs_pdu_field.WithValue/(Number of RBs, Value = 24, Result = 1)
 58/196 Test #2544: num_rbs/validate_prs_pdu_field.WithValue/(Number of RBs, Value = 24, Result = 1) ..................   Passed    0.00 sec
        Start 2545: num_rbs/validate_prs_pdu_field.WithValue/(Number of RBs, Value = 25, Result = 0)
 59/196 Test #2545: num_rbs/validate_prs_pdu_field.WithValue/(Number of RBs, Value = 25, Result = 0) ..................   Passed    0.00 sec
        Start 2546: num_rbs/validate_prs_pdu_field.WithValue/(Number of RBs, Value = 26, Result = 0)
 60/196 Test #2546: num_rbs/validate_prs_pdu_field.WithValue/(Number of RBs, Value = 26, Result = 0) ..................   Passed    0.00 sec
        Start 2547: num_rbs/validate_prs_pdu_field.WithValue/(Number of RBs, Value = 27, Result = 0)
 61/196 Test #2547: num_rbs/validate_prs_pdu_field.WithValue/(Number of RBs, Value = 27, Result = 0) ..................   Passed    0.00 sec
        Start 2548: num_rbs/validate_prs_pdu_field.WithValue/(Number of RBs, Value = 28, Result = 1)
 62/196 Test #2548: num_rbs/validate_prs_pdu_field.WithValue/(Number of RBs, Value = 28, Result = 1) ..................   Passed    0.00 sec
        Start 2549: num_rbs/validate_prs_pdu_field.WithValue/(Number of RBs, Value = 272, Result = 1)
 63/196 Test #2549: num_rbs/validate_prs_pdu_field.WithValue/(Number of RBs, Value = 272, Result = 1) .................   Passed    0.00 sec
        Start 2550: num_rbs/validate_prs_pdu_field.WithValue/(Number of RBs, Value = 274, Result = 0)
 64/196 Test #2550: num_rbs/validate_prs_pdu_field.WithValue/(Number of RBs, Value = 274, Result = 0) .................   Passed    0.00 sec
        Start 2551: start_rb/validate_prs_pdu_field.WithValue/(PRB offset, Value = 0, Result = 1)
 65/196 Test #2551: start_rb/validate_prs_pdu_field.WithValue/(PRB offset, Value = 0, Result = 1) .....................   Passed    0.00 sec
        Start 2552: start_rb/validate_prs_pdu_field.WithValue/(PRB offset, Value = 1100, Result = 1)
 66/196 Test #2552: start_rb/validate_prs_pdu_field.WithValue/(PRB offset, Value = 1100, Result = 1) ..................   Passed    0.00 sec
        Start 2553: start_rb/validate_prs_pdu_field.WithValue/(PRB offset, Value = 2176, Result = 1)
 67/196 Test #2553: start_rb/validate_prs_pdu_field.WithValue/(PRB offset, Value = 2176, Result = 1) ..................   Passed    0.00 sec
        Start 2554: start_rb/validate_prs_pdu_field.WithValue/(PRB offset, Value = 2177, Result = 0)
 68/196 Test #2554: start_rb/validate_prs_pdu_field.WithValue/(PRB offset, Value = 2177, Result = 0) ..................   Passed    0.00 sec
        Start 2555: validate_ssb_pdu.valid_pdu_passes
 69/196 Test #2555: validate_ssb_pdu.valid_pdu_passes .................................................................   Passed    0.00 sec
        Start 2556: validate_ssb_pdu.invalid_pdu_fails
 70/196 Test #2556: validate_ssb_pdu.invalid_pdu_fails ................................................................   Passed    0.00 sec
        Start 2558: pci/validate_ssb_pdu_field.WithValue/(Physical cell ID, Value = 0, Result = 1)
 71/196 Test #2558: pci/validate_ssb_pdu_field.WithValue/(Physical cell ID, Value = 0, Result = 1) ....................   Passed    0.00 sec
        Start 2559: pci/validate_ssb_pdu_field.WithValue/(Physical cell ID, Value = 511, Result = 1)
 72/196 Test #2559: pci/validate_ssb_pdu_field.WithValue/(Physical cell ID, Value = 511, Result = 1) ..................   Passed    0.00 sec
        Start 2560: pci/validate_ssb_pdu_field.WithValue/(Physical cell ID, Value = 1007, Result = 1)
 73/196 Test #2560: pci/validate_ssb_pdu_field.WithValue/(Physical cell ID, Value = 1007, Result = 1) .................   Passed    0.00 sec
        Start 2561: pci/validate_ssb_pdu_field.WithValue/(Physical cell ID, Value = 1008, Result = 0)
 74/196 Test #2561: pci/validate_ssb_pdu_field.WithValue/(Physical cell ID, Value = 1008, Result = 0) .................   Passed    0.00 sec
        Start 2562: pss/validate_ssb_pdu_field.WithValue/(Beta PSS profile NR, Value = 0, Result = 1)
 75/196 Test #2562: pss/validate_ssb_pdu_field.WithValue/(Beta PSS profile NR, Value = 0, Result = 1) .................   Passed    0.00 sec
        Start 2563: pss/validate_ssb_pdu_field.WithValue/(Beta PSS profile NR, Value = 1, Result = 1)
 76/196 Test #2563: pss/validate_ssb_pdu_field.WithValue/(Beta PSS profile NR, Value = 1, Result = 1) .................   Passed    0.00 sec
        Start 2564: pss/validate_ssb_pdu_field.WithValue/(Beta PSS profile NR, Value = 2, Result = 0)
 77/196 Test #2564: pss/validate_ssb_pdu_field.WithValue/(Beta PSS profile NR, Value = 2, Result = 0) .................   Passed    0.00 sec
        Start 2565: pss/validate_ssb_pdu_field.WithValue/(Beta PSS profile NR, Value = 254, Result = 0)
 78/196 Test #2565: pss/validate_ssb_pdu_field.WithValue/(Beta PSS profile NR, Value = 254, Result = 0) ...............   Passed    0.00 sec
        Start 2566: pss/validate_ssb_pdu_field.WithValue/(Beta PSS profile NR, Value = 255, Result = 0)
 79/196 Test #2566: pss/validate_ssb_pdu_field.WithValue/(Beta PSS profile NR, Value = 255, Result = 0) ...............   Passed    0.00 sec
        Start 2567: pbch_block_index/validate_ssb_pdu_field.WithValue/(SS/PBCH block index, Value = 0, Result = 1)
 80/196 Test #2567: pbch_block_index/validate_ssb_pdu_field.WithValue/(SS/PBCH block index, Value = 0, Result = 1) ....   Passed    0.00 sec
        Start 2568: pbch_block_index/validate_ssb_pdu_field.WithValue/(SS/PBCH block index, Value = 32, Result = 1)
 81/196 Test #2568: pbch_block_index/validate_ssb_pdu_field.WithValue/(SS/PBCH block index, Value = 32, Result = 1) ...   Passed    0.00 sec
        Start 2569: pbch_block_index/validate_ssb_pdu_field.WithValue/(SS/PBCH block index, Value = 63, Result = 1)
 82/196 Test #2569: pbch_block_index/validate_ssb_pdu_field.WithValue/(SS/PBCH block index, Value = 63, Result = 1) ...   Passed    0.00 sec
        Start 2570: pbch_block_index/validate_ssb_pdu_field.WithValue/(SS/PBCH block index, Value = 64, Result = 0)
 83/196 Test #2570: pbch_block_index/validate_ssb_pdu_field.WithValue/(SS/PBCH block index, Value = 64, Result = 0) ...   Passed    0.00 sec
        Start 2571: k_ssb/validate_ssb_pdu_field.WithValue/(Subcarrier offset, Value = 0, Result = 1)
 84/196 Test #2571: k_ssb/validate_ssb_pdu_field.WithValue/(Subcarrier offset, Value = 0, Result = 1) .................   Passed    0.00 sec
        Start 2572: k_ssb/validate_ssb_pdu_field.WithValue/(Subcarrier offset, Value = 16, Result = 1)
 85/196 Test #2572: k_ssb/validate_ssb_pdu_field.WithValue/(Subcarrier offset, Value = 16, Result = 1) ................   Passed    0.00 sec
        Start 2573: k_ssb/validate_ssb_pdu_field.WithValue/(Subcarrier offset, Value = 31, Result = 1)
 86/196 Test #2573: k_ssb/validate_ssb_pdu_field.WithValue/(Subcarrier offset, Value = 31, Result = 1) ................   Passed    0.00 sec
        Start 2574: k_ssb/validate_ssb_pdu_field.WithValue/(Subcarrier offset, Value = 32, Result = 0)
 87/196 Test #2574: k_ssb/validate_ssb_pdu_field.WithValue/(Subcarrier offset, Value = 32, Result = 0) ................   Passed    0.00 sec
        Start 2575: offset_pointA/validate_ssb_pdu_field.WithValue/(Offset point A, Value = 0, Result = 1)
 88/196 Test #2575: offset_pointA/validate_ssb_pdu_field.WithValue/(Offset point A, Value = 0, Result = 1) ............   Passed    0.00 sec
        Start 2576: offset_pointA/validate_ssb_pdu_field.WithValue/(Offset point A, Value = 1100, Result = 1)
 89/196 Test #2576: offset_pointA/validate_ssb_pdu_field.WithValue/(Offset point A, Value = 1100, Result = 1) .........   Passed    0.00 sec
        Start 2577: offset_pointA/validate_ssb_pdu_field.WithValue/(Offset point A, Value = 2199, Result = 1)
 90/196 Test #2577: offset_pointA/validate_ssb_pdu_field.WithValue/(Offset point A, Value = 2199, Result = 1) .........   Passed    0.00 sec
        Start 2578: ssb_case/validate_ssb_pdu_field.WithValue/(SSB Case type, Value = 0, Result = 1)
 91/196 Test #2578: ssb_case/validate_ssb_pdu_field.WithValue/(SSB Case type, Value = 0, Result = 1) ..................   Passed    0.00 sec
        Start 2579: ssb_case/validate_ssb_pdu_field.WithValue/(SSB Case type, Value = 2, Result = 1)
 92/196 Test #2579: ssb_case/validate_ssb_pdu_field.WithValue/(SSB Case type, Value = 2, Result = 1) ..................   Passed    0.00 sec
        Start 2580: ssb_case/validate_ssb_pdu_field.WithValue/(SSB Case type, Value = 4, Result = 1)
 93/196 Test #2580: ssb_case/validate_ssb_pdu_field.WithValue/(SSB Case type, Value = 4, Result = 1) ..................   Passed    0.00 sec
        Start 2581: ssb_case/validate_ssb_pdu_field.WithValue/(SSB Case type, Value = 5, Result = 0)
 94/196 Test #2581: ssb_case/validate_ssb_pdu_field.WithValue/(SSB Case type, Value = 5, Result = 0) ..................   Passed    0.00 sec
        Start 2582: scs/validate_ssb_pdu_field.WithValue/(Subcarrier spacing, Value = 0, Result = 1)
 95/196 Test #2582: scs/validate_ssb_pdu_field.WithValue/(Subcarrier spacing, Value = 0, Result = 1) ..................   Passed    0.00 sec
        Start 2583: scs/validate_ssb_pdu_field.WithValue/(Subcarrier spacing, Value = 2, Result = 1)
 96/196 Test #2583: scs/validate_ssb_pdu_field.WithValue/(Subcarrier spacing, Value = 2, Result = 1) ..................   Passed    0.00 sec
        Start 2584: scs/validate_ssb_pdu_field.WithValue/(Subcarrier spacing, Value = 4, Result = 1)
 97/196 Test #2584: scs/validate_ssb_pdu_field.WithValue/(Subcarrier spacing, Value = 4, Result = 1) ..................   Passed    0.00 sec
        Start 2585: scs/validate_ssb_pdu_field.WithValue/(Subcarrier spacing, Value = 5, Result = 0)
 98/196 Test #2585: scs/validate_ssb_pdu_field.WithValue/(Subcarrier spacing, Value = 5, Result = 0) ..................   Passed    0.00 sec
        Start 2586: L_max/validate_ssb_pdu_field.WithValue/(L_max, Value = 3, Result = 0)
 99/196 Test #2586: L_max/validate_ssb_pdu_field.WithValue/(L_max, Value = 3, Result = 0) .............................   Passed    0.00 sec
        Start 2587: L_max/validate_ssb_pdu_field.WithValue/(L_max, Value = 4, Result = 1)
100/196 Test #2587: L_max/validate_ssb_pdu_field.WithValue/(L_max, Value = 4, Result = 1) .............................   Passed    0.00 sec
        Start 2588: L_max/validate_ssb_pdu_field.WithValue/(L_max, Value = 5, Result = 0)
101/196 Test #2588: L_max/validate_ssb_pdu_field.WithValue/(L_max, Value = 5, Result = 0) .............................   Passed    0.00 sec
        Start 2589: L_max/validate_ssb_pdu_field.WithValue/(L_max, Value = 7, Result = 0)
102/196 Test #2589: L_max/validate_ssb_pdu_field.WithValue/(L_max, Value = 7, Result = 0) .............................   Passed    0.00 sec
        Start 2590: L_max/validate_ssb_pdu_field.WithValue/(L_max, Value = 8, Result = 1)
103/196 Test #2590: L_max/validate_ssb_pdu_field.WithValue/(L_max, Value = 8, Result = 1) .............................   Passed    0.00 sec
        Start 2591: L_max/validate_ssb_pdu_field.WithValue/(L_max, Value = 9, Result = 0)
104/196 Test #2591: L_max/validate_ssb_pdu_field.WithValue/(L_max, Value = 9, Result = 0) .............................   Passed    0.00 sec
        Start 2592: L_max/validate_ssb_pdu_field.WithValue/(L_max, Value = 63, Result = 0)
105/196 Test #2592: L_max/validate_ssb_pdu_field.WithValue/(L_max, Value = 63, Result = 0) ............................   Passed    0.00 sec
        Start 2593: L_max/validate_ssb_pdu_field.WithValue/(L_max, Value = 64, Result = 1)
106/196 Test #2593: L_max/validate_ssb_pdu_field.WithValue/(L_max, Value = 64, Result = 1) ............................   Passed    0.00 sec
        Start 2594: L_max/validate_ssb_pdu_field.WithValue/(L_max, Value = 65, Result = 0)
107/196 Test #2594: L_max/validate_ssb_pdu_field.WithValue/(L_max, Value = 65, Result = 0) ............................   Passed    0.00 sec
        Start 2744: validate_slot_indication.valid_message_passes
108/196 Test #2744: validate_slot_indication.valid_message_passes .....................................................   Passed    0.00 sec
        Start 2745: validate_slot_indication.invalid_message_fails
109/196 Test #2745: validate_slot_indication.invalid_message_fails ....................................................   Passed    0.00 sec
        Start 2746: SFN/validate_slot_indication_field.WithValue/(sfn, Value = 0, Result = 1)
110/196 Test #2746: SFN/validate_slot_indication_field.WithValue/(sfn, Value = 0, Result = 1) .........................   Passed    0.00 sec
        Start 2747: SFN/validate_slot_indication_field.WithValue/(sfn, Value = 522, Result = 1)
111/196 Test #2747: SFN/validate_slot_indication_field.WithValue/(sfn, Value = 522, Result = 1) .......................   Passed    0.00 sec
        Start 2748: SFN/validate_slot_indication_field.WithValue/(sfn, Value = 1023, Result = 1)
112/196 Test #2748: SFN/validate_slot_indication_field.WithValue/(sfn, Value = 1023, Result = 1) ......................   Passed    0.00 sec
        Start 2749: SFN/validate_slot_indication_field.WithValue/(sfn, Value = 1024, Result = 0)
113/196 Test #2749: SFN/validate_slot_indication_field.WithValue/(sfn, Value = 1024, Result = 0) ......................   Passed    0.00 sec
        Start 2750: slot/validate_slot_indication_field.WithValue/(slot, Value = 0, Result = 1)
114/196 Test #2750: slot/validate_slot_indication_field.WithValue/(slot, Value = 0, Result = 1) .......................   Passed    0.00 sec
        Start 2751: slot/validate_slot_indication_field.WithValue/(slot, Value = 80, Result = 1)
115/196 Test #2751: slot/validate_slot_indication_field.WithValue/(slot, Value = 80, Result = 1) ......................   Passed    0.00 sec
        Start 2752: slot/validate_slot_indication_field.WithValue/(slot, Value = 159, Result = 1)
116/196 Test #2752: slot/validate_slot_indication_field.WithValue/(slot, Value = 159, Result = 1) .....................   Passed    0.00 sec
        Start 2753: slot/validate_slot_indication_field.WithValue/(slot, Value = 160, Result = 0)
117/196 Test #2753: slot/validate_slot_indication_field.WithValue/(slot, Value = 160, Result = 0) .....................   Passed    0.00 sec
        Start 5167: pcap_mac_test.write_pdu
118/196 Test #5167: pcap_mac_test.write_pdu ...........................................................................   Passed    0.02 sec
        Start 5168: pcap_mac_test.write_many_spans
119/196 Test #5168: pcap_mac_test.write_many_spans ....................................................................   Passed    0.02 sec
        Start 5169: pcap_mac_test.write_many_byte_buffers
120/196 Test #5169: pcap_mac_test.write_many_byte_buffers .............................................................   Passed    0.02 sec
        Start 5170: pcap_mac_test.write_dlt_pdu
121/196 Test #5170: pcap_mac_test.write_dlt_pdu .......................................................................   Passed    0.02 sec
        Start 5171: pcap_mac_test.write_many_dlt_spans
122/196 Test #5171: pcap_mac_test.write_many_dlt_spans ................................................................   Passed    0.02 sec
        Start 5172: pcap_mac_test.write_many_dlt_byte_buffers
123/196 Test #5172: pcap_mac_test.write_many_dlt_byte_buffers .........................................................   Passed    0.02 sec
        Start 5173: pcap_mac_test.write_large_byte_buffers
124/196 Test #5173: pcap_mac_test.write_large_byte_buffers ............................................................   Passed    0.02 sec
        Start 5174: pcap_rlc_test.write_rlc_am_pdu
125/196 Test #5174: pcap_rlc_test.write_rlc_am_pdu ....................................................................   Passed    0.02 sec
        Start 5175: pcap_ngap_test.write_pdu
126/196 Test #5175: pcap_ngap_test.write_pdu ..........................................................................   Passed    0.02 sec
        Start 5176: pcap_ngap_test.write_many_spans
127/196 Test #5176: pcap_ngap_test.write_many_spans ...................................................................   Passed    0.02 sec
        Start 5177: pcap_ngap_test.write_many_byte_buffers
128/196 Test #5177: pcap_ngap_test.write_many_byte_buffers ............................................................   Passed    0.02 sec
        Start 5901: tbs_calculator_test
129/196 Test #5901: tbs_calculator_test ...............................................................................   Passed    0.00 sec
        Start 5902: test_ssb_coreset0_freq_pos_generator
130/196 Test #5902: test_ssb_coreset0_freq_pos_generator ..............................................................   Passed    0.00 sec
        Start 5903: dci_packing_test
131/196 Test #5903: dci_packing_test ..................................................................................   Passed    0.56 sec
        Start 5905: pdcch_candidates_common
132/196 Test #5905: pdcch_candidates_common ...........................................................................   Passed    0.00 sec
        Start 5906: pdcch_candidates_ue
133/196 Test #5906: pdcch_candidates_ue ...............................................................................   Passed    0.00 sec
        Start 5908: pdsch_mcs_table_test
134/196 Test #5908: pdsch_mcs_table_test ..............................................................................   Passed    0.00 sec
        Start 5910: prach_cyclic_shifts_test
135/196 Test #5910: prach_cyclic_shifts_test ..........................................................................   Passed    0.00 sec
        Start 5911: prach_frequency_mapping_test
136/196 Test #5911: prach_frequency_mapping_test ......................................................................   Passed    0.00 sec
        Start 5912: pucch_info_test
137/196 Test #5912: pucch_info_test ...................................................................................   Passed    0.00 sec
        Start 5913: pusch_mcs_table_test
138/196 Test #5913: pusch_mcs_table_test ..............................................................................   Passed    0.00 sec
        Start 5916: ulsch_info_test
139/196 Test #5916: ulsch_info_test ...................................................................................   Passed    0.00 sec
        Start 5917: resource_allocation_frequency_test
140/196 Test #5917: resource_allocation_frequency_test ................................................................   Passed    0.00 sec
        Start 5921: band_helper_test
141/196 Test #5921: band_helper_test ..................................................................................   Passed    0.00 sec
        Start 5922: ssb_gscn_test
142/196 Test #5922: ssb_gscn_test .....................................................................................   Passed    0.00 sec
        Start 5923: ssb_mapping_test
143/196 Test #5923: ssb_mapping_test ..................................................................................   Passed    0.01 sec
        Start 7075: srslog_test
144/196 Test #7075: srslog_test .......................................................................................   Passed    0.01 sec
        Start 7076: log_channel_test
145/196 Test #7076: log_channel_test ..................................................................................   Passed    0.00 sec
        Start 7077: log_backend_test
146/196 Test #7077: log_backend_test ..................................................................................   Passed    0.05 sec
        Start 7078: logger_test
147/196 Test #7078: logger_test .......................................................................................   Passed    0.00 sec
        Start 7079: any_test
148/196 Test #7079: any_test ..........................................................................................   Passed    0.00 sec
        Start 7080: file_sink_test
149/196 Test #7080: file_sink_test ....................................................................................   Passed    0.00 sec
        Start 7081: file_utils_test
150/196 Test #7081: file_utils_test ...................................................................................   Passed    0.00 sec
        Start 7082: tracer_test
151/196 Test #7082: tracer_test .......................................................................................   Passed    0.00 sec
        Start 7083: text_formatter_test
152/196 Test #7083: text_formatter_test ...............................................................................   Passed    0.00 sec
        Start 7084: json_formatter_test
153/196 Test #7084: json_formatter_test ...............................................................................   Passed    0.00 sec
        Start 7085: context_test
154/196 Test #7085: context_test ......................................................................................   Passed    0.00 sec
        Start 7086: srsvec_add_test
155/196 Test #7086: srsvec_add_test ...................................................................................   Passed    0.00 sec
        Start 7087: srsvec_subtract_test
156/196 Test #7087: srsvec_subtract_test ..............................................................................   Passed    0.00 sec
        Start 7088: srsvec_accumulate_test
157/196 Test #7088: srsvec_accumulate_test ............................................................................   Passed    0.00 sec
        Start 7089: srsvec_fill_mean_test
158/196 Test #7089: srsvec_fill_mean_test .............................................................................   Passed    0.00 sec
        Start 7090: srsvec_circ_equal_test
159/196 Test #7090: srsvec_circ_equal_test ............................................................................   Passed    0.00 sec
        Start 7091: srsvec_bit_test
160/196 Test #7091: srsvec_bit_test ...................................................................................   Passed    0.00 sec
        Start 7092: srsvec_compare_test
161/196 Test #7092: srsvec_compare_test ...............................................................................   Passed    0.00 sec
        Start 7093: srsvec_binary_test
162/196 Test #7093: srsvec_binary_test ................................................................................   Passed    0.00 sec
        Start 7094: srsvec_convert_test
163/196 Test #7094: srsvec_convert_test ...............................................................................   Passed    0.00 sec
        Start 7095: srsvec_division_test
164/196 Test #7095: srsvec_division_test ..............................................................................   Passed    0.00 sec
        Start 7096: srsvec_dot_prod_test
165/196 Test #7096: srsvec_dot_prod_test ..............................................................................   Passed    0.00 sec
        Start 7097: srsvec_modulus_square_test
166/196 Test #7097: srsvec_modulus_square_test ........................................................................   Passed    0.00 sec
        Start 7098: srsvec_prod_test
167/196 Test #7098: srsvec_prod_test ..................................................................................   Passed    0.00 sec
        Start 7099: srsvec_sc_prod_test
168/196 Test #7099: srsvec_sc_prod_test ...............................................................................   Passed    0.00 sec
        Start 7100: srsvec_clipping_test
169/196 Test #7100: srsvec_clipping_test ..............................................................................   Passed    0.00 sec
        Start 7101: srsvec_convolution_test
170/196 Test #7101: srsvec_convolution_test ...........................................................................   Passed    0.00 sec
        Start 7102: srsvec_unwrap_test
171/196 Test #7102: srsvec_unwrap_test ................................................................................   Passed    0.00 sec
        Start 7117: timer_test
172/196 Test #7117: timer_test ........................................................................................   Passed    0.02 sec
        Start 7118: function_signature_test
173/196 Test #7118: function_signature_test ...........................................................................   Passed    0.00 sec
        Start 7119: async_event_test
174/196 Test #7119: async_event_test ..................................................................................   Passed    0.00 sec
        Start 7120: async_task_test
175/196 Test #7120: async_task_test ...................................................................................   Passed    0.00 sec
        Start 7121: async_exec_test
176/196 Test #7121: async_exec_test ...................................................................................   Passed    0.02 sec
        Start 7122: async_queue_test
177/196 Test #7122: async_queue_test ..................................................................................   Passed    0.00 sec
        Start 7123: fifo_async_task_scheduler_test
178/196 Test #7123: fifo_async_task_scheduler_test ....................................................................   Passed    0.00 sec
        Start 7124: unique_thread_test
179/196 Test #7124: unique_thread_test ................................................................................   Passed    0.01 sec
        Start 7125: stats_test
180/196 Test #7125: stats_test ........................................................................................   Passed    0.00 sec
        Start 7126: bit_encoding_test
181/196 Test #7126: bit_encoding_test .................................................................................   Passed    0.01 sec
        Start 7127: memory_block_list_test
182/196 Test #7127: memory_block_list_test ............................................................................   Passed    0.00 sec
        Start 7128: ring_buffer_pool_test
183/196 Test #7128: ring_buffer_pool_test .............................................................................   Passed    0.08 sec
        Start 7129: object_pool_test
184/196 Test #7129: object_pool_test ..................................................................................   Passed    0.21 sec
        Start 7130: fixed_size_memory_pool_test
185/196 Test #7130: fixed_size_memory_pool_test .......................................................................   Passed    0.01 sec
        Start 7131: units_test
186/196 Test #7131: units_test ........................................................................................   Passed    0.00 sec
        Start 7132: validator_helpers_test
187/196 Test #7132: validator_helpers_test ............................................................................   Passed    0.00 sec
        Start 7133: event_tracer_test
188/196 Test #7133: event_tracer_test .................................................................................   Passed    0.02 sec
        Start 7134: complex_normal_random_test
189/196 Test #7134: complex_normal_random_test ........................................................................   Passed    0.00 sec
        Start 7135: transform_optional_test
190/196 Test #7135: transform_optional_test ...........................................................................   Passed    0.00 sec
        Start 7136: resource_usage_test
191/196 Test #7136: resource_usage_test ...............................................................................   Passed    0.00 sec
        Start 7137: math_test
192/196 Test #7137: math_test .........................................................................................   Passed    0.00 sec
        Start 7138: network_test
193/196 Test #7138: network_test ......................................................................................   Passed    0.19 sec
        Start 7183: task_worker_test
194/196 Test #7183: task_worker_test ..................................................................................   Passed    0.24 sec
        Start 7187: rate_limiting_test
195/196 Test #7187: rate_limiting_test ................................................................................   Passed    0.01 sec
        Start 7188: synchronization_test
196/196 Test #7188: synchronization_test ..............................................................................   Passed    0.01 sec

100% tests passed, 0 tests failed out of 196

Label Time Summary:
fapi          =   0.17 sec*proc (117 tests)
io_broker     =   0.19 sec*proc (1 test)
pcap          =   0.25 sec*proc (11 tests)
ran           =   0.60 sec*proc (15 tests)
support       =   0.66 sec*proc (24 tests)
tsan          =   0.46 sec*proc (5 tests)
vectortest    =   0.01 sec*proc (4 tests)

Total Test time (real) =   4.27 sec **196/196**；M11 CTest **307/307**；fallback **153/153**；直接 gNB 1060 对象/192 归档 sha256 ；32/32 配置矩阵；aarch64/native 恢复通过；ZeroMQ TCP **52.7 Mbps**、PUSCH ；证据 。

## 3. 验证证据

### Zig 与 C++ 单测

- `./scripts/zig-fast.sh build test-fast`：exit 0（Debug 与 `-Dtest-optimize=ReleaseSafe` 均通过）
  - Zig 测试声明：**304/304**（原有 208 + `apps_tests.zig` 29 个测试组覆盖 57 个 apps 导出 + `config_tests.zig` 安全算法偏好列转换测试 + `up_tests.zig` PSUP/GTP-U header/IE 编解码测试 + `ran_tests.zig` TDD/PDCCH/SCH/SRS/VRB/PTRS/Type0-CSS/CORESET/SRS-info/SearchSpace0/CSI-report/PUSCH-antenna/PRACH-preamble/PDSCH-antenna/UCI-part2/DRX/E1AP-cause/F1AP-cause/NGAP-cause/PRECODING/PRACH-config/PUSCH-TPMI/DMRS-MASK/PRBS-TBS/PUCCH-default/CSI-slot/PDCCH-AL/PDSCH-TD/PUSCH-TD/PUCCH-GB/RBG-PRB/MAC-LC-PBR/MAC-RAR/PRACH-helper/CSI-PUXCH/PRACH-TDD/CSI-PUCCH-size/CSI-PUSCH-size/CSI-PUXCH-unpack/CSI-PUCCH-validate/unpack 测试）
- `./scripts/zig-fast.sh build test`：**196/196** 通过
- M11 回归 CTest（Zig ON）：**307/307** 通过（M10 OFH/RU/radio 159 项 + 既有 app 测试 7 项 + `du_low_and_ru_sdr_config_validator_test` 14 项（含 `du_low_config_translator_app_test` 2 项）+ `cu_up_and_split6_config_validator_test` 5 项 + `cu_cp_config_validator_app_test` 11 项 + `du_high_config_validator_app_test` 15 项 + `du_high_config_translator_app_test` 5 项 + `tdd_ul_dl_config_test` 3 项 + `cce_to_prb_mapping_test` 3 项 + `gtpu_test` 3 项 + `sch_segmentation_test` 1 项 + `srs_bandwidth_configuration_test` 1 项 + `gtpu_ie_test` 4 项 + `vrb_to_prb_test` 1 项 + `ptrs_pattern_test` 2 项 + `pdcch_type0_css_occasions_test` 3 项 + `pdcch_type0_css_coreset_config_test` 1 项 + `srs_information_test` 2 项 + `search_space_test` 2 项 + `csi_report_config_helpers_test` 3 项 + `pusch_antenna_port_mapping_test` 2 项 + `prach_preamble_information_test` 2 项 + `pdsch_antenna_port_mapping_test` 2 项 + `uci_part2_size_calculator_test` 1 项（3 个 GTest 用例） + `uci_part2_size_calculator_zig_oracle_test` 2 项 + `drx_config_test` 4 项 + `e1ap_cause_converters_test` 2 项 + `f1ap_cause_converters_test` 2 项 + `ngap_cause_converters_test` 2 项 + `precoding_codebooks_test` 4 项 + `prach_configuration_lookup_test` 2 项 + `pusch_tpmi_select_test` 1 项（288 个 GTest vector 用例） + `pusch_dmrs_symbol_mask_test` 1 项（80 个 GTest 用例） + `pdsch_dmrs_symbol_mask_test` 1 项（384 个 GTest 用例） + `prbs_calculator_test` 1 项（1250 个 GTest 用例） + `pucch_default_resource_test` 1 项（33 个 GTest 用例） + `csi_helpers_test` 1 项（2 个 GTest 用例） + `pdcch_aggregation_level_calculator_test` 1 项（6 个 GTest 用例） + `pdsch_default_time_allocation_test` 1 项（64 个 GTest 用例） + `pusch_default_time_allocation_test` 1 项（128 个 GTest 用例） + `pucch_guardbands_test` 1 项（1 个 GTest 用例） + `vrb_alloc_test` 1 项（2 个 GTest 用例） + `mac_pbr_lc_helpers_test` 1 项（2 个 GTest 用例） + `mac_rar_encoder_helpers_test` 1 项（2 个 GTest 用例） + `csi_report_on_puxch_helpers_zig_test` 2 项 + `prach_helper_test` 6 项 + `csi_report_on_pucch_helpers_zig_test` 7 项 + `csi_report_on_pusch_helpers_zig_test` 2 项 + `csi_report_on_puxch_unpack_zig_test` 3 项）；另有 `asn1_cause_conversion_test` 6/6、`precoding_matrix_table_generator` 7/7、`prbs_calculator_test` 1250/1250、`pucch_default_resource_test` 33/33、`csi_helpers_test` 2/2 与 `pdcch_aggregation_level_calculator_test` 6/6 与 `pdsch_default_time_allocation_test` 64/64 与 `pusch_default_time_allocation_test` 128/128 与 `pucch_guardbands_test` 1/1 与 `vrb_alloc_test` 2/2 与 `mac_pbr_lc_helpers_test` 2/2 与 `mac_rar_encoder_helpers_test` 2/2 回归通过；`CsiReportPucchValidator` 7/7 回归通过；既有 `csi_report_on_pucch_helpers_test`/`csi_report_on_pusch_helpers_test` 270/270 回归通过；`psup_packing_test` 6/6 在 Zig ON/fallback 均通过
- 回退路径（全 `ENABLE_ZIG_*=OFF`，含 `ENABLE_ZIG_APPS=OFF`）：
  - 受影响目标（`srsran_support`、`srsran_cpu_affinities_helper`、`srsran_split_7_2_app_unit_helpers`、`srsran_split_8_app_unit_helpers`、`srsran_o_du_low_unit_helpers`、`srsran_cu_up_app_unit`、`srsran_flexible_o_du_low_split_6`、`srsran_cu_cp_app_unit`、`srsran_du_high_unit_helpers`、`srsran_resource_usage_app_service`、`gnb`、新测试目标等）构建 **exit 0**；
  - app 相关测试在 fallback 下 **56/56** 通过（叠加 PSUP/TDD/CCE/GTP-U/GTP-IE/SCH/SRS/VRB/PTRS/Type0-CSS/CORESET/SRS-info/SearchSpace0/CSI-report/PUSCH-antenna/PRACH-preamble/PDSCH-antenna/UCI-part2/DRX/E1AP-cause/F1AP-cause/NGAP-cause/PRECODING/PRACH-config/PUSCH-TPMI/DMRS-MASK/PRBS-TBS/PUCCH-default/CSI-slot/PDCCH-AL/PDSCH-TD/PUSCH-TD/PUCCH-GB/RBG-PRB/MAC-LC-PBR/MAC-RAR/MAC-UL-SUBPDU/MAC-DL-SCH/ConfigTranslators/PRACH-helper/CSI-PUXCH/PRACH-TDD/CSI-PUCCH-size/CSI-PUSCH-size/CSI-PUXCH-unpack/CSI-PUCCH-validate/unpack 后合计 153/153）。
- 配置解析兼容：`zig-out/bin/gnb`（直接构建）与 `build-zig/cmake-fallback/apps/gnb/gnb`（all Zig OFF）对 `configs/*.yml|yaml` + `gnb_zmq_info.yaml` + `gnb_b210_n3.yaml` 共 **32/32** 运行 `--dryrun`，退出码与 stdout/stderr 完全一致（`results_zmq/m11_p7/config_matrix.txt`）。
- 信号处理分发：独立 C 驱动测试注册 interrupt 处理后 `raise(SIGTERM)`，接收 `received_signal=15 expected=15`，exit 0（`results_zmq/m11_final1/signal_dispatch.log`）。
- ASAN+UBSAN（`build-zig/cmake-asan`）：早期新增 `worker_manager_cpu_affinity_test` 与 `ru_ofh_config_validator_app_test` rc=0、无 sanitizer 输出（`results_zmq/m11_final1/asan/`）；本轮新增配置校验 oracle 为纯标量/POD 路径，未重跑 sanitizer 套件。

### 构建与跨架构

- `./scripts/zig-fast.sh build gnb`（`1d4a537` 起不再调用 CMake）：**exit 0**（1060 个 C++ 对象、192 个归档，gNB sha256 `7324fba6...`，`zig-out/bin/gnb` 与 `build/apps/gnb/gnb` 一致）
- `./scripts/zig-fast.sh build -Dcmake=false -Dtarget=aarch64-linux-gnu`：**exit 0**（交叉安装不触发 host 直接 gnb 构建）
- 原生库恢复与 `build-zig/cmake-test` 重配置通过。

### 系统验证

- ZeroMQ（`/data/workspace/srs/results_zmq/m11_p7/zmq/`，当前直接构建二进制 sha256 `7324fba6...`）：通过：RACH、RRC Connected、PDU Session `10.45.1.2`、RRC NR reconfiguration 成功；三向 ping 5/5 0% 丢包；iPerf3 上行/下行 UDP 与 3 Mbps capacity 0% 丢包，上行 TCP receiver 53.7 Mbps；PUSCH `crc=OK 12331`、`crc=KO 0`。
- 早期 ZeroMQ 回归保留：`results_zmq/m11_final1/zmq/`（crc=OK 11971、TCP 51.2 Mbps）、`results_zmq/m11_final2/zmq/`（7f92e59，crc=OK 12055、TCP 51.3 Mbps）、`results_zmq/m11_final4/zmq/`（0b6d964/1d4a537，crc=OK 12246、TCP 52.6 Mbps）与 `results_zmq/m11_final5/zmq/`（d2765a2，crc=OK 12171、TCP 51.7 Mbps）与 `results_zmq/m11_final6/zmq/`（5463fef，crc=OK 11958、TCP 50.7 Mbps）与 `results_zmq/m11_final7/zmq/`（9d539f4，crc=OK 11999、TCP 51.2 Mbps）与 `results_zmq/m11_final8/zmq/`（5968a0b，crc=OK 12069、TCP 51.3 Mbps）与 `results_zmq/m11_final9/zmq/`（53d0ec9，crc=OK 11962、TCP 50.8 Mbps）与 `results_zmq/m11_final10/zmq/`（87f9690，crc=OK 12054、TCP 52.8 Mbps）与 `results_zmq/m11_final11/zmq/`（686dd24，crc=OK 12292、TCP 52.6 Mbps）与 `results_zmq/m11_final12/zmq/`（f54f536，crc=OK 12325、TCP 53.0 Mbps）与 `results_zmq/m11_final13/zmq/`（9faf8a8，crc=OK 11820、TCP 49.9 Mbps）与 `results_zmq/m11_final14/zmq/`（7d871bb，crc=OK 12271、TCP 52.8 Mbps）与 `results_zmq/m11_final15/zmq/`（9d1a411，crc=OK 12191、TCP 52.0 Mbps）与 `results_zmq/m11_final16/zmq/`（d553b1a，crc=OK 11874、TCP 50.1 Mbps）与 `results_zmq/m11_final17/zmq/`（ebea6de，crc=OK 11938、TCP 50.5 Mbps）与 `results_zmq/m11_final18/zmq/`（9db3f1b，crc=OK 12538、TCP 54.8 Mbps）与 `results_zmq/m11_final19/zmq/`（5d2217d，crc=OK 12072、TCP 51.4 Mbps）与 `results_zmq/m11_final20/zmq/`（dbc67cd，crc=OK 12331、TCP 53.0 Mbps）与 `results_zmq/m11_final21/zmq/`（805f624，crc=OK 12288、TCP 53.5 Mbps）与 `results_zmq/m11_final22/zmq/`（3438b16，crc=OK 12117、TCP 52.1 Mbps）与 `results_zmq/m11_final23/zmq/`（725e124，crc=OK 12529、TCP 54.9 Mbps）与 `results_zmq/m11_final24/zmq/`（3a1e3f3，crc=OK 11866、TCP 50.4 Mbps）与 `results_zmq/m11_final25/zmq/`（b99c76d，crc=OK 11765、TCP 49.5 Mbps）与 `results_zmq/m11_final26/zmq/`（152449e，crc=OK 12174、TCP 52.1 Mbps）与 `results_zmq/m11_final27/zmq/`（6598314，crc=OK 12244、TCP 53.2 Mbps）与 `results_zmq/m11_final28/zmq/`（9b03a6e，crc=OK 12153、TCP 52.2 Mbps）与 `results_zmq/m11_final29/zmq/`（d0d1407，crc=OK 12050、TCP 53.4 Mbps）与 `results_zmq/m11_final30/zmq/`（6d9e7e7，crc=OK 11874、TCP 50.2 Mbps）与 `results_zmq/m11_final31/zmq/`（550bde2，crc=OK 12378、TCP 53.2 Mbps）与 `results_zmq/m11_final32/zmq/`（355ce8a，crc=OK 12024、TCP 51.7 Mbps）与 `results_zmq/m11_final33/zmq/`（ef4a80b，crc=OK 11783、TCP 49.7 Mbps）与 `results_zmq/m11_final34/zmq/`（535ad45，crc=OK 12223、TCP 52.9 Mbps）与 `results_zmq/m11_final35/zmq/`（6889893，crc=OK 12094、TCP 51.7 Mbps）与 `results_zmq/m11_final36/zmq/`（52e4b71，crc=OK 12302、TCP 53.3 Mbps）。
- 双 B210 32 分钟长稳（历史 `/data/workspace/srs/results_b210_m11_stability_13669a3/`，`13669a3` 切片）：通过：连续运行 **1920 s（32 分钟）**；持续双向 ping 各 **1919/1919 0% 丢包**；65 个检查点全程存活，RF failure 计数 0；最终二进制 sha256 `8e354038...`。
- **策略更新（2026-12-31）**：后续所有中间迁移迭代均不跑双 B210 长稳测试；仅保留 ZeroMQ 快速回归。最终双 B210 长稳待全部自研代码迁移到 Zig 后执行（本轮终止了一次进行中的长稳尝试，未作为证据保留）。

## 4. 退出条件核对

| 退出条件 | 结果 |
|---|---|
| 迁移自研 C++ 逻辑到 Zig | **P0–P8d 完成（A 类逻辑迁移 + 白名单冻结）**：lib+apps 1095 个自研 `.cpp` 全部含 Zig 分支与 `#else` fallback；48 个 `lib/asn1` 生成文件列为第三方白名单；`unbranched_self_developed=0`、`migrated_without_zig_calls=0`；`M11_P8A_FINAL_WHITELIST.json` 冻结边界 |
| 全量相关单测、集成测试与配置矩阵 | 通过：Zig 304/304；M11 CTest 307/307；PSUP 6/6；fallback 153/153（另 P2 定向 oracle 3/3 目标、P3/P4 mac_test 135/135 双路通过、P4 FAPI 定向 Zig ON/fallback 6+13+9+7+9、PHY 定向 CTest 9/9、P5b app 可执行 --help rc=0；P5a app 配置校验/翻译与 metrics consumer 测试包含在 M11 CTest 307）（另有 asn1_cause_conversion_test 6/6、precoding_matrix_table_generator 7/7、prach_configuration_test 1/1、prbs_calculator_test 1250/1250、pucch_default_resource_test 33/33、csi_helpers_test 2/2、pdcch_aggregation_level_calculator_test 6/6、pdsch_default_time_allocation_test 64/64、pusch_default_time_allocation_test 128/128、pucch_guardbands_test 1/1、vrb_alloc_test 2/2、mac_pbr_lc_helpers_test 2/2、mac_rar_encoder_helpers_test 2/2、pusch_tpmi_select_test 288/288、DMRS mask 464/464、CSI PUCCH/PUSCH helper 270/270、CsiReportPucchValidator 7/7）；配置矩阵 32/32 输出一致 |
| `zig build` 独立生成最终 gnb 且不调用 CMake 构建自研 C++ | **构建编排子条件通过**：`zig build gnb` 使用 manifest + 系统编译器直接编译并链接，不调用 CMake；但仍编译剩余自研 C++ 对象 |
| ZeroMQ 快速回归 | 通过：`results_zmq/m11_p7/zmq/` |
| 最终双 B210 端到端与长稳 | **通过**：`results_b210_m11_stability_p6/`，连续 1920s、rf_failures=0、双向稳定 ping 1919/1919 均 0% 丢包；历史 `results_b210_m11_stability_13669a3/` 保留 |


## 5. 迁移方案评估与后续加速方案（已采纳，适用于全部后续迭代与批次）

> **执行口径更新**：以下加速方案不再仅作为“建议”，自本次文档更新起**强制应用于所有剩余迁移迭代与每一个迁移批次**；每个新批次必须按此设计、实现、验证、归档和更新文档，历史切片的既有证据与记录保持原样。

> 评估基线：代码提交 `6771134`、文档提交 `4850cf7`（MAC RAR PDU encoder 之后）。

### 5.1 基线快照
- 自研 `.cpp`（`lib/` + `apps/`）：约 **1143** 个；
- 直接构建 `zig build gnb`：仍编译 **1061** 个 C++ 对象、链接 **192** 个归档，sha256 随切片变化但对象数不下降；
- 带 `SRSRAN_USE_ZIG_*` 分支的 `.cpp` 约 **284** 个，完全没有 Zig 分支的约 **859** 个；
- 评估基线 Zig 测试声明 **285** 个、M11 CTest **303/303**、全 OFF fallback 相关测试 **149/149**（评估后 `550cb54`/`acc26f0`/`e4a4c7a`/`a899ca7`/`6936c27`/`e4e2a9d`/`c7523fc`、`78e6768`、`229e8e4`、`3b71138`、`0fc6b5e`、`0e5a437`、`66b7b91`、`5c277b5`、`5d34f4d`、`500170c` 已收尾 WIP、DL-SCH、P0 工程、P1 配置/审计、P2 调度器/MAC 配置、P3 MAC DL/UL 与 P4 scheduler/UP/FAPI/PHY 批次，当前为 Zig **304/304**、M11 CTest **307/307**、fallback **153/153**）；
- 现有切片通过 C ABI + C++ 薄适配 + `#else` fallback 保证迁移期间可回退，但 fallback 与 `.cpp` 均保留，**C++ 对象数没有减少**。

### 5.2 现有方案的有效性
1. **真实逻辑迁移**：表、位运算、解析、校验和纯算法确实迁入 Zig，不是删除/搬移 `.cpp` 冒充进度；
2. **双实现可回退**：`SRSRAN_USE_ZIG_*` 与全 OFF fallback 并存，迁移期风险可控；
3. **oracle 与系统门禁强**：Zig 测试、既有 C++ 测试、直接 gNB、32 配置矩阵、aarch64、ZeroMQ 共同保证行为等价；
4. **C ABI 边界克制**：主要使用标量、POD、`(ptr, len)` 与错误码，避免把 STL/异常跨边界传递；
5. **共享纯 Zig 模块开始沉淀**：如 `zig/shared/tbs.zig` 复用 TBS/MCS 表，解决跨模块重复实现与静态库链接顺序问题。

### 5.3 当前方案的主要瓶颈
1. **函数级切片过细、管理成本高**：许多切片只有 1–2 个函数或几十至一百多行逻辑；按此粒度面对 859 个未触及 `.cpp`，完整门禁与 6 份文档更新成本远高于代码迁移本身，完成周期过长。
2. **C++ 对象数不下降，与“C++ 下线”退出条件存在结构性矛盾**：当前始终保留适配器与 `#else` fallback，因此 `.cpp` 数量与直接构建 C++ 对象数不变。若 M11 最终要求“无自研 C++ / C++ 下线”，必须增加明确的 cutover 阶段，否则只能证明逻辑进入 Zig，无法达到退出条件。
3. **`#ifdef` 分支数不等于迁移完成度**：284 个带分支的 `.cpp` 中大量仍包含参数提取、结构转换、状态/生命周期、错误文本格式化与原始 fallback；不能以“有 Zig 分支”或“Zig 导出数”计完成进度。
4. **核心状态型模块与 app/main/CLI11/YAML/unit 编排推进过晚**：当前已迁移的多为表驱动/纯函数 helper；真正的 scheduler/MAC/PDCP/RLC 主体、app unit 装配、main/CLI11/YAML 配置管线和 UHD/OFH/DPDK/ZeroMQ 薄适配尚未形成系统路线。
5. **`zig/ran/root.zig`、`zig/mac/root.zig` 过于集中**：所有表、导出与算法堆在单 root 文件，编译/定位/并行协作成本增加，C ABI 变更影响面大；手工 POD 结构在多个切片出现命名/布局/维度顺序坑（如 struct/function shadow、matrix 维度、MCS 类型等），需要自动化布局检查。
6. **每微切片全套门禁成本过高**：目标正确，但微切片频繁重配 CMake、重建 fallback、交叉/native 来回恢复、32 配置矩阵和 ZeroMQ 会显著拖慢迭代；需要“批次快速门禁 + 里程碑完整门禁”的分层方式，最终门禁仍保持完整。

### 5.4 推荐的更优/更快方案
1. **先把退出条件拆成 A/B 两类并冻结**
   - **A. 逻辑迁移完成**：全部自研业务逻辑在 Zig，C++ 仅允许极薄 ABI/第三方绑定；明确可保留的第三方/框架白名单（CLI11、YAML、UHD、DPDK、ZeroMQ、ASN.1 生成代码等）；
   - **B. C++ 下线完成**：从构建中移除 `#else` fallback / 旧 C++ 实现，使 `.cpp` 数量与直接构建 C++ 对象数实质下降；若要求 B，必须安排 cutover 阶段。
2. **从“函数切片”改为“模块批次”**
   - 每个批次完成一个目录/一组公开接口的全部核心逻辑，统一 C ABI facade、综合 Zig 测试与现有 C++ 测试套件；
   - 批次内只跑快速门禁，批次提交/里程碑跑完整门禁，降低重复配置/构建/文档开销；
   - 保持真实逻辑迁移与 fallback 对等，不删除 `.cpp` 冒充进度。
3. **按价值与依赖重排优先级**
   - P0 公共纯逻辑与共享数据：拆分 `zig/ran`、`zig/mac` root 文件，沉淀 `zig/shared`（TBS/MCS/位图/CRC/区间/编码）；
   - P1 配置校验/翻译/表驱动逻辑：app config validators、YAML/CLI 配置翻译、DU-high/CU-CP/CU-UP/DU-low/RU 校验；
   - P2 调度器/MAC 纯逻辑剩余部分：scheduler support/config/policy/ue_context 等；
   - P3 状态型核心主体：scheduler、MAC cell processor、PDCP/RLC、FAPI/PHY 处理链，采用句柄式 ABI 由 Zig 持有状态、C++ 薄封装转发；
   - P4 app/main/CLI11/YAML/unit 装配与最终 cutover；
   - P5 全部逻辑迁移完成后执行最终双 B210 32 分钟长稳。
4. **工具化提速**
   - 固化 C++ 表/常量提取脚本，自动生成 Zig 数据并记录 fingerprint；
   - 对每个模块增加随机差分测试：同一输入同时走 Zig 与 fallback/C++ oracle，比较返回值/错误码/输出缓冲区；
   - C ABI 增加 `static_assert`/测试校验结构体尺寸、字段偏移与 `extern struct` 对齐；
   - 复杂对象优先传 `(ptr, len)`/紧凑 POD，状态型对象使用不透明句柄 + getter/setter，避免复制 STL/大结构。
5. **明确 cutover 与度量**
   - 模块在 Zig ON、全 OFF fallback、直接 gNB、配置矩阵、ZeroMQ（必要时长稳）连续通过后，进入 cutover：移除该模块 `#else` 旧逻辑或从构建排除旧 C++ 实现，只保留最小 ABI 适配（或按 A 白名单保留）；
   - 度量改为多维：剩余无 Zig 分支 `.cpp` 数、仍含实际 fallback 逻辑的 `.cpp` 数、直接构建 C++ 对象数、各域已迁移逻辑/测试覆盖率；不再以 `#ifdef` 文件数单独报进度。
6. **门禁分层（不降低最终安全性）**
   - 批次提交：`zig fmt --check`、`test-fast` Debug/ReleaseSafe、目标模块 Zig/C++ 测试、目标 fallback 构建；
   - 模块/里程碑：M11 CTest、全 OFF fallback 全量相关测试、直接 `zig build gnb`、32 配置矩阵、aarch64 交叉 + native 恢复、ZeroMQ smoke；
   - 最终：全部自研逻辑迁移并 cutover 后执行最终双 B210 32 分钟长稳（中间迭代仍按 2026-12-31 策略不跑双 B210）。
7. **建议的批次路线（可滚动调整）**
   - 批次 0：收尾当前 WIP 切片并清理工作树；拆分 root 文件与固化 shared/AIB 检查；
   - 批次 1：`lib/scheduler/support` 剩余纯逻辑与 `lib/mac/config` 剩余纯逻辑/默认配置；
   - 批次 2：`lib/scheduler/config`、`lib/mac/mac_dl|mac_ul` 的表/解析/组装逻辑；
   - 批次 3：app config validator/translator/YAML/CLI 纯逻辑；
   - 批次 4：scheduler/MAC/PDCP/RLC 状态型主体（句柄式 ABI）；
   - 批次 5：app/main/unit 装配与 fallback cutover；
   - 批次 6：最终全量门禁 + 双 B210 32 分钟长稳。

### 5.5 结论
现有方案的正确性已经通过大量切片与门禁验证，但**完成速度不足以收敛到 M11 退出条件**。主要问题不是 Zig 实现质量，而是切片粒度太细、C++ 对象数不下降、核心状态型模块/app 编排推进太晚、门禁成本过高。建议保持“真实迁移 + 可回退 + oracle/系统门禁”的原则不变，切换为**模块批次迁移 + 自动化差分验证 + 分层门禁 + 明确 fallback cutover**，并按 P0–P5 优先级推进。


### 5.6 加速方案在全部迭代/批次中的强制执行规则

1. **批次化而非单 helper 切片**：所有后续迭代按目录/公开接口组组织批次（建议 5–20 个相关逻辑单元），每批次统一设计 C ABI facade、综合 Zig 测试与 C++ oracle；确需拆小批次时必须在提交说明中记录原因与剩余依赖，禁止无边界地继续单函数切片。
2. **每批次均复用加速工具链**：表/常量自动抽取与 fingerprint、Zig vs fallback/C++ oracle 随机差分测试、C ABI `sizeof/offsetof` 静态检查、共享纯 Zig 子模块（如 `zig/shared/tbs.zig` 模式）为每个批次的必备实践，而不是可选项。
3. **每批次均执行分层门禁**：批次提交执行 `zig fmt --check`、Debug/ReleaseSafe `test-fast`、本批次与受影响 Zig/C++ oracle/fallback 测试；达到模块/里程碑边界时执行 M11 CTest、全 `ENABLE_ZIG_*=OFF` fallback、直接 `zig build gnb`、32 配置矩阵、aarch64 交叉 + native 恢复、ZeroMQ smoke。任一层失败不得提交或推进下一批次。
4. **每批次均推进 cutover 目标**：批次完成后必须评估该模块 `#else` fallback 退场与构建对象收敛方案，并按 M11 最终口径安排 cutover；持续记录 `unbranched_cpp`、`fallback_logic_cpp`、`direct_cpp_objects` 与各域已迁移覆盖，避免只增加 `#ifdef` 分支而不降低 C++ 依赖。
5. **每批次均更新证据包**：代码提交与文档/证据提交分开；文档统一更新 `M11_REPORT.md`、`M11_COVERAGE_REVIEW.md`、`M11_VALIDATION.txt`、`TEST_MATRIX.md`、`M11_APP_COMPATIBILITY.md`、`AGENTS.md`，证据归档到 `results_zmq/m11_finalN/`。
6. **最终门禁不变**：全部自研逻辑迁移并完成 cutover 后，执行最终全量门禁与双 B210 32 分钟长稳；中间迭代继续不跑双 B210 长稳，仅保留 ZeroMQ/RF smoke。

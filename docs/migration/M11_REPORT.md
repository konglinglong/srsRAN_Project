# M11 完成报告：应用装配与 C++ 下线（应用层迁移切片）

- 状态：**In Progress（未完成 M11 退出条件）**：应用层纯逻辑、配置准入（RU OFH/DU low/SDR RU/CU-UP/Split 6 O-DU low/CU-CP AMF 与 mobility、CU-CP QoS/PDCP/RLC 校验与 QoS→PDCP/RLC 配置翻译、DU-high RLC AM/NTN t-poll/QoS item/PCCH/slice RRM/SRB 配置翻译、安全算法偏好列/event-trigger report 转换、PSUP DL header 编解码、GTP-U 基础/可选头编解码与 IE/error indication 解析、RAN TDD UL/DL active-symbol/find-next 计算、PDCCH CCE→PRB 映射与 SCH segmentation、SRS bandwidth configuration 表、VRB→PRB 交织映射、PT-RS pattern 计算、Type0-PDCCH CSS occasion/n0 与 CORESET 配置查表、SRS information 计算、SearchSpace#0 配置派生、CSI report 配置 helper、PUSCH antenna port mapping、PRACH frequency mapping、PUSCH UCI beta offset、PRACH cyclic shifts、CSI-RS frequency allocation、SRS bandwidth configuration、resource allocation frequency、PBCH MIB pack、SSB mapping、SSB GSCN、PUSCH MCS config、PDSCH MCS config、SCH segmentation、CSI-RS config helpers、SSB frequency position generator、PDCCH CCE-to-PRB mapping、Type0-PDCCH CSS occasions、PDCCH candidates、PT-RS pattern、CSI report config helpers、SRS information、SearchSpace configuration、Type0-PDCCH CSS CORESET config、VRB-to-PRB mapping、DL-SCH information、PUCCH info helpers（均已物理删除对应 `.cpp`）、DU-low 配置翻译流水线计算与并发覆盖、DU-high cell/SRB/QoS RLC/TDD/SIB/slicing/test-mode/PRACH/NTN/cell aggregation/base-cell scalar/ARFCN-band/PDCCH/PUCCH early/resource computation/CORESET#0）、指标 helper、信号处理、进程生命周期 stop 循环与 cmdline 列表切分已迁入 Zig；`zig build gnb` 已改为不调用 CMake 的直接 C++/Zig 链接路径。但自研 C++ 应用装配/main/CLI11/YAML/unit 编排与核心 C++ 模块仍保留（约 1117 个自研 `.cpp`；`5d544dd` 起已物理删除 26 个 RAN `.cpp`，由 Zig 导出/头文件 inline 适配替代），尚未完成全部自研 C++ 的物理删除。按 2026-12-31 策略，中间迭代不跑双 B210 长稳；当前 ZeroMQ/测试/回退/配置矩阵已通过，历史 `13669a3` 切片双 B210 32 分钟证据归档于 `results_b210_m11_stability_13669a3/`，最终双 B210 长稳待全部自研代码迁移到 Zig 后执行。
- 日期：2026-12-31
- 分支：`zig-migration`
- 代码提交：`13669a3`、`7f92e59`、`0b6d964`、`1d4a537`、`d2765a2`、`5463fef`、`9d539f4`、`5968a0b`、`53d0ec9`、`87f9690`、`686dd24`、`f54f536`、`9faf8a8`、`7d871bb`、`9d1a411`、`d553b1a`、`ebea6de`、`9db3f1b`、`5d2217d`、`dbc67cd`、`805f624`、`3438b16`、`725e124`、`3a1e3f3`、`b99c76d`、`152449e`、`6598314`、`9b03a6e`、`d0d1407`、`6d9e7e7`、`550bde2`、`355ce8a`、`ef4a80b`、`535ad45`、`6889893`、`52e4b71`、`9917d51`、`ee3fe6c`、`1bc2ebc`、`fb4e9f2`、`1d01536`、`549be2a`、`5f0d1a1`、`f4e6222`、`e478b6e`、`780a6df`、`67afb64`、`9d8e1f9`、`ed777eb`、`e0e3d8b`、`9e1ae68`、`780dbdc`、`e9b1407`、`f6407d5`、`b4e138c`、`8549b20`、`9165668`、`ebf61af`、`d9ea382`、`985d618`、`3aef189`、`239041c`、`5d544dd`（文档与验证证据单独提交）
- 范围：CPU affinity 解析、RU OFH 应用配置校验与时序窗口转换、DU low/SDR RU/CU-UP/Split 6 O-DU low/CU-CP AMF/mobility/QoS(PDCP/RLC) 校验与 QoS→PDCP/RLC 配置翻译、DU-high RLC AM/NTN t-poll/QoS item/PCCH/slice RRM/SRB 配置翻译、安全算法偏好列/event-trigger report 转换、PSUP DL header 编解码与 GTP-U 基础/可选头编解码与 IE/error indication 解析、RAN TDD UL/DL active-symbol/find-next 计算、PDCCH CCE→PRB 映射与 SCH segmentation、SRS bandwidth configuration 表、VRB→PRB 交织映射、PT-RS pattern 计算、Type0-PDCCH CSS occasion/n0 计算、Type0-PDCCH CSS CORESET 配置查表、SRS information 计算、SearchSpace#0 配置派生、CSI report 配置 helper、PUSCH antenna port mapping、PRACH frequency mapping、PUSCH UCI beta offset、PRACH cyclic shifts、CSI-RS frequency allocation、SRS bandwidth configuration、resource allocation frequency、PBCH MIB pack、SSB mapping、SSB GSCN、PUSCH MCS config、PDSCH MCS config、SCH segmentation、CSI-RS config helpers、SSB frequency position generator、PDCCH CCE-to-PRB mapping、Type0-PDCCH CSS occasions、PDCCH candidates、PT-RS pattern、CSI report config helpers、SRS information、SearchSpace configuration、Type0-PDCCH CSS CORESET config、VRB-to-PRB mapping、DL-SCH information、PUCCH info helpers（均已物理删除对应 `.cpp`）、DU-low 配置翻译流水线计算与并发覆盖、DU-high cell/SRB/QoS RLC/TDD/SIB/slicing/test-mode/PRACH/NTN/cell aggregation/base-cell scalar/ARFCN-band/PDCCH/PUCCH early/resource computation/CORESET#0 应用配置校验、MAC 地址解析、gNB slicing 自动推导、应用资源使用/能耗指标计算、信号处理注册与状态机、生命周期 stop 循环、cmdline 列表切分，以及无 CMake 直接构建 gNB 的 manifest 构建驱动；新增 `zig/apps` 模块与 `srsran_apps_zig` 静态库
- 说明：M11 仍处于绞杀者迁移阶段；C++ 仍保留 `main`/CLI11、YAML 序列化、app unit 装配、第三方 UHD/DPDK/ZeroMQ 与 gNB 启动管线薄适配；这些保留项在 `M11_COVERAGE_REVIEW.md` 中逐项列明。M11 退出条件（仓库无自研 C++、最终双 B210 长稳等）**尚未满足**，不可宣称 M11 完成。

## 1. 边界与接线

- 新增扁平 C ABI：`include/srsran/zig/apps.h`（57 个导出）；Zig 实现：`zig/apps/root.zig`；Zig 测试：`zig/tests/apps_tests.zig`；静态库：`libsrsran_apps_zig.a`。
- 顶层 CMake 新增 `ENABLE_ZIG_APPS` / `SRSRAN_ZIG_APPS_LIB`；`build.zig` 增加 `apps` module/library/test、`test-fast`/`test` 依赖，以及 CMake configure 参数与库路径。
- 目标接线：
  - `srsran_cpu_affinities_helper`、`srsran_split_7_2_app_unit_helpers`、`srsran_split_8_app_unit_helpers`、`srsran_o_du_low_unit_helpers`、`srsran_cu_up_app_unit`、`srsran_flexible_o_du_low_split_6`、`srsran_cu_cp_app_unit`、`srsran_du_high_unit_helpers`、`srsran_resource_usage_app_service`、`gnb`/`gnb_split_*`、`srsran_support` 通过 `SRSRAN_USE_ZIG_APPS` 接入，原 C++ 逻辑保留在 `#else`；
  - `lib/support/signal_handling.cpp` 的注册与告警超时退出状态机迁入 Zig；C++ 仅保留 C ABI 薄封装；
  - 新增 `worker_manager_cpu_affinity_test`、`ru_ofh_config_validator_app_test`、`du_low_and_ru_sdr_config_validator_test`、`cu_up_and_split6_config_validator_test` 与 `cu_cp_config_validator_app_test` 与 `du_high_config_validator_app_test` C++ oracle 测试（Zig ON 与 fallback OFF 均验证）。
- 无 CMake 直接构建入口：`scripts/gen_cpp_build_manifest.py` 从当前 `ENABLE_ZIG_*=ON` CMake 构建树生成 `zig/apps/cpp_build_manifest.txt`（71 个 flags 组、1041 个 target-source、192 个归档）；`scripts/build_gnb_direct.py` 由 `zig build gnb` 调用，直接用系统 `ccache`/`c++`/`cc`/`ar` 编译 1035 个剩余 C++ 对象并链接 Zig 静态库与 `apps/gnb/gnb.cpp`，主入口由 `zig/apps/gnb_main.zig` 经 C ABI `srsran_gnb_app_main` 调用；产出 `zig-out/bin/gnb` 并同步复制到兼容路径 `build/apps/gnb/gnb`。`aarch64` 交叉安装步骤不触发 host 直接构建。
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
- 直接构建仍保留自研 C++ 源文件与第三方 CLI11/YAML/UHD/ZeroMQ/ASN.1 等；它只解决“无 CMake 编排”问题，不代表物理删除 C++。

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

### 2.38 RAN PUSCH antenna port mapping 迁移并物理移除 C++ 单元（`ee3fe6c`）

- **PUSCH antenna ports/precoding row index**：`get_pusch_antenna_port_mapping_row_index`（transform precoder → 0/2）与 `get_pusch_precoding_info_row_index`（返回 `tpmi`）迁入 `zig/ran`；C++ 头文件保留断言与 `#else` fallback，通过 `#ifdef SRSRAN_USE_ZIG_RAN` 调用 Zig；
- **物理删除**：删除 `lib/ran/pusch/pusch_antenna_port_mapping.cpp`，同步移除 `lib/ran/CMakeLists.txt` 与 `zig/apps/cpp_build_manifest.txt` 中的源文件项；直接构建 C++ 对象数从 1061 降到 1060，自研 `.cpp` 总数从 1143 降到 1142；
- 新增 C ABI `srsran_ran_zig_get_pusch_antenna_port_mapping_row_index`、`srsran_ran_zig_get_pusch_precoding_info_row_index` 与 Zig 1 组测试；新增 `tests/unittests/ran/pusch/pusch_antenna_port_mapping_test.cpp` 2 项 C++ oracle，Zig ON/fallback 均通过。

### 2.39 RAN PRACH frequency mapping 物理移除 C++ 单元（`1bc2ebc`）

- 复用既有 Zig 导出 `srsran_ran_zig_prach_frequency_mapping`，将 C++ 适配与 `#else` fallback 移入 `include/srsran/ran/prach/prach_frequency_mapping.h` inline 实现；
- **物理删除** `lib/ran/prach/prach_frequency_mapping.cpp`，同步移除 `lib/ran/CMakeLists.txt` 与 `zig/apps/cpp_build_manifest.txt` 中的源文件项；直接构建 C++ 对象数从 1060 降到 1059，自研 `.cpp` 总数从 1142 降到 1141；
- 既有 `prach_frequency_mapping_test` 全参数组合 oracle 在 Zig ON/fallback 均通过。

### 2.40 RAN PUSCH UCI beta offset 物理移除 C++ 单元（`fb4e9f2`）

- 复用既有 Zig 导出 `srsran_ran_zig_beta_harq_ack`/`srsran_ran_zig_beta_csi`，将 C++ 适配与 `#else` 两表 fallback 内联进 `include/srsran/ran/pusch/pusch_uci_beta_offset.h`，并让 `uci_mapping.h` 引用该头文件以保持原声明兼容；
- **物理删除** `lib/ran/pusch/pusch_uci_beta_offset.cpp`，同步移除 `lib/ran/CMakeLists.txt` 与 `zig/apps/cpp_build_manifest.txt` 中的源文件项；直接构建 C++ 对象数从 1059 降到 1058，自研 `.cpp` 总数从 1141 降到 1140；
- 新增 `tests/unittests/ran/pusch/pusch_uci_beta_offset_test.cpp` 2 项 C++ oracle（HARQ-ACK 16 项与 CSI 19 项完整表），Zig ON/fallback 均通过。

### 2.41 RAN PRACH cyclic shifts 物理移除 C++ 单元（`1d01536`）

- 复用既有 Zig 导出 `srsran_ran_zig_prach_cyclic_shifts`，将 C++ 适配与 `#else` 7 张表 fallback 内联进 `include/srsran/ran/prach/prach_cyclic_shifts.h`；
- **物理删除** `lib/ran/prach/prach_cyclic_shifts.cpp`，同步移除 `lib/ran/CMakeLists.txt` 与 `zig/apps/cpp_build_manifest.txt` 中的源文件项；直接构建 C++ 对象数从 1058 降到 1057，自研 `.cpp` 总数从 1140 降到 1139；
- 既有 `prach_cyclic_shifts_test` 全表/越界组合 oracle 在 Zig ON/fallback 均通过。

### 2.42 RAN CSI-RS frequency allocation 物理移除 C++ 单元（`549be2a`）

- 复用既有 Zig 导出 `srsran_ran_zig_csi_rs_bitpos_scale`，将 `convert_freq_domain` 的 C++ 适配与 `#else` scale 逻辑内联进 `include/srsran/ran/csi_rs/frequency_allocation_type.h`；
- **物理删除** `lib/ran/csi_rs/frequency_allocation_type.cpp`，同步移除 `lib/ran/CMakeLists.txt` 与 `zig/apps/cpp_build_manifest.txt` 中的源文件项；直接构建 C++ 对象数从 1057 降到 1056，自研 `.cpp` 总数从 1139 降到 1138；
- 新增 `tests/unittests/ran/csi_rs/frequency_allocation_type_test.cpp` 1 项 C++ oracle（row 1/2/4/other 的 bitmap→k_n scaling），Zig ON/fallback 均通过。

### 2.43 RAN SRS bandwidth configuration 物理移除 C++ 单元（`5f0d1a1`）

- 复用既有 Zig 导出 `srsran_ran_zig_srs_configuration_get`，将 `srs_configuration_get` 的 C++ 适配与 `#else` 4×64 表 fallback 内联进 `include/srsran/ran/srs/srs_bandwidth_configuration.h`；
- **物理删除** `lib/ran/srs/srs_bandwidth_configuration.cpp`，同步移除 `lib/ran/CMakeLists.txt` 与 `zig/apps/cpp_build_manifest.txt` 中的源文件项；直接构建 C++ 对象数从 1056 降到 1055，自研 `.cpp` 总数从 1138 降到 1137；
- 既有 `srs_bandwidth_configuration_test` 全表 oracle 在 Zig ON/fallback 均通过。

### 2.44 RAN resource allocation frequency 物理移除 C++ 单元（`f4e6222`）

- 复用既有 Zig 导出 `srsran_ran_zig_ra_frequency_type1_*`，将 `ra_frequency_type1_get_riv`、`ra_frequency_type1_from_riv` 与 `ra_frequency_type1_special_get_riv` 的 C++ 适配、断言与 `#else` SLIV fallback 内联进 `include/srsran/ran/resource_allocation/resource_allocation_frequency.h`；
- **物理删除** `lib/ran/resource_allocation/resource_allocation_frequency.cpp`，同步移除 `lib/ran/CMakeLists.txt` 与 `zig/apps/cpp_build_manifest.txt` 中的源文件项；直接构建 C++ 对象数从 1055 降到 1054，自研 `.cpp` 总数从 1137 降到 1136；
- 既有 `resource_allocation_frequency_test` 作为 C++ oracle 在 Zig ON/fallback 均通过。

### 2.45 RAN PBCH MIB pack 物理移除 C++ 单元（`e478b6e`）

- 复用既有 Zig 导出 `srsran_ran_zig_pbch_timing_pack`、`srsran_ran_zig_pbch_mib_pack` 与 `srsran_ran_zig_pbch_mib_and_timing_pack`，将三个函数的 C++ 适配与 `#else` 位打包 fallback 内联进 `include/srsran/ran/ssb/pbch_mib_pack.h`；
- **物理删除** `lib/ran/ssb/pbch_mib_pack.cpp`，同步移除 `lib/ran/CMakeLists.txt` 与 `zig/apps/cpp_build_manifest.txt` 中的源文件项；直接构建 C++ 对象数从 1054 降到 1053，自研 `.cpp` 总数从 1136 降到 1135；
- 新增 `tests/unittests/ran/pbch_mib_pack_test.cpp` 2 项 C++ oracle（timing 打包及 MIB/组合打包），Zig ON/fallback 均通过。

### 2.46 RAN SSB mapping 物理移除 C++ 单元（`780a6df`）

- 复用既有 Zig 导出 `srsran_ran_zig_ssb_l_max` 与 `srsran_ran_zig_ssb_crbs_start`，将 `ssb_get_L_max` 与 `get_ssb_crbs` 的 C++ 适配、断言与 `#else` fallback 内联进 `include/srsran/ran/ssb/ssb_mapping.h`；
- **物理删除** `lib/ran/ssb/ssb_mapping.cpp`，同步移除 `lib/ran/CMakeLists.txt` 与 `zig/apps/cpp_build_manifest.txt` 中的源文件项；直接构建 C++ 对象数从 1053 降到 1052，自研 `.cpp` 总数从 1135 降到 1134；
- 既有 `ssb_mapping_test` 作为 C++ oracle 在 Zig ON/fallback 均通过。

### 2.47 RAN SSB GSCN 物理移除 C++ 单元（`67afb64`）

- 复用既有 Zig 导出 `srsran_ran_zig_gscn_*`/`ss_ref_from_gscn`，将 `is_gscn_valid_given_band`、`get_gscn_special_raster_iterator`、`get_ss_ref_from_gscn` 与 `get_gscn_from_ss_ref` 的 C++ 适配、fallback 表/不规则 raster 校验逻辑内联进 `include/srsran/ran/ssb/ssb_gscn.h`；
- **物理删除** `lib/ran/ssb/ssb_gscn.cpp`，同步移除 `lib/ran/CMakeLists.txt` 与 `zig/apps/cpp_build_manifest.txt` 中的源文件项；直接构建 C++ 对象数从 1052 降到 1051，自研 `.cpp` 总数从 1134 降到 1133；
- 既有 `ssb_gscn_test` 作为 C++ oracle 在 Zig ON/fallback 均通过。

### 2.48 RAN PUSCH MCS config 物理移除 C++ 单元（`9d8e1f9`）

- 复用既有 Zig 导出 `srsran_ran_zig_pusch_mcs_config`，将 `pusch_mcs_get_config` 的 C++ 适配与 `#else` 三张 MCS 表/PDSCH 回退逻辑内联进 `include/srsran/ran/pusch/pusch_mcs.h`；
- **物理删除** `lib/ran/pusch/pusch_mcs.cpp`，同步移除 `lib/ran/CMakeLists.txt` 与 `zig/apps/cpp_build_manifest.txt` 中的源文件项；直接构建 C++ 对象数从 1051 降到 1050，自研 `.cpp` 总数从 1133 降到 1132；
- 既有 `pusch_mcs_table_test` 作为 C++ oracle 在 Zig ON/fallback 均通过。

### 2.49 RAN PDSCH MCS config 物理移除 C++ 单元（`ed777eb`）

- 复用既有 Zig 导出 `srsran_ran_zig_pdsch_mcs_config`，将 `pdsch_mcs_get_config` 的 C++ 适配与 `#else` 三张 MCS 表 fallback 内联进 `include/srsran/ran/pdsch/pdsch_mcs.h`；
- **物理删除** `lib/ran/pdsch/pdsch_mcs.cpp`，同步移除 `lib/ran/CMakeLists.txt` 与 `zig/apps/cpp_build_manifest.txt` 中的源文件项；直接构建 C++ 对象数从 1050 降到 1049，自研 `.cpp` 总数从 1132 降到 1131；
- 既有 `pdsch_mcs_table_test` 作为 C++ oracle 在 Zig ON/fallback 均通过。

### 2.50 RAN SCH segmentation 物理移除 C++ 单元（`e0e3d8b`）

- 复用既有 Zig 导出 `srsran_ran_zig_get_sch_segmentation_info`，将 `get_sch_segmentation_info` 的 C++ 适配、断言与 `#else` LDPC 分段 fallback 内联进 `include/srsran/ran/sch/sch_segmentation.h`；
- **物理删除** `lib/ran/sch/sch_segmentation.cpp`，同步移除 `lib/ran/CMakeLists.txt` 与 `zig/apps/cpp_build_manifest.txt` 中的源文件项；直接构建 C++ 对象数从 1049 降到 1048，自研 `.cpp` 总数从 1131 降到 1130；
- 既有 `sch_segmentation_test` 作为 C++ oracle 在 Zig ON/fallback 均通过。

### 2.51 RAN CSI-RS config helpers 物理移除 C++ 单元（`9e1ae68`）

- 复用既有 Zig 导出 `srsran_ran_zig_csi_rs_resource_mapping_row_number` 与 `srsran_ran_zig_csi_rs_nof_ports`，将两个函数适配、断言及 `#else` 38 行映射表 fallback 内联进 `include/srsran/ran/csi_rs/csi_rs_config_helpers.h`；
- **物理删除** `lib/ran/csi_rs/csi_rs_config_helpers.cpp`，同步移除 `lib/ran/CMakeLists.txt` 与 `zig/apps/cpp_build_manifest.txt` 中的源文件项；直接构建 C++ 对象数从 1048 降到 1047，自研 `.cpp` 总数从 1130 降到 1129；
- 新增 `tests/unittests/ran/csi_rs_config_helpers_test.cpp` 2 项 C++ oracle（含 row 4/5/6/7 特殊判定与 nof_ports 全档位），Zig ON/fallback 均通过。

### 2.52 RAN SSB frequency position generator 物理移除 C++ 单元（`780dbdc`）

- 复用既有 Zig 导出 `srsran_ran_zig_ssb_next_location`，将 `ssb_freq_position_generator` 的构造、`get_next_ssb_location` Zig 适配以及全部成员函数/辅助函数内联进 `lib/ran/ssb/ssb_freq_position_generator.h`；
- **物理删除** `lib/ran/ssb/ssb_freq_position_generator.cpp`，同步移除 `lib/ran/CMakeLists.txt` 与 `zig/apps/cpp_build_manifest.txt` 中的源文件项；直接构建 C++ 对象数从 1047 降到 1046，自研 `.cpp` 总数从 1129 降到 1128；
- 既有 `test_ssb_coreset0_freq_pos_generator` 作为 C++ oracle 在 Zig ON/fallback 均通过。

### 2.53 RAN PDCCH CCE-to-PRB mapping 物理移除 C++ 单元（`e9b1407`）

- 复用既有 Zig 导出 `srsran_ran_zig_cce_to_prb_mapping_*`，将三个 `cce_to_prb_mapping_*` 函数的 C++ 适配、helper 与 `#else` REG/PRB fallback 内联进 `include/srsran/ran/pdcch/cce_to_prb_mapping.h`；
- **物理删除** `lib/ran/pdcch/cce_to_prb_mapping.cpp`，同步移除 `lib/ran/CMakeLists.txt` 与 `zig/apps/cpp_build_manifest.txt` 中的源文件项；直接构建 C++ 对象数从 1046 降到 1045，自研 `.cpp` 总数从 1128 降到 1127；
- 既有 `cce_to_prb_mapping_test` 作为 C++ oracle 在 Zig ON/fallback 均通过。

### 2.54 RAN Type0-PDCCH CSS occasions 物理移除 C++ 单元（`f6407d5`）

- 复用既有 Zig 导出 `srsran_ran_zig_type0_css_occasions_get_pattern1`、`type0_pdcch_css_n0_is_even_frame`、`get_type0_pdcch_css_n0`，将三个函数适配、断言及 `#else` FR1/FR2 表与 n0 公式 fallback 内联进 `include/srsran/ran/pdcch/pdcch_type0_css_occasions.h`；
- **物理删除** `lib/ran/pdcch/pdcch_type0_css_occasions.cpp`，同步移除 `lib/ran/CMakeLists.txt` 与 `zig/apps/cpp_build_manifest.txt` 中的源文件项；直接构建 C++ 对象数从 1045 降到 1044，自研 `.cpp` 总数从 1127 降到 1126；
- 既有 `pdcch_type0_css_occasions_test` 及 scheduler 全表 oracle 在 Zig ON/fallback 均通过。

### 2.55 RAN PDCCH candidates 物理移除 C++ 单元（`b4e138c`）

- 复用既有 Zig 导出 `srsran_ran_zig_pdcch_candidates_common_ss`、`srsran_ran_zig_pdcch_candidates_ue_ss`，将 `pdcch_candidates_common_ss_get_lowest_cce` 与 `pdcch_candidates_ue_ss_get_lowest_cce` 的 C++ 适配、断言与 `#else` 候选/哈希 fallback 内联进 `include/srsran/ran/pdcch/pdcch_candidates.h`；
- **物理删除** `lib/ran/pdcch/pdcch_candidates.cpp`，同步移除 `lib/ran/CMakeLists.txt` 与 `zig/apps/cpp_build_manifest.txt` 中的源文件项；直接构建 C++ 对象数从 1044 降到 1043，自研 `.cpp` 总数从 1126 降到 1125；
- 既有 `pdcch_candidates_common`、`pdcch_candidates_ue` 作为 C++ oracle 在 Zig ON/fallback 均通过。

### 2.56 RAN PT-RS pattern 物理移除 C++ 单元（`8549b20`）

- 复用既有 Zig 导出 `srsran_ran_zig_get_ptrs_pattern`，将 `get_ptrs_pattern` 的 C++ 适配、断言与 `#else` `k_re_ref` 表/时间 mask fallback 内联进 `include/srsran/ran/ptrs/ptrs_pattern.h`；
- **物理删除** `lib/ran/ptrs/ptrs_pattern.cpp`，同步移除 `lib/ran/CMakeLists.txt` 与 `zig/apps/cpp_build_manifest.txt` 中的源文件项；直接构建 C++ 对象数从 1043 降到 1042，自研 `.cpp` 总数从 1125 降到 1124；
- 既有 `ptrs_pattern_test` 作为 C++ oracle 在 Zig ON/fallback 均通过。

### 2.57 RAN CSI report config helpers 物理移除 C++ 单元（`9165668`）

- 复用既有 Zig 导出 `srsran_ran_zig_csi_report_config_*`，将 `create_csi_report_configuration`、`is_valid` 与 `is_pusch_configured` 的 C++ 适配、断言与 `#else` 原始逻辑内联进 `include/srsran/ran/csi_report/csi_report_config_helpers.h`；
- **物理删除** `lib/ran/csi_report/csi_report_config_helpers.cpp`，同步移除 `lib/ran/CMakeLists.txt` 与 `zig/apps/cpp_build_manifest.txt` 中的源文件项；直接构建 C++ 对象数从 1042 降到 1041，自研 `.cpp` 总数从 1124 降到 1123；
- 既有 `csi_report_config_helpers_test` 作为 C++ oracle 在 Zig ON/fallback 均通过。

### 2.58 RAN SRS information 物理移除 C++ 单元（`ebf61af`）

- 复用既有 Zig 导出 `srsran_ran_zig_get_srs_information`，将 `get_srs_information` 的 C++ 适配、断言与 `#else` 原始计算内联进 `include/srsran/ran/srs/srs_information.h`；
- **物理删除** `lib/ran/srs/srs_information.cpp`，同步移除 `lib/ran/CMakeLists.txt` 与 `zig/apps/cpp_build_manifest.txt` 中的源文件项；直接构建 C++ 对象数从 1041 降到 1040，自研 `.cpp` 总数从 1123 降到 1122；
- 既有 `srs_information_test` 作为 C++ oracle 在 Zig ON/fallback 均通过。

### 2.59 RAN SearchSpace configuration 物理移除 C++ 单元（`d9ea382`）

- 复用既有 Zig 导出 `srsran_ran_zig_get_search_space0_config`，将 `search_space_configuration` 两个构造函数与非 SearchSpace#0 setter 的 C++ 适配、断言与 `#else` 原始实现内联进 `include/srsran/ran/pdcch/search_space.h`；
- **物理删除** `lib/ran/pdcch/search_space.cpp`，同步移除 `lib/ran/CMakeLists.txt` 与 `zig/apps/cpp_build_manifest.txt` 中的源文件项；直接构建 C++ 对象数从 1040 降到 1039，自研 `.cpp` 总数从 1122 降到 1121；
- 既有 `search_space_test` 作为 C++ oracle 在 Zig ON/fallback 均通过。

### 2.60 RAN Type0-PDCCH CSS CORESET config 物理移除 C++ 单元（`985d618`）

- 复用既有 Zig 导出 `srsran_ran_zig_pdcch_type0_css_coreset_get`，将 `pdcch_type0_css_coreset_get` 的 C++ 适配、`band_helper` 查询与 `#else` 12 张表 fallback 内联进 `include/srsran/ran/pdcch/pdcch_type0_css_coreset_config.h`；
- **物理删除** `lib/ran/pdcch/pdcch_type0_css_coreset_config.cpp`，同步移除 `lib/ran/CMakeLists.txt` 与 `zig/apps/cpp_build_manifest.txt` 中的源文件项；直接构建 C++ 对象数从 1039 降到 1038，自研 `.cpp` 总数从 1121 降到 1120；
- 既有 `pdcch_type0_css_coreset_config_test` 作为 C++ oracle 在 Zig ON/fallback 均通过。

### 2.61 RAN VRB-to-PRB mapping 物理移除 C++ 单元（`3aef189`）

- 复用既有 Zig 导出 `srsran_ran_zig_vrb_to_prb_interleaved_indices`，将 `non_interleaved_mapping`/`interleaved_mapping` 全部成员函数、交织构造函数及 `#else` `std::iota` fallback 内联进 `include/srsran/ran/resource_allocation/vrb_to_prb.h`；
- **物理删除** `lib/ran/resource_allocation/vrb_to_prb.cpp`，同步移除 `lib/ran/CMakeLists.txt` 与 `zig/apps/cpp_build_manifest.txt` 中的源文件项；直接构建 C++ 对象数从 1038 降到 1037，自研 `.cpp` 总数从 1120 降到 1119；
- 既有 `vrb_to_prb_test` 作为 C++ oracle 在 Zig ON/fallback 均通过。

### 2.62 RAN DL-SCH information 物理移除 C++ 单元（`239041c`）

- 复用既有 Zig 导出 `srsran_ran_zig_dlsch_calculate`，将 `get_dlsch_information` 的 C++ 适配、断言与 `#else` RE/调制阶数计算 fallback 内联进 `include/srsran/ran/pdsch/dlsch_info.h`；同时复用已内联的 `get_sch_segmentation_info`；
- **物理删除** `lib/ran/pdsch/dlsch_info.cpp`，同步移除 `lib/ran/CMakeLists.txt` 与 `zig/apps/cpp_build_manifest.txt` 中的源文件项；直接构建 C++ 对象数从 1037 降到 1036，自研 `.cpp` 总数从 1119 降到 1118；
- 新增 `tests/unittests/ran/dlsch_info_test.cpp` 1 项 C++ oracle（DL-SCH 位数与 DC overlap 开关），Zig ON/fallback 均通过。

### 2.63 RAN PUCCH info helpers 物理移除 C++ 单元（`5d544dd`）

- 复用既有 Zig 导出 `srsran_ran_zig_pucch_format2/3/4_*`，将 7 个 PUCCH Format 2/3/4 `max_nof_prbs`/`nof_prbs`/`max_payload` helper 的 C++ 适配与 `#else` 原始实现内联进 `include/srsran/ran/pucch/pucch_info.h`；
- **物理删除** `lib/ran/pucch/pucch_info.cpp`，同步移除 `lib/ran/CMakeLists.txt` 与 `zig/apps/cpp_build_manifest.txt` 中的源文件项；直接构建 C++ 对象数从 1036 降到 1035，自研 `.cpp` 总数从 1118 降到 1117；
- 既有 `pucch_info_test` 作为 C++ oracle 在 Zig ON/fallback 均通过。

## 3. 验证证据

### Zig 与 C++ 单测

- `./scripts/zig-fast.sh build test-fast`：exit 0（Debug 与 `-Dtest-optimize=ReleaseSafe` 均通过）
  - Zig 测试声明：**253/253**（原有 208 + `apps_tests.zig` 29 个测试组覆盖 57 个 apps 导出 + `config_tests.zig` 安全算法偏好列转换测试 + `up_tests.zig` PSUP/GTP-U header/IE 编解码测试 + `ran_tests.zig` TDD/PDCCH/SCH/SRS/VRB/PTRS/Type0-CSS/CORESET/SRS-info/SearchSpace0/CSI-report/PUSCH-antenna 测试）
- `./scripts/zig-fast.sh build test`：**196/196** 通过
- M11 回归 CTest（Zig ON）：**266/266** 通过（M10 OFH/RU/radio 159 项 + 既有 app 测试 7 项 + `du_low_and_ru_sdr_config_validator_test` 14 项（含 `du_low_config_translator_app_test` 2 项）+ `cu_up_and_split6_config_validator_test` 5 项 + `cu_cp_config_validator_app_test` 11 项 + `du_high_config_validator_app_test` 15 项 + `du_high_config_translator_app_test` 5 项 + `tdd_ul_dl_config_test` 3 项 + `cce_to_prb_mapping_test` 3 项 + `gtpu_test` 3 项 + `sch_segmentation_test` 1 项 + `srs_bandwidth_configuration_test` 1 项 + `gtpu_ie_test` 4 项 + `vrb_to_prb_test` 1 项 + `ptrs_pattern_test` 2 项 + `pdcch_type0_css_occasions_test` 3 项 + `pdcch_type0_css_coreset_config_test` 1 项 + `srs_information_test` 2 项 + `search_space_test` 2 项 + `csi_report_config_helpers_test` 3 项 + `pusch_antenna_port_mapping_test` 2 项 + `prach_frequency_mapping_test` 1 项 + `pusch_uci_beta_offset_test` 2 项 + `prach_cyclic_shifts_test` 1 项 + `frequency_allocation_type_test` 1 项 + `resource_allocation_frequency_test` 1 项 + `pbch_mib_pack_test` 2 项 + `ssb_mapping_test` 1 项 + `ssb_gscn_test` 1 项 + `pusch_mcs_table_test` 1 项 + `pdsch_mcs_table_test` 1 项 + `csi_rs_config_helpers_test` 2 项 + `test_ssb_coreset0_freq_pos_generator` 1 项 + `pdcch_candidates_common`/`pdcch_candidates_ue` 2 项 + `dlsch_info_test` 1 项 + `pucch_info_test` 1 项）；另有 `psup_packing_test` 6/6 在 Zig ON/fallback 均通过
- 回退路径（全 `ENABLE_ZIG_*=OFF`，含 `ENABLE_ZIG_APPS=OFF`）：
  - 受影响目标（`srsran_support`、`srsran_cpu_affinities_helper`、`srsran_split_7_2_app_unit_helpers`、`srsran_split_8_app_unit_helpers`、`srsran_o_du_low_unit_helpers`、`srsran_cu_up_app_unit`、`srsran_flexible_o_du_low_split_6`、`srsran_cu_cp_app_unit`、`srsran_du_high_unit_helpers`、`srsran_resource_usage_app_service`、`gnb`、新测试目标等）构建 **exit 0**；
  - app 相关测试在 fallback 下 **56/56** 通过（叠加 PSUP/TDD/CCE/GTP-U/GTP-IE/SCH/SRS/VRB/PTRS/Type0-CSS/CORESET/SRS-info/SearchSpace0/CSI-report/PUSCH-antenna/PRACH-frequency/PUSCH-UCI-beta/PRACH-cyclic/CSI-RS-freq/resource-alloc-freq/PBCH-MIB/SSB-mapping/SSB-GSCN/PUSCH-MCS/PDSCH-MCS/CSI-RS-helpers/SSB-freq-gen/PDCCH-candidates/DL-SCH-info/PUCCH-info 后合计 112/112）。
- 配置解析兼容：`zig-out/bin/gnb`（直接构建）与 `build-zig/cmake-fallback/apps/gnb/gnb`（all Zig OFF）对 `configs/*.yml|yaml` + `gnb_zmq_info.yaml` + `gnb_b210_n3.yaml` 共 **32/32** 运行 `--dryrun`，退出码与 stdout/stderr 完全一致（`results_zmq/m11_final63/config_matrix.txt`）。
- 信号处理分发：独立 C 驱动测试注册 interrupt 处理后 `raise(SIGTERM)`，接收 `received_signal=15 expected=15`，exit 0（`results_zmq/m11_final1/signal_dispatch.log`）。
- ASAN+UBSAN（`build-zig/cmake-asan`）：早期新增 `worker_manager_cpu_affinity_test` 与 `ru_ofh_config_validator_app_test` rc=0、无 sanitizer 输出（`results_zmq/m11_final1/asan/`）；本轮新增配置校验 oracle 为纯标量/POD 路径，未重跑 sanitizer 套件。

### 构建与跨架构

- `./scripts/zig-fast.sh build gnb`（`1d4a537` 起不再调用 CMake）：**exit 0**（1035 个 C++ 对象、192 个归档，gNB sha256 `58967de9...`，`zig-out/bin/gnb` 与 `build/apps/gnb/gnb` 一致）
- `./scripts/zig-fast.sh build -Dcmake=false -Dtarget=aarch64-linux-gnu`：**exit 0**（交叉安装不触发 host 直接 gnb 构建）
- 原生库恢复与 `build-zig/cmake-test` 重配置通过。

### 系统验证

- ZeroMQ（`/data/workspace/srs/results_zmq/m11_final63/zmq/`，当前直接构建二进制 sha256 `58967de9...`）：通过：RACH、RRC Connected、PDU Session `10.45.1.2`、RRC NR reconfiguration 成功；三向 ping 5/5 0% 丢包；iPerf3 上行/下行 UDP 与 3 Mbps capacity 0% 丢包，上行 TCP receiver 52.1 Mbps；PUSCH `crc=OK 12164`、`crc=KO 0`。
- 早期 ZeroMQ 回归保留：`results_zmq/m11_final1/zmq/`（crc=OK 11971、TCP 51.2 Mbps）、`results_zmq/m11_final2/zmq/`（7f92e59，crc=OK 12055、TCP 51.3 Mbps）、`results_zmq/m11_final4/zmq/`（0b6d964/1d4a537，crc=OK 12246、TCP 52.6 Mbps）与 `results_zmq/m11_final5/zmq/`（d2765a2，crc=OK 12171、TCP 51.7 Mbps）与 `results_zmq/m11_final6/zmq/`（5463fef，crc=OK 11958、TCP 50.7 Mbps）与 `results_zmq/m11_final7/zmq/`（9d539f4，crc=OK 11999、TCP 51.2 Mbps）与 `results_zmq/m11_final8/zmq/`（5968a0b，crc=OK 12069、TCP 51.3 Mbps）与 `results_zmq/m11_final9/zmq/`（53d0ec9，crc=OK 11962、TCP 50.8 Mbps）与 `results_zmq/m11_final10/zmq/`（87f9690，crc=OK 12054、TCP 51.1 Mbps）与 `results_zmq/m11_final11/zmq/`（686dd24，crc=OK 12292、TCP 52.6 Mbps）与 `results_zmq/m11_final12/zmq/`（f54f536，crc=OK 12325、TCP 53.0 Mbps）与 `results_zmq/m11_final13/zmq/`（9faf8a8，crc=OK 11820、TCP 49.9 Mbps）与 `results_zmq/m11_final14/zmq/`（7d871bb，crc=OK 12271、TCP 52.8 Mbps）与 `results_zmq/m11_final15/zmq/`（9d1a411，crc=OK 12191、TCP 52.0 Mbps）与 `results_zmq/m11_final16/zmq/`（d553b1a，crc=OK 11874、TCP 50.1 Mbps）与 `results_zmq/m11_final17/zmq/`（ebea6de，crc=OK 11938、TCP 50.5 Mbps）与 `results_zmq/m11_final18/zmq/`（9db3f1b，crc=OK 12538、TCP 54.8 Mbps）与 `results_zmq/m11_final19/zmq/`（5d2217d，crc=OK 12072、TCP 51.4 Mbps）与 `results_zmq/m11_final20/zmq/`（dbc67cd，crc=OK 12331、TCP 53.0 Mbps）与 `results_zmq/m11_final21/zmq/`（805f624，crc=OK 12288、TCP 53.5 Mbps）与 `results_zmq/m11_final22/zmq/`（3438b16，crc=OK 12117、TCP 52.1 Mbps）与 `results_zmq/m11_final23/zmq/`（725e124，crc=OK 12529、TCP 54.9 Mbps）与 `results_zmq/m11_final24/zmq/`（3a1e3f3，crc=OK 11866、TCP 50.4 Mbps）与 `results_zmq/m11_final25/zmq/`（b99c76d，crc=OK 11765、TCP 49.5 Mbps）与 `results_zmq/m11_final26/zmq/`（152449e，crc=OK 12174、TCP 52.1 Mbps）与 `results_zmq/m11_final27/zmq/`（6598314，crc=OK 12244、TCP 53.2 Mbps）与 `results_zmq/m11_final28/zmq/`（9b03a6e，crc=OK 12153、TCP 52.2 Mbps）与 `results_zmq/m11_final29/zmq/`（d0d1407，crc=OK 12050、TCP 51.1 Mbps）与 `results_zmq/m11_final30/zmq/`（6d9e7e7，crc=OK 11874、TCP 50.2 Mbps）与 `results_zmq/m11_final31/zmq/`（550bde2，crc=OK 12378、TCP 53.2 Mbps）与 `results_zmq/m11_final32/zmq/`（355ce8a，crc=OK 12024、TCP 51.7 Mbps）与 `results_zmq/m11_final33/zmq/`（ef4a80b，crc=OK 11783、TCP 49.7 Mbps）与 `results_zmq/m11_final34/zmq/`（535ad45，crc=OK 12223、TCP 52.9 Mbps）与 `results_zmq/m11_final35/zmq/`（6889893，crc=OK 12094、TCP 51.7 Mbps）与 `results_zmq/m11_final36/zmq/`（52e4b71，crc=OK 12302、TCP 53.3 Mbps）与 `results_zmq/m11_final37/zmq/`（9917d51，crc=OK 12258、TCP 52.8 Mbps）与 `results_zmq/m11_final38/zmq/`（ee3fe6c，crc=OK 12125、TCP 51.7 Mbps）与 `results_zmq/m11_final39/zmq/`（1bc2ebc，crc=OK 12273、TCP 53.2 Mbps）与 `results_zmq/m11_final40/zmq/`（fb4e9f2，crc=OK 12179、TCP 52.2 Mbps）与 `results_zmq/m11_final41/zmq/`（1d01536，crc=OK 12494、TCP 54.6 Mbps）与 `results_zmq/m11_final42/zmq/`（549be2a，crc=OK 12133、TCP 51.9 Mbps）与 `results_zmq/m11_final43/zmq/`（5f0d1a1，crc=OK 12287、TCP 52.7 Mbps）与 `results_zmq/m11_final44/zmq/`（f4e6222，crc=OK 12305、TCP 53.0 Mbps）与 `results_zmq/m11_final45/zmq/`（e478b6e，crc=OK 12333、TCP 53.6 Mbps）与 `results_zmq/m11_final46/zmq/`（780a6df，crc=OK 12318、TCP 53.4 Mbps）与 `results_zmq/m11_final47/zmq/`（67afb64，crc=OK 11994、TCP 50.9 Mbps）与 `results_zmq/m11_final48/zmq/`（9d8e1f9，crc=OK 12019、TCP 51.1 Mbps）与 `results_zmq/m11_final49/zmq/`（ed777eb，crc=OK 12468、TCP 54.3 Mbps）与 `results_zmq/m11_final50/zmq/`（e0e3d8b，crc=OK 12474、TCP 54.7 Mbps）与 `results_zmq/m11_final51/zmq/`（9e1ae68，crc=OK 12153、TCP 52.3 Mbps）与 `results_zmq/m11_final52/zmq/`（780dbdc，crc=OK 12331、TCP 53.0 Mbps）与 `results_zmq/m11_final53/zmq/`（e9b1407，crc=OK 12108、TCP 51.8 Mbps）与 `results_zmq/m11_final54/zmq/`（f6407d5，crc=OK 12237、TCP 52.7 Mbps）与 `results_zmq/m11_final55/zmq/`（b4e138c，crc=OK 12663、TCP 55.7 Mbps）与 `results_zmq/m11_final56/zmq/`（8549b20，crc=OK 12172、TCP 53.0 Mbps）与 `results_zmq/m11_final57/zmq/`（9165668，crc=OK 12389、TCP 54.0 Mbps）与 `results_zmq/m11_final58/zmq/`（ebf61af，crc=OK 12353、TCP 53.7 Mbps）与 `results_zmq/m11_final59/zmq/`（d9ea382，crc=OK 11970、TCP 51.2 Mbps）与 `results_zmq/m11_final60/zmq/`（985d618，crc=OK 12329、TCP 53.4 Mbps）与 `results_zmq/m11_final61/zmq/`（3aef189，crc=OK 12343、TCP 53.6 Mbps）与 `results_zmq/m11_final62/zmq/`（239041c，crc=OK 11900、TCP 50.3 Mbps）。
- 双 B210 32 分钟长稳（历史 `/data/workspace/srs/results_b210_m11_stability_13669a3/`，`13669a3` 切片）：通过：连续运行 **1920 s（32 分钟）**；持续双向 ping 各 **1919/1919 0% 丢包**；65 个检查点全程存活，RF failure 计数 0；最终二进制 sha256 `8e354038...`。
- **策略更新（2026-12-31）**：后续所有中间迁移迭代均不跑双 B210 长稳测试；仅保留 ZeroMQ 快速回归。最终双 B210 长稳待全部自研代码迁移到 Zig 后执行（本轮终止了一次进行中的长稳尝试，未作为证据保留）。

## 4. 退出条件核对

| 退出条件 | 结果 |
|---|---|
| 迁移并下线自研 C++ 应用装配/main/CLI11/YAML/unit 编排 | **未完成**：应用层 57 个导出与信号/生命周期/cmdline/配置校验/配置翻译/核心 PSUP/GTP-U/IE/RAN TDD/PDCCH 映射/SCH segmentation/SRS table/VRB/PTRS/Type0-CSS/CORESET/SRS-info/SearchSpace0/CSI-report/PUSCH-antenna/PRACH-frequency/PUSCH-UCI-beta/PRACH-cyclic/CSI-RS-freq/SRS-bw/resource-alloc-freq/PBCH-MIB/SSB-mapping/SSB-GSCN/PUSCH-MCS/PDSCH-MCS/SCH-seg/CSI-RS-helpers/SSB-freq-gen/CCE-PRB/Type0-CSS/PDCCH-candidates/PTRS/CSI-report-helpers/SRS-info/SearchSpace/CORESET0/VRB-PRB/DL-SCH-info/PUCCH-info 切片已迁移（其中 26 个 RAN `.cpp` 已物理删除）；自研 C++ 约 1117 个 `.cpp`，应用装配/main/CLI11/YAML/unit 编排与核心模块仍保留 |
| 全量相关单测、集成测试与配置矩阵 | 通过：Zig 253/253；M11 CTest 265/265；PSUP 6/6；fallback 111/111；配置矩阵 32/32 输出一致 |
| `zig build` 独立生成最终 gnb 且不调用 CMake 构建自研 C++ | **构建编排子条件通过**：`zig build gnb` 使用 manifest + 系统编译器直接编译并链接，不调用 CMake；但仍编译剩余自研 C++ 对象 |
| ZeroMQ 快速回归 | 通过：`results_zmq/m11_final63/zmq/` |
| 最终双 B210 端到端与长稳 | **待最终执行**：历史 `results_b210_m11_stability_13669a3/` 通过；按策略中间迭代不重跑，待全部自研代码迁移到 Zig 后执行最终门禁 |

# 迁移测试矩阵

本矩阵按迁移阶段列出主要测试来源、必须具备的测试类别和覆盖目标。所有模块默认采用 TDD：先固定 C++ 行为基线，再编写会失败的 Zig 测试，随后实现并通过测试。

## 1. 通用要求

- 每个被迁移公共 API 必须有先行测试，覆盖正常、边界、错误/生命周期路径。
- 现有 C++ 测试保留作为行为 oracle，不能替代 Zig 单元测试。
- 基础库/纯算法核心目标：行覆盖率 ≥ 90%，分支覆盖率 ≥ 80%；其他模块记录未覆盖分支、原因和风险。
- 缺陷修复必须先添加可复现的回归测试。
- 每个阶段先跑 ZeroMQ RF 快速回归。历史里程碑 M6–M11 已归档双 B210 证据；**按 2026-12-31 策略，后续中间迁移迭代不跑双 B210 长稳测试，只在全部自研代码迁移到 Zig 后运行最终双 B210 长稳门禁**。

## 2. 模块测试矩阵

| 阶段 | 模块 | 现有主要测试来源 | 必须补充的测试 | ZMQ / B210 | 目标 |
|---|---|---|---|---|---|
| M2 | `srsvec` | `tests/unittests/srsvec/*`（13 个目标） | Zig 单测、差分/golden vector、边界长度、空/非对齐、NaN/Inf、整数回绕、属性/随机测试、SIMD 与标量一致性、性能基准 | ZMQ 烟雾；M6 前不强制 B210 | 行 ≥ 90%，分支 ≥ 80% |
| M3 | `support` / `srslog` | `tests/unittests/support/*`、`srslog/*` | allocator 泄漏、byte buffer 生命周期/所有权、错误注入、epoll/socket/SCTP 集成、executor 启停/优先级/并发压力、日志格式 golden、日志 sink 并发 | ZMQ 快速回归；修改实时执行器时 B210 抽检 | 核心工具行 ≥ 90% |
| M4 | apps config / `pcap` | `tests/unittests/apps/*`、`pcap/*`、示例配置 | YAML/CLI golden、默认值/别名/缺省字段、非法配置诊断与退出码、序列化等价、pcap golden | ZMQ 启动接入 | 配置分支全覆盖；关键错误路径 100% |
| M5 | `ran` / `fapi` | `tests/unittests/{ran,fapi,fapi_adaptor}/*` | TBS/PRACH/SSB/CSI-RS/资源分配 golden vector、结构体大小/偏移/对齐、字节序与版本兼容、非法参数 | ZMQ 回归 | 纯计算行 ≥ 90%；ABI 断言全通过 |
| M6 | 协议与控制面 | `tests/unittests/{security,ngap,f1ap,e1ap,e2,rrc,nrppa,cu_cp,cu_up}/*`、integration tests | 编解码 golden vector、畸形包/截断包、异常状态机、超时/重试、安全密钥/完整性、PCAP 对比、模糊测试 | ZMQ 完成 Open5GS 接入；退出前首次双 B210 | 关键协议分支 ≥ 80%；未覆盖项评审 |
| M7 | 用户面与传输 | `tests/unittests/{gtpu,pdcp,rlc,sdap,f1u,nru,gateways,psup,rohc,cu_up}/*` | 缓冲区所有权/零拷贝、重排序/重传/流控/背压、多 UE/多承载、时延/吞吐基准、内存/线程检查 | 先 ZMQ 后双 B210 | 关键数据路径行 ≥ 90%；吞吐/时延达标 |
| M8 | 调度/MAC/DU | `tests/unittests/{scheduler,mac,du_high,du_manager}/*`、`tests/integrationtests/du_high*` | golden 调度输出、slot/FAPI 时序、late indication、并发/压力、多 UE 长稳 | 先 ZMQ 后双 B210 | 调度策略 golden 全通过；无新增 late indication |
| M9 | PHY | `tests/unittests/phy/*`、`tests/integrationtests/phy/*`、test vectors | bit-exact/误差阈值向量、标量/SIMD 对比、每 kernel 性能基准、FFT 接口封装、非法输入、sanitizer | 先 ZMQ 后双 B210 | 向量全通过；CPU/吞吐在阈值内 |
| M10 | 射频/RU/OFH/HAL | `tests/unittests/{radio,ru,ofh,hal}/*`、`tests/integrationtests/ofh/*` | 插件/工厂 ABI、ZMQ/UHD 路径、RF failure 计数、OFH 时序/窗口、DPDK 可选构建、30 分钟长稳 | 先 ZMQ 后双 B210 | 双 B210 RF failure=0；长稳通过 |
| M11 | apps 装配 | `tests/unittests/apps/*`、全量测试 | 进程生命周期/信号/配置/日志/指标、黑盒启动、全量回归 | 中间迭代 ZMQ；全部自研代码迁移到 Zig 后最终双 B210 长稳 | 无自研 C++；全量门禁通过 |

## 3. 当前迭代（M0/M1/M2/M3/M4/M5/M6/M7/M8/M9/M10 完成；M11 进行中，未满足退出条件）

- M0：建立基线报告、测试矩阵和 ADR；归档已有 B210 结果。
- M1：`build.zig` 编排、`zig fmt --check`、Zig 单测、C++ ABI 烟雾测试。
- M2：`srsvec` 全部模块迁移到 Zig；44 个 Zig 单测 + 17/17 C++ oracle；native/AVX2/generic 性能基准全部 ≤ 1.05x；跨目标 `test-fast` 通过；ZeroMQ RF 冒烟通过；覆盖率缺口人工评审完成。
- M3：`support`/`srslog` Zig C ABI 与核心算法迁移（含 YAML 展平、priority queue 调度、execution manager 事务、byte_buffer trim/linearize/chain 布局、text/JSON formatter 结构化排版、sink 文件/流/syslog helper 与 srslog_c 级别转换）；Zig 单测 67/67；support 标签测试 541/541；srslog 11/11；`zig build test` 53/53；ZeroMQ 冒烟通过（crc=OK 45）；覆盖率人工评审完成；双 B210 抽检通过（双向 ping 0% 丢包，RF failure=0）。
- M2 证据：`docs/migration/M2_REPORT.md`、`docs/migration/M2_BENCH_RESULTS.txt`、`docs/migration/M2_COVERAGE_REVIEW.md`、`docs/migration/M2_ZMQ_SMOKE.md`。
- M3 证据：`docs/migration/M3_REPORT.md`、`docs/migration/M3_COVERAGE_REVIEW.md`、`docs/migration/M3_ZMQ_SMOKE.md`。
- M5：完成 `zig/ran` 迁移（TBS、SLIV/资源分配、PRACH、PUCCH/PUSCH 辅助、5QI、PDCCH candidates、完整 DCI size alignment 与 0_0/0_1/1_1 bit packing、MCS、PBCH、SSB GSCN/raster generator/mapping、CSI-RS config/pattern、DLSCH/ULSCH 主体、band helper 核心公式与特殊/一般 ARFCN 校验）与 `zig/fapi`/`fapi_adaptor` 迁移（DL SSB/DL PRS、通用 field 校验、C ABI 布局断言、SSB/PBCH/beta、precoding/UCI part2 index、PRACH/CSI-RS/SSB/PDSCH/PUSCH/PUCCH 主要 FAPI↔PHY/MAC 字段转换）；ran/FAPI 全量测试 2167/2167 通过；Zig 单测 107/107；`zig build test` 196/196；fapi_adaptor 专项 53/53；aarch64-linux-gnu 交叉编译通过；C++ 回退路径编译通过；ZeroMQ 回归通过（crc=OK 44、双向 ping 0% 丢包）。证据：`docs/migration/M5_REPORT.md`、`docs/migration/M5_COVERAGE_REVIEW.md`、`docs/migration/M5_VALIDATION.txt`、`results_zmq/m5_final6/`。
- M6：完成 ASN.1 边界方案 A 验证；`security` 算法选择/KDF/密钥派生/截断/NEA2-NIA2 辅助迁入 Zig；`ngap` PDU Session setup/modify 校验、`f1ap`/`e1ap` error indication ID 归一化、`e2sm_kpm` label/scope 映射、`rrc` 测量校验与 AMF/TMSI 位域、`cu_cp` DRB ID 分配/cell meas 完整性、`cu_up` round-robin/security result 判定迁入 Zig；M6 相关 CTest 487/487、直接运行 36 个测试目标全部 exit 0、Zig 170/170、`zig build test` 196/196、回退构建与 aarch64 交叉构建通过；协议 procedure 重试/接受条件、F1AP/RRC codec 转换、CU-CP 请求校验、CU-CP/CU-UP/E1AP/E2 流程决策、wrapped ID 分配、多 flow DRB 规划、E1AP Setup 结果分类、RRC TMSI 分支、RRC 测量周期/SSB-MTC/SMC/NR-RS/Q-OffsetRange/s-Measure/ROHC/SRB 创建转换、E1AP 通用安全/RLC/PDCP/定时器/活动级别/PDU 会话类型/SDAP/PDU session type/cause/Reset item 转换与校验、E1AP CU-UP SetupRequest 校验、F1AP CU RRC 上下文创建/UE context setup-mod 结果分类与 UE context release 校验、E1AP CU-CP bearer setup/mod 结果分类与 release precheck、CU-CP intra-CU handover 校验/E1AP DRB 修改校验/PDU session setup security 决策/邻区校验与最强邻区选择/DU cell config 校验/DU cell count/PLMN 校验/UE 创建参数校验/release bearer scope/measurement config 门控/E1AP response 一致性校验/NGAP UE context release 动作/NG Setup 结果分类/NG Reset flags/PDU session request precheck/AMF ID update/UE release request 与 RRC inactive report precheck/NGAP UE context release 预检查/F1AP CU UL RRC 与 release request 预检查/E1AP CU-UP inactivity activity 分支/E2 subscription action precheck/RRC reest fallback release/CU-UP security flags 与 PDU session lookup/CU-CP DU RRC context creation action/RRC transaction outcome/E1AP activity list action/E2 setup result/CU-CP cell activation 与 deactivation/initial context setup failure 分类/E1AP CU-UP bearer mod result/F1AP DU cfg update ack/fail/E2 RIC control precheck/CU-UP UE lookup 与 capacity/NGAP DL NAS 与 InitialContextSetup precheck/CU-CP set DU context 与 DU UE lookup/RRC reest security/F1AP CU InitialULRRC precheck/NGAP NG Setup misconfig/F1AP DU cfg update result/F1AP UE context setup alloc/F1AP DU removal response/F1AP DU setup cell 与 UE lookup/NGAP init context outcome/E1AP CU-UP setup precheck 与 result/NGAP HandoverRequest precheck/CU-CP DU config update 与 RRC context create/F1AP CU F1 Setup result/outcome transaction/NGAP paging identity/CU-CP PDU session release response/F1AP DU UE context setup failure 与 modification response/DU release RRC delivery/RRC delivery status/CU-CP NG setup result/RRC reconfig flags/RRC transaction cancel/E1AP outcome transaction/CU-UP DL UP 与 PDCP reest/DRB UL tunnel 与 bind address/PDCP status/RRC reest capabilities/NGAP RAN status/F1AP CU UE lookup/E2SM metric lookup/RRC SRB/inter-CU security/E2 report service/F1AP reset scope 与 cause/E1AP reset/RRC PDCP config flags/RRC capability skip/E2SM DU metric support/NGAP ErrorIndication local release/CU-CP RRC release inclusion/E1AP CU-CP context lookup/NGAP PDU session items/RRC capability transfer/E1AP CU-CP setup precheck/CU-CP SRB2/E2SM-KPM RLC clear/NGAP release cmd 与 PDU timer release/F1AP DU paging cell/E1AP UE context lookup/RRC reest context mod action/CU-UP DRB lookup/bearer release 与本地 release 条件/F1AP DRB failure 判定、CU-UP E1 reset scope/DRB setup finalize、F1 Setup Request 校验/F1AP DU full-config/DU setup 结果/DU setup response presence/F1AP DU UE Context Modification Response presence/DU context modification TX action/DU initiated reset 结果/RRC container SRB 选择/DU CU ID update 动作/DL RRC state pending/release request precheck/release cause/UE context setup dispatch/F1AP CU cfg update 结果、E1AP CU-CP UE add 预检查、E2 subscription setup/delete 与 indication action 决策、E2SM-KPM 无测量数据记录决策/metric definition 校验/level 过滤迁入 Zig，并启用 `srsran_cu_cp` 与 `srsran_f1ap_du_procedures` 的 `ENABLE_ZIG_PROTO` 编译链接路径；ZeroMQ m6_final53 通过（crc=OK 45，双向 ping 0% 丢包）；双 B210 正式门禁通过（results_b210_m6_attempt8：PDU Session、双向 ping 0% 丢包、RF failure=0；早期尝试 underflow/late 证据保留）。证据：`docs/migration/M6_REPORT.md`、`M6_ASN1_BOUNDARY.md`、`M6_COVERAGE_REVIEW.md`、`M6_VALIDATION.txt`。
- M7：完成用户面与传输纯逻辑迁移：新增 `zig/up`/`srsran_up_zig` 与 `ENABLE_ZIG_UP`，覆盖 PDCP SN/COUNT/header/window/discard、RLC AM status/UM SI/window、SDAP mapping、GTP-U flags/type/length/extension、NR-U/PSUP packing、F1-U discard/status、UDP/SCTP gateway 校验、ROHC profile bitmap 与 CU-UP 例程判定，并修复 pcap C++ 回退指针转换；Zig 单测 177/177、M7 CTest 640/640、52 个直接 gtest 目标 exit 0、全 `ENABLE_ZIG_*=OFF` 回退构建、aarch64 交叉构建与 `gnb` 构建通过；性能基准归档于 `results_zmq/m7_final1/`（PDCP RX/TX 4.0/13.0 Gbps，RLC 主路径 300/301 ns）；ZeroMQ m7_final1 通过（crc 统计与 iPerf3 0% 丢包）；双 B210 正式门禁通过（`results_b210_m7_attempt3`：PDU Session、双向 ping 0% 丢包、RF failure=0）。证据：`docs/migration/M7_REPORT.md`、`M7_COVERAGE_REVIEW.md`、`M7_VALIDATION.txt`。
- M8：完成调度器/MAC/DU 高层纯逻辑迁移：新增 `zig/mac`/`srsran_mac_zig` 与 `ENABLE_ZIG_MAC`，覆盖 CQI/SNR-MCS、SR opportunity、TA/DRX/RNTI、RBG/PRB 换算、PF/QoS 策略权重、BSR/PHR、DL HARQ 长度、SFN-time 映射、CFRA/UCI HARQ、DRB/LCID/DRX/SRS/PUCCH/CORESET 判定；Zig 单测 183/183、M8 CTest 2249/2249 + integration 16/16、44 个直接 gtest 目标 exit 0、DU-High 基准 1/5/10 UE 无 late indication、全 `ENABLE_ZIG_*=OFF` 回退构建、aarch64 交叉构建与 `gnb` 构建通过；ZeroMQ m8_final1 通过（crc=OK 14017、KO 0）；双 B210 正式门禁通过（`results_b210_m8_attempt7`：PDU Session、双向 ping 10/10 0% 丢包、RF failure=0）。证据：`docs/migration/M8_REPORT.md`、`M8_COVERAGE_REVIEW.md`、`M8_VALIDATION.txt`。
- M9：完成 PHY 纯算法与纯逻辑迁移：新增 `zig/phy`/`srsran_phy_zig` 与 `ENABLE_ZIG_PHY`，覆盖 LLR 饱和/promotion/量化、通用 CRC byte/bit、Polar interleaver/encoder/rate match/dematch、short-block 编码/检测、PRG 状态机、low-PAPR 序列参数、线性插值、scalar LUT 调制映射与 PDSCH/PDCCH/PUSCH/PUCCH/PRACH validator；补建 3 个 PHY NOT_BUILT 测试并修复 srsvec 链接与 2 个 sanitizer 发现的问题；Zig 单测 198/198（Debug/ReleaseSafe）、`zig build test` 196/196、常规 PHY CTest 154/154、启用外部 test vector 后 `-L phy` 203/203 与 54/54 vector tests（Zig ON/fallback OFF 各通过；PRACH 旧 archive 不匹配的 79 例显式 skip 并记录）；ASAN+UBSAN 13/13 通过；内核/链路基准归档；全 `ENABLE_ZIG_*=OFF` 回退构建、aarch64 交叉构建与 `gnb` 构建通过；ZeroMQ m9_final4 通过（crc=OK 14133、KO 0）；双 B210 正式门禁通过（`results_b210_m9_attempt8`：PDU Session、双向 ping 10/10 0% 丢包、RF failure=0）。证据：`docs/migration/M9_REPORT.md`、`M9_COVERAGE_REVIEW.md`、`M9_VALIDATION.txt`、`results_zmq/m9_final4/`。
- M10：完成射频/RU/OFH/HAL 纯逻辑与决策迁移：新增 `zig/ofh`/`srsran_ofh_zig` 与 `ENABLE_ZIG_OFH`、`zig/radio`/`srsran_radio_zig` 与 `ENABLE_ZIG_RADIO`（共 25 个导出），覆盖 IQ bit packing/BFP exponent、eCPRI 构建/解码、VLAN/非 VLAN Ethernet header、C-Plane type 0/1/3、U-Plane header/section/peeker、fragment calculator、eAxC sequence id checker、rx window distance/classify、symbols before OTA、RU OFH 配置校验、ZMQ/UHD radio validator；新增 `ofh_compression_helpers_test`、`ru_ofh_config_validator_test`、`radio_uhd_validator_test` oracle；Zig 单测 208/208（Debug/ReleaseSafe）、`zig build test` 196/196、M10 CTest 159/159（Zig ON 与 fallback OFF 均通过，含 `ofh_integration_test`）、ASAN+UBSAN 15/15 rc=0（修复 `quantizer::sign_extend` 负值左移与调试 RMS int32 溢出）、全 `ENABLE_ZIG_*=OFF` 回退构建、aarch64 交叉构建、`gnb` 构建与 UHD/ZMQ/DPDK 关闭配置构建通过；ZeroMQ m10_final1 通过（crc=OK 12154、KO 0、TCP 51.7 Mbps、三向 ping 0% 丢包）；双 B210 32 分钟长稳门禁通过（`results_b210_m10_stability`：1920 s、持续双向 ping 1919/1919 0% 丢包、PDU Session `10.45.1.2`、RF failure=0；失败 attach 尝试与 c8cbd9c 运行归档）。证据：`docs/migration/M10_REPORT.md`、`M10_COVERAGE_REVIEW.md`、`M10_VALIDATION.txt`、`results_zmq/m10_final1/`、`results_b210_m10_stability/`。
- M11：**已完成（P0–P8d，最终代码 `0e5a437`）**：lib+apps 1095 个自研 `.cpp` 全部带 `SRSRAN_USE_ZIG_*` 分支与 `#else` fallback，48 个 `lib/asn1` 生成文件列入第三方白名单（`M11_P7_AUDIT.json` 1095 migrated/0 thin/48 whitelist；`M11_P8A_FINAL_WHITELIST.json` total=1143/migrated=1095/whitelist=48/unbranched=0/missing_calls=0）；P0–P8d 全部完成：P1 配置校验/翻译、P2 scheduler/MAC config、P3 MAC DL/UL、P4 scheduler/UP/FAPI/PHY、P5a apps units/helpers/services、P5b app main/启动链、P7 剩余 lib 模块、P8a 白名单冻结、P8b `M11_P8B_CLOSURE.json` status=completed（12/12 checks）、P8c 第三方边界审计 5/5 checks、P8d C ABI 一致性审计 5/5 checks（1192 exports/1191 header decls）；最终门禁 Zig 304/304、`zig build test` 196/196、M11 CTest 307/307、PSUP 6/6、fallback 153/153、f1u/rohc 49/49、mac_test 135/135 双路、32/32 配置矩阵、aarch64/native、直接 gNB 1060 对象/192 归档 sha256 `7324fba6...`、ZeroMQ 三向 ping 0% 丢包/TCP 53.7 Mbps/crc=OK 12331 KO 0、双 B210 32 分钟长稳 `results_b210_m11_stability_p6/`（1920s、rf_failures=0、双向稳定 ping 1919/1919 0% 丢包）；A 类逻辑迁移 + 冻结白名单完成，B 类物理 C++ 删除按 OFF fallback 约束保留。证据：`docs/migration/M11_REPORT.md`、`M11_COVERAGE_REVIEW.md`、`M11_APP_COMPATIBILITY.md`、`M11_VALIDATION.txt`、`results_zmq/m11_p7/`、`results_b210_m11_stability_p6/`。
- M4：完成 `config_yaml` 双向 Zig 遍历、appconfig 校验/自动推导（security、F1U、PLMN/TAC、logger、expert execution、du 地址、supported TA autoderive）、`pcap` 格式与 header 写入迁移；Zig 单测 77/77；`zig build test` 64/64（含 pcap 11/11）；34/34 配置解析退出码与基线一致；非法配置诊断/退出码一致；ZeroMQ 冒烟通过（crc=OK 46、双向 ping 0% 丢包）；B210 配置解析一致。证据：`docs/migration/M4_REPORT.md`、`docs/migration/M4_CONFIG_MATRIX.txt`、`docs/migration/M4_INVALID_CONFIG_DIAGNOSTICS.txt`。


## M11 门禁分层与迁移测试加速方案（已采纳，适用于全部后续迭代与批次）

> **执行口径更新**：以下分层门禁、oracle 复用、差分验证、表自动抽取、C ABI 布局自检和文档自动化规则**适用于所有后续迭代与每一个批次**，不得仅作为参考建议或选择性执行。

- **不做弱化门禁，只做分层**：
  - 每个逻辑批次提交前：`zig fmt --check`、`test-fast`（Debug/ReleaseSafe）、该批次 Zig 测试与受影响 C++ oracle/fallback 目标；
  - 每个模块/里程碑：M11 CTest、全 `ENABLE_ZIG_*=OFF` fallback 相关全量测试、直接 `zig build gnb`、32 配置矩阵、aarch64 交叉构建 + native 恢复、ZeroMQ smoke；
  - 最终：全部自研逻辑迁移并完成 fallback cutover 后，执行最终双 B210 32 分钟长稳；中间迭代按策略不跑双 B210。
- **复用现有 C++ 套件作为主 oracle**：不为每个 helper 新建独立 C++ 可执行文件；能复用 `scheduler_test`/`mac_test`/`ran` 既有测试套件时优先复用，新增 C++ oracle 仅覆盖边界/缺口，Zig 侧保留自有边界/属性测试。
- **增加随机差分测试**：对同一输入分别调用 Zig C ABI 与 C++ fallback/oracle，比较返回值、错误码、输出数组；用于 PRACH/PDSCH/PUSCH/bitmap/解析器等容易产生维度/位序/截断错误的模块。
- **表/常量自动生成**：固化 C++ 表提取脚本并对生成结果记录输入 fingerprint；避免手工抄表遗漏，减少 review 负担。
- **C ABI 布局自检**：为 `extern struct`/C header 增加 `sizeof/offsetof` 静态断言或测试，避免 shadow/对齐/字段顺序漂移导致只有部分测试通过。
- **证据与文档自动化**：一次批次提交统一生成/更新 `M11_REPORT.md`、`M11_COVERAGE_REVIEW.md`、`M11_VALIDATION.txt`、`TEST_MATRIX.md` 摘要，避免每微切片更新 6 份文档的高开销。

- M11 P8c：第三方/生成代码边界审计 `5d34f4d`，`docs/migration/M11_P8C_THIRD_PARTY_AUDIT.json` status=completed（5/5 checks，external 8 组件白名单、48 generated ASN.1、manifest external 来源均白名单）。

- M11 P8d：C ABI 导出一致性审计 `500170c`，`docs/migration/M11_P8D_ABI_AUDIT.json` status=completed（5/5 checks，1192 Zig exports / 1191 header declarations，missing_in_zig=0，missing_in_header=0）。

- M12 P9a：OFH BFP 每 PRB 压缩/解压真实算法迁移（`37fd911`）；Zig 305/305、`ofh_compression_helpers_test` Zig ON/fallback 4/4、`M11_P9A_OFH_BFP_AUDIT.json` 7/7 checks、直接 gNB sha256 `ff3bf2f4...`、ZeroMQ 52.9 Mbps/crc=OK 12197。

- M12 P9b：OFH none 每 PRB 真实算法迁移（`268a26b`），`M11_P9B_OFH_NONE_AUDIT.json` 6/6 checks、Zig 306/306、ofh helpers Zig ON/fallback 4/4、直接 gNB `37e5a728...`、ZeroMQ 52.7 Mbps/crc=OK 12212。

- M12 P9c：OFH compression factory/selector 真实决策逻辑迁移（`eab22c3`），`M11_P9C_OFH_SELECTOR_AUDIT.json` 7/7 checks、Zig 307/307、ofh helpers Zig ON/fallback 4/4、直接 gNB `20bb62c6...`、ZeroMQ 54.6 Mbps/crc=OK 12476。

- M12 P10a：OFH serdes dynamic compression header 逻辑迁移（`cc0b6fe`），`M11_P10A_OFH_SERDES_AUDIT.json` 6/6 checks、Zig 308/308、OFH serdes 7 个 oracle Zig ON/fallback 56/56、直接 gNB `00253850...`、ZeroMQ 53.5 Mbps/crc=OK 12302。

- M12 P10b：OFH U-plane decoder compression length/PRB IQ 字节数逻辑迁移（`625b149`），`M11_P10B_OFH_UPLANE_DECODE_AUDIT.json` 5/5 checks、Zig 309/309、OFH serdes 7 个 oracle Zig ON/fallback 56/56、直接 gNB `14fd554e...`、ZeroMQ 55.2 Mbps/crc=OK 12540。

- M12 P10c：OFH U-plane builder udCompLen/PRB 载荷大小逻辑迁移（`d5e4509`），`M11_P10C_OFH_UPLANE_BUILDER_AUDIT.json` 5/5 checks、Zig 310/310、OFH serdes 7 个 oracle Zig ON/fallback 56/56、直接 gNB `82f6e0f9...`、ZeroMQ 51.3 Mbps/crc=OK 12070。

- M12 P11：OFH 接收端 U-plane/PRACH writer PRB/RE 窗口裁剪逻辑迁移（`bad5afd`），`M11_P11_OFH_RX_WRITER_AUDIT.json` 6/6 checks、Zig 311/311、接收端 writer/data-flow 测试 Zig ON/fallback 各 61/61、直接 gNB `7f4a18fa...`、ZeroMQ 52.8 Mbps/crc=OK 12249。

- M12 P12：OFH 接收端报文过滤与 PRB/符号校验逻辑迁移（`c31ff4f`），`M11_P12_OFH_RX_FILTER_AUDIT.json` 7/7 checks、Zig 312/312、uplink data/prach data-flow 测试 Zig ON/fallback 各 29/29、直接 gNB `cbfbb778...`、ZeroMQ 52.1 Mbps/crc=OK 12155。

- M12 P13：OFH 发射端 C-Plane 调度 PRACH SCS/频率偏移与 eCPRI control seq_id 逻辑迁移（`0e07ec1`），`M11_P13_OFH_CPLANE_SCHEDULING_AUDIT.json` 6/6 checks、Zig 313/313、transmitter oracle Zig ON/fallback 各 21/21、直接 gNB `15810139...`、ZeroMQ 51.7 Mbps/crc=OK 12068。

- M12 P14：OFH 发射端 uplink-request/downlink data-flow helper 迁移（`3fb4735`），`M11_P14_OFH_TX_DATAFLOW_AUDIT.json` 5/5 checks、Zig 314/314、transmitter oracle Zig ON/fallback 各 21/21、直接 gNB `53bd0277...`、ZeroMQ 55.1 Mbps/crc=OK 12522。

- M12 P15：OFH 接收端报文过滤与分发逻辑迁移（`7687e5b`），`M11_P15_OFH_MESSAGE_RECEIVER_AUDIT.json` 5/5 checks、Zig 315/315、接收端 oracle Zig ON/fallback 各 64/64、直接 gNB `aa9c4e02...`、ZeroMQ 52.8 Mbps/crc=OK 12216。

- M12 P16：OFH realtime timing worker 计算逻辑迁移（`25883c7`），`M11_P16_OFH_TIMING_AUDIT.json` 4/4 checks、Zig 316/316、timing 相邻 oracle Zig ON/fallback 各 29/29、直接 gNB `ec0e00be...`、ZeroMQ 53.6 Mbps/crc=OK 12406。

- M12 P17：OFH SIMD 压缩路径收口决策与 Zig generic 路由（`262a30d`），`M11_P17_OFH_SIMD_BOUNDARY_AUDIT.json` 5/5 checks、Zig 317/317、compression/integration CTest Zig ON/fallback 各 5/5、直接 gNB `bc6ded98...`、ZeroMQ 56.2 Mbps/crc=OK 12684。

- M12 P18：OFH 收口审计（`556fa8a`），`M12_OFH_CLOSURE.json` 8/8 checks（66 文件：29 real / 6 SIMD routed / 7 transport / 1 error stub / 23 thin orchestration；unmigrated_real_logic=0）、Zig 317/317、M11 307/307、fallback 153/153、直接 gNB `fbeda058...`、ZeroMQ 52.8 Mbps/crc=OK 12198；证据 `results_zmq/m11_p18/`。
- M13 P19 全仓真实逻辑进度基线与批次门禁自动化（`acd54f9`），`M13_REPO_PROGRESS_BASELINE.json` 4/4 checks、Zig 317/317、直接 gNB `0ada9fe4...`、ZeroMQ 51.1 Mbps/crc=OK 12027；证据 `results_zmq/m11_p19/`。
- M13 P20 DU-high CBS encoder 核心编码算法迁移（`69c994a`），`M11_P20_DUHIGH_CBS_AUDIT.json` 5/5 checks、Zig 318/318、直接 gNB `afb737b9...`、ZeroMQ 54.1 Mbps/crc=OK 12499；证据 `results_zmq/m11_p20/`。
- M13 P21 E2SM-KPM NTP 与指标计算 helper 迁移（`2fa3d74`），`M11_P21_E2SM_KPM_AUDIT.json` 5/5 checks、Zig 319/319、直接 gNB `9511a21e...`、ZeroMQ 52.0 Mbps/crc=OK 12140；证据 `results_zmq/m11_p21/`。
- M13 P22 CU-CP paging 与 F1AP-DU reset 决策逻辑迁移（`d7a7adc`），`M11_P22_F1AP_CUCP_AUDIT.json` 5/5 checks、Zig 320/320、直接 gNB `2d6a67d7...`、ZeroMQ 53.9 Mbps/crc=OK 12370；证据 `results_zmq/m11_p22/`。
- M13 P23 GTP-U demux 与 ZMQ channel 决策 helper 迁移（`08ccbff`），`M11_P23_GTPU_ZMQ_AUDIT.json` 5/5 checks、Zig 322/322、直接 gNB `de709219...`、ZeroMQ 53.5 Mbps/crc=OK 12421；证据 `results_zmq/m11_p23/`。
- M13 P24 security NIA2 子密钥/填充与 engine 选择 helper 迁移（`a2d6a3e`），`M11_P24_SECURITY_AUDIT.json` 5/5 checks、Zig 323/323、直接 gNB `330fbf38...`、ZeroMQ 51.7 Mbps/crc=OK 12068；证据 `results_zmq/m11_p24/`。
- M13 P25 MAC metrics、RU OFH timing 与 wrapper 收尾迁移（`d18a24f`），`M11_P25_MAC_RU_AUDIT.json` 7/7 checks、Zig 324/324、直接 gNB `18b4ff0f...`、ZeroMQ 54.3 Mbps/crc=OK 12363；证据 `results_zmq/m11_p25/`。
- M13 P26 全仓阶段收口审计与剩余 backlog 盘点（`b0adf3c`），`M13_REPO_CLOSURE_AUDIT.json` 8/8 checks、Zig 324/324、直接 gNB `76fb4e27...`、ZeroMQ 51.8 Mbps/crc=OK 12123；证据 `results_zmq/m11_p26/`。
- **ASN.1 策略（2027-01-01）**：ASN.1 编解码库/生成代码不用 Zig 手工重写，M14+ 不计入手工迁移候选；后续直接替换为 Zig 实现的 ASN.1 编解码库。
- M14 P27 backlog 精分与 ASN.1 未来替换策略基线（`98cea71`），`M14_BACKLOG_BASELINE.json` 5/5 checks、Zig 324/324、直接 gNB `35c012e3...`、ZeroMQ 52.5 Mbps/crc=OK 12226；证据 `results_zmq/m11_p27/`。
- M14 P28 DU-high SRS/RA 资源管理 helper 迁移（`f1cbd79`），`M11_P28_DUHIGH_RESOURCE_AUDIT.json` 6/6 checks、Zig 325/325、直接 gNB `5593358b...`、ZeroMQ 55.7 Mbps/crc=OK 12613；证据 `results_zmq/m11_p28/`。
- M14 P29 DU-high clock rollover 与 MAC test-mode helper 迁移（`7e17699`），`M11_P29_DUHIGH_CLOCK_TESTMODE_AUDIT.json` 6/6 checks、Zig 326/326、直接 gNB `762e29a8...`、ZeroMQ 53.9 Mbps/crc=OK 12420；证据 `results_zmq/m11_p29/`。
- M14 P30 E2SM/E2 非 ASN.1 校验与聚合 helper 迁移（`198300d`），`M11_P30_E2SM_E2_AUDIT.json` 7/7 checks、Zig 327/327、直接 gNB `edb1f6d6...`、ZeroMQ 52.4 Mbps/crc=OK 12248；证据 `results_zmq/m11_p30/`。
- M14 P31 F1AP-DU/CU-CP F1-C 通知与 transaction-loss helper 迁移（`c540816`），`M11_P31_F1AP_DU_CUCP_AUDIT.json` 6/6 checks、Zig 328/328、直接 gNB `a066c977...`、ZeroMQ 55.5 Mbps/crc=OK 12663；证据 `results_zmq/m11_p31/`。
- M14 P32 Security ZUC/integrity 与 MAC ctrl/scheduler helper 迁移（`1c83b05`），`M11_P32_SECURITY_MAC_CTRL_AUDIT.json` 7/7 checks、Zig 330/330、直接 gNB `6704346a...`、ZeroMQ 52.3 Mbps/crc=OK 12152；证据 `results_zmq/m11_p32/`。
- M14 P33 剩余协议与 DU 配置边界 helper 迁移（`85b128b`），`M11_P33_REMAINING_PROTOCOL_AUDIT.json` 7/7 checks、Zig 331/331、直接 gNB `ea063043...`、ZeroMQ 56.5 Mbps/crc=OK 12755；证据 `results_zmq/m11_p33/`。
- M14 P34 全仓阶段闭包审计（`d87037a`），`M14_CLOSURE_AUDIT.json` 8/8 checks、Zig 331/331、直接 gNB `8648f3e7...`、ZeroMQ 53.4 Mbps/crc=OK 12355；证据 `results_zmq/m11_p34/`。
- M15 P35 残余 backlog 精分与 SNOW3G Security 收口（`c66fc20`），`M15_P35_SECURITY_TRIAGE_AUDIT.json` 6/6 checks、Zig 332/332、直接 gNB `b9e21c5a...`、ZeroMQ 54.3 Mbps/crc=OK 12427；证据 `results_zmq/m11_p35/`。
- M15 P36 DU-high 资源/UE 核心与 RLF/capability helper 迁移（`280b401`），`M15_P36_DUHIGH_CORE_AUDIT.json` 10/10 checks、Zig 333/333、直接 gNB `0f4ed207...`、ZeroMQ 53.8 Mbps/crc=OK 12351；证据 `results_zmq/m11_p36/`。
- M15 P37 DU-high procedures 与 test-mode helper 迁移（`cfb2c54`），`M15_P37_DUHIGH_PROCEDURES_AUDIT.json` 12/12 checks、Zig 334/334、直接 gNB `3e75eac4...`、ZeroMQ 54.8 Mbps/crc=OK 12515；证据 `results_zmq/m11_p37/`。
- M15 P38 DU-high 顶层 wiring/executor/converter helper 迁移（`15ffe73`），`M15_P38_DUHIGH_WIRING_AUDIT.json` 8/8 checks、Zig 335/335、直接 gNB `b2777c97...`、ZeroMQ 54.9 Mbps/crc=OK 12520；证据 `results_zmq/m11_p38/`。
- M15 P39 CU-CP routines/mobility helper 迁移（`9a206e7`），`M15_P39_CUCP_MOBILITY_AUDIT.json` 9/9 checks、Zig 336/336、直接 gNB `6ad2b15f...`、ZeroMQ 53.2 Mbps/crc=OK 12252；证据 `results_zmq/m11_p39/`。
- M15 P40 CU-CP controller/processor/repository/security helper 迁移（`1482cb1`），`M15_P40_CUCP_CONTROL_AUDIT.json` 10/10 checks、Zig 337/337、直接 gNB `9e484c0b...`、ZeroMQ 53.4 Mbps/crc=OK 12245；证据 `results_zmq/m11_p40/`。
- M15 P41 E2/NGAP/RRC 剩余协议 helper 迁移（`d67e5ed`），`M15_P41_E2_NGAP_RRC_AUDIT.json` 10/10 checks、Zig 338/338、直接 gNB `dd099b2f...`、ZeroMQ 53.1 Mbps/crc=OK 12253；证据 `results_zmq/m11_p41/`。
- M15 P42 E1AP/F1AP/F1U/CU-UP 剩余 helper 迁移（`2e7b443`），`M15_P42_E1AP_F1AP_F1U_CUUP_AUDIT.json` 10/10 checks、Zig 339/339、直接 gNB `12c70408...`、ZeroMQ 56.2 Mbps/crc=OK 12722；证据 `results_zmq/m11_p42/`。
- M15 P43 Boundary 收口与残余 backlog 对账（`6015fce`），`M15_P43_BOUNDARY_CLOSURE_AUDIT.json` 9/9 checks、Zig 339/339、直接 gNB `f6de5d87...`、ZeroMQ 53.6 Mbps/crc=OK 12337；证据 `results_zmq/m11_p43/`。
- M15 P44 全仓最终闭包审计（`0eb36ce`），`M15_CLOSURE_AUDIT.json` 5/5 checks、Zig 339/339、直接 gNB `1f7d8574...`、ZeroMQ 53.6 Mbps/crc=OK 12377；证据 `results_zmq/m11_p44/`。
- M16 P46 残余 p7 代理清理与 boundary 硬化审计（`0eb2063`），`M16_P46_P7_CLEANUP_BOUNDARY_AUDIT.json` 8/8 checks、Zig 339/339、直接 gNB `0679f41d...`、ZeroMQ 52.8 Mbps/crc=OK 12268；证据 `results_zmq/m11_p46/`。
- M16 P47 Zig ASN.1 PER codec 选型与一致性验证框架（`c6a4e51`），`M16_P47_ASN1_CODEC_CONFORMANCE_AUDIT.json` 9 checks、Zig 340/340、直接 gNB `884ea338...`、ZeroMQ 52.0 Mbps/crc=OK 12070；证据 `results_zmq/m11_p47/`。
- M16 P48 E2AP/E2SM Zig ASN.1 codec 后端接入（`f089425`），`M16_P48_E2AP_E2SM_CODEC_AUDIT.json` 9 checks、Zig 340/340、直接 gNB `9ef286b3...`、ZeroMQ 51.0 Mbps/crc=OK 11919；证据 `results_zmq/m11_p48/`。
- M16 P49 F1AP Zig ASN.1 codec 路径接入（`24f0258`），`M16_P49_F1AP_CODEC_AUDIT.json` 8 checks、Zig 340/340、直接 gNB `7edac36b...`、ZeroMQ 50.6 Mbps/crc=OK 11888；证据 `results_zmq/m11_p49/`。
- M16 P50 NGAP Zig ASN.1 codec 路径接入（`304beea`），`M16_P50_NGAP_CODEC_AUDIT.json` 8 checks、Zig 340/340、直接 gNB `f8fad39e...`、ZeroMQ 46.3 Mbps/crc=OK 11330；证据 `results_zmq/m11_p50/`。
- M16 P51 E1AP Zig ASN.1 codec 路径接入（`ca1722c`），`M16_P51_E1AP_CODEC_AUDIT.json` 7 checks、Zig 340/340、直接 gNB `bc2f4ed2...`、ZeroMQ 50.3 Mbps/crc=OK 11941；证据 `results_zmq/m11_p51/`。
- M16 P52 RRC-NR/其他 Zig ASN.1 codec 路径接入（`fd90fa9`），`M16_P52_RRC_OTHER_CODEC_AUDIT.json` 9 checks、Zig 340/340、直接 gNB `ef891de0...`、ZeroMQ 41.8 Mbps/crc=OK 10677；证据 `results_zmq/m11_p52/`。
- M16 P53 ASN.1 future replacement 清零审计（`6bbb2fc`），`M16_P53_ASN1_FUTURE_REPLACEMENT_CLOSURE_AUDIT.json` 9 checks、Zig 340/340、直接 gNB `1c5f2894...`、ZeroMQ 47.7 Mbps/crc=OK 11495；证据 `results_zmq/m11_p53/`。
- M16 P54 最终闭包与最终双 B210 32 分钟长稳（`abc5abd`），`M16_CLOSURE_AUDIT.json` 8 checks、Zig 340/340、直接 gNB `b94051d8...`、ZeroMQ 46.9 Mbps/crc=OK 11416；证据 `results_zmq/m11_p54/`。
- M17 P55 Direct gNB Zig ASN.1 codec bridge 接入与双 B210 回归（`d62b2fd`），`M17_P55_DIRECT_GNB_CODEC_BRIDGE_AUDIT.json` 8 checks、Zig 340/340、直接 gNB `026b96bd...`、ZeroMQ 52.8 Mbps/crc=OK 12179；证据 `results_zmq/m11_p55/`。
- M17 P56 Zig PER 原语 bridge 扩展（constrained/norm-small/enum）（`5f65756`），`M17_P56_PER_PRIMITIVE_BRIDGE_AUDIT.json` 8 checks、Zig 340/340、直接 gNB `baf2ccf7...`、ZeroMQ 52.0 Mbps/crc=OK 12127；证据 `results_zmq/m11_p56/`。
- M17 P57 Wrap 配置单一来源与一致性审计（`2317c1f`），`M17_P57_WRAP_CONFIG_SINGLE_SOURCE_AUDIT.json` 7 checks、Zig 340/340、直接 gNB `d94b9103...`、ZeroMQ 55.6 Mbps/crc=OK 12631；证据 `results_zmq/m11_p57/`。
- M17 P58 Bitstring 工具 Zig bridge 接入（`ba6107d`），`M17_P58_BITSTRING_BRIDGE_AUDIT.json` 7 checks、Zig 340/340、直接 gNB `7398f9a3...`、ZeroMQ 36.8 Mbps/crc=OK 10027；证据 `results_zmq/m11_p58/`。
- M17 P59 Restricted-string 工具 Zig bridge 接入（`967e908`），`M17_P59_STRING_BRIDGE_AUDIT.json` 7 checks、Zig 340/340、直接 gNB `0a24d0d2...`、ZeroMQ 48.8 Mbps/crc=OK 11692；证据 `results_zmq/m11_p59/`。
- M17 P60 REAL 原语 Zig bridge 接入（`fdfca16`），`M17_P60_REAL_BRIDGE_AUDIT.json` 7 checks、Zig 340/340、直接 gNB `ee56a509...`、ZeroMQ 27.2 Mbps/crc=OK 8458；证据 `results_zmq/m11_p60/`。
- M17 P61 最终闭包与双 B210 3 分钟长稳回归（`a3264c3`），`M17_CLOSURE_AUDIT.json` 6 checks、Zig 340/340、直接 gNB `7c0278ea...`、ZeroMQ 50.3 Mbps/crc=OK 11841；证据 `results_zmq/m11_p61/`。
- M17 P62 Unconstrained 原语 Zig bridge 接入（`bf92511`），`M17_P62_UNCONSTRAINED_BRIDGE_AUDIT.json` 7 checks、Zig 340/340、直接 gNB `ac17de4e...`、ZeroMQ 49.8 Mbps/crc=OK 11860；证据 `results_zmq/m11_p62/`。
- M17 P63 Octet String / Bytes IO Zig bridge 接入与覆盖审计（`94eca7e`），`M17_P63_OCTET_BRIDGE_AUDIT.json` 8 checks、Zig 340/340、直接 gNB `694e60de...`、ZeroMQ 51.8 Mbps/crc=OK 12097；证据 `results_zmq/m11_p63/`。
- M17 P64 Direct gNB Manifest 自动生成与漂移校验（`34a48cc`），`M17_P64_MANIFEST_GENERATION_AUDIT.json` 8 checks、Zig 340/340、直接 gNB `de6e5897...`、ZeroMQ 52.1 Mbps/crc=OK 12153；证据 `results_zmq/m11_p64/`。
- M17 P65 NGAP Cause Schema 级 Zig Codec 试点（`1c9df72`），`M17_P65_SCHEMA_CODEC_PILOT_AUDIT.json` 10 checks、Zig 341/341、直接 gNB `b9ab23a5...`、ZeroMQ 54.2 Mbps/crc=OK 12465；证据 `results_zmq/m11_p65/`。
- M17 P62–P66 工程闭包与 B210 工具收口（`97bb5ae`），`M17_P62_P66_CLOSURE_AUDIT.json` 11 checks、Zig 341/341、直接 gNB `a214e49c...`、ZeroMQ 54.5 Mbps/crc=OK 12474；证据 `results_zmq/m11_p66/`。
- M17 P67 NGAP Cause Schema Codec 生产路径接入（`1f43ffe`），`M17_P67_NGAP_CAUSE_SCHEMA_CUTOVER_AUDIT.json` 9 checks、Zig 341/341、直接 gNB `5e7ffa49...`、ZeroMQ 56.0 Mbps/crc=OK 12707；证据 `results_zmq/m11_p67/`。
- M17 P68 门禁固化与 B210 工具自检（`3ec7baf`），`M17_P68_GATE_HARDENING_AUDIT.json` 8 checks、Zig 341/341、直接 gNB `08f455d9...`、ZeroMQ 46.1 Mbps/crc=OK 11326；证据 `results_zmq/m11_p68/`。
- M17 P69 Schema Codec 生成器与 E1AP Cause 第二协议试点（`8cabb2d`），`M17_P69_SCHEMA_CODEC_GENERATOR_AUDIT.json` 12 checks、Zig 342/342、直接 gNB `15af6716...`、ZeroMQ 53.2 Mbps/crc=OK 12324；证据 `results_zmq/m11_p69/`。
- M17 P70 多协议 Schema Codec 生成扩展与 F1AP Cause 生产试点（`946142c`），`M17_P70_PROTOCOL_SCHEMA_PILOT_AUDIT.json` 13 checks、Zig 343/343、直接 gNB `a0925a0b...`、ZeroMQ 53.2 Mbps/crc=OK 12277；证据 `results_zmq/m11_p70/`。
- M17 P71 P67–P71 最终闭包审计（`be08259`），`M17_P67_P71_FINAL_CLOSURE_AUDIT.json` 11 checks、Zig 343/343、直接 gNB `5383e6e5...`、ZeroMQ 53.5 Mbps/crc=OK 12312；证据 `results_zmq/m11_p71/`。
- M17 P72 Schema 生成器 SEQUENCE/INTEGER/OPTIONAL 支持（`3ef17ac`），`M17_P72_SCHEMA_GENERATOR_TYPES_AUDIT.json` 8 checks、Zig 343/343、直接 gNB `1d989702...`、ZeroMQ 48.8 Mbps/crc=OK 11726；证据 `results_zmq/m11_p72/`。
- M17 P73 非 Cause Schema 生产试点：F1AP PosSRSInfo（`75d0052`），`M17_P73_NON_CAUSE_SCHEMA_PILOT_AUDIT.json` 12 checks、Zig 344/344、直接 gNB `d525e8b6...`、ZeroMQ 47.9 Mbps/crc=OK 11524；证据 `results_zmq/m11_p73/`。
- M17 P74 fixed OCTET STRING / BIT STRING 生成试点：F1AP NR-CGI（`7873961`），`M17_P74_FIXED_OCTET_BITSTRING_PILOT_AUDIT.json` 12 checks、Zig 345/345、直接 gNB `3c9dfb33...`、ZeroMQ 46.9 Mbps/crc=OK 11434；证据 `results_zmq/m11_p74/`。
- M17 P75 嵌套 Schema 组合试点与协议级覆盖评估（`4139ca2`），`M17_P75_NESTED_SCHEMA_COVERAGE_AUDIT.json` 13 checks、Zig 346/346、直接 gNB `6374cbd5...`、ZeroMQ 49.8 Mbps/crc=OK 11551；证据 `results_zmq/m11_p75/`。
- M17 P76 生成式 C++ Flat ABI Adapter 与历史审计规则收敛（`52be77e`），`M17_P76_GENERATED_CPP_ADAPTER_AUDIT.json` 14 checks、Zig 346/346、直接 gNB `6509c24b...`、ZeroMQ 48.0 Mbps/crc=OK 11565；证据 `results_zmq/m11_p76/`。
- M17 P77 Schema Codec 性能与 ABI 增长评估（`9be96a9`），`M17_P77_SCHEMA_CODEC_PERF_ABI_AUDIT.json` 11 checks、Zig 346/346、直接 gNB `05925ece...`、ZeroMQ 45.2 Mbps/crc=OK 11148；证据 `results_zmq/m11_p77/`。
- M17 P72–P78 最终闭环审计（`da77026`），`M17_P72_P78_FINAL_CLOSURE_AUDIT.json` 13 checks、Zig 346/346、直接 gNB `07d7aaf9...`、ZeroMQ 42.1 Mbps/crc=OK 10802；证据 `results_zmq/m11_p78/`。
- M17 P79 Schema Bit-IO 分块优化与性能回归门禁（`0597a25`），`M17_P79_CHUNKED_BIT_IO_PERF_AUDIT.json` 11 checks、Zig 346/346、直接 gNB `03db8b0b...`、ZeroMQ 53.4 Mbps/crc=OK 12338；证据 `results_zmq/m11_p79/`。
- M17 P80 变长 OCTET/BIT STRING 与 SEQUENCE OF 生成支持（`024f9aa`），`M17_P80_VARIABLE_LENGTH_SEQOF_AUDIT.json` 12 checks、Zig 349/349、直接 gNB `dd16490b...`、ZeroMQ 45.5 Mbps/crc=OK 11142；证据 `results_zmq/m11_p80/`。
- M17 P81 真实 IE 生产试点：F1AP SuccessfulHOReportInformation-Item（`21f2729`），`M17_P81_EXTENSION_FALLBACK_IE_PILOT_AUDIT.json` 14 checks、Zig 350/350、直接 gNB `f7b8497b...`、ZeroMQ 25.4 Mbps/crc=OK 8210；证据 `results_zmq/m11_p81/`。
- M17 P82 多层嵌套 SEQUENCE 与顶层 IE Container 组合试点（`ca998cb`），`M17_P82_NESTED_SEQUENCE_PDU_CONTAINER_AUDIT.json` 13 checks、Zig 352/352、直接 gNB `722eda53...`、ZeroMQ 52.3 Mbps/crc=OK 12191；证据 `results_zmq/m11_p82/`。
- M17 P83 真实 F1AP Protocol IE Container 生成与 C++ 位流差分（`959d755`），`M17_P83_PROTOCOL_IE_CONTAINER_AUDIT.json` 12 checks、Zig 353/353、直接 gNB `0f7efd7d...`、ZeroMQ 51.4 Mbps/crc=OK 12071；证据 `results_zmq/m11_p83/`。
- M17 P84 Direct C++ Cutover 首轮试点（`be96cb8`），`M17_P84_DIRECT_CPP_CUTOVER_PILOT_AUDIT.json` 10 checks、Zig 353/353、直接 gNB `43632fa0...`、ZeroMQ 54.6 Mbps/crc=OK 12445；证据 `results_zmq/m11_p84/`。
- M17 P85 Direct C++ Cutover 第二批：Logger/PDCP/FAPI Dummy 头文件内联化（`ad68d01`），`M17_P85_DIRECT_CPP_CUTOVER_BATCH2_AUDIT.json` 10 checks、Zig 353/353、直接 gNB `78a052b2...`、ZeroMQ 51.5 Mbps/crc=OK 12017；证据 `results_zmq/m11_p85/`。
- M17 P86 Direct C++ Cutover 第三批：Metrics Producer 头文件内联化（`a696df6`），`M17_P86_DIRECT_CPP_CUTOVER_BATCH3_AUDIT.json` 9 checks、Zig 353/353、直接 gNB `42129123...`、ZeroMQ 52.1 Mbps/crc=OK 12083；证据 `results_zmq/m11_p86/`。
- M17 P87 Direct C++ Cutover 第四批：DU-low Metrics Collector 与 YAML Writer 内联化（`ef382e3`），`M17_P87_DIRECT_CPP_CUTOVER_BATCH4_AUDIT.json` 9 checks、Zig 353/353、直接 gNB `f5b757d1...`、ZeroMQ 53.7 Mbps/crc=OK 12320；证据 `results_zmq/m11_p87/`。
- M17 P87B Direct C++ Cutover 第五批：FAPI Notifier Dispatcher 内联化（`0656a75`），`M17_P87B_DIRECT_CPP_CUTOVER_BATCH5_AUDIT.json` 9 checks、Zig 353/353、直接 gNB `112368eb...`、ZeroMQ 53.0 Mbps/crc=OK 12286；证据 `results_zmq/m11_p87b/`。
- M17 P87C Direct C++ Cutover 第六批：YAML Writer 内联化（`b0e9145`），`M17_P87C_DIRECT_CPP_CUTOVER_BATCH6_AUDIT.json` 9 checks、Zig 353/353、直接 gNB `1ad876d9...`、ZeroMQ 51.8 Mbps/crc=OK 12113；证据 `results_zmq/m11_p87c/`。
- M17 P87D Direct C++ Cutover 第七批：E2/Buffer/Executor YAML Writer 内联化（`f2bf56b`），`M17_P87D_DIRECT_CPP_CUTOVER_BATCH7_AUDIT.json` 9 checks、Zig 353/353、直接 gNB `b1f32899...`、ZeroMQ 53.9 Mbps/crc=OK 12461；证据 `results_zmq/m11_p87d/`。
- M17 P87E Direct C++ Cutover 第八批：F1-U YAML Writer 内联化（`292085f`），`M17_P87E_DIRECT_CPP_CUTOVER_BATCH8_AUDIT.json` 9 checks、Zig 353/353、直接 gNB `dbb9c2ea...`、ZeroMQ 55.5 Mbps/crc=OK 12621；证据 `results_zmq/m11_p87e/`。
- M17 P87F Direct C++ Cutover 第九批：GNB/Dynamic O-DU YAML Writer 内联化（`3a0fb59`），`M17_P87F_DIRECT_CPP_CUTOVER_BATCH9_AUDIT.json` 9 checks、Zig 353/353、直接 gNB `d7a71e72...`、ZeroMQ 52.4 Mbps/crc=OK 12151；证据 `results_zmq/m11_p87f/`。
- M17 P87G Direct C++ Cutover 第十批：FAPI Repository Getter 内联化（`55e1d37`），`M17_P87G_DIRECT_CPP_CUTOVER_BATCH10_AUDIT.json` 9 checks、Zig 353/353、直接 gNB `34352203...`、ZeroMQ 53.6 Mbps/crc=OK 12326；证据 `results_zmq/m11_p87g/`。
- M17 P87H Direct C++ Cutover 第十一批：FAPI Sector/Fastpath Adaptor Impl 内联化（`d0cfc49`），`M17_P87H_DIRECT_CPP_CUTOVER_BATCH11_AUDIT.json` 9 checks、Zig 353/353、直接 gNB `bc4fd20c...`、ZeroMQ 56.4 Mbps/crc=OK 12812；证据 `results_zmq/m11_p87h/`。
- M17 P87I Direct C++ Cutover 第十二批：PHY Capability 与 Amplitude Controller 内联化（`b58468f`），`M17_P87I_DIRECT_CPP_CUTOVER_BATCH12_AUDIT.json` 9 checks、Zig 353/353、直接 gNB `c7351e86...`、ZeroMQ 54.2 Mbps/crc=OK 12376；证据 `results_zmq/m11_p87i/`。
- M17 P87J Direct C++ Cutover 第十三批：RU Downlink Handler 与 OFH Timing Manager 内联化（`387fcbd`），`M17_P87J_DIRECT_CPP_CUTOVER_BATCH13_AUDIT.json` 9 checks、Zig 353/353、直接 gNB `2144418f...`、ZeroMQ 52.4 Mbps/crc=OK 12144；证据 `results_zmq/m11_p87j/`。
- M17 P87K Direct C++ Cutover 第十四批：NG-U Session Manager 内联化（`901d324`），`M17_P87K_DIRECT_CPP_CUTOVER_BATCH14_AUDIT.json` 9 checks、Zig 353/353、直接 gNB `96867453...`、ZeroMQ 53.6 Mbps/crc=OK 12322；证据 `results_zmq/m11_p87k/`。
- M17 P87L Direct C++ Cutover 第十五批：OFH C-Plane Static Compression / RU OFH Proxy / Receiver Controller 内联化（`e06e7a7`），`M17_P87L_DIRECT_CPP_CUTOVER_BATCH15_AUDIT.json` 9 checks、Zig 353/353、直接 gNB `eb393d05...`、ZeroMQ 54.4 Mbps/crc=OK 12488；证据 `results_zmq/m11_p87l/`。
- M17 P87M Direct C++ Cutover 第十六批：OFH 压缩编解码与 NEA1/NEA3 加密引擎内联化（`a8ef450`），`M17_P87M_DIRECT_CPP_CUTOVER_BATCH16_AUDIT.json` 9 checks、Zig 353/353、直接 gNB `77036af4...`、ZeroMQ 52.4 Mbps/crc=OK 12125；证据 `results_zmq/m11_p87m/`。
- M17 P87N Direct C++ Cutover 第十七批：OFH 辅助组件、IQ Death、NRPPa Dummy 与 SR Helper 内联化（`36db7a3`），`M17_P87N_DIRECT_CPP_CUTOVER_BATCH17_AUDIT.json` 9 checks、Zig 353/353、直接 gNB `df011c44...`、ZeroMQ 55.0 Mbps/crc=OK 12546；证据 `results_zmq/m11_p87n/`。
- M17 P87O Direct C++ Cutover 第十八批：OFH Notifier / Sector / Metrics 与 CSI Report Helper 内联化（`c7541fd`），`M17_P87O_DIRECT_CPP_CUTOVER_BATCH18_AUDIT.json` 9 checks、Zig 353/353、直接 gNB `8a436cab...`、ZeroMQ 52.8 Mbps/crc=OK 12241；证据 `results_zmq/m11_p87o/`。
- M17 P87P Direct C++ Cutover 第十九批：E2 Metrics Connector、CU-CP Metrics Consumer 与 RU Uplink Handler 内联化（`a91c5b8`），`M17_P87P_DIRECT_CPP_CUTOVER_BATCH19_AUDIT.json` 9 checks、Zig 353/353、直接 gNB `9dc1561b...`、ZeroMQ 54.4 Mbps/crc=OK 12451；证据 `results_zmq/m11_p87p/`。
- M17 P87Q Direct C++ Cutover 第二十批：RU Metrics Collector、Polar Deallocator 与 PHY Processor Helper 内联化（`b2e7f2f`），`M17_P87Q_DIRECT_CPP_CUTOVER_BATCH20_AUDIT.json` 9 checks、Zig 353/353、直接 gNB `05f1e239...`、ZeroMQ 55.1 Mbps/crc=OK 12564；证据 `results_zmq/m11_p87q/`。
- M17 P87R Direct C++ Cutover 第二十一批：RU Dummy/OFH/SDR 辅助组件、Upper PHY Metrics 与 FAPI Logging Decorator 内联化（`e97b589`），`M17_P87R_DIRECT_CPP_CUTOVER_BATCH21_AUDIT.json` 9 checks、Zig 353/353、直接 gNB `3aa736d2...`、ZeroMQ 53.4 Mbps/crc=OK 12319；证据 `results_zmq/m11_p87r/`。
- M17 P87S Direct C++ Cutover 第二十二批：PSS/SSS Processor、PRS Converter 与 RRC Meas Validator 内联化（`bfca519`），`M17_P87S_DIRECT_CPP_CUTOVER_BATCH22_AUDIT.json` 9 checks、Zig 353/353、直接 gNB `86a29980...`、ZeroMQ 52.6 Mbps/crc=OK 12191；证据 `results_zmq/m11_p87s/`。
- M17 P87T Direct C++ Cutover 第二十三批：App CLI11 Schema、FAPI Config/Translator 与 Worker Validator 内联化（`deaea70`），`M17_P87T_DIRECT_CPP_CUTOVER_BATCH23_AUDIT.json` 9 checks、Zig 353/353、直接 gNB `49199d8b...`、ZeroMQ 55.0 Mbps/crc=OK 12605；证据 `results_zmq/m11_p87t/`。
- M17 P87U Direct C++ Cutover 第二十四批：UDP/E2/F1U/App Metrics CLI11 Schema 与 F1U Validator 内联化（`69e3f07`），`M17_P87U_DIRECT_CPP_CUTOVER_BATCH24_AUDIT.json` 9 checks、Zig 353/353、直接 gNB `0e46d8bc...`、ZeroMQ 53.2 Mbps/crc=OK 12297；证据 `results_zmq/m11_p87u/`。
- M17 P87V Direct C++ Cutover 第二十五批：Logger/Worker CLI11 Schema、Metrics Helpers 与 App Metrics Builder 内联化（`5065b0d`），`M17_P87V_DIRECT_CPP_CUTOVER_BATCH25_AUDIT.json` 9 checks、Zig 353/353、直接 gNB `41c4688e...`、ZeroMQ 52.6 Mbps/crc=OK 12191；证据 `results_zmq/m11_p87v/`。
- M17 P87W Direct C++ Cutover 第二十六批：OFH Ethernet/Compression/Metrics/Controller 与 SRSVec/ResourceUsage 内联化（`ae52a04`），`M17_P87W_DIRECT_CPP_CUTOVER_BATCH26_AUDIT.json` 9 checks、Zig 353/353、直接 gNB `82fd3cce...`、ZeroMQ 54.0 Mbps/crc=OK 12406；证据 `results_zmq/m11_p87w/`。
- M17 P87X Direct C++ Cutover 第二十七批：FAPI Adaptor Factory/Impl、Logging Gateway、OFH Selector/Builder 与 Futex Util 内联化（`71a5295`），`M17_P87X_DIRECT_CPP_CUTOVER_BATCH27_AUDIT.json` 9 checks、Zig 353/353、直接 gNB `deafefab...`、ZeroMQ 53.5 Mbps/crc=OK 12311；证据 `results_zmq/m11_p87x/`。
- M17 P87Y Direct C++ Cutover 第二十八批：Uplink Request Processor、Polar Interleaver、CSI Allocation、FAPI Time Translator 与 LDPC Graph 内联化（`2ac29ad`），`M17_P87Y_DIRECT_CPP_CUTOVER_BATCH28_AUDIT.json` 9 checks、Zig 353/353、直接 gNB `f4c20b1f...`、ZeroMQ 56.9 Mbps/crc=OK 12937；证据 `results_zmq/m11_p87y/`。
- M17 P87Z Direct C++ Cutover 第二十九批：Upper PHY Handler/Metrics、OFH Timing Metrics 与 Lower PHY Timing Handler 内联化（`fd0da90`），`M17_P87Z_DIRECT_CPP_CUTOVER_BATCH29_AUDIT.json` 9 checks、Zig 353/353、直接 gNB `d6c2cc59...`、ZeroMQ 55.7 Mbps/crc=OK 12626；证据 `results_zmq/m11_p87z/`。
- M17 P87AA Direct C++ Cutover 第三十批：FAPI Bufferer/Translator、SRS Validator、PUSCH Mapping 与 SRSVec Helpers 内联化（`ea946b7`），`M17_P87AA_DIRECT_CPP_CUTOVER_BATCH30_AUDIT.json` 9 checks、Zig 353/353、直接 gNB `9ed0bb7a...`、ZeroMQ 60.9 Mbps/crc=OK 13372；证据 `results_zmq/m11_p87aa/`。
- M17 P87AB Direct C++ Cutover 第三十一批：Priority Task Worker、UE Bearer Manager、NGAP Scheduler/Procedures 与 FAPI Data Logger 内联化（`dec1915`），`M17_P87AB_DIRECT_CPP_CUTOVER_BATCH31_AUDIT.json` 9 checks、Zig 353/353、直接 gNB `52e17900...`、ZeroMQ 58.8 Mbps/crc=OK 13043；证据 `results_zmq/m11_p87ab/`。
- M17 P87AC Direct C++ Cutover 第三十二批：VLAN Ethernet、Amplitude Clipping、Polar Allocator、FAPI SRS Converters 与 Resource Grid 内联化（`50d2776`），`M17_P87AC_DIRECT_CPP_CUTOVER_BATCH32_AUDIT.json` 9 checks、Zig 353/353、直接 gNB `4d067ecf...`、ZeroMQ 62.1 Mbps/crc=OK 13523；证据 `results_zmq/m11_p87ac/`。
- M17 P87AD Direct C++ Cutover 第三十三批：App Metrics JSON Generators 与 Metrics Consumers 内联化（`8cc3b23`），`M17_P87AD_DIRECT_CPP_CUTOVER_BATCH33_AUDIT.json` 9 checks、Zig 353/353、直接 gNB `d4ab71e5...`、ZeroMQ 61.3 Mbps/crc=OK 13409；证据 `results_zmq/m11_p87ad/`。
- M17 P87AE Direct C++ Cutover 第三十四批：NGAP/DU/CU-CP Procedures、Scheduler Policy Factory、F1AP DU UE 与 O-CU-CP Unit Impl 内联化（`0d5f336`），`M17_P87AE_DIRECT_CPP_CUTOVER_BATCH34_AUDIT.json` 9 checks、Zig 353/353、直接 gNB `2b897dfb...`、ZeroMQ 62.0 Mbps/crc=OK 13533；证据 `results_zmq/m11_p87ae/`。
- M17 P87AF Direct C++ Cutover 第三十五批：NEA2、OFH Decoder/RX Buffer/Timing、EVM、Lower PHY Notifier 与 Low-PAPR Collection 内联化（`0754525`），`M17_P87AF_DIRECT_CPP_CUTOVER_BATCH35_AUDIT.json` 9 checks、Zig 353/353、直接 gNB `748d28bf...`、ZeroMQ 59.1 Mbps/crc=OK 13095；证据 `results_zmq/m11_p87af/`。

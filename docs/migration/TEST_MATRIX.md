# 迁移测试矩阵

本矩阵按迁移阶段列出主要测试来源、必须具备的测试类别和覆盖目标。所有模块默认采用 TDD：先固定 C++ 行为基线，再编写会失败的 Zig 测试，随后实现并通过测试。

## 1. 通用要求

- 每个被迁移公共 API 必须有先行测试，覆盖正常、边界、错误/生命周期路径。
- 现有 C++ 测试保留作为行为 oracle，不能替代 Zig 单元测试。
- 基础库/纯算法核心目标：行覆盖率 ≥ 90%，分支覆盖率 ≥ 80%；其他模块记录未覆盖分支、原因和风险。
- 缺陷修复必须先添加可复现的回归测试。
- 每个阶段先跑 ZeroMQ RF 快速回归；M6 首次双 B210，M7 起关键里程碑必须双 B210。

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
| M11 | apps 装配 | `tests/unittests/apps/*`、全量测试 | 进程生命周期/信号/配置/日志/指标、黑盒启动、全量回归 | ZMQ + 双 B210 长稳 | 无自研 C++；全量门禁通过 |

## 3. 当前迭代（M0/M1/M2/M3/M4/M5/M6 完成）

- M0：建立基线报告、测试矩阵和 ADR；归档已有 B210 结果。
- M1：`build.zig` 编排、`zig fmt --check`、Zig 单测、C++ ABI 烟雾测试。
- M2：`srsvec` 全部模块迁移到 Zig；44 个 Zig 单测 + 17/17 C++ oracle；native/AVX2/generic 性能基准全部 ≤ 1.05x；跨目标 `test-fast` 通过；ZeroMQ RF 冒烟通过；覆盖率缺口人工评审完成。
- M3：`support`/`srslog` Zig C ABI 与核心算法迁移（含 YAML 展平、priority queue 调度、execution manager 事务、byte_buffer trim/linearize/chain 布局、text/JSON formatter 结构化排版、sink 文件/流/syslog helper 与 srslog_c 级别转换）；Zig 单测 67/67；support 标签测试 541/541；srslog 11/11；`zig build test` 53/53；ZeroMQ 冒烟通过（crc=OK 45）；覆盖率人工评审完成；双 B210 抽检通过（双向 ping 0% 丢包，RF failure=0）。
- M2 证据：`docs/migration/M2_REPORT.md`、`docs/migration/M2_BENCH_RESULTS.txt`、`docs/migration/M2_COVERAGE_REVIEW.md`、`docs/migration/M2_ZMQ_SMOKE.md`。
- M3 证据：`docs/migration/M3_REPORT.md`、`docs/migration/M3_COVERAGE_REVIEW.md`、`docs/migration/M3_ZMQ_SMOKE.md`。
- M5：完成 `zig/ran` 迁移（TBS、SLIV/资源分配、PRACH、PUCCH/PUSCH 辅助、5QI、PDCCH candidates、完整 DCI size alignment 与 0_0/0_1/1_1 bit packing、MCS、PBCH、SSB GSCN/raster generator/mapping、CSI-RS config/pattern、DLSCH/ULSCH 主体、band helper 核心公式与特殊/一般 ARFCN 校验）与 `zig/fapi`/`fapi_adaptor` 迁移（DL SSB/DL PRS、通用 field 校验、C ABI 布局断言、SSB/PBCH/beta、precoding/UCI part2 index、PRACH/CSI-RS/SSB/PDSCH/PUSCH/PUCCH 主要 FAPI↔PHY/MAC 字段转换）；ran/FAPI 全量测试 2167/2167 通过；Zig 单测 107/107；`zig build test` 196/196；fapi_adaptor 专项 53/53；aarch64-linux-gnu 交叉编译通过；C++ 回退路径编译通过；ZeroMQ 回归通过（crc=OK 44、双向 ping 0% 丢包）。证据：`docs/migration/M5_REPORT.md`、`docs/migration/M5_COVERAGE_REVIEW.md`、`docs/migration/M5_VALIDATION.txt`、`results_zmq/m5_final6/`。
- M6：完成 ASN.1 边界方案 A 验证；`security` 算法选择/KDF/密钥派生/截断/NEA2-NIA2 辅助迁入 Zig；`ngap` PDU Session setup/modify 校验、`f1ap`/`e1ap` error indication ID 归一化、`e2sm_kpm` label/scope 映射、`rrc` 测量校验与 AMF/TMSI 位域、`cu_cp` DRB ID 分配/cell meas 完整性、`cu_up` round-robin/security result 判定迁入 Zig；M6 相关 CTest 487/487、直接运行 36 个测试目标全部 exit 0、Zig 164/164、`zig build test` 196/196、回退构建与 aarch64 交叉构建通过；协议 procedure 重试/接受条件、F1AP/RRC codec 转换、CU-CP 请求校验、CU-CP/CU-UP/E1AP/E2 流程决策、wrapped ID 分配、多 flow DRB 规划、E1AP Setup 结果分类、RRC TMSI 分支、RRC 测量周期/SSB-MTC/SMC/NR-RS/Q-OffsetRange/s-Measure/ROHC/SRB 创建转换、E1AP 通用安全/RLC/PDCP/定时器/活动级别/PDU 会话类型/SDAP/PDU session type/cause/Reset item 转换与校验、E1AP CU-UP SetupRequest 校验、F1AP CU RRC 上下文创建/UE context setup-mod 结果分类与 UE context release 校验、E1AP CU-CP bearer setup/mod 结果分类与 release precheck、CU-CP intra-CU handover 校验/E1AP DRB 修改校验/PDU session setup security 决策/邻区校验与最强邻区选择/DU cell config 校验/DU cell count/PLMN 校验/UE 创建参数校验/release bearer scope/measurement config 门控/E1AP response 一致性校验/NGAP UE context release 动作/NG Setup 结果分类/NG Reset flags/PDU session request precheck/AMF ID update/UE release request 与 RRC inactive report precheck/NGAP UE context release 预检查/F1AP CU UL RRC 与 release request 预检查/E1AP CU-UP inactivity activity 分支/E2 subscription action precheck/RRC reest fallback release/CU-UP security flags 与 PDU session lookup/CU-CP DU RRC context creation action/RRC transaction outcome/E1AP activity list action/E2 setup result/CU-CP cell activation 与 deactivation/initial context setup failure 分类/E1AP CU-UP bearer mod result/F1AP DU cfg update ack/fail/E2 RIC control precheck/CU-UP UE lookup 与 capacity/NGAP DL NAS 与 InitialContextSetup precheck/CU-CP set DU context 与 DU UE lookup/RRC reest security/F1AP CU InitialULRRC precheck/NGAP NG Setup misconfig/F1AP DU cfg update result/F1AP UE context setup alloc/F1AP DU removal response/F1AP DU setup cell 与 UE lookup/NGAP init context outcome/E1AP CU-UP setup precheck 与 result/NGAP HandoverRequest precheck/CU-CP DU config update 与 RRC context create/NGAP RAN status/F1AP CU UE lookup/E2SM metric lookup/RRC SRB/inter-CU security/E2 report service/F1AP reset scope 与 cause/E1AP reset/RRC PDCP config flags/RRC capability skip/E2SM DU metric support/NGAP ErrorIndication local release/CU-CP RRC release inclusion/E1AP CU-CP context lookup/NGAP PDU session items/RRC capability transfer/E1AP CU-CP setup precheck/CU-CP SRB2/E2SM-KPM RLC clear/NGAP release cmd 与 PDU timer release/F1AP DU paging cell/E1AP UE context lookup/RRC reest context mod action/CU-UP DRB lookup/bearer release 与本地 release 条件/F1AP DRB failure 判定、CU-UP E1 reset scope/DRB setup finalize、F1 Setup Request 校验/F1AP DU full-config/DU setup 结果/DU setup response presence/F1AP DU UE Context Modification Response presence/DU context modification TX action/DU initiated reset 结果/RRC container SRB 选择/DU CU ID update 动作/DL RRC state pending/release request precheck/release cause/UE context setup dispatch/F1AP CU cfg update 结果、E1AP CU-CP UE add 预检查、E2 subscription setup/delete 与 indication action 决策、E2SM-KPM 无测量数据记录决策/metric definition 校验/level 过滤迁入 Zig，并启用 `srsran_cu_cp` 与 `srsran_f1ap_du_procedures` 的 `ENABLE_ZIG_PROTO` 编译链接路径；ZeroMQ m6_final47 通过（crc=OK 45，双向 ping 0% 丢包）；双 B210 四次尝试受实验室 RF underflow/late 阻塞待环境恢复补跑。证据：`docs/migration/M6_REPORT.md`、`M6_ASN1_BOUNDARY.md`、`M6_COVERAGE_REVIEW.md`、`M6_VALIDATION.txt`。
- M4：完成 `config_yaml` 双向 Zig 遍历、appconfig 校验/自动推导（security、F1U、PLMN/TAC、logger、expert execution、du 地址、supported TA autoderive）、`pcap` 格式与 header 写入迁移；Zig 单测 77/77；`zig build test` 64/64（含 pcap 11/11）；34/34 配置解析退出码与基线一致；非法配置诊断/退出码一致；ZeroMQ 冒烟通过（crc=OK 46、双向 ping 0% 丢包）；B210 配置解析一致。证据：`docs/migration/M4_REPORT.md`、`docs/migration/M4_CONFIG_MATRIX.txt`、`docs/migration/M4_INVALID_CONFIG_DIAGNOSTICS.txt`。

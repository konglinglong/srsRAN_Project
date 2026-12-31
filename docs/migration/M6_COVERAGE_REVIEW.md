# M6 覆盖率与缺口人工评审

- 日期：2026-12-30
- 范围：`zig/proto`、`security`、`ngap`、`f1ap`、`e1ap`、`e2`、`rrc`、`cu_cp`、`cu_up` 迁移切片
- 结论：无高风险未覆盖分支；ASN.1 生成代码与 C++ 协议 procedure 状态机保留薄适配，是阶段边界而非缺口；B210 正式回归受实验室环境阻塞，需恢复后补跑。

## 1. 已有验证

- Zig 测试 **170/170**（含 `proto` 63 个测试：安全 KDF/算法选择、NGAP 校验/paging identity/HandoverRequest precheck/UE context release 动作/NG Setup 结果分类与 misconfig 判定/InitialContextSetup outcome/DL 与 UL RAN status transfer/PDU session items presence/ErrorIndication local release/NG Reset flags/DL NAS 与 InitialContextSetup precheck/UE context release cmd/PDU session timer release/PDU session request precheck/AMF ID update/UE release request 与 RRC inactive report 预检查、procedure retry/接受条件、RRC 枚举/子载波/测量周期/SSB-MTC/安全模式/NR-RS/Q-OffsetRange/s-Measure/ROHC/SRB 创建/transaction cancel/security 与 inter-CU security/PDCP config flags/reest fallback release/context mod action/security action/transaction outcome/capability skip 与 transfer response 转换、E1AP 通用安全/RLC/PDCP/定时器/活动级别/PDU 会话类型/SDAP/PDU session type/cause/Reset item/UE context lookup 转换与校验、CU-CP NG setup result/PDU session release response/请求校验/DU config update/DU RRC context creation/handover 校验/DRB 修改校验/PDU session security 决策/RRC reconfig flags/SRB2 setup/RRC release inclusion 决策/邻区校验与最强邻区选择/DU cell config 校验/DU cell count/PLMN 校验/UE 创建参数校验/set UE DU context/DU UE lookup/DU RRC context creation/cell activation 与 deactivation/initial context setup failure 分类决策/release bearer scope/measurement config 门控/E1AP response 一致性校验/bearer release 与本地 release 条件/F1AP DRB failure 判定、CU-UP E1 reset scope/DRB setup finalize/DRB UL tunnel/DL UP params/PDCP reest/bind address/PDCP status/security flags/PDU session 与 DRB lookup/UE context lookup/UE capacity、F1AP setup 校验/DU UE context setup cell 与 UE lookup/setup failure/UE context modification RRC/response/RRC delivery status/DU release RRC delivery/DU paging cell action/DU cfg update ack/fail/result/DU removal response/DU initiated reset scope/cause/DU full-config/DU setup 结果/DU setup response presence/DU context modification response presence/DU context modification TX action/DU initiated reset 结果/UE context modification response presence/UE context release 校验/RRC container SRB 选择/UE context setup-mod 结果分类/DU CU ID update 动作/DL RRC state pending/release request precheck/release cause/UE context setup dispatch、F1AP CU UL RRC/release request precheck、E1AP CU-CP setup response/outcome transaction/bearer setup precheck/context lookup/partial reset/release precheck/UE add 预检查/E1AP CU-UP setup request precheck/setup result/outcome transaction/bearer setup-mod 结果分类、E1AP CU-UP inactivity action/E1AP CU-CP activity list action/CU-UP bearer modification result action、E2 setup result/RIC control precheck/subscription setup/delete/action precheck 与 indication action 决策、E2SM-KPM RLC metrics clear/DU 与 CU metric support/lookup 决策/无数据记录决策/metric definition 校验/level 过滤、协议/控制面辅助）；
- `zig build test` **196/196**；
- M6 相关 CTest **487/487**；
- M6 36 个目标直接运行全部 exit 0；
- C++ `ENABLE_ZIG_*=OFF` 回退构建 **exit 0**；
- aarch64 Zig 库交叉构建 **exit 0**；
- ZeroMQ m6_final53：RACH/RRC/PDU Session、双向 ping 0% 丢包、crc=OK 45/KO 0。

## 2. 分支评审表

| 范围 | 风险 | 说明与处置 |
|---|---|---|
| 安全算法选择/KDF/密钥派生/截断 | 低 | Zig 已知向量覆盖 K_rrc/K_up/K_ng_ran_star/128-bit truncation；既有 128 个 security CTest 全通过；mbedTLS/HMAC 对比一致。 |
| NEA1/NEA2/NEA3、NIA1/NIA2/NIA3 密码内核 | 保留 | mbedTLS、打包 Snow3G/ZUC 原语保留 C++ 薄封装；nonce/preamble/tail 位操作已迁 Zig；全量 32/36/60 向量通过。 |
| NGAP PDU Session Setup/Modify 校验 | 低 | 重复 PSI/IPv4v6/QoS 组合规则在 Zig 中判定，7 个 ngap_validator 测试与 68 个 ngap 测试全通过；日志/失败响应结构保留 C++。 |
| 协议 procedure 决策/重试/响应类型 | 低 | NG/F1/E1/E2 setup retry/timeout/TimeToWait、F1 UE context setup DRB 校验、F1 DU config update 响应、E1 release 响应、RRC setup/reconfig/reestablishment 接受条件均在 Zig 判定；对应 CTest/直接目标通过。 |
| F1AP/E1AP Error Indication 可选 ID | 低 | present/absent 归一化在 Zig，C++ 仅组装 ASN.1 PDU；相关 packer/procedure 测试通过。 |
| E2SM KPM label/scope 映射 | 低 | label/scope 字符串与 presence 优先级在 Zig；E2AP/E2SM 34 个测试及 e2sm_kpm 6 个测试通过。 |
| F1AP codec 转换 | 低 | RLC mode、PDCP SN length、cause tag 转换在 Zig；f1ap_cu_test 30/30、f1ap_du_test 42/42、f1ap_asn1_packer_test 8/8 通过。 |
| RRC 测量校验/位域转换/枚举/子载波 | 低 | 配置校验、AMF ID 拆分、5G-S-TMSI 拼接、安全算法/SDAP/establishment cause/subcarrier spacing 转换在 Zig；rrc_ue_test 20/20 通过。 |
| CU-CP DRB/测量配置/流程 | 低 | DRB 排除集合+dirty mask 扫描、serving cell completeness、PDU session setup/modify/release 请求校验、PDU session setup 分支、handover context setup 响应检查在 Zig；up_resource_manager 10/10、cell_meas_manager 12/12、cu_cp_test 104/104 通过。 |
| CU-UP round-robin/security indication/DRB flow | 低 | round-robin 索引、security_result_required、DRB precheck、QoS flow mapping 原因判定在 Zig；cu_up 相关 18 项测试通过。 |
| ASN.1 生成代码 | 保留（非目标） | 79.6 万行生成代码不手写重写，继续由 C++ 生成结构体承载；通过扁平 C ABI 隔离。 |
| 协议 procedure 状态机/协程框架 | 保留薄适配 | 继续由现有 C++ 框架和 executor 执行；Zig 负责纯判定/转换，符合绞杀者策略。 |
| NRPPA | 保留 | 当前只有 dummy 实现，无协议算法逻辑。 |
| 非法输入断言/death tests | 低 | 既有协议 death/validator 测试保留；Zig C ABI 对空指针/越界输入有防御分支，未新增 panic 路径。 |
| 真实 aarch64 运行 | 保留 | 仅完成交叉编译；无真实 aarch64 硬件。 |
| 双 B210 RF | 阻塞（环境） | M6 七次尝试（含重上电后 attempt6/7）及 M4 均出现实验室 underflow/late；attempt7 达到 RACH/RRC Connected 但仍失败；M3 有成功归档。需实验室恢复后补跑正式门禁。 |

## 3. 结论

M6 代码迁移、ABI 隔离、单测、回退、跨架构和 ZeroMQ 验证均通过；剩余项是明确保留的生成代码/协议框架边界，以及需要外部 B210 环境恢复的最后真实 RF 门禁。

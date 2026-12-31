# M8 覆盖率与缺口人工评审

- 日期：2026-12-31
- 范围：`zig/mac`、scheduler、MAC、DU manager/DU high 迁移切片
- 结论：调度/MAC/DU 的关键纯判定、资源换算、时序映射与配置/资源检查已迁入 Zig，C++ 资源管理器、executor/协程、ASN.1 与容器生命周期保留薄适配；无高风险未覆盖分支。

## 1. 已有验证

- Zig 测试声明 **183/183**（原有 177 + `mac_tests.zig` 6 个测试组，覆盖 33 个 M8 导出）；
- `./scripts/zig-fast.sh build test-fast`：exit 0；
- `./scripts/zig-fast.sh build test`：**196/196** 通过；
- M8 CTest 标签 `^(sched|mac|du_high|du_manager)$`：**2249/2249** 通过（`sched` 722、`mac` 135、`du_high` 1392、`du_manager` 1354，标签可重叠；含 integrationtest 37、du_high_test 35 用例、多小区/多 UE/并发测试）；
- M8 integration regex（`du_high_test|mac_test_mode_adapter_test|cu_du_test`）：**16/16** 通过；
- 直接运行 44 个 M8 测试可执行文件：全部退出码 0（含 `du_high_test`、`mac_test`、`scheduler_test`、`multiple_ue_sched_test` 等），记录见 `results_zmq/m8_final1/m8_direct_exec.txt`；
- DU-High 基准（`du_high_benchmark`，200 slots，1/5/10 UEs，TDD，time_qos）：
  - 统计输出 0 个 late indication / real-time failure；
  - slot 处理时延中位 17.9 / 24.0 / 26.2 us，最差 28.9 / 55.5 / 55.2 us；
  - 10 UE 场景 PDSCH 5.42/slot、PUSCH 3.45/slot；记录 `results_zmq/m8_final1/m8_du_high_benchmark.txt`。

## 2. 分支评审表

| 范围 | 风险 | 说明与处置 |
|---|---|---|
| Scheduler CQI/SNR/MCS 与 SR | 低 | CQI→MCS 3 张表、SNR→UL MCS 3 张表、SR offset modulo 索引发 Zig；mcs/pdcch aggregation 测试及 scheduler 套件通过。 |
| Scheduler TA/DRX/RNTI | 低 | N_TA 样本均值/离群过滤、新 TA 命令与阈值、DRX on-duration 窗口、RNTI 候选取模迁入 Zig；ta_manager/ue_scheduler 测试通过。 |
| Scheduler RBG/PRB 资源换算 | 低 | nominal RBG size、RBG 数量/大小、PRB→RBG 索引迁入 Zig；scheduler_cell_resource/multiple_ue/scheduler 测试通过，输出与基线一致。 |
| Scheduler policy weights | 低 | PF metric、QoS/GBR/PF 组合权重、slot elapsed 限幅迁入 Zig；scheduler_policy_test 33 项及 QoS 调度套件通过。 |
| MAC BSR/PHR/RNTI/HARQ length | 低 | short/long BSR 字段与 5/8-bit buffer size 表、SBSR 解码、PH/P_CMAX 区间、RNTI 分配、DL HARQ 最大 PDU 字节数迁入 Zig；mac_test 全部通过。 |
| MAC timing/UCI/CFRA | 低 | SFN-time 打包/解包/时间重建、CFRA preamble 判定、HARQ ACK UCI 状态映射迁入 Zig；slot_point_time_mapper/mac_rach_handler/uci tests 通过。 |
| DU DRB/LCID/SRS/DRX | 低 | DRB setup/mod 预检查、DRB LCID 最小空闲分配、long DRX 使能条件、SRS 起始符号计算迁入 Zig；du_bearer/du_ran_resource_manager/du_srs 测试通过。 |
| DU PUCCH/CORESET 校验 | 低 | CSI offset 超 PUCCH grant 判定、CORESET#0/SearchSpace0 索引校验迁入 Zig；du_ran_resource_manager/du_manager procedure 测试通过。 |
| 调度器状态机/资源池/executor | 保留薄适配 | 调度器具体 slot 流程、HARQ pool、PUCCH/RBG bitmap 容器、异步 procedure 和协程仍由 C++ 承担；Zig 只提供标量判定/换算，无隐式分配/锁。 |
| ASN.1/第三方 | 保留（非目标） | DU 配置/RRC 容器 ASN.1 解码与协议类型保持 C++/生成代码；不纳入 Zig 重写。 |
| 真实 aarch64 运行 | 保留 | 仅完成交叉编译；无真实 aarch64 硬件。 |
| 双 B210 RF | 通过 | `results_b210_m8_attempt7`：PDU Session `10.45.1.2`、双向 ping 5/5 与 10/10 均 0% 丢包、RF failure=0；早期 attempts 1–6 RF timing/underflow 日志保留。 |

## 3. 结论

M8 调度/MAC/DU 纯逻辑迁移、Zig 单测、C++ 单元/集成测试、DU-High 基准、回退构建、aarch64 交叉构建及 ZeroMQ/双 B210 门禁均已完成；保留项仅为明确的 C++ 框架/ASN.1/第三方边界和真实 aarch64 硬件验证。

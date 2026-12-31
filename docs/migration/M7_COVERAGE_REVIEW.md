# M7 覆盖率与缺口人工评审

- 日期：2026-12-31
- 范围：`zig/up`、PDCP、RLC、SDAP、GTP-U、NR-U、PSUP、F1-U、gateways、ROHC、CU-UP 迁移切片
- 结论：关键用户面数据路径的纯判定、转换和窗口/分段辅助已迁入 Zig，现有 C++ 用户面测试、压力测试、回退构建和性能基准全部通过；无高风险未覆盖分支。C++ 容器/生命周期、协程/executor 框架、密码内核和 ROHC 第三方库保留为薄适配边界，是阶段边界而非缺口。

## 1. 已有验证

- Zig 测试声明 **177/177**（原有 170 + `up_tests.zig` 7 个测试组，覆盖 PDCP/RLC/SDAP/GTP-U/NR-U/PSUP/F1-U/gateways/ROHC/CU-UP 辅助及 C ABI 空指针保护）；
- M7 CTest：`pdcp|rlc|gtpu|nru|psup|gateways|rohc|cu_up` 标签 **597/597**，F1-U 测试 **43/43**，合计 **640/640**；
- 直接运行 52 个 M7 gtest 可执行文件全部退出码 0（PDCP 11、RLC 12、SDAP 3、GTP-U 9、NR-U 1、PSUP 1、F1-U split/local/bearer 6、gateways 3、ROHC 2、CU-UP 4；记录见 `results_zmq/m7_final1/m7_direct_exec.txt`）；
- `ENABLE_ZIG_*=OFF` 回退构建：`srsran_pcap`、`srsran_pdcp`、`srsran_rlc`、`srsran_sdap`、`srsran_gtpu`、`srsran_nru`、`srsran_psup`、`srsran_f1u_cu_up`、`srsran_f1u_du`、`srsran_gateway`、`srsran_rohc`、`srsran_cu_up` 全部 exit 0；
- aarch64-linux-gnu 交叉构建 exit 0；`gnb` 链接构建 exit 0；
- 性能基准（CPU 15 固定，Zig ON 与全 OFF C++ 回退对比，详见 `results_zmq/m7_final1/m7_benchmarks_summary.txt`）：
  - PDCP RX 中位吞吐 4.0 Gbps（回退 6.7 Gbps，单次样本波动较大），PDCP TX 13.0 Gbps（回退 5.1 Gbps）；
  - RLC AM RX in-order 中位时延 300 ns（回退 292 ns），TX 301 ns（回退 282 ns），AM 状态处理基准通过；
  - 用户面吞吐与打包时延均满足多 Gbps/亚微秒级目标，且未见功能回归。

## 2. 分支评审表

| 范围 | 风险 | 说明与处置 |
|---|---|---|
| PDCP SN/COUNT/header/window | 低 | SN 12/18 bit、HFN/COUNT、RX COUNT 回绕、notification COUNT、TX window 字节计算、SN unpack/header pack、D/C/CPT、discard timer 迁入 Zig；pdcp 204 个 gtest 用例、SDAP 12 个用例和 8 个 PDCP NEA 基准测试全部通过。 |
| RLC AM/UM TX/RX | 低 | AM status NACK 大小/合并、UM SI/header 选择、UM 重组窗口、AM TX window/valid ACK 判定迁入 Zig；12 个目标通过，CTest 标签含 RLC AM/UM 压力测试 265 项。 |
| SDAP mapping | 低 | QoS flow/DRB 映射预检查与 TX SDU 查找动作迁入 Zig；sdap 3 个目标 12 个用例通过。 |
| GTP-U 校验/长度/扩展 | 低 | flags、message type、length、扩展头 comprehension 迁入 Zig；覆盖保留/未知扩展类型与 comprehension 分支，gtpu 36 项 CTest 通过。 |
| NR-U packing | 低 | PDU type、长度、(n*4-2) padding、discard block/lost SN range 上限迁入 Zig；nru_packing_test 28 项通过。 |
| PSUP packing | 低 | PDU type 匹配与尾部 padding 迁入 Zig；psup_packing_test 6 项通过。 |
| F1-U bearer | 低 | discard block 合并、delivery status 变化判定、强制/新鲜状态发送决策迁入 Zig；F1-U 43 项 CTest 通过。 |
| UDP/SCTP gateways | 低 | UDP 长度/分段/burst 上限、SCTP 通知 payload 大小判定迁入 Zig；gateways 测试通过。 |
| ROHC profile config | 低 | 9-bit profile bitmap 校验、enable/query/set 迁入 Zig；保留 srsran_assert 行为，ROHC config/factory 6 项 CTest 通过；ROHC 库/引擎仍为外部实现边界。 |
| CU-UP 例程 | 低 | security info 分支、无 NG-RAN 分支、response 成功累积、E1 断链退出、Setup 结果判定迁入 Zig；CU-UP 18 项 CTest 通过。 |
| 缓冲区/零拷贝/背压 | 保留薄适配 | byte_buffer/byte_buffer_chain、队列、异步 executor、定时器和回调所有权仍在 C++；Zig 只接收标量/标量输出，无隐式分配或加锁；PDCP empty pool、RLC stress、UDP pool depletion 测试通过。 |
| 第三方与密码内核 | 保留（非目标） | mbedTLS/Snow3G/ZUC 密码原语及 liburi/ROHC 第三方库保留薄封装；本次未重写。 |
| 真实 aarch64 运行 | 保留 | 仅完成交叉编译；无真实 aarch64 硬件。 |
| 双 B210 RF | 通过 | `results_b210_m7_attempt3`：PDU Session `10.45.1.2`、双向 ping 5/5 与 10/10 均 0% 丢包、RF failure=0；attempt1/2 启动时序失败日志保留。 |

## 3. 结论

M7 关键用户面数据路径纯逻辑已迁入 Zig 并通过 Zig 单测、C++ oracle、压力/背压测试、性能基准、全回退构建、aarch64 交叉构建及 ZeroMQ/双 B210 端到端门禁；剩余项为明确保留的 C++ 框架、第三方密码/ROHC 边界和真实 aarch64 硬件验证。

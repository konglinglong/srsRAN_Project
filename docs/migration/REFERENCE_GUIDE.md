# 参考实现索引

迁移中的架构和实现问题按以下优先级参考：

1. `/data/workspace/gNB_SW`（首选）
2. `/data/workspace/openairinterface5g`（次选）

参考库只作为设计/实现参考，不引入为编译期或运行期依赖。借鉴后需在 ADR、提交说明或模块文档中记录来源路径、借鉴内容和适配差异；不得复制许可证不兼容的代码。

## 1. `/data/workspace/gNB_SW`

| 关注领域 | 参考路径 | 典型用途 |
|---|---|---|
| 公共基础/日志/ASN.1/工具 | `common/asn/`、`common/asn_enc_dec/`、`common/loggingFrameWork/`、`common/utility/`、`common/porting/`、`common/qcli/` | ASN.1 适配、日志框架、配置/CLI、平台抽象、基础工具 |
| CU-CP | `gNB_CU/cu_cp/`（`common/`、`interfaces/`、`l3/`、`oam/`、`rrm/`、`son/`） | 控制面分层、状态管理、接口边界、OAM/RRM/SON 组织 |
| CU-UP | `gNB_CU/cu_up/`（`common/`、`pdcp/`） | 用户面控制、PDCP、承载管理 |
| DU 管理/OAM | `gNB_DU/dumgr/`、`gNB_DU/duoam/`、`gNB_DU/ducli/` | DU 管理、F1AP 接口、配置/CLI、OAM |
| MAC/调度 | `gNB_DU/mac/`（`scheduler/`、`execution_scheduler/`、`assembly_deassembly_unit/`） | 调度器结构、执行时序、MAC PDU 组装/解组装 |
| RLC | `gNB_DU/rlc/`（`core/`、`rlc_lower/`、`main/`） | RLC 状态机、分段/重传、下层接口 |
| GTP-U/中继/SDAP | `gtpuPacketRelay/`（`egtpu/`、`packetRelay/`、`sdap/`） | GTP-U、数据转发、SDAP 分层 |

## 2. `/data/workspace/openairinterface5g`

| 关注领域 | 参考路径 | 典型用途 |
|---|---|---|
| PHY | `openair1/PHY/`（`NR_TRANSPORT/`、`NR_ESTIMATION/`、`NR_REFSIG/`、`MODULATION/`、`CODING/`、`TOOLS/`） | NR PHY 处理链、估计/参考信号、调制/编码、DSP 工具 |
| 调度与 UE PHY | `openair1/SCHED_NR/`、`openair1/SCHED_NR_UE/`、`openair1/SIMULATION/NR_PHY/` | 调度时序、UE PHY 流程、仿真/测试向量 |
| L2/L3 协议 | `openair2/`（`F1AP/`、`E1AP/`、`E2AP/`、`RRC/`、`SDAP/`、`NR_PHY_INTERFACE/`、`LAYER2/`） | 协议层实现、FAPI/PHY 接口、RRC/SDAP/L2 |
| NGAP/NAS/安全/SCTP | `openair3/NGAP/`、`openair3/NAS/`、`openair3/SECU/`、`openair3/SCTP/`、`openair3/NRPPA/` | NGAP、NAS、安全、SCTP、NRPPA |
| 前传/射频 | `fronthaul/`、`radio/` | OFH/前传、射频抽象 |
| 公共/测试 | `common/`、`tests/` | 公共工具、测试方法和测试用例 |

## 3. 使用流程

1. 遇到架构问题先查 `gNB_SW` 对应目录，记录可借鉴的分层、接口和线程/数据流设计。
2. `gNB_SW` 无明确对应设计时再查 `openairinterface5g`。
3. 实现细节问题同样按上述顺序参考，优先复用算法/边界处理和测试思路，不复制不兼容代码。
4. 与 srsRAN 现有行为冲突时，以 srsRAN 测试基线和迁移门禁为准；需要改变行为时单独写 ADR 并明确批准。

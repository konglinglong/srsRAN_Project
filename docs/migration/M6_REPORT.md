# M6 完成报告：协议栈与控制面

- 状态：Completed（实现、软件门禁与双 B210 正式 RF 门禁全部通过）
- 日期：2026-12-31
- 分支：`zig-migration`
- 代码提交：`0669620`、`329487a`、`4d96f5f`、`d203949`、`0f262ba`、`79ee1fe`、`3c87298`、`9c773b8`、`8bfc9aa`、`87dc8f5`、`8510a90`、`90c4b69`、`39f19e9`、`29b45f3`、`81eaaf0`、`08bc3a3`、`3977173`、`771aea9`、`b47c665`、`68e2960`、`09c8c14`、`2abfcc2`、`4ce8d26`、`d702fc7`、`dee5c4b`、`132d4d9`、`e2065c8`、`234815f`、`cc8e07d`、`0153372`、`e92c076`、`b34ceac`、`e1c883c`、`a0a9920`
- 范围：`security`、`ngap`、`f1ap`、`e1ap`、`e2`、`rrc`、`cu_cp`、`cu_up` 的协议/控制面纯逻辑与转换；ASN.1 生成代码保留

## 1. ASN.1 边界结论

按 `docs/migration/M6_ASN1_BOUNDARY.md` 采用方案 A：保留 79.6 万行 ASN.1 生成代码，在协议手写逻辑和 Zig 之间增加扁平 C ABI。新增：

- `include/srsran/zig/proto.h`
- `zig/proto/root.zig`
- `zig/tests/proto_tests.zig`
- `libsrsran_proto_zig.a`

CMake 新增 `ENABLE_ZIG_PROTO` / `SRSRAN_ZIG_PROTO_LIB`；关闭时保留原始 C++ 分支。

## 2. 迁移内容

### 2.1 `security`

- `security_context::select_algorithms`：偏好/支持算法选择、NIA0 拒绝；
- `generic_kdf`：Zig 构造 FC/P0/P1 编码并执行 HMAC-SHA256；
- `generate_k_rrc`、`generate_k_up`、`generate_k_ng_ran_star`：派生 RRC/UP 加密完整性密钥及 K_NG-RAN*；
- `truncate_key`：256-bit → 128-bit 截断；
- NEA2 nonce 构造、NIA2 CMAC preamble 构造、tail-bit 清零辅助；
- mbedTLS AES/CMAC 与打包的 Snow3G/ZUC 密码原语仍位于 C++ 薄封装层。

### 2.2 协议与控制面

- **NGAP**：`verify_pdu_session_resource_setup_request` / `modify_request` 的重复 PDU Session ID、IPv4v6 不支持、非 GBR QoS 缺少 aggregate maximum bit rate 判定迁入 Zig；C++ 保留失败响应对象组装和日志。
- **F1AP / E1AP**：Error Indication 可选 UE ID 归一化逻辑统一走 Zig。
- **E2SM KPM**：label/scope 字符串映射和 `asn1_label_2_enum` 优先级判定迁入 Zig。
- **RRC**：测量触发量配置校验、AMF identifier 位域拆分、39+9 bit 5G-S-TMSI 拼接迁入 Zig。
- **协议 procedure 决策与状态转换**：NG Setup、F1 Setup、E1 Setup、E2 Setup 的 outcome/retry/timeout/最大重试/TimeToWait 决策；F1AP UE Context Setup 的 RAN 配置更新判定与 DRB setup 项检查；F1AP gNB-DU Configuration Update 响应类型校验；E1AP E1 Release 响应类型校验；RRC Setup Complete 消息/PLMN 校验、RRC Reconfiguration connected 状态检查、RRC Reestablishment 接收条件判定；F1AP ASN.1 RLC mode/PDCP SN length/cause 转换；RRC ASN.1 安全算法/SDAP header/establishment cause/subcarrier spacing 枚举转换；E1AP CU-UP modification request 类型校验、E2 RIC control ack/failure 响应决策、CU-UP PDU session setup 重复/容量预检查；E1AP CU-CP、CU-CP UE manager、CU-UP UE manager 的 wrapped control-plane ID 分配与 hole 搜索、CU-CP 多 QoS flow DRB ID 批量规划、E1AP CU-UP Setup 结果分类、RRC Setup Complete 5G-S-TMSI 选择分支、RRC 测量周期/SSB-MTC 周期编解码、E1AP CU-UP SetupRequest 校验、F1AP CU UE Context Setup RRC 上下文创建决策、E1AP 通用安全算法/RLC/PDCP/丢弃与重排序定时器/活动通知级别/PDU 会话类型/SDAP header 编解码转换及 RRC SecurityModeCommand 安全算法映射、CU-CP intra-CU handover 请求校验及 CU-CP E1AP DRB 修改校验迁入 Zig；并启用 `srsran_cu_cp` 的 `ENABLE_ZIG_PROTO` 编译/链接路径，修复该路径下 PDU session setup 协程变量声明导致的编译错误；启用 `srsran_f1ap_du_procedures` 的 `ENABLE_ZIG_PROTO` 路径，并将 F1 Setup Request 校验与 F1AP DU UE Context Modification Response presence 决策迁入 Zig；继续迁入 E1AP PDU Session Type to ASN.1、E1AP cause 归一化、RRC NR-RS-Type 转换、F1AP UE Context Release Complete 校验及 E2SM-KPM 无测量数据记录决策；并将 CU-CP PDU Session Setup 中 NGAP/default security indication 与 CU-UP security result 的安全启用/响应决策迁入 Zig；并将 Cell Measurement 的邻区配置校验与最强邻区选择算法迁入 Zig；继续迁移 CU-CP DU cell config 校验、CU-CP UE 创建参数校验、PDU Session release bearer scope 决策及 E1AP CU-UP Reset item 校验；并迁移 NGAP UE Context Release 结果动作、F1AP DU Setup 结果动作与 F1AP CU gNB-CU Configuration Update 结果动作；并迁移 E2SM-KPM CU/DU metric definition 校验和 level 过滤决策；并迁移 E2 subscription setup 预检查、subscription delete 存在性决策与 indication action 选择决策；并迁移 F1AP CU UE Context Setup/Modification 与 E1AP CU-CP Bearer Context Setup/Modification 的 procedure result 分类决策；并迁移 DU cell count/CGI 与 served PLMN 校验，以及 measurement config generation 的 cell/config 完整性门控；并迁移 F1AP DU UE Context Setup Response presence 决策与 UE Context Release RRC-container SRB 选择决策；并迁移 CU-CP E1AP response 的 session/DRB 与 request/next-config 一致性校验、CU-UP E1 reset scope 决策；并迁移 F1AP DU initiated reset 结果分类、DU UE Context Modification TX action 决策与 NGAP NG Setup 结果分类；并迁移 E1AP CU-CP UE context add 预检查、F1AP DU full-config 判定与 CU-UP DRB setup finalize 决策；并迁移 CU-CP bearer context release 条件、NGAP 本地 release 条件与 F1AP DRB setup/mod failure 判定；并迁移 NGAP NG Reset connection item flags 与 RRC Q-OffsetRange 编解码转换；并迁移 E1AP CU-CP BearerContextReleaseCommand 预检查、RRC s-MeasureConfig choice 与 ROHC type 选择；并迁移 NGAP PDU Session Setup/Modify/Release request 预检查与 F1AP DU gNB-CU UE F1AP ID 更新动作；并迁移 F1AP DU DL RRC state pending 判定、UE context release request 预检查与 release cause 选择。
- **CU-CP**：UP resource manager 的 DRB ID 分配/排除集合/dirty mask 扫描、dirty index 计算；serving cell 测量配置完整性校验；PDU Session Setup/Modify/Release 请求有效性、重复 session/5QI/release-all 校验描述符；PDU Session Resource Setup 的请求有效性/初始上下文与修改分支决策；handover UE Context Setup Response 的 UE/SRB/DRB/C-RNTI 完整性检查。
- **CU-UP**：NG-U round-robin gateway 索引计算、PDU Session 安全结果是否需要生成判定、DRB setup 预检查与 QoS flow mapping 结果/原因决策。

### 2.3 保留的薄适配边界

- 生成 ASN.1 PDU 编解码、字段访问、C++ builder/容器赋值、异常日志和对象生命周期仍保留 C++ 薄适配层。
- 协议 procedure 状态机/协程框架继续由现有 C++ 执行器编排；Zig 负责已迁移的纯判定、编码/位域转换、索引和安全派生逻辑。
- `nrppa` 当前仅有 135 行 dummy 实现（无定位算法/协议逻辑），继续保留为占位接口。
- 密码原语依赖第三方/打包实现（mbedTLS、Snow3G、ZUC）保留薄封装，不重写密码内核。

## 3. 验证证据

### Zig 与 C++ 单测

- `./scripts/zig-fast.sh build test-fast`：exit 0
  - Zig 测试声明：**170/170**（`srsvec` 44 + `support` 17 + `srslog` 8 + `pcap` 4 + `config` 4 + `ran` 17 + `fapi` 13 + `proto` 63）
- `./scripts/zig-fast.sh build test`：**196/196** 通过

### M6 相关 CTest / 目标

```bash
ctest --test-dir build-zig/cmake-test \
  -L '^(security|ngap|f1ap|f1ap_du|e1ap|e2ap|rrc|rrc_ue|cu_cp|cu_up|cell_meas_manager|du_processor)$' \
  --output-on-failure -j 8
```

结果：**487/487 通过**（security 128、ngap 68、f1ap/f1ap_cu/f1ap_du 71、e1ap/e1ap_cu_up 50、e2ap 34、rrc/rrc_ue 20、cu_cp 系列 141、cu_up 系列 18 等标签统计）。

额外直接运行 36 个已构建 M6 测试可执行文件：**全部 exit 0**（含未注册到 CTest 的 message/procedure 目标；其中部分自定义 main 目标不输出 gtest 统计）。

### 回退与跨架构

- 关闭全部 `ENABLE_ZIG_*` 后构建受影响 C++ 目标：
  `srsran_security`、`srsran_ngap`、`srsran_f1ap_common`、`srsran_f1ap_du`、`srsran_e1ap_common`、`srsran_e1ap_cu_up`、`srsran_e2`、`srsran_rrc`、`srsran_up_resource_manager`、`srsran_cu_cp_cell_meas_manager`、`srsran_cu_cp`、`srsran_cu_up`：**exit 0**。
- `./scripts/zig-fast.sh build -Dcmake=false -Dtarget=aarch64-linux-gnu`：**exit 0**。
- `./scripts/zig-fast.sh build gnb`：**exit 0**。

### 系统验证

- ZeroMQ（`/data/workspace/srs/results_zmq/m6_final53/`，记录提交 `50be856`）：
  - RACH、RRC Connected、PDU Session `10.45.1.2`、RRC reconfiguration 成功；
  - UE→网关、VM→UE ping 均 **5/5、0% 丢包**；
  - PUSCH **`crc=OK 45`、`crc=KO 0`**。
- 双 B210 验证：
  - 早期尝试目录：`/data/workspace/srs/results_b210_m6/`、`results_b210_m6_retry/`、`results_b210_m6_final/`、`results_b210_m6_attempt4/`、`results_b210_m6_attempt5/`、`results_b210_m6_attempt6/`、`results_b210_m6_attempt7/`，其中前六次受 RF `underflow`/`late` 阻塞；attempt7 达到 RACH/RRC Connected 但仍有 42 次 RF failure；
  - 最终通过尝试：`/data/workspace/srs/results_b210_m6_attempt8/`（2026-12-31，新主机双 B210 直连，本地 Open5GS `10.53.1.1/10.53.1.2`，gNB 绑定 CPU 0-7、srsUE 绑定 CPU 8-15）：
    - B210 设备 `jiagui_11`（gNB）与 `jiagui_22`（srsUE）均完成 UHD 初始化；
    - attempted RACH 恢复后完成 RACH、RRC Connected、`PDU Session Establishment successful IP: 10.45.1.2`、`RRC NR reconfiguration successful`；
    - UE→网关 ping **5/5 0% 丢包**（扩展 **10/10 0% 丢包**），host→UE ping **5/5 0% 丢包**（扩展 **10/10 0% 丢包**）；
    - gNB `Real-time failure` 计数 **0**；
    - 证据：`gnb_b210.log`、`gnb_stdout.log`、`ue_stdout.log`、`ping_ue_to_gw.log`、`ping_ue_to_gw_extended.log`、`ping_host_to_ue.log`、`ping_host_to_ue_extended.log`、`run_stdout.log`。

## 4. 退出条件核对

| 退出条件 | 结果 |
|---|---|
| ASN.1 生成代码和 shim 明确标记为第三方/生成代码 | 通过：`M6_ASN1_BOUNDARY.md`，生成代码零修改 |
| 协议/控制面单测、golden vector 通过 | 通过：487/487 CTest；36 个 M6 测试目标全部 exit 0 |
| Zig 单测、`zig build test` | 通过：170/170 与 196/196 |
| C++ 回退路径 | 通过：全部受影响目标 `ENABLE_ZIG_*=OFF` 构建成功 |
| aarch64 交叉构建 | 通过：exit 0 |
| ZeroMQ Open5GS 接入/PDU/ping/CRC | 通过：m6_final53，crc=OK 45、KO 0 |
| 首次双 B210 验证 | 通过：results_b210_m6_attempt8，PDU Session、双向 ping 0% 丢包、RF failure=0 |

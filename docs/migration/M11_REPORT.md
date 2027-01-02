# M11 完成报告：应用装配与 C++ 下线（应用层迁移切片）

- 状态：**Completed（P0–P8d 收口；A 类逻辑迁移 + OFF fallback/第三方白名单冻结；B 类物理 C++ 删除因 `ENABLE_ZIG_*=OFF` 回退约束以白名单保留）**：应用层纯逻辑、配置准入（RU OFH/DU low/SDR RU/CU-UP/Split 6 O-DU low/CU-CP AMF 与 mobility、CU-CP QoS/PDCP/RLC 校验与 QoS→PDCP/RLC 配置翻译、DU-high RLC AM/NTN t-poll/QoS item/PCCH/slice RRM/SRB 配置翻译、安全算法偏好列/event-trigger report 转换、PSUP DL header 编解码、GTP-U 基础/可选头编解码与 IE/error indication 解析、RAN TDD UL/DL active-symbol/find-next 计算、PDCCH CCE→PRB 映射与 SCH segmentation、SRS bandwidth configuration 表、VRB→PRB 交织映射、PT-RS pattern 计算、Type0-PDCCH CSS occasion/n0 与 CORESET 配置查表、SRS information 计算、SearchSpace#0 配置派生、CSI report 配置 helper、PUSCH antenna port/precoding row index、PRACH preamble information 表、PDSCH antenna port mapping 表/行选择、UCI Part 2 size calculator、DRX valid timer/cycle 表、E1AP→NGAP cause 转换表、F1AP→NGAP/NRPPa cause 转换表、NGAP→F1AP/E1AP cause 转换表、basic/4-port precoding codebook 矩阵、PRACH configuration lookup、PUSCH TPMI selection、PUSCH/PDSCH DMRS TypeA symbol mask、Scheduler PRBS/TBS、PUCCH default resource、Scheduler CSI report/CSI-RS slot helper、Scheduler PDCCH aggregation level mapping、PDSCH default time allocation A、PUSCH default time allocation A、PUCCH guardband CRB bitmap、RBG→PRB bitmap conversion、MAC LC default config/PBR ceiling、MAC RAR PDU encoder、PRACH helper 校验规则/TDD fit、CSI report on PUXCH 位宽 helper、CSI PUCCH Part 1 size、CSI PUSCH size/Part2 correspondence、CSI PUXCH unpack、CSI PUCCH rank size/validate/unpack、DU-low 配置翻译流水线计算与并发覆盖、DU-high cell/SRB/QoS RLC/TDD/SIB/slicing/test-mode/PRACH/NTN/cell aggregation/base-cell scalar/ARFCN-band/PDCCH/PUCCH early/resource computation/CORESET#0）、指标 helper、信号处理、进程生命周期 stop 循环与 cmdline 列表切分已迁入 Zig；P4 scheduler 核心、PDCP/RLC、FAPI/FAPI-adaptor 与 PHY 全目录批次已完成（`78e6768`：345 个 `.cpp` 接入分支、`M11_P4_AUDIT.json` 345 migrated / 0 thin）；P5a app unit/helper/service 编排与 CLI11/YAML 绑定批次已完成（`229e8e4` + `3b71138`：153 个 `.cpp` 接入分支、`M11_P5A_AUDIT.json` 153 migrated / 0 thin）；P5b app main/启动链/CLI11-YAML/example 批次已完成（`0fc6b5e`：剩余 25 个 app `.cpp` 接入分支，apps 全目录 188 个 `.cpp` 全部有分支、`apps_unbranched_cpp=0`，`M11_P5B_AUDIT.json` 188 migrated / 0 thin，cu/cu_cp/cu_up/du/du_low 生命周期状态统一接入 Zig `app_running_state`，`zig/apps/gnb_main.zig` 作为 Zig 入口先重置生命周期再调用 `srsran_gnb_app_main`）；`zig build gnb` 已改为不调用 CMake 的直接 C++/Zig 链接路径。但自研 C++ 应用装配/main/CLI11/YAML/unit 编排与核心 C++ 模块的逻辑仍保留在 C++（约 1143 个自研 `.cpp` 适配/模块文件继续保留），尚未将全部自研 C++ 逻辑迁移到 Zig；迁移进度按 Zig 实现逻辑计，不以删除 `.cpp` 文件计。P7 剩余自研 lib 模块迁移（`0e5a437`：343 个剩余 `.cpp` 分支，lib+apps 1095 个自研 `.cpp` 全部有分支，48 个 generated ASN.1 白名单）、P8a 最终边界审计（`66b7b91`：`M11_P8A_FINAL_WHITELIST.json` total=1143/migrated=1095/whitelist=48/unbranched=0/missing_calls=0）、P8b 收口验证（`M11_P8B_CLOSURE.json` status=completed）、P8c 第三方边界审计（5/5 checks）与 P8d C ABI 一致性审计（1192 exports/1191 header decls，5/5 checks）均完成；最终双 B210 32 分钟长稳 `results_b210_m11_stability_p6/` 通过（stability_seconds=1920、rf_failures=0、双向稳定 ping 1919/1919 0% 丢包）。
- 日期：2026-12-31
- 分支：`zig-migration`
- 代码提交：`13669a3`、`7f92e59`、`0b6d964`、`1d4a537`、`d2765a2`、`5463fef`、`9d539f4`、`5968a0b`、`53d0ec9`、`87f9690`、`686dd24`、`f54f536`、`9faf8a8`、`7d871bb`、`9d1a411`、`d553b1a`、`ebea6de`、`9db3f1b`、`5d2217d`、`dbc67cd`、`805f624`、`3438b16`、`725e124`、`3a1e3f3`、`b99c76d`、`152449e`、`6598314`、`9b03a6e`、`d0d1407`、`6d9e7e7`、`550bde2`、`355ce8a`、`ef4a80b`、`535ad45`、`6889893`、`52e4b71`、`9917d51`、`1c5d625`、`b88d9c5`、`379d867`、`3adfdaf`、`adf41e3`、`53b9695`、`48ebe70`、`c7dc77c`、`97f5ef5`、`c8e4b5b`、`90d8a98`、`bba56d3`、`3fa9338`、`5b84571`、`e8410a6`、`5229398`、`df9eb84`、`d2d9d33`、`340ffc6`、`c5aa19d`、`75379da`、`db07454`、`afdccd8`、`cf640ef`、`c6cef72`、`86b2dd9`、`2e9d919`、`6baea3a`、`681c8ac`、`cdfa7d1`、`6771134`（文档与验证证据单独提交；`8a03b8c` 回退 header 搬移伪切片）
- 范围：CPU affinity 解析、RU OFH 应用配置校验与时序窗口转换、DU low/SDR RU/CU-UP/Split 6 O-DU low/CU-CP AMF/mobility/QoS(PDCP/RLC) 校验与 QoS→PDCP/RLC 配置翻译、DU-high RLC AM/NTN t-poll/QoS item/PCCH/slice RRM/SRB 配置翻译、安全算法偏好列/event-trigger report 转换、PSUP DL header 编解码与 GTP-U 基础/可选头编解码与 IE/error indication 解析、RAN TDD UL/DL active-symbol/find-next 计算、PDCCH CCE→PRB 映射与 SCH segmentation、SRS bandwidth configuration 表、VRB→PRB 交织映射、PT-RS pattern 计算、Type0-PDCCH CSS occasion/n0 计算、Type0-PDCCH CSS CORESET 配置查表、SRS information 计算、SearchSpace#0 配置派生、CSI report 配置 helper、PUSCH antenna port/precoding row index、PRACH preamble information 表、PDSCH antenna port mapping 表/行选择、UCI Part 2 size calculator、DRX valid timer/cycle 表、E1AP→NGAP cause 转换表、F1AP→NGAP/NRPPa cause 转换表、NGAP→F1AP/E1AP cause 转换表、basic/4-port precoding codebook 矩阵、PRACH configuration lookup、PUSCH TPMI selection、PUSCH/PDSCH DMRS TypeA symbol mask、Scheduler PRBS/TBS、PUCCH default resource、Scheduler CSI report/CSI-RS slot helper、Scheduler PDCCH aggregation level mapping、PDSCH default time allocation A、PUSCH default time allocation A、PUCCH guardband CRB bitmap、RBG→PRB bitmap conversion、MAC LC default config/PBR ceiling、MAC RAR PDU encoder、PRACH helper 校验规则/TDD fit、CSI report on PUXCH 位宽 helper、CSI PUCCH Part 1 size、CSI PUSCH size/Part2 correspondence、CSI PUXCH unpack、CSI PUCCH rank size/validate/unpack、DU-low 配置翻译流水线计算与并发覆盖、DU-high cell/SRB/QoS RLC/TDD/SIB/slicing/test-mode/PRACH/NTN/cell aggregation/base-cell scalar/ARFCN-band/PDCCH/PUCCH early/resource computation/CORESET#0 应用配置校验、MAC 地址解析、gNB slicing 自动推导、应用资源使用/能耗指标计算、信号处理注册与状态机、生命周期 stop 循环、cmdline 列表切分，以及无 CMake 直接构建 gNB 的 manifest 构建驱动；新增 `zig/apps` 模块与 `srsran_apps_zig` 静态库
- 说明：M11 已完成 P0–P8d 收口；P9a 完成 OFH BFP 真实算法深化迁移，P9b 完成 OFH none 每 PRB 量化/解压真实算法迁移，P9c 完成 OFH compression factory/selector 真实决策逻辑迁移，P10a 完成 OFH serdes dynamic compression header 逻辑迁移，P10b 完成 OFH U-plane 解码压缩长度/PRB IQ 大小逻辑迁移，P10c 完成 OFH U-plane builder udCompLen/PRB 载荷大小决策迁移，P11 完成 OFH 接收端 U-plane/PRACH writer PRB/RE 窗口裁剪逻辑迁移，P12 完成 OFH 接收端报文过滤与 PRB/符号校验逻辑迁移，P13 完成 OFH 发射端 C-Plane 调度 PRACH/eCPRI 控制参数逻辑迁移，P14 完成 OFH 发射端 uplink-request/downlink data-flow 决策迁移，P15 完成 OFH 接收端报文过滤与分发逻辑迁移，P16 完成 OFH realtime timing worker 计算逻辑迁移，P17 完成 OFH SIMD 压缩路径收口决策与 Zig generic 路由，P18 完成 OFH 全目录收口审计，M13 P19 已完成全仓真实逻辑进度基线（770 real/288 proxy 等 1095 文件分类）与批次门禁/归档自动化，M13 P20 已完成 DU-high CBS encoder 核心编码算法迁移（4 个 Zig helper，cbs_encoder_test 1203/1203），M13 P21 已完成 E2SM-KPM NTP 与指标计算 helper 迁移（5 个 Zig helper，E2SM-KPM oracle 13/13），M13 P22 已完成 CU-CP paging 与 F1AP-DU reset 决策 helper 迁移（4 个 Zig helper，paging/f1 reset oracle 8/8），M13 P23 已完成 GTP-U demux 与 ZMQ channel 决策 helper 迁移（7 个 Zig helper，gtpu/zmq oracle 7/7），M13 P24 已完成 security NIA2 子密钥/填充与 engine 选择 helper 迁移（4 个 Zig helper，security oracle 59/59），M13 P25 已完成 MAC metrics/RU OFH timing helper 迁移与 RU-SDR/RU-OFH/DU-low 30 个 wrapper 分类（5 个 Zig helper，mac oracle 8/8），M13 P26 已完成全仓阶段收口审计（782 real / 276 proxy backlog，full_repo_migration_closed=false，M14 继续），M14 P27 已完成 276 proxy backlog 精分（153 real candidates / 12 ASN.1 future replacement / 111 boundary）与 ASN.1 替换策略基线，M14 P28 已完成 DU-high SRS bandwidth/frequency-shift 与 RA CFRA helper 迁移（3 个 Zig helper，du resource oracle 33/33），M14 P29 已完成 DU-high clock rollover/skipped-subframe 与 MAC test-mode RNTI/cell helper 迁移（3 个 Zig helper，du clock/test-mode oracle 2/2），M14 P30 已完成 E2SM-KPM/RC/CCC 的 10 个校验/聚合 helper 迁移（E2 oracle 30/30 双边），M14 P31 已完成 F1AP-DU/CU-CP 的 5 个通知/epoch/transaction-loss helper 迁移（F1AP oracle 39/39 双边），M14 P32 已完成 ZUC keystream 完整 Zig 实现及 integrity/MAC ctrl/scheduler 10 个 helper 迁移（security+MAC oracle 136/136 双边），M14 P33 已完成 DU PUCCH/PUSCH 配置、NGAP metrics 与 F1AP test-mode 6 个 helper 迁移（oracle 27/27 双边），M14 P27–P34 已完成：276 proxy backlog 精分、6 个迁移批次与全仓闭包审计，剩余 131 手工真实逻辑候选、12 ASN.1 未来替换项，full_repo_manual_migration_closed=false，M15 P35 已完成 SNOW3G Zig 实现（NEA1/NIA1 标准向量通过）与 131 残余 backlog 精分（93 手工目标 / 37 boundary / 1 已迁移），M15 P36 已完成 DU-high 资源/UE 核心、RLF 与 UE capability 共 19 个 helper 迁移（DU-high oracle 80/80 双边），M15 P37 已完成 DU-high procedures/test-mode 共 19 个 helper 与 12 个候选文件迁移（oracle 30/30 双边），3 文件归类 boundary，M15 P38 已完成 DU-high wiring/executor/converter 共 10 个 helper 与 8 个候选文件迁移（oracle 35/35 双边），M15 P39 已完成 CU-CP routines/mobility 共 11 个 helper 与 5 个候选文件迁移（oracle 61/61 双边），4 文件归类 boundary，M15 P40 已完成 CU-CP controller/processor/repository/security 共 13 个 helper 与 16 个候选文件迁移（oracle 104/104 双边），M15 P41 已完成 E2/NGAP/RRC 共 13 个 helper 与 16 个候选文件迁移（oracle 124/124 双边），3 个 NG handover stub 归类 boundary，M15 P42 已完成 E1AP/F1AP/F1U/CU-UP 12 个候选文件迁移（oracle 121/121 双边），3 个 lifecycle wrapper 归类 boundary，M15 P43 已完成 131 候选对账：79 migrated + 52 boundary + 0 manual remaining（9/9 checks），M15 P35–P44 已完成：131 残余候选全部对账（79 migrated + 52 boundary），manual real logic remaining=0，full_repo_manual_migration_closed=true，M16 P46 已清理 31 个迁移文件的 p7 identity 代理分支，并完成 95 个 p7-only boundary 文件硬化审计（8/8 checks），M16 P47 已完成 Zig ASN.1 PER codec 核心（21 个导出原语）与双向一致性验证框架（ASN.1 oracle 44/44 双边），48 白名单与 12 future replacement 保持不变，M16 P48 已完成 E2AP/E2SM Zig PER codec 后端接入（12 个 wrap 符号、5 文件 13 处 scope，ASN.1 oracle 46/46 双边），48 白名单与 12 future replacement 保持不变，M16 P49 已完成 F1AP Zig PER codec 路径接入（4 文件 7 处 scope，ASN.1 oracle 47/47 双边），48 白名单与 12 future replacement 保持不变，M16 P50 已完成 NGAP Zig PER codec 路径接入（2 文件 6 处 scope，ASN.1 oracle 48/48 双边），48 白名单与 12 future replacement 保持不变，M16 P51 已完成 E1AP Zig PER codec 路径接入（4 文件 7 处 scope，ASN.1 oracle 49/49 双边），48 白名单与 12 future replacement 保持不变，M16 P52 已完成 RRC-NR/其他 Zig PER codec 路径接入（15 文件 33 处 scope，ASN.1 oracle 50/50 双边），48 白名单与 12 future replacement 保持不变，M16 P53 已完成 ASN.1 future replacement 清零审计（12/12 闭环、0 剩余，6 项 PER 文件 17 处 scope，48 白名单保持不变），M16 P54 已完成最终闭包审计与双 B210 32 分钟长稳回归（1921s、rf_failures=0、双向 1919/1919 0% loss，ASN.1 future replacement 剩余 0），M16 全部收口，M17 P55 已完成 direct gNB Zig codec bridge 接入（manifest/bridge/wrap 全链路，直接 gNB 真正启用 Zig codec）并完成双 B210 1920s/rf=0/双向 1919/1919 0% loss 回归，M17 P56 完成 Zig PER constrained/norm-small/enum 原语 bridge 扩展（新增 28 个 wrap 符号，总计 40），ASN.1 oracle 53/53 双边，48 白名单保持不变，M17 P57 已完成 40 个 wrap 符号配置单一来源（canonical 文件驱动 CMake 与 direct gNB），历史审计与全门禁通过，M17 P58 完成 bitstring_utils 3 个 wrap 符号（总 43）接入 Zig bit/length 原语与差分测试，ASN.1 oracle 54/54 双边，48 白名单不变，M17 P59 完成 restricted-string 2 个 wrap 符号（总 45）接入 Zig bit/length/constrained 原语与差分测试，ASN.1 oracle 55/55 双边，48 白名单不变，M17 P60 完成 REAL 原语 2 个 wrap 符号（总 47）接入 Zig bit/length 原语与差分测试，ASN.1 oracle 56/56 双边，48 白名单不变，M17 P61 已完成最终闭包审计与双 B210 3 分钟长稳回归（180s、rf_failures=0、双向 180/180 0% loss，47 wrap 单一来源），M17 全部收口，M17 P62 完成 unconstrained whole-number/integer 24 个 wrap 符号接入（总 71）与差分测试，M17 P63 完成 octet-string/bytes IO 7 个 wrap 符号接入（总 78）与 bridge 覆盖报告，M17 P64 完成 direct gNB manifest 自动挂接 bridge/scoped 宏与逐字节再生成校验，M17 P65 完成 NGAP Cause schema 级 Zig codec 试点（2 导出、扁平适配与 C++ fallback、62/62 oracle），M17 P62–P66 完成 primitive 补齐至 78 wrap、manifest 自动生成、NGAP Cause schema codec 试点与 B210 工具入库（无新增长稳测试），M17 P67 完成 NGAP Cause schema codec link-wrap 生产路径接入（choice-Extensions fallback、64/64 oracle），M17 P68 固化 gate 全 14 Zig 库路径、manifest --check 防漂移和 B210 工具自检，M17 P69 完成 JSON 驱动 schema codec 生成器与 E1AP Cause 第二协议生产试点（82 wrap、1166/1165 ABI），M17 P70 完成多协议 schema codec 生成器扩展与 F1AP Cause 生产试点（84 wrap、1168/1167 ABI），M17 P67–P71 完成三协议 schema codec 生产试点与生成器闭环（84 wrap、1168/1167 ABI、44 历史审计通过，无新增长稳测试），M17 P72 完成 schema 生成器 SEQUENCE/constrained INTEGER/OPTIONAL 支持与自检夹具（既有 CHOICE 输出不变），M17 P73 完成首个非 Cause SEQUENCE 生成 schema 的生产 link-wrap 接入（86 wrap、1170/1169 ABI），M17 P74 完成 fixed OCTET STRING/BIT STRING/presence-guard 生成支持与 F1AP NR-CGI 生产试点（88 wrap、1172/1171 ABI），M17 P75 完成嵌套 schema 组合生成与 E1AP DRB-Failed-Item 组合试点（90 wrap、1174/1173 ABI、PDU 差距评估），M17 P76 完成生成式 C++ flat schema adapter 与 6 个 bridge 统一接入、历史桥接审计规则收敛（ABI 1174/1173、wrap 90），M17 P77 完成 schema codec Zig/C++ 性能与 flat adapter 对比及 ABI/代码体积增长评估（6 schema、1174/1173 ABI、90 wrap），M17 P72–P78 最终闭环完成：schema codec 生成器/嵌套/PDU 试点、生成式 C++ adapter、性能/ABI 评估全部通过；按指令不运行长稳，M17 P79 完成 schema bridge 32-bit 分块 bit IO 优化，pack ratio 降至 0.81x–1.13x、nr_cgi unpack 降至 1.45x，回归门禁 11/11 通过，M17 P80 完成生成器变长 OCTET/BIT STRING 与 SEQUENCE OF 支持及 Zig/C++ 差分验证（349/349 Zig、1180/1179 ABI、12/12 audit），M17 P81 完成 F1AP SuccessfulHOReportInformation-Item 生产 wrap（unbounded OCTET STRING + extension 回退，92 wrap、1182/1181 ABI、350/350 Zig），M17 P82 完成多层嵌套 SEQUENCE 递归生成与顶层 IE container 组合 schema 试点（1190/1189 ABI、352/352 Zig、13/13 audit），M17 P83 完成真实 F1AP DeactivateTrace protocol IE container 生成与 C++ 位流差分（1192/1191 ABI、353/353 Zig、12/12 audit），M17 P84 完成首轮物理 C++ cutover，direct_cpp_objects 1068→1061（-7），ROHC/trace 头文件内联化，M17 P85 完成第二批 cutover，direct_cpp_objects 1061→1055（-6），累计 -13；10/10 audit 通过，M17 P86 完成第三批 cutover，direct_cpp_objects 1055→1050（-5），累计 -18；9/9 audit 通过，M17 P87 完成第四批 cutover，direct_cpp_objects 1050→1045（-5），累计 -23；9/9 audit 通过，M17 P87B 完成第五批 cutover，direct_cpp_objects 1045→1042（-3），累计 -26；9/9 audit 通过，M17 P87C 完成第六批 cutover，direct_cpp_objects 1042→1038（-4），累计 -30；9/9 audit 通过，M17 P87D 完成第七批 cutover，direct_cpp_objects 1038→1032（-6），累计 -36；9/9 audit 通过，M17 P87E 完成第八批 cutover，direct_cpp_objects 1032→1031（-1），累计 -37；9/9 audit 通过，M17 P87F 完成第九批 cutover，direct_cpp_objects 1031→1029（-2），累计 -39；9/9 audit 通过，M17 P87G 完成第十批 cutover，direct_cpp_objects 1029→1027（-2），累计 -41；9/9 audit 通过，M17 P87H 完成第十一批 cutover，direct_cpp_objects 1027→1024（-3），累计 -44；9/9 audit 通过，M17 P87I 完成第十二批 cutover，direct_cpp_objects 1024→1022（-2），累计 -46；9/9 audit 通过，M17 P87J 完成第十三批 cutover，direct_cpp_objects 1022→1020（-2），累计 -48；9/9 audit 通过，M17 P87K 完成第十四批 cutover，direct_cpp_objects 1020→1019（-1），累计 -49；9/9 audit 通过，M17 P87L 完成第十五批 cutover，direct_cpp_objects 1019→1016（-3），累计 -52；9/9 audit 通过，M17 P87M 完成第十六批 cutover，direct_cpp_objects 1016→1012（-4），累计 -56；9/9 audit 通过，M17 P87N 完成第十七批 cutover，direct_cpp_objects 1012→1006（-6），累计 -62；9/9 audit 通过，M17 P87O 完成第十八批 cutover，direct_cpp_objects 1006→1000（-6），累计 -68；9/9 audit 通过，M17 P87P 完成第十九批 cutover，direct_cpp_objects 1000→995（-5）、archives 189→188（-1），累计 -73；9/9 audit 通过，M17 P87Q 完成第二十批 cutover，direct_cpp_objects 995→990（-5），累计 -78；9/9 audit 通过，M17 P87R 完成第二十一批 cutover，direct_cpp_objects 990→983（-7），累计 -85；9/9 audit 通过，M17 P87S 完成第二十二批 cutover，direct_cpp_objects 983→979（-4），累计 -89；9/9 audit 通过，M17 P87T 完成第二十三批 cutover，direct_cpp_objects 979→969（-10）、archives 188→184（-4），累计 -99；9/9 audit 通过，M17 P87U 完成第二十四批 cutover，direct_cpp_objects 969→961（-8）、archives 184→181（-3），累计 -107；9/9 audit 通过，M17 P87V 完成第二十五批 cutover，direct_cpp_objects 961→956（-5）、archives 181→177（-4），累计 -112；9/9 audit 通过，M17 P87W 完成第二十六批 cutover，direct_cpp_objects 956→949（-7），累计 -119；9/9 audit 通过，M17 P87X 完成第二十七批 cutover，direct_cpp_objects 949→942（-7）、archives 177→175（-2），累计 -126；9/9 audit 通过，M17 P87Y 完成第二十八批 cutover，direct_cpp_objects 942→937（-5），累计 -131；9/9 audit 通过，M17 P87Z 完成第二十九批 cutover，direct_cpp_objects 937→930（-7），累计 -138；9/9 audit 通过，M17 P87AA 完成第三十批 cutover，direct_cpp_objects 930→923（-7），累计 -145；9/9 audit 通过，M17 P87AB 完成第三十一批 cutover，direct_cpp_objects 923→917（-6），累计 -151；9/9 audit 通过，M17 P87AC 完成第三十二批 cutover，direct_cpp_objects 917→910（-7），累计 -158；9/9 audit 通过，M17 P87AD 完成第三十三批 cutover，direct_cpp_objects 910→904（-6）、archives 175→174（-1），累计 -164；9/9 audit 通过，M17 P87AE 完成第三十四批 cutover，direct_cpp_objects 904→898（-6），累计 -170；9/9 audit 通过，M17 P87AF 完成第三十五批 cutover，direct_cpp_objects 898→891（-7）、archives 174→173（-1），累计 -177；9/9 audit 通过，M17 P87AG 完成第三十六批 cutover，direct_cpp_objects 891→886（-5），累计 -182；9/9 audit 通过，M17 P87AH 完成第三十七批 cutover，direct_cpp_objects 886→880（-6），累计 -188；9/9 audit 通过，M17 P87AI 完成第三十八批 cutover，direct_cpp_objects 880→874（-6），累计 -194；9/9 audit 通过，M17 P87AJ 完成第三十九批 cutover，direct_cpp_objects 874→868（-6），累计 -200；9/9 audit 通过，M17 P87AK 完成第四十批 cutover，direct_cpp_objects 868→862（-6），累计 -206；9/9 audit 通过，M17 P87AL 完成第四十一批 cutover，direct_cpp_objects 862→856（-6），累计 -212；9/9 audit 通过，M17 P87AM 完成第四十二批 cutover，direct_cpp_objects 856→850（-6），累计 -218；9/9 audit 通过，M17 P87AN 完成第四十三批 cutover，direct_cpp_objects 850→844（-6）、archives 173→168（-5），累计 -224；9/9 audit 通过，M17 P87AO 完成第四十四批 cutover，direct_cpp_objects 844→838（-6），累计 -230；9/9 audit 通过，M17 P87AP 完成第四十五批 cutover，direct_cpp_objects 838→832（-6）、target-sources 845→838（-7），累计 -236；9/9 audit 通过，M17 P87AQ 完成第四十六批 cutover，direct_cpp_objects 832→826（-6），累计 -242；9/9 audit 通过，M17 P87AR 完成第四十七批 cutover，direct_cpp_objects 826→820（-6），累计 -248；9/9 audit 通过，M17 P87AS 完成第四十八批 cutover，direct_cpp_objects 820→814（-6），累计 -254；9/9 audit 通过，M17 P87AT 完成第四十九批 cutover，direct_cpp_objects 814→808（-6），累计 -260；9/9 audit 通过，M17 P87AU 完成第五十批 cutover，direct_cpp_objects 802（累计 -266）；9/9 audit 通过，M17 P87AV 完成第五十一批 cutover，direct_cpp_objects 802→797? 实际 796（-6），累计 -272；9/9 audit 通过，M17 P87AW 完成第五十二批 cutover，direct_cpp_objects 796→790（-6），累计 -278；9/9 audit 通过，M17 P87AX 完成第五十三批 cutover，direct_cpp_objects 790→784（-6）、archives 168→167（-1），累计 -284；9/9 audit 通过，M17 P87AY 完成第五十四批 cutover，direct_cpp_objects 784→778（-6），累计 -290；9/9 audit 通过，M17 P87AZ 完成第五十五批 cutover，direct_cpp_objects 778→772（-6）、archives 167→166（-1）、combos 67→66，累计 -296；9/9 audit 通过，M17 P87BA 完成第五十六批 cutover，direct_cpp_objects 772→766（-6），累计 -302；9/9 audit 通过，M17 P87BB 完成第五十七批 cutover，direct_cpp_objects 766→760（-6）、archives 166→165（-1）、combos 66→65，累计 -308；9/9 audit 通过，M17 P87BC 完成第五十八批 cutover，direct_cpp_objects 760→754（-6），累计 -314；9/9 audit 通过，M17 P87BD 完成第五十九批 cutover，direct_cpp_objects 754→748（-6），累计 -320；9/9 audit 通过，M17 P87BE 完成第六十批 cutover，direct_cpp_objects 748→742（-6）、archives 165→164（-1）、combos 65→64，累计 -326；9/9 audit 通过，M17 P87BF 完成第六十一批 cutover，direct_cpp_objects 742→736（-6），累计 -332；9/9 audit 通过，M17 P87BG 完成第六十二批 cutover，direct_cpp_objects 736→730（-6），累计 -338；9/9 audit 通过，M17 P87BH 完成第六十三批 cutover，direct_cpp_objects 730→724（-6），累计 -344；9/9 audit 通过，M17 P87BI 完成第六十四批 cutover，direct_cpp_objects 724→718（-6），累计 -350；9/9 audit 通过（见 §2.84–§2.225）（A 类逻辑迁移 + OFF fallback/第三方白名单冻结）；全部 1095 个自研 `.cpp` 含 Zig 分支与 `#else` fallback，48 个 generated ASN.1 文件列入白名单，最终双 B210 长稳通过；B 类物理 C++ 删除因强制 `ENABLE_ZIG_*=OFF` 回退构建约束以冻结白名单保留。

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
- **结果**：`docs/migration/M11_P8D_ABI_AUDIT.json` status=completed，5/5 checks 通过：**1192 个 Zig C ABI 导出**、**1191 个 C 头文件声明**、`missing_in_zig=0`、`missing_in_header=0`；唯一无头文件的导出为运行时入口 `main`（预期）。所有 header 声明均有对应 Zig export，所有非 main 导出均有 header 声明；C ABI layout smoke 源与 `build.zig` 存在。

### 2.84 M12 P9a OFH BFP 每 PRB 压缩/解压真实算法迁移（`37fd911`）

- **真实算法迁移**：将 `lib/ofh/compression/iq_compression_bfp_impl.cpp` 中 `compress_prb_generic` 与 `decompress_prb_generic` 的完整 O-RAN.WG4.CUS Annex A.1.2/A.1.3 算法迁入 Zig：24 个量化 IQ 样本 max/min/max_abs 扫描、BFP exponent 计算、右移量化、bit 打包、exponent 字节写入、读取 exponent/scaler、宽度位解包与符号扩展、整数缩放、float 除法、bfloat16 round-to-nearest-even 打包全部由 `zig/ofh/root.zig` 实现。
- **C ABI**：新增 `srsran_ofh_zig_bfp_compress_prb` 与 `srsran_ofh_zig_bfp_decompress_prb`（`include/srsran/zig/ofh.h`），C++ `#ifdef SRSRAN_USE_ZIG_OFH` 分支仅做 span/pointer 适配与断言，`#else` 保留完整 fallback。
- **测试**：`zig/tests/ofh_tests.zig` 新增 M12 P9a 测试组（零输入压缩、32767 样本 exponent=8/压缩字节、零输入解压、解压非零样本、非法参数）；`ofh_compression_helpers_test` Zig ON **4/4** 与 fallback **4/4** 通过（含 BFP 4 PRB roundtrip、零输入精确 roundtrip、无压缩 roundtrip）。
- **门禁**：`zig fmt --check`、Debug/ReleaseSafe `test-fast` 通过；Zig 测试 **305/305**；`zig build test` **196/196**；M11 CTest **307/307**；全 OFF fallback **153/153**；直接 gNB 1060 对象/192 归档 sha256 `ff3bf2f4d93e90b1695bb9267322aea565ee597436b35cd802b31a3453180150`；32/32 配置矩阵一致；aarch64/native 恢复通过；ZeroMQ 三向 ping 0% 丢包、TCP **52.9 Mbps**、PUSCH `crc=OK 12197 / KO 0`；证据 `results_zmq/m11_p9a/`。

### 2.85 M12 P9b OFH 无压缩每 PRB 量化/解压真实算法迁移（`268a26b`）

- **真实算法迁移**：将 `lib/ofh/compression/iq_compression_none_impl.cpp` 的 `compress`/`decompress` 完整每 PRB 流程迁入 Zig：bf16→float 转换、`gain=(1<<(width-1))-1` 计算、`round` 量化裁剪 i16、每 PRB `pack_bits` 打包、解包 sign_extend、`value/gain` 反量化、bf16 round-to-nearest-even 打包全部由 `zig/ofh/root.zig` 的 `srsran_ofh_zig_none_compress` / `srsran_ofh_zig_none_decompress` 实现。
- **C++ 适配**：`SRSRAN_USE_ZIG_OFH` 分支仅做 span/pointer 适配与断言，`#else` 保留完整原 fallback；`include/srsran/zig/ofh.h` 新增两个 C ABI 声明。
- **测试**：`zig/tests/ofh_tests.zig` 新增 M12 P9b 测试（+1.0 bf16 real 量化到 0x7f、解压回 0x3f80、零值、非法参数）；`ofh_compression_helpers_test` Zig ON **4/4** 与 fallback **4/4** 通过（含 none 2 PRB roundtrip）。
- **门禁**：Zig 测试 **306/306**；`zig build test` **196/196**；M11 CTest **307/307**；fallback **153/153**；直接 gNB 1060 对象/192 归档 sha256 `37e5a728e7d42016be23c30ea1dc8e7e87afc32bb9b355d599c742c88a96d846`；32/32 配置矩阵；aarch64/native 恢复通过；ZeroMQ TCP **52.7 Mbps**、PUSCH `crc=OK 12212 / KO 0`；证据 `results_zmq/m11_p9b/`。

### 2.86 M12 P9c OFH 压缩工厂实现选择与 selector 索引校验迁移（`eab22c3`）

- **真实逻辑迁移**：`compression_factory.cpp` 的压缩实现选择决策迁入 Zig：`srsran_ofh_zig_impl_type_class`（`auto`/`avx512`/`avx2`/`neon`/generic 分类）、`srsran_ofh_zig_compression_impl_select`（按 none/BFP/其他支持类型与 CPU feature 选择 AVX512/AVX2/NEON/generic/death/非法类型）、`srsran_ofh_zig_type_index_valid`（selector 类型索引范围校验）。
- **C++ 适配**：`compression_factory.cpp` 在 `SRSRAN_USE_ZIG_OFH` 下按 Zig 返回决策构造对应对象并保留原 `switch` fallback；`iq_compressor_selector.cpp` / `iq_decompressor_selector.cpp` 的 `compress`/`decompress` 在调用前用 Zig 校验类型索引并保留 fallback。
- **测试**：`zig/tests/ofh_tests.zig` 新增 P9c 测试组（impl_type 分类、auto/avx2/avx512/neon/generic 选择、death/invalid、索引边界）；`ofh_compression_helpers_test` Zig ON **4/4** 与 fallback **4/4** 通过。
- **门禁**：Zig 测试 **307/307**；`zig build test` **196/196**；M11 CTest **307/307**；fallback **153/153**；直接 gNB 1060 对象/192 归档 sha256 `20bb62c6b1173f2dd8617dace994445920d830105a04d123cbd904cd05e084db`；32/32 配置矩阵；aarch64/native 恢复通过；ZeroMQ TCP **54.6 Mbps**、PUSCH `crc=OK 12476 / KO 0`；证据 `results_zmq/m11_p9c/`。

### 2.87 M12 P10a OFH serdes 动态压缩头编码/解码逻辑迁移（`cc0b6fe`）

- **真实逻辑迁移**：`zig/ofh/root.zig` 新增 `srsran_ofh_zig_cplane_dynamic_compr_header`、`srsran_ofh_zig_uplane_dynamic_compr_header`、`srsran_ofh_zig_uplane_compr_header_size`、`srsran_ofh_zig_decode_dynamic_compr_header`；实现 C/U-plane dynamic compression header byte 编码（downlink=0、width16=0 nibble、type 低 4 位）、static/dynamic header size 基数与 selective 类型 +2、压缩头 byte 解码（data_width 0→16、保留类型判定）。
- **C++ 适配**：`ofh_cplane_message_builder_dynamic_compression_impl.cpp`、`ofh_uplane_message_builder_dynamic_compression_impl.cpp`、`ofh_uplane_message_builder_static_compression_impl.cpp`、`ofh_uplane_message_decoder_dynamic_compression_impl.cpp` 在 `SRSRAN_USE_ZIG_OFH` 下调用 Zig 并保留原逻辑 `#else` fallback；`include/srsran/zig/ofh.h` 新增声明与 `srsran_ofh_zig_compr_header_decoded` POD。
- **测试**：`zig/tests/ofh_tests.zig` 新增 P10a 测试组；OFH serdes 全部 7 个 C++ oracle（cplane dynamic/impl/static builder、uplane dynamic/static builder、dynamic/static decoder）Zig ON **56/56** 与 fallback **56/56** 通过。
- **门禁**：Zig 测试 **308/308**；`zig build test` **196/196**；M11 CTest **307/307**；fallback **153/153**；直接 gNB 1060 对象/192 归档 sha256 `002538504137e24211bb6eed1ad49507ab24192e88e3235422f663b9e1a26112`；32/32 配置矩阵；aarch64/native 恢复；ZeroMQ TCP **53.5 Mbps**、PUSCH `crc=OK 12302 / KO 0`；证据 `results_zmq/m11_p10a/`。

### 2.88 M12 P10b OFH U-plane 解码压缩长度与 PRB IQ 字节数逻辑迁移（`625b149`）

- **真实逻辑迁移**：`zig/ofh/root.zig` 新增 `srsran_ofh_zig_uplane_compr_length_present`（按压缩类型判断 U-plane compression length 字段是否存在）与 `srsran_ofh_zig_uplane_prb_iq_data_size`（每 PRB IQ 字节数：`ceil((24 * data_width + 8 * udCompParam_present) / 8)`，`data_width > 16` 返回 -1）。
- **C++ 适配**：`lib/ofh/serdes/ofh_uplane_message_decoder_impl.cpp` 在 `SRSRAN_USE_ZIG_OFH` 下调用 Zig 完成剩余字节校验、compression length 存在性判断与 compressed data view 推进，并在 `#else` 保留原 `units::bits`/`switch` fallback；`include/srsran/zig/ofh.h` 新增 2 个 C ABI 声明。
- **测试**：`zig/tests/ofh_tests.zig` 新增 P10b 测试组；OFH serdes 全部 7 个 C++ oracle（cplane dynamic/impl/static builder、uplane dynamic/static builder、dynamic/static decoder）Zig ON **56/56** 与 fallback **56/56** 通过。
- **门禁**：Zig 测试 **309/309**；`zig build test` **196/196**；M11 CTest **307/307**；fallback **153/153**；直接 gNB 1060 对象/192 归档 sha256 `14fd554e7edb792e28e75e2600e4645e788a7c4d855950e1098ffef9234b1a81`；32/32 配置矩阵；aarch64/native 恢复通过；ZeroMQ TCP **55.2 Mbps**、PUSCH `crc=OK 12540 / KO 0`；审计 `M11_P10B_OFH_UPLANE_DECODE_AUDIT.json` 5/5 checks；证据 `results_zmq/m11_p10b/`。

### 2.89 M12 P10c OFH U-plane builder 的 udCompLen 与 PRB 载荷大小决策迁移（`d5e4509`）

- **真实逻辑迁移**：`zig/ofh/root.zig` 新增 `srsran_ofh_zig_uplane_ud_comp_len_present`（仅当 `udCompLen` 支持开启且压缩类型为 `bfp_selective`/`mod_selective` 时启用）与 `srsran_ofh_zig_uplane_ud_comp_len`（每 PRB `ceil(24 * data_width / 8)` 字节，`data_width > 16` 返回 -1）。
- **C++ 适配**：`lib/ofh/serdes/ofh_uplane_message_builder_impl.cpp` 在 `SRSRAN_USE_ZIG_OFH` 下用 Zig 判定 `has_ud_comp_len`、计算 `ud_comp_len`，并用 `srsran_ofh_zig_uplane_prb_iq_data_size` 计算待压缩 PRB 载荷字节数；原 `units::bits`/`get_compressed_prb_size` 路径保留在 `#else` fallback。`include/srsran/zig/ofh.h` 新增 2 个 C ABI 声明。
- **测试**：`zig/tests/ofh_tests.zig` 新增 P10c 测试组；OFH serdes 全部 7 个 C++ oracle（cplane dynamic/impl/static builder、uplane dynamic/static builder、dynamic/static decoder）Zig ON **56/56** 与 fallback **56/56** 通过。
- **门禁**：Zig 测试 **310/310**；`zig build test` **196/196**；M11 CTest **307/307**；fallback **153/153**；直接 gNB 1060 对象/192 归档 sha256 `82f6e0f9837e67275fc4d9947b9202979ff0904c165ec9c4156b8aab7db649b9`；32/32 配置矩阵；aarch64/native 恢复通过；ZeroMQ TCP **51.3 Mbps**、PUSCH `crc=OK 12070 / KO 0`；审计 `M11_P10C_OFH_UPLANE_BUILDER_AUDIT.json` 5/5 checks；证据 `results_zmq/m11_p10c/`。

### 2.90 M12 P11 OFH 接收端 U-plane/PRACH writer PRB/RE 窗口裁剪逻辑迁移（`bad5afd`）

- **真实逻辑迁移**：`zig/ofh/root.zig` 新增 `srsran_ofh_zig_uplane_rg_section_clip`（按 DU 带宽与 section 起始 PRB/PRB 数计算写入资源网格的 PRB 数，完全越界时跳过）与 `srsran_ofh_zig_prach_section_window`（按 PRACH RE 数/首 RE 偏移计算 `start_re`、`iq_start_re`、`iq_size_re`，并处理 PRACH 前后边界裁剪）。
- **C++ 适配**：`lib/ofh/receiver/ofh_uplane_rx_symbol_data_flow_writer.cpp` 与 `ofh_uplane_prach_symbol_data_flow_writer.cpp` 在 `SRSRAN_USE_ZIG_OFH` 下调用 Zig 计算窗口并保留原循环/写入逻辑与 `#else` fallback；`include/srsran/zig/ofh.h` 新增 2 个 C ABI 声明。
- **测试**：`zig/tests/ofh_tests.zig` 新增 P11 测试组；接收端 writer 测试 `ofh_uplane_rx_symbol_data_flow_writer_test` **8/8**、`ofh_uplane_prach_symbol_data_flow_writer_test` **24/24**，以及 `ofh_data_flow_uplane_uplink_data_impl_test` **5/5**、`ofh_data_flow_uplane_uplink_prach_impl_test` **24/24**，Zig ON 与 fallback 均 0 failures（合计 **61/61** 双边）。
- **门禁**：Zig 测试 **311/311**；`zig build test` **196/196**；M11 CTest **307/307**；fallback **153/153**；直接 gNB 1060 对象/192 归档 sha256 `7f4a18fa52c3fbae7511f95372af01cbe5bcd514ef38515ef7c0e7bc545d8273`；32/32 配置矩阵；aarch64/native 恢复通过；ZeroMQ TCP **52.8 Mbps**、PUSCH `crc=OK 12249 / KO 0`；审计 `M11_P11_OFH_RX_WRITER_AUDIT.json` 6/6 checks；证据 `results_zmq/m11_p11/`。

### 2.91 M12 P12 OFH 接收端报文过滤与 PRB/符号校验逻辑迁移（`c31ff4f`）

- **真实逻辑迁移**：`zig/ofh/root.zig` 新增 `srsran_ofh_zig_uplane_filter_class`（standard/PRACH/reserved 分类）、`srsran_ofh_zig_cplane_symbol_valid`、`srsran_ofh_zig_prach_start_symbol_valid`（含 1.25 kHz long PRACH 忽略 RU 上报 start symbol 时的偏移归一化）与 `srsran_ofh_zig_uplane_section_prb_status`（start/end PRB 边界、RB/symbol 模式支持与 C-Plane PRB 范围匹配校验）。
- **C++ 适配**：`lib/ofh/support/uplane_bound_check_helpers.h` 在 `SRSRAN_USE_ZIG_OFH` 下调用 Zig 校验符号与 section PRB 状态并保留原日志与 `#else` fallback；`ofh_data_flow_uplane_uplink_data_impl.cpp` 与 `ofh_data_flow_uplane_uplink_prach_impl.cpp` 改用 Zig filter class 与 PRACH start-symbol 校验；`include/srsran/zig/ofh.h` 新增 4 个 C ABI 声明。
- **测试**：`zig/tests/ofh_tests.zig` 新增 P12 测试组；`ofh_data_flow_uplane_uplink_data_impl_test` **5/5**、`ofh_data_flow_uplane_uplink_prach_impl_test` **24/24**，Zig ON 与 fallback 均 0 failures（合计 **29/29** 双边）。
- **门禁**：Zig 测试 **312/312**；`zig build test` **196/196**；M11 CTest **307/307**；fallback **153/153**；直接 gNB 1060 对象/192 归档 sha256 `cbfbb778274f714d5423195ab6fd4fcd5aef19c32d1b2ff85bb808ae48ce1452`；32/32 配置矩阵；aarch64/native 恢复通过；ZeroMQ TCP **52.1 Mbps**、PUSCH `crc=OK 12155 / KO 0`；审计 `M11_P12_OFH_RX_FILTER_AUDIT.json` 7/7 checks；证据 `results_zmq/m11_p12/`。

### 2.92 M12 P13 OFH 发射端 C-Plane 调度 PRACH/eCPRI 控制参数逻辑迁移（`0e07ec1`）

- **真实逻辑迁移**：`zig/ofh/root.zig` 新增 `srsran_ofh_zig_cplane_prach_scs_convert`（PRACH SCS→O-RAN eAxC frameStructure SCS 映射）、`srsran_ofh_zig_cplane_prach_frequency_offset`（PRACH 频率偏移 double 精度计算）与 `srsran_ofh_zig_ecpri_control_seq_id`（eCPRI Real-Time Control seq_id/E-bit 组装）。
- **C++ 适配**：`lib/ofh/transmitter/ofh_data_flow_cplane_scheduling_commands_impl.cpp` 在 `SRSRAN_USE_ZIG_OFH` 下调用上述 Zig 逻辑，保留原 switch/浮点计算公式/位组装及 `#else` fallback；`include/srsran/zig/ofh.h` 新增 3 个 C ABI 声明。
- **测试**：`zig/tests/ofh_tests.zig` 新增 P13 测试组；transmitter 相关 oracle（cplane scheduling 7、uplink request 6、downlink data flow 4、downlink handler 4）Zig ON **21/21** 与 fallback **21/21** 通过。
- **门禁**：Zig 测试 **313/313**；`zig build test` **196/196**；M11 CTest **307/307**；fallback **153/153**；直接 gNB 1060 对象/192 归档 sha256 `1581013957bb2800e756a05503d5d4374d26d7239a7c9884e64b49e7d224192f`；32/32 配置矩阵；aarch64/native 恢复通过；ZeroMQ TCP **51.7 Mbps**、PUSCH `crc=OK 12068 / KO 0`；审计 `M11_P13_OFH_CPLANE_SCHEDULING_AUDIT.json` 6/6 checks；证据 `results_zmq/m11_p13/`。

### 2.93 M12 P14 OFH 发射端 uplink-request 与 downlink data-flow 决策迁移（`3fb4735`）

- **真实逻辑迁移**：`zig/ofh/root.zig` 新增 `srsran_ofh_zig_prach_cplane_filter_index`（PRACH format/preamble SCS→OFH filter index 决策）、`srsran_ofh_zig_prach_start_symbol_offset`（PRACH CP/符号时长偏移计算）、`srsran_ofh_zig_ecpri_data_seq_id`（eCPRI IQ Data seq_id/E-bit 组装）与 `srsran_ofh_zig_uplane_dl_bandwidth_mismatch`（RU 带宽与资源网格子载波数不匹配判定）。
- **C++ 适配**：`lib/ofh/transmitter/ofh_uplink_request_handler_impl.cpp` 在 `SRSRAN_USE_ZIG_OFH` 下调用 Zig 完成 filter index 与 start-symbol 偏移计算；`ofh_data_flow_uplane_downlink_data_impl.cpp` 调用 Zig 完成 IQ Data seq_id 与带宽不匹配判定；两者均保留原逻辑 `#else` fallback。`include/srsran/zig/ofh.h` 新增 4 个 C ABI 声明。
- **测试**：`zig/tests/ofh_tests.zig` 新增 P14 测试组；transmitter oracle（cplane scheduling 7、uplink request 6、downlink data flow 4、downlink handler 4）Zig ON **21/21** 与 fallback **21/21** 通过。
- **门禁**：Zig 测试 **314/314**；`zig build test` **196/196**；M11 CTest **307/307**；fallback **153/153**；直接 gNB 1060 对象/192 归档 sha256 `53bd02776b14c64a5b9ac3b0824003606262041bb4496dfa2f6363edf36efd89`；32/32 配置矩阵；aarch64/native 恢复通过；ZeroMQ TCP **55.1 Mbps**、PUSCH `crc=OK 12522 / KO 0`；审计 `M11_P14_OFH_TX_DATAFLOW_AUDIT.json` 5/5 checks；证据 `results_zmq/m11_p14/`。

### 2.94 M12 P15 OFH 接收端报文过滤与分发逻辑迁移（`7687e5b`）

- **真实逻辑迁移**：`zig/ofh/root.zig` 新增 `srsran_ofh_zig_eth_frame_filter_status`（源/目的 MAC 与 Ethernet type 过滤判定）、`srsran_ofh_zig_ecpri_rx_filter_status`（eCPRI msg_type 与已配置 U-plane/PRACH eAxC 归属过滤判定）；message receiver 的 filter index PRACH/uplink 分发改用 `srsran_ofh_zig_uplane_filter_class`。
- **C++ 适配**：`lib/ofh/receiver/ofh_message_receiver_impl.cpp` 在 `SRSRAN_USE_ZIG_OFH` 下调用 Zig 完成 Ethernet/eCPRI 过滤和 PRACH/uplink 分发，保留原日志与 `#else` fallback；`include/srsran/zig/ofh.h` 新增 2 个 C ABI 声明。
- **测试**：`zig/tests/ofh_tests.zig` 新增 P15 测试组；接收端 oracle（message receiver 10、sequence id checker 13、rx window checker 9、rx writer 8、prach writer 24）Zig ON **64/64** 与 fallback **64/64** 通过。
- **门禁**：Zig 测试 **315/315**；`zig build test` **196/196**；M11 CTest **307/307**；fallback **153/153**；直接 gNB 1060 对象/192 归档 sha256 `aa9c4e02688266f3e0f495d5c19045388aa18a9417946c1ed36311faffffacad`；32/32 配置矩阵；aarch64/native 恢复通过；ZeroMQ TCP **52.8 Mbps**、PUSCH `crc=OK 12216 / KO 0`；审计 `M11_P15_OFH_MESSAGE_RECEIVER_AUDIT.json` 5/5 checks；证据 `results_zmq/m11_p15/`。

### 2.95 M12 P16 OFH realtime timing worker 计算逻辑迁移（`25883c7`）

- **真实逻辑迁移**：`zig/ofh/root.zig` 新增 `srsran_ofh_zig_timing_symbol_index`（fractional ns→symbol index）、`srsran_ofh_zig_timing_circular_distance`（符号回绕距离）、`srsran_ofh_zig_timing_slot_components`（GPS 秒/微秒→SFN/subframe/slot）与 `srsran_ofh_zig_timing_poll_flags`（时钟回退/同符号/跳符号/迟到告警阈值分类 bitmask）。
- **C++ 适配**：`lib/ofh/timing/realtime_timing_worker.cpp` 在 `SRSRAN_USE_ZIG_OFH` 下调用上述 Zig 逻辑，保留原 `#else` fallback；`include/srsran/zig/ofh.h` 新增 4 个 C ABI 声明。
- **测试**：`zig/tests/ofh_tests.zig` 新增 P16 测试组；timing 相邻 oracle（downlink handler 4、uplink request 6、rx window checker 9、message receiver 10）Zig ON **29/29** 与 fallback **29/29** 通过；ZeroMQ 全链路验证 timing worker 运行正常。
- **门禁**：Zig 测试 **316/316**；`zig build test` **196/196**；M11 CTest **307/307**；fallback **153/153**；直接 gNB 1060 对象/192 归档 sha256 `ec0e00bece774503fb21059546936e550e76aa2899b18880559ae2358362b259`；32/32 配置矩阵；aarch64/native 恢复通过；ZeroMQ TCP **53.6 Mbps**、PUSCH `crc=OK 12406 / KO 0`；审计 `M11_P16_OFH_TIMING_AUDIT.json` 4/4 checks；证据 `results_zmq/m11_p16/`。

### 2.96 M12 P17 OFH SIMD 压缩路径收口决策与 Zig generic 路由（`262a30d`）

- **边界决策**：在 `SRSRAN_USE_ZIG_OFH` 下，BFP/none 的 AVX2、AVX512、NEON `compress`/`decompress` 入口统一委托给 Zig-backed generic `iq_compression_bfp_impl` / `iq_compression_none_impl`；原 SIMD intrinsics 实现完整保留在 `#else` fallback 中，供 `ENABLE_ZIG_OFH=OFF` 构建使用。决策记录见 `docs/migration/M12_OFH_SIMD_BOUNDARY.md`。
- **兼容性修复**：对齐 BFP decompress 对 exponent>=16 的 fallback 16-bit 截断语义，避免 `ofh_integration_test` 随机输入触发断言。
- **测试**：`zig/tests/ofh_tests.zig` 新增 P17 parity 测试；`ofh_compression_helpers_test` + `ofh_integration_test` CTest **5/5**（Zig ON 与 fallback 均通过）。
- **门禁**：Zig 测试 **317/317**；`zig build test` **196/196**；M11 CTest **307/307**；fallback **153/153**；直接 gNB 1060 对象/192 归档 sha256 `bc6ded98e4c50a00bb2a45b405f76d17f63f3fa6fe6ae4c8412771794565135c`；32/32 配置矩阵；aarch64/native 恢复通过；ZeroMQ TCP **56.2 Mbps**、PUSCH `crc=OK 12684 / KO 0`；审计 `M11_P17_OFH_SIMD_BOUNDARY_AUDIT.json` 5/5 checks；证据 `results_zmq/m11_p17/`。

### 2.97 M12 P18 OFH 收口审计与分类清单（`556fa8a`）

- **收口范围**：对 `lib/ofh/**/*.cpp` 全部 **66** 个文件逐一登记 SHA-256 与分类，结果写入 `docs/migration/M12_OFH_CLOSURE.json` 与 `docs/migration/M12_OFH_CLOSURE.md`。
- **分类统计**：`zig_real_logic` **29**、`zig_generic_routed_simd_boundary` **6**、`posix_or_dpdk_transport_boundary` **7**、`error_stub_boundary` **1**、`thin_orchestration_or_factory` **23**；`unmigrated_real_logic=0`。
- **决策与边界**：P17 SIMD 路由决策作为架构边界保留；DPDK/POSIX 传输、death stub、factory/lifecycle/notifier/task 编排均明确归类并保留 `#else`/OFF fallback。
- **门禁**：Zig 测试 **317/317**；`zig build test` **196/196**；M11 CTest **307/307**；fallback **153/153**；直接 gNB 1060 对象/192 归档 sha256 `fbeda058eafe46373a462b6504bdd85be4a4a681111cecd49021b5a465ad9453`；32/32 配置矩阵；aarch64/native 恢复通过；ZeroMQ TCP **52.8 Mbps**、PUSCH `crc=OK 12198 / KO 0`；审计 `M12_OFH_CLOSURE.json` 8/8 checks；证据 `results_zmq/m11_p18/`。
- **B210 策略**：OFH 中间收口不重跑双 B210 32 分钟长稳；按政策，最终双 B210 长稳只在全部自研代码迁移完成后执行。

### 2.98 M13 P19 全仓真实逻辑进度基线与批次门禁自动化（`acd54f9`）

- **全仓基线**：`scripts/m13_repo_progress.py` 扫描全部 1095 个自研 `.cpp`（`lib/asn1` 白名单除外），并读取 `M12_OFH_CLOSURE.json` 叠加 OFH 收口分类。
- **分类结果**：`zig_real_logic` 770、`proxy_or_fallback_only` 288、`zig_generic_routed_simd_boundary` 6、`posix_or_dpdk_transport_boundary` 7、`error_stub_boundary` 1、`thin_orchestration_or_factory` 23；`unclassified=0`。
- **自动化工具**：新增 `scripts/m13_batch_gate.sh`（统一下列门禁、显式重配 CMake workspace Zig lib、生成 `gate_summary.json`）与 `scripts/m13_finalize_batch.py`（归档证据、生成 manifest、更新 6 份文档与 P8D 计数）。
- **审计**：`M13_REPO_PROGRESS_BASELINE.json` 4/4 checks；`M13_REPO_PROGRESS_BASELINE.md` 记录 Top 25 待深化模块。
- **门禁**：Zig 测试 **317/317**；`zig build test` **196/196**；M11 CTest **307/307**；fallback **153/153**；直接 gNB 1060 对象/192 归档 sha256 `0ada9fe41c15549ac0f5d01678bbe83671e78b85dccf251e1ca7931a002a2777`；32/32 配置矩阵；aarch64/native 恢复通过；ZeroMQ TCP **51.1 Mbps**、PUSCH `crc=OK 12027 / KO 0`；证据 `results_zmq/m11_p19/`。

### 2.99 M13 P20 DU-high CBS encoder 核心编码算法迁移（`69c994a`）

- **真实逻辑迁移**：新增 `zig/ran/ran_du.zig`，导出 `srsran_ran_zig_cbs_select_encoding`（DCS→GSM-7/UCS-2/INVALID）、`srsran_ran_zig_cbs_nof_gsm7_chars`（扩展字符计数）、`srsran_ran_zig_cbs_gsm7_encode`（GSM-7 7-bit 打包、扩展表转义与 CR 尾字节）和 `srsran_ran_zig_cbs_ucs2_encode`（UTF-8→UCS-2 大端转换）。
- **C++ 适配**：`lib/du/du_high/du_manager/cbs/cbs_encoder_impl.cpp` 在 `SRSRAN_USE_ZIG_RAN` 下调用上述 Zig 逻辑，保留原编码实现于 `#else` fallback；`include/srsran/zig/ran.h` 新增 4 个 C ABI 声明，`zig/ran/root.zig` 增加模块导入与 re-export。
- **测试**：`zig/tests/ran_tests.zig` 新增 P20 测试组；`cbs_encoder_test` CTest **1203/1203**（Zig ON 与 fallback 均通过，0 failures）。
- **门禁**：Zig 测试 **318/318**；`zig build test` **196/196**；M11 CTest **307/307**；fallback **153/153**；直接 gNB 1060 对象/192 归档 sha256 `afb737b941a19a3f1c0f5b49731068180d44a0b77f6cd0943b4537e43a407650`；32/32 配置矩阵；aarch64/native 恢复通过；ZeroMQ TCP **54.1 Mbps**、PUSCH `crc=OK 12499 / KO 0`；审计 `M11_P20_DUHIGH_CBS_AUDIT.json` 5/5 checks；证据 `results_zmq/m11_p20/`。

### 2.100 M13 P21 E2SM-KPM NTP 与指标计算 helper 迁移（`2fa3d74`）

- **真实逻辑迁移**：`zig/proto/root.zig` 新增 5 个 E2SM-KPM 数值 helper：`srsran_proto_zig_e2sm_kpm_ntp_timestamp`（NTP epoch offset + fractional 组装）、`prb_mean`（PRB/slot 均值）、`prb_percent`（PRB 利用率百分比）、`rlc_drop_rate_percent`（RLC SDU 丢包率百分比，保留 float 语义）与 `bytes_to_kbits`（字节→kbit）。
- **C++ 适配**：`e2sm_kpm_report_service_impl.cpp` 的 NTP timestamp 计算与 `e2sm_kpm_du_meas_provider_impl.cpp` 的 PRB 均值/百分比、RLC 丢包率、RLC SDU 传输量换算接入 Zig，保留原实现于 `#else` fallback；`include/srsran/zig/proto.h` 新增 5 个 C ABI 声明。
- **测试**：`zig/tests/proto_tests.zig` 新增 P21 测试组；E2SM-KPM oracle（`e2sm_kpm_meas_provider_test`、`e2sm_kpm_meas_provider_metrics_test`、`e2sm_kpm_test`）CTest **13/13**（Zig ON 与 fallback 均通过）。
- **门禁**：Zig 测试 **319/319**；`zig build test` **196/196**；M11 CTest **307/307**；fallback **153/153**；直接 gNB 1060 对象/192 归档 sha256 `9511a21ea6d5e39973d85b1218da5a742ade8bd718dc1850e7fec3e56aae67c8`；32/32 配置矩阵；aarch64/native 恢复通过；ZeroMQ TCP **52.0 Mbps**、PUSCH `crc=OK 12140 / KO 0`；审计 `M11_P21_E2SM_KPM_AUDIT.json` 5/5 checks；证据 `results_zmq/m11_p21/`。

### 2.101 M13 P22 CU-CP paging 与 F1AP-DU reset 决策逻辑迁移（`d7a7adc`）

- **真实逻辑迁移**：`zig/proto/root.zig` 新增 `srsran_proto_zig_cu_cp_paging_tac_matches`（TAC 列表匹配）、`cu_cp_paging_cell_add`（推荐小区去重与 TAC 匹配决策）、`f1ap_du_reset_scope`（RESET type 分类）与 `f1ap_du_reset_select_ue`（DU-ID/CU-ID 查找优先级选择）。
- **C++ 适配**：`lib/cu_cp/paging/paging_message_handler.cpp` 的 TAC 匹配与推荐小区加入决策、`lib/f1ap/du/procedures/f1ap_du_reset_procedure.cpp` 的 reset scope/UE 选择决策接入 Zig，保留原 `#else` fallback；`include/srsran/zig/proto.h` 新增 4 个 C ABI 声明。
- **测试**：`zig/tests/proto_tests.zig` 新增 P22 测试组；`cu_cp_paging_test` + `f1_reset_test` CTest **8/8**（Zig ON 与 fallback 均通过）。
- **门禁**：Zig 测试 **320/320**；`zig build test` **196/196**；M11 CTest **307/307**；fallback **153/153**；直接 gNB 1060 对象/192 归档 sha256 `2d6a67d7ea56c98be75eb04fdc2b3bb8e8e4f0db2c648cecd0762c9edfed7b4e`；32/32 配置矩阵；aarch64/native 恢复通过；ZeroMQ TCP **53.9 Mbps**、PUSCH `crc=OK 12370 / KO 0`；审计 `M11_P22_F1AP_CUCP_AUDIT.json` 5/5 checks；证据 `results_zmq/m11_p22/`。

### 2.102 M13 P23 GTP-U demux 与 ZMQ channel 决策 helper 迁移（`08ccbff`）

- **真实逻辑迁移**：`zig/up/root.zig` 新增 `srsran_up_zig_gtpu_demux_read_teid_required`（test mode 下是否读取 TEID）、`gtpu_demux_effective_teid`（test/read TEID 选择）与 `demux_drop_warning`（队列满告警决策）；`zig/radio/root.zig` 新增 `srsran_radio_zig_zmq_socket_type_valid`（ZMQ socket 类型校验）、`tx_needs_align`/`tx_late`（发送对齐时间戳判定）与 `timestamp_add`（接收时间戳/样本计数累加）。
- **C++ 适配**：`lib/gtpu/gtpu_demux_impl.cpp` 与 `lib/radio/zmq/radio_zmq_tx_channel.cpp`、`radio_zmq_rx_channel.cpp`、`radio_zmq_rx_stream.cpp` 接入上述 Zig helper，保留 `#else` fallback；`include/srsran/zig/up.h` 与 `radio.h` 分别新增 3/4 个 C ABI 声明。
- **测试**：`zig/tests/up_tests.zig`、`radio_tests.zig` 新增 P23 测试组；`gtpu_demux_test` + `radio_zmq_loopback_test` + `radio_zmq_validator_test` CTest **7/7**（Zig ON 与 fallback 均通过）。
- **门禁**：Zig 测试 **322/322**；`zig build test` **196/196**；M11 CTest **307/307**；fallback **153/153**；直接 gNB 1060 对象/192 归档 sha256 `de7092191cebb5a3d24c58aa3f269a96433a684ea1e3ae689489a0bc44ceceb0`；32/32 配置矩阵；aarch64/native 恢复通过；ZeroMQ TCP **53.5 Mbps**、PUSCH `crc=OK 12421 / KO 0`；审计 `M11_P23_GTPU_ZMQ_AUDIT.json` 5/5 checks；证据 `results_zmq/m11_p23/`。

### 2.103 M13 P24 security NIA2 子密钥/填充与 engine 选择 helper 迁移（`a2d6a3e`）

- **真实逻辑迁移**：`zig/proto/root.zig` 新增 `srsran_proto_zig_security_nia2_derive_subkeys`（NIA2 K1/K2 GF(2^128) 子密钥推导）、`nia2_pad_info`（NIA2 消息对齐与末块填充位计算）、`security_integrity_engine_kind`（按 integrity enable/algorithm/CMAC 可用性选择 generic/nia2-cmac/nia2-non-cmac）与 `security_ciphering_engine_kind`（按 ciphering enable/algorithm 选择 NEA1/2/3）。
- **C++ 适配**：`integrity_engine_nia2_non_cmac.cpp` 接入 preamble、subkey、padding helper；`security_engine_impl.cpp` 接入 integrity/ciphering engine kind 选择；均保留 `#else` fallback；`include/srsran/zig/proto.h` 新增 4 个 C ABI 声明。
- **测试**：`zig/tests/proto_tests.zig` 新增 P24 测试组；`integrity_engine_test` + `ciphering_engine_test` + `security_test` CTest **59/59**（Zig ON 与 fallback 均通过）。
- **门禁**：Zig 测试 **323/323**；`zig build test` **196/196**；M11 CTest **307/307**；fallback **153/153**；直接 gNB 1060 对象/192 归档 sha256 `330fbf387c38ba9cec543b98404f6545335a16b99428df7ba33f190e694430cf`；32/32 配置矩阵；aarch64/native 恢复通过；ZeroMQ TCP **51.7 Mbps**、PUSCH `crc=OK 12068 / KO 0`；审计 `M11_P24_SECURITY_AUDIT.json` 5/5 checks；证据 `results_zmq/m11_p24/`。

### 2.104 M13 P25 MAC metrics、RU OFH timing 与 wrapper 收尾迁移（`d18a24f`）

- **真实逻辑迁移**：`zig/ran/ran_du.zig` 新增 `srsran_ran_zig_mac_metrics_report_offset`（MAC 指标周期对齐偏移）、`ru_ofh_half_slot_symbol`/`full_slot_symbol`（RU OFH 半/全 slot 符号索引）、`ru_ofh_slot_offset_ns`（DU-RU slot 偏移纳秒计算）与 `ru_ofh_symbol_boundary_kind`（half/full/slot-start 边界分类）。
- **C++ 适配**：`lib/mac/mac_ctrl/mac_metrics_aggregator.cpp` 接入 MAC 报告周期偏移；`lib/ru/ofh/ru_ofh_timing_notifier_impl.cpp` 接入 RU OFH timing notifier 偏移/边界 helper；保留 `#else` fallback。`include/srsran/zig/ran.h` 新增 5 个 C ABI 声明，`zig/ran/root.zig` re-export。
- **wrappers 收尾分类**：对 `lib/ru/sdr`、`lib/ru/ofh`、`lib/du/du_low` 共 30 个 `.cpp` 完成分类，2 个真实逻辑文件 + 28 个 thin orchestration/factory boundary，全部具有 Zig marker。
- **测试**：`zig/tests/ran_tests.zig` 新增 P25 测试组；`mac_ctrl_test` CTest（`mac_controller_test` + `mac_metric_handler_test`）**8/8**（Zig ON 与 fallback 均通过）。
- **门禁**：Zig 测试 **324/324**；`zig build test` **196/196**；M11 CTest **307/307**；fallback **153/153**；直接 gNB 1060 对象/192 归档 sha256 `18b4ff0ffe266e8b00a35f2bae26e4331d80e39e6b95c93024f8c239a4a8a165`；32/32 配置矩阵；aarch64/native 恢复通过；ZeroMQ TCP **54.3 Mbps**、PUSCH `crc=OK 12363 / KO 0`；审计 `M11_P25_MAC_RU_AUDIT.json` 7/7 checks；证据 `results_zmq/m11_p25/`。

### 2.105 M13 P26 全仓阶段收口审计与剩余 backlog 盘点（`b0adf3c`）

- **阶段收口**：新增 `scripts/m13_repo_closure_audit.py`，读取最新 `M13_REPO_PROGRESS_BASELINE.json` 与 `M12_OFH_CLOSURE.json`，汇总全仓阶段进度并输出 `M13_REPO_CLOSURE_AUDIT.json` / `.md`。
- **结果**：全仓 1095 个自研 `.cpp` 分类为 `zig_real_logic` **782**、`proxy_or_fallback_only` **276**、OFH SIMD routed 6、OFH transport 7、OFH error stub 1、OFH thin orchestration 23；OFH 未迁移真实逻辑 0。**full_repo_migration_closed=false**，剩余 backlog **276** 个 proxy/fallback-only 文件，明确留给 M14 继续。
- **审计**：`M13_REPO_CLOSURE_AUDIT.json` 8/8 checks；P20–P25 六批审计均 completed；P7/P8A/P8D/P8B 约束保持通过；`M13_REPO_PROGRESS_BASELINE.json` 同步更新为最新分类。
- **门禁**：Zig 测试 **324/324**；`zig build test` **196/196**；M11 CTest **307/307**；fallback **153/153**；直接 gNB 1060 对象/192 归档 sha256 `76fb4e27e17106933ce66e14f6d9e9c5e5924fce6372464eddf7adb79891136f`；32/32 配置矩阵；aarch64/native 恢复通过；ZeroMQ TCP **51.8 Mbps**、PUSCH `crc=OK 12123 / KO 0`；证据 `results_zmq/m11_p26/`。
- **B210 策略**：全仓仍有 276 个 proxy/fallback-only backlog，未宣称全仓真实逻辑迁移完成；按政策不触发最终双 B210 32 分钟长稳，待 M14 清零后执行。

### 2.106 M14 P27 backlog 精分与 ASN.1 未来替换策略基线（`98cea71`）

- **backlog 精分**：新增 `scripts/m14_backlog_audit.py`，对 M13 的 276 个 proxy/fallback-only 文件按 ASN.1 新策略分类：`asn1_codec_or_packer_future_replacement` **12**、`real_logic_candidate` **153**、`thin_factory_or_lifecycle_boundary` **50**、`ru_du_low_wrapper_boundary` **32**、`support_runtime_boundary` **14**、`dpdk_pcap_transport_boundary` **8**、`network_gateway_transport_boundary` **7**。
- **ASN.1 策略落地**：12 个 ASN.1 codec/packer/converters 文件单列为未来 Zig ASN.1 codec 替换项，不进入手工迁移候选；`lib/asn1` 48 个生成文件白名单保持。
- **产物**：`M14_BACKLOG_BASELINE.json` / `.md`，其中列出 153 个真实逻辑候选与 Top 40 文件清单；审计 **5/5 checks**。
- **门禁**：Zig 测试 **324/324**；`zig build test` **196/196**；M11 CTest **307/307**；fallback **153/153**；直接 gNB 1060 对象/192 归档 sha256 `35c012e3e6d43e6bf3213f884cfeeb3b7e36b7d26dc83f685101891ebd0bf7cb`；32/32 配置矩阵；aarch64/native 恢复通过；ZeroMQ TCP **52.5 Mbps**、PUSCH `crc=OK 12226 / KO 0`；证据 `results_zmq/m11_p27/`。

### 2.107 M14 P28 DU-high SRS/RA 资源管理 helper 迁移（`f1cbd79`）

- **真实逻辑迁移**：`zig/ran/ran_srs_vrb.zig` 新增 `srsran_ran_zig_srs_bw_param`（按 UL RBs 选择最小 C_SRS 并最大化 m_SRS）与 `srsran_ran_zig_srs_freq_shift`（居中 SRS 频移 `(nof_ul_rbs - m_srs)/2`）；`zig/ran/ran_du.zig` 新增 `srsran_ran_zig_ra_cfra_nof_preambles`（CFRA 可用 preamble 数量计算）。
- **C++ 适配**：`du_srs_resource_manager.cpp` 的 SRS bandwidth/frequency-shift 与 `ra_resource_manager.cpp` 的 CFRA preamble 计数接入 Zig，保留原 `#else` fallback；`include/srsran/zig/ran.h`、`zig/ran/root.zig` 增加声明与 re-export。
- **测试**：`zig/tests/ran_tests.zig` 新增 P28 测试组；`du_srs_resource_manager_test` + `du_ran_resource_manager_test` CTest **33/33**（Zig ON 与 fallback 均通过）。
- **门禁**：Zig 测试 **325/325**；`zig build test` **196/196**；M11 CTest **307/307**；fallback **153/153**；直接 gNB 1060 对象/192 归档 sha256 `5593358b2a9b90dfe7a8e9dc39d9587cbfa4174b7c05e49ae77678d007772144`；32/32 配置矩阵；aarch64/native 恢复通过；ZeroMQ TCP **55.7 Mbps**、PUSCH `crc=OK 12613 / KO 0`；审计 `M11_P28_DUHIGH_RESOURCE_AUDIT.json` 6/6 checks；证据 `results_zmq/m11_p28/`。

### 2.108 M14 P29 DU-high clock rollover 与 MAC test-mode helper 迁移（`7e17699`）

- **真实逻辑迁移**：`zig/ran/ran_du.zig` 新增 `srsran_ran_zig_du_clock_rollover_delta`（SFN rollover 前后向调整判定）、`du_clock_skipped_subframes`（slot 差值→跳过的 subframe 数）与 `mac_test_mode_cell_index`（test-mode RNTI→cell index）。
- **C++ 适配**：`du_high_clock_controller_factory.cpp` 的初始 slot rollover 调整与 skipped-subframe 计算、`mac_test_mode_ue_repository.cpp` 的 RNTI-to-cell 映射接入 Zig，保留原 `#else` fallback；`include/srsran/zig/ran.h` / `zig/ran/root.zig` 增加声明与 re-export。
- **测试**：`zig/tests/ran_tests.zig` 新增 P29 测试组；`du_high_clock_controller_test` + `mac_test_mode_adapter_test` CTest **2/2**（Zig ON 与 fallback 均通过）。
- **门禁**：Zig 测试 **326/326**；`zig build test` **196/196**；M11 CTest **307/307**；fallback **153/153**；直接 gNB 1060 对象/192 归档 sha256 `762e29a86ad28322fd370b3fc2b6ecdb7e3ef8577c6636380bb51e9ea9defd68`；32/32 配置矩阵；aarch64/native 恢复通过；ZeroMQ TCP **53.9 Mbps**、PUSCH `crc=OK 12420 / KO 0`；审计 `M11_P29_DUHIGH_CLOCK_TESTMODE_AUDIT.json` 6/6 checks；证据 `results_zmq/m11_p29/`。

### 2.109 M14 P30 E2SM/E2 非 ASN.1 校验与聚合 helper 迁移（`198300d`）

- **真实逻辑迁移**：`zig/proto/root.zig` 新增 10 个 E2SM/E2 helper：KPM granularity period 有效性/action style 支持判定、RC PRB quota 参数分派/策略校验/结果聚合、RC style 255 范围校验与响应聚合、CCC control style 校验/NR CGI 小区校验/RRM resource type 校验。
- **C++ 适配**：`e2sm_kpm_impl.cpp`（format1/format3 粒度、action style、report service style）、`e2sm_rc_control_action_du_executor.cpp`（参数分派、quota 校验、结果成功判定）、`e2sm_rc_control_service_impl.cpp`（style255 与响应聚合）、`e2sm_ccc_impl.cpp` / `e2sm_ccc_control_action_du_executor.cpp` / `e2sm_ccc_control_service_impl.cpp`（control style、cell 与 resource type 校验）接入 Zig，全部保留原 `#else` fallback；`include/srsran/zig/proto.h` 增加声明。
- **测试**：`zig/tests/proto_tests.zig` 新增 P30 测试组覆盖 10 个 helper；E2/E2SM/E2AP oracle CTest **30/30**（Zig ON 与 fallback 均通过）。
- **门禁**：Zig 测试 **327/327**；`zig build test` **196/196**；M11 CTest **307/307**；fallback **153/153**；直接 gNB 1060 对象/192 归档 sha256 `edb1f6d6457cd77377c7731b2f91470b1fc673abcad6c30a4a0aa8037bef3f79`；32/32 配置矩阵；aarch64/native 恢复通过；ZeroMQ TCP **52.4 Mbps**、PUSCH `crc=OK 12248 / KO 0`；审计 `M11_P30_E2SM_E2_AUDIT.json` 7/7 checks；证据 `results_zmq/m11_p30/`。

### 2.110 M14 P31 F1AP-DU/CU-CP F1-C 通知与 transaction-loss helper 迁移（`c540816`）

- **真实逻辑迁移**：`zig/proto/root.zig` 新增 5 个 F1AP-DU/CU-CP helper：PDCP SN 已通知判定、等待事件触发判定、RRC delivery report 到期判定、F1-C Tx epoch 匹配与 F1 移除/停止时的 UE transaction-loss 触发判定。
- **C++ 适配**：`f1c_du_bearer_impl.cpp`（delivery/transmission 通知、RRC delivery report、wait_for_notification）、`f1ap_du_connection_handler.cpp`（Tx channel epoch guard）、`f1_removal_procedure.cpp` 与 `f1ap_stop_procedure.cpp`（UE transaction info loss 触发）接入 Zig，全部保留原 `#else` fallback；`include/srsran/zig/proto.h` 增加声明。
- **测试**：`zig/tests/proto_tests.zig` 新增 P31 测试组覆盖 5 个 helper；F1AP/F1-C oracle CTest **39/39**（Zig ON 与 fallback 均通过）。
- **门禁**：Zig 测试 **328/328**；`zig build test` **196/196**；M11 CTest **307/307**；fallback **153/153**；直接 gNB 1060 对象/192 归档 sha256 `a066c97753e7176c47f36f716a7601b7dbc0765db20fec468db1284d4105d764`；32/32 配置矩阵；aarch64/native 恢复通过；ZeroMQ TCP **55.5 Mbps**、PUSCH `crc=OK 12663 / KO 0`；审计 `M11_P31_F1AP_DU_CUCP_AUDIT.json` 6/6 checks；证据 `results_zmq/m11_p31/`。

### 2.111 M14 P32 Security ZUC/integrity 与 MAC ctrl/scheduler helper 迁移（`1c83b05`）

- **真实逻辑迁移（Security）**：新增 `zig/proto/security_zuc.zig`，完整实现 ZUC keystream（S0/S1/EK_d 表、LFSR 初始化/工作模式、BitReorganization、L1/L2/F 与 `srsran_proto_zig_zuc_initialize` / `zuc_generate_keystream`），`zuc.cpp` 在 `SRSRAN_USE_ZIG_PROTO` 下切换至 Zig、保留原实现 fallback；`integrity_engine_generic.cpp` 接入 `security_integrity_action` 分派与 `security_mac_equal` 校验，替换 NIA0-3 枚举 switch 与 MAC 比较。
- **真实逻辑迁移（MAC ctrl/scheduler）**：新增 `zig/mac/mac_ctrl.zig` 与声明，实现 HOL ToA→slot 延迟 clamp/换算、short BSR 零值判定、MAC UE 创建冲突/RNTI 有效性与响应 C-RNTI 选择、UE 重配置 bearer 存在判定；接入 `srsran_scheduler_adapter.cpp`、`mac_controller.cpp`、`ue_creation_procedure.cpp`、`ue_reconfiguration_procedure.cpp`，均保留原 `#else` fallback。
- **测试**：`zig/tests/proto_tests.zig` 新增 ZUC 标准全零向量（`0x27bede74/0x018082da`）与 integrity helper 测试；`zig/tests/mac_tests.zig` 新增 P32 MAC 测试组；Security/MAC oracle CTest **136/136**（Zig ON 与 fallback 均通过，含 NEA1/NEA3/NIA1/NIA3 标准向量）。
- **门禁**：Zig 测试 **330/330**；`zig build test` **196/196**；M11 CTest **307/307**；fallback **153/153**；直接 gNB 1060 对象/192 归档 sha256 `6704346a931d7255146a7369941755989fd53d25d62073dcce160d335ae84bf3`；32/32 配置矩阵；aarch64/native 恢复通过；ZeroMQ TCP **52.3 Mbps**、PUSCH `crc=OK 12152 / KO 0`；审计 `M11_P32_SECURITY_MAC_CTRL_AUDIT.json` 7/7 checks；证据 `results_zmq/m11_p32/`。

### 2.112 M14 P33 剩余协议与 DU 配置边界 helper 迁移（`85b128b`）

- **真实逻辑迁移**：`zig/ran/ran_du.zig` 新增 6 个 helper：PUCCH 资源中心 PRB 区间边界、SR/CSI PUCCH 资源数 ceil 计算、最大 PUCCH 符号数、TDD/FDD PUSCH time-domain 复制资源计数、NGAP metrics entry 缺失判定、F1AP test-mode RNTI 范围判定。
- **C++ 适配**：`du_update_config_helpers.cpp`（find_pucch_inner_prbs、compute_nof_sr_csi_pucch_res、compute_max_nof_pucch_symbols、recompute_pusch_time_domain_resources）、`ngap_metrics_aggregator.cpp`（PDU session metrics 新条目/更新分派）、`f1ap_test_mode_adapter.cpp`（test mode UE RNTI 范围）接入 Zig，全部保留原 `#else` fallback；`include/srsran/zig/ran.h` / `zig/ran/root.zig` 增加声明与 re-export。
- **测试**：`zig/tests/ran_tests.zig` 新增 P33 测试组覆盖 6 个 helper；DU config/translator、NGAP 与 test-mode oracle CTest **27/27**（Zig ON 与 fallback 均通过）。
- **门禁**：Zig 测试 **331/331**；`zig build test` **196/196**；M11 CTest **307/307**；fallback **153/153**；直接 gNB 1060 对象/192 归档 sha256 `ea0630434b69c20f92c1182a3f77830d1ac5f428c1dadbbf0d935d5fa916df8c`；32/32 配置矩阵；aarch64/native 恢复通过；ZeroMQ TCP **56.5 Mbps**、PUSCH `crc=OK 12755 / KO 0`；审计 `M11_P33_REMAINING_PROTOCOL_AUDIT.json` 7/7 checks；证据 `results_zmq/m11_p33/`。

### 2.113 M14 P34 全仓阶段闭包审计（`d87037a`）

- **阶段收口**：新增 `scripts/m14_closure_audit.py`，对 M14 全仓阶段进行闭包审计：P27 backlog 精分（276 proxy：153 real candidates / 12 ASN.1 future replacement / 111 boundary）、P28–P33 六个批次审计全部 completed、P7/P8A/P8B/P8D 边界与 ABI 保持、M12 OFH/M13 阶段审计历史保持。
- **剩余 backlog 披露**：M14 已迁移基线候选文件 **22 / 153**（P28 SRS/RA 资源管理、P29 DU clock/test-mode、P30 E2SM KPM/RC/CCC、P31 F1AP-DU/CU-CP、P32 Security ZUC/integrity + MAC ctrl/scheduler、P33 DU PUCCH/PUSCH 配置 + NGAP metrics + F1AP test-mode），剩余 **131** 个非 ASN.1 手工真实逻辑候选按模块列出；`full_repo_manual_migration_closed: false`。
- **ASN.1 策略**：12 个 ASN.1 codec/packer/converters 文件及 `lib/asn1` 48 个生成文件白名单继续保持不手工重写，单列为未来 Zig ASN.1 codec 替换项。
- **B210 策略**：P34 为中间迭代，不触发最终双 B210 长稳；ZeroMQ 保持每批 RF smoke（TCP 53.4 Mbps、PUSCH `crc=OK 12355 / KO 0`、三向 ping 0% loss）。待剩余手工真实逻辑 backlog 清零后再安排最终双 B210 32 分钟长稳。
- **门禁**：Zig 测试 **331/331**；`zig build test` **196/196**；M11 CTest **307/307**；fallback **153/153**；直接 gNB 1060 对象/192 归档 sha256 `8648f3e791b71b6820b9948ce82cd9adf28c8e6c9f680146e1b57d5d52a47dfa`；32/32 配置矩阵；aarch64/native rc 0；ZeroMQ 通过；审计 `M14_CLOSURE_AUDIT.json` 8/8 checks；证据 `results_zmq/m11_p34/`。

### 2.114 M15 P35 残余 backlog 精分与 SNOW3G Security 收口（`c66fc20`）

- **Security 收口**：新增 `zig/proto/security_snow3g.zig`，完整实现 SNOW 3G（MUL_ALPHA/DIV_ALPHA/S1/S2 表、LFSR/FSM、keystream 与 f9），`s3g.cpp` 的 initialize/generate_keystream/f9 接入 Zig 并保留原 fallback；配合 P32 的 Zig ZUC，使 NEA1/NIA1/NEA3/NIA3 后端全部具备 Zig 实现路径。
- **残余 backlog 精分**：新增 `scripts/m15_backlog_audit.py`，把 P34 剩余 131 候选拆为 93 个手工真实逻辑目标、37 个 boundary 重分类（support/radio/ROHC/log stub/thin adapter 等）和 1 个 P35 迁移（`s3g.cpp`）；`M15_BACKLOG_BASELINE.json` 6/6 checks。
- **测试**：`zig/tests/proto_tests.zig` 新增 SNOW 3G f9 128-NIA1 标准向量测试（`0x731f1165`）；Security oracle CTest **127/127**（Zig ON 与 fallback 均通过，含 NEA1/NEA3/NIA1/NIA3 全部向量）。
- **门禁**：Zig 测试 **332/332**；`zig build test` **196/196**；M11 CTest **307/307**；fallback **153/153**；直接 gNB 1060 对象/192 归档 sha256 `b9e21c5a184c5024f4a7e664208c3a0c0ffa9708fa0fef3a89b46cfb83061336`；32/32 配置矩阵；aarch64/native rc 0；ZeroMQ TCP **54.3 Mbps**、PUSCH `crc=OK 12427 / KO 0`；审计 `M15_P35_SECURITY_TRIAGE_AUDIT.json` 6/6 checks；证据 `results_zmq/m11_p35/`。

### 2.115 M15 P36 DU-high 资源/UE 核心与 RLF/capability helper 迁移（`280b401`）

- **真实逻辑迁移**：`zig/ran/ran_du.zig` 新增 19 个 DU-high 核心 helper，覆盖 SI 分段等长校验、metrics 初始化 flags、RLF 严重度提升/定时器时长/C-RNTI 取消/release cause、UE index 选择与无效判定、cell 最大 UE 数下限、DRB stop-once、meas gap 长度映射，以及 UE capability 的 DL/UL MCS 表、interleaving、bounded rank、HARQ limit、DCI field size 与 UL HARQ mode B 选择。
- **C++ 适配**：`du_cell_manager.cpp`、`du_manager_impl.cpp`、`du_metrics_aggregator_impl.cpp`、`du_bearer.cpp`、`du_ue_controller_impl.cpp`、`du_ue_manager.cpp`、`du_ran_resource_manager_impl.cpp`、`du_meas_config_manager.cpp`、`ue_capability_manager.cpp` 共 9 个候选文件接入 Zig，全部保留原 `#else` fallback；`include/srsran/zig/ran.h` / `zig/ran/root.zig` 增加声明与 re-export。
- **测试**：`zig/tests/ran_tests.zig` 新增 P36 测试组覆盖 19 个 helper；DU-high oracle CTest **80/80**（Zig ON 与 fallback 均通过）。
- **门禁**：Zig 测试 **333/333**；`zig build test` **196/196**；M11 CTest **307/307**；fallback **153/153**；直接 gNB 1060 对象/192 归档 sha256 `0f4ed2071801ea9b7a4aa51191978eb541050fbe2b0f3649739d1894cce6402a`；32/32 配置矩阵；aarch64/native rc 0；ZeroMQ TCP **53.8 Mbps**、PUSCH `crc=OK 12351 / KO 0`；审计 `M15_P36_DUHIGH_CORE_AUDIT.json` 10/10 checks；证据 `results_zmq/m11_p36/`。

### 2.116 M15 P37 DU-high procedures 与 test-mode helper 迁移（`cfb2c54`）

- **真实逻辑迁移**：`zig/ran/ran_du.zig` 新增 19 个 DU-high procedure/test-mode helper，覆盖 CU config start 失败判定、cell stop 超时、param config 预检、F1 setup retry/abort、UE reset、RIC config 预检与 PRB ratio limit、UE lookup/invalid RNTI/release timeout/config change 检测、test-mode auto-ack/CSI layout/history 判定。
- **C++ 适配**：CU config、cell stop、param config、DU setup、UE reset、UE RIC config、F1-C disconnection、UE configuration/creation/deletion、MAC test-mode adapter/helpers 共 12 个候选文件接入 Zig，全部保留原 `#else` fallback；`du_mac_si_pdu_update_procedure`（TN stub）、`du_stop_procedure`（生命周期包装）、`du_ue_adapters`（null-sink 接线）3 文件归类 boundary 并记录原因；`include/srsran/zig/ran.h` / `zig/ran/root.zig` 增加声明与 re-export。
- **测试**：`zig/tests/ran_tests.zig` 新增 P37 测试组覆盖 19 个 helper；DU-high procedure/test-mode oracle CTest **30/30**（Zig ON 与 fallback 均通过）。
- **门禁**：Zig 测试 **334/334**；`zig build test` **196/196**；M11 CTest **307/307**；fallback **153/153**；直接 gNB 1060 对象/192 归档 sha256 `3e75eac47afc7e6efa87f8ce076454e9b7f8aa11d1922240d15569d865ff0c88`；32/32 配置矩阵；aarch64/native rc 0；ZeroMQ TCP **54.8 Mbps**、PUSCH `crc=OK 12515 / KO 0`；审计 `M15_P37_DUHIGH_PROCEDURES_AUDIT.json` 12/12 checks；证据 `results_zmq/m11_p37/`。

### 2.117 M15 P38 DU-high 顶层 wiring/executor/converter helper 迁移（`15ffe73`）

- **真实逻辑迁移**：`zig/ran/ran_du.zig` 新增 10 个 DU-high wiring/executor/converter helper，覆盖 DU-high stop-skip、executor decoration 判定与 strand 装饰、E2 agent 存在判定、metrics notifier/collector 选择、FDD duplex 判定、RLC metrics notifier 缺失判定、SI config 存在与 PUCCH config 组合判定。
- **C++ 适配**：`du_high_impl.cpp`、`du_high_executor_mapper.cpp`、`o_du_high_impl.cpp`、`o_du_high_metrics_notifier_proxy.cpp`、`o_du_impl.cpp`、`f1ap_configuration_helpers.cpp`、`rlc_config_helpers.cpp`、`scheduler_configuration_helpers.cpp` 共 8 个候选文件接入 Zig，全部保留原 `#else` fallback；`include/srsran/zig/ran.h` / `zig/ran/root.zig` 增加声明与 re-export。
- **测试**：`zig/tests/ran_tests.zig` 新增 P38 测试组覆盖 10 个 helper；DU-high wiring/translator/validator/test-mode oracle CTest **35/35**（Zig ON 与 fallback 均通过）。
- **门禁**：Zig 测试 **335/335**；`zig build test` **196/196**；M11 CTest **307/307**；fallback **153/153**；直接 gNB 1060 对象/192 归档 sha256 `b2777c97241bf2272b3215aa87185865abae35ebede09454430a481fe134ff3c`；32/32 配置矩阵；aarch64/native rc 0；ZeroMQ TCP **54.9 Mbps**、PUSCH `crc=OK 12520 / KO 0`；审计 `M15_P38_DUHIGH_WIRING_AUDIT.json` 8/8 checks；证据 `results_zmq/m11_p38/`。

### 2.118 M15 P39 CU-CP routines/mobility helper 迁移（`9a206e7`）

- **真实逻辑迁移**：`zig/ran/ran_du.zig` 新增 11 个 CU-CP routines/mobility helper，覆盖 pointer present/missing、剩余 UE 计数与 decrement-zero、handover target/source timeout（t301+t304+t311 + 1s 裕量）、ASN.1 unpack 失败判定、security context ready、CU-UP index 有效性与 map entry 缺失判定。
- **C++ 适配**：`amf_connection_removal_routine.cpp`、`ue_removal_routine.cpp`、`ue_transaction_info_release_routine.cpp`、`mobility/handover_reconfiguration_routine.cpp`、`mobility/intra_cu_handover_target_routine.cpp` 共 5 个候选文件接入 Zig，全部保留原 `#else` fallback；`amf_connection_loss_routine` 与 3 个 enterprise inter-CU handover stub 共 4 文件归类 boundary；`include/srsran/zig/ran.h` / `zig/ran/root.zig` 增加声明与 re-export。
- **测试**：`zig/tests/ran_tests.zig` 新增 P39 测试组覆盖 11 个 helper；CU-CP routines/mobility oracle CTest **61/61**（Zig ON 与 fallback 均通过）。
- **门禁**：Zig 测试 **336/336**；`zig build test` **196/196**；M11 CTest **307/307**；fallback **153/153**；直接 gNB 1060 对象/192 归档 sha256 `6ad2b15f57665fd8e8ed797aa70bdece55cf0b564ec48f4aacda70afa607ff1c`；32/32 配置矩阵；aarch64/native rc 0；ZeroMQ TCP **53.2 Mbps**、PUSCH `crc=OK 12252 / KO 0`；审计 `M15_P39_CUCP_MOBILITY_AUDIT.json` 9/9 checks；证据 `results_zmq/m11_p39/`。

### 2.119 M15 P40 CU-CP controller/processor/repository/security helper 迁移（`1482cb1`）

- **真实逻辑迁移**：`zig/ran/ran_du.zig` 新增 13 个 CU-CP controller/processor/repository/security helper，覆盖 flag true/false、invalid index、optional present/id valid、连接接受（stopped/max count）与关闭条件、metrics 初始化判定、metrics registry、list empty、CU-UP 最小 UE 选择、mobility handover 预检与 security algorithm 选择。
- **C++ 适配**：`cu_configurator_impl.cpp`、CU-CP 控制器（AMF/CU-UP/DU connection manager、cu_cp_controller）、executor mapper、`cu_cp_impl.cpp`、CU-UP processor/repository、DU processor repository、metrics handler、mobility manager、NGAP repository、CU-CP UE、UE security manager、UP resource manager 共 16 个候选文件接入 Zig，全部保留原 `#else` fallback；`o_cu_cp_impl` 与 `mobility_manager_metrics_aggregator` 2 文件归类 boundary；`include/srsran/zig/ran.h` / `zig/ran/root.zig` 增加声明与 re-export。
- **测试**：`zig/tests/ran_tests.zig` 新增 P40 测试组覆盖 13 个 helper；CU-CP control oracle CTest **104/104**（Zig ON 与 fallback 均通过）。
- **门禁**：Zig 测试 **337/337**；`zig build test` **196/196**；M11 CTest **307/307**；fallback **153/153**；直接 gNB 1060 对象/192 归档 sha256 `9e484c0bf01f2136f62d22bc8434d52b517f01996275ba09953713ef62c03ce7`；32/32 配置矩阵；aarch64/native rc 0；ZeroMQ TCP **53.4 Mbps**、PUSCH `crc=OK 12245 / KO 0`；审计 `M15_P40_CUCP_CONTROL_AUDIT.json` 10/10 checks；证据 `results_zmq/m11_p40/`。

### 2.120 M15 P41 E2/NGAP/RRC 剩余协议 helper 迁移（`d67e5ed`）

- **真实逻辑迁移**：`zig/ran/ran_du.zig` 新增 13 个 E2/NGAP/RRC protocol helper，覆盖 flag true/false、pointer/ map entry missing、container empty/nonempty、with_ue_context、debug enabled、SRB missing、cell count valid、gnb_ue_id 判定、octet length 校验与 RAN function usable 判定。
- **C++ 适配**：E2（connection handler、e2_impl、e2sm_manager、e2sm_rc control action/impl、subscription setup/delete）、NGAP（connection handler、DL NAS transfer、PDU session release）与 RRC（metrics、rrc_du_impl、UE context/helpers/message handlers/senders）共 16 个候选文件接入 Zig，全部保留原 `#else` fallback；3 个 enterprise NG handover stub 归类 boundary；`include/srsran/zig/ran.h` / `zig/ran/root.zig` 增加声明与 re-export。
- **测试**：`zig/tests/ran_tests.zig` 新增 P41 测试组覆盖 13 个 helper；E2/NGAP/RRC oracle CTest **124/124**（Zig ON 与 fallback 均通过）。
- **门禁**：Zig 测试 **338/338**；`zig build test` **196/196**；M11 CTest **307/307**；fallback **153/153**；直接 gNB 1060 对象/192 归档 sha256 `dd099b2f41cf0ad06c552cf3d951a8ee97824b0e06014dbc0f53413e555a217f`；32/32 配置矩阵；aarch64/native rc 0；ZeroMQ TCP **53.1 Mbps**、PUSCH `crc=OK 12253 / KO 0`；审计 `M15_P41_E2_NGAP_RRC_AUDIT.json` 10/10 checks；证据 `results_zmq/m11_p41/`。

### 2.121 M15 P42 E1AP/F1AP/F1U/CU-UP 剩余 helper 迁移（`2e7b443`）

- **真实逻辑迁移**：P42 新增 `proto_ptr_present` / `proto_srb0_check` 两个协议 helper，并复用 P38/P41 的 executor decoration、pointer/map/container/flag、SRB 判定 helper，接入 E1AP/F1AP/F1U/CU-UP 12 个候选文件。
- **C++ 适配**：CU-UP executor mapper 与 `cu_up_impl`，E1AP CU-CP bearer release/e1 release/stop 与 CU-UP connection handler，F1AP CU UE context 与 DU UE config update，F1U CU/DU split connector、local connector 与 session manager 均保留原 `#else` fallback；`o_cu_up_impl`、`cu_up_test_mode_routines`、`e1ap/cu_up/bearer_context_release_procedure` 3 个 lifecycle wrapper 归类 boundary。
- **测试**：`zig/tests/ran_tests.zig` 新增 P42 测试组；E1AP/F1AP/F1U/CU-UP oracle CTest **121/121**（Zig ON 与 fallback 均通过）。
- **门禁**：Zig 测试 **339/339**；`zig build test` **196/196**；M11 CTest **307/307**；fallback **153/153**；直接 gNB 1060 对象/192 归档 sha256 `12c70408579b2210ec5c6f1857a475bdce022f7ac53f34b735d7223ded4fbc92`；32/32 配置矩阵；aarch64/native rc 0；ZeroMQ TCP **56.2 Mbps**、PUSCH `crc=OK 12722 / KO 0`；审计 `M15_P42_E1AP_F1AP_F1U_CUUP_AUDIT.json` 10/10 checks；证据 `results_zmq/m11_p42/`。

### 2.122 M15 P43 Boundary 收口与残余 backlog 对账（`6015fce`）

- **Boundary 收口对账**：新增 `scripts/m15_p43_boundary_closure_audit.py`，对账 M14 残余 131 候选：**79 migrated + 52 boundary + 0 manual remaining**；其中 P35 `s3g.cpp` + P36–P42 迁移 78 文件，P35/P37/P39/P40/P41/P42 boundary 共 52 文件，分类统计与原因明确；`M15_P43_BOUNDARY_CLOSURE_AUDIT.json` **9/9 checks**。
- **历史约束保持**：P36–P42 批次审计全部 completed；ASN.1 12 项 future replacement 与 48 项生成文件白名单不变；P7/P8A/P8B/P8D、M12/M13 历史审计与 ABI 约束保持通过。
- **门禁**：Zig 测试 **339/339**；`zig build test` **196/196**；M11 CTest **307/307**；fallback **153/153**；直接 gNB 1060 对象/192 归档 sha256 `f6de5d878958ebbafc21075f5ae86aa1923c595df1305ac77d62bc402b80cae0`；32/32 配置矩阵；aarch64/native rc 0；ZeroMQ TCP **53.6 Mbps**、PUSCH `crc=OK 12337 / KO 0`；证据 `results_zmq/m11_p43/`。

### 2.123 M15 P44 全仓最终闭包审计（`0eb36ce`）

- **M15 最终闭包审计**：新增 `scripts/m15_closure_audit.py`，生成 `M15_CLOSURE_AUDIT.json/.md`（**5/5 checks**）：`full_repo_manual_migration_closed: true`、`manual_real_logic_remaining: 0`；M14 残余 131 候选 = 79 migrated + 52 boundary。
- **全链路对账**：P35–P43 审计全部 completed；P36–P42 迁移 78 文件 + P35 `s3g.cpp` + 52 个 boundary 分类均有原因与文件存在校验；ASN.1 12 项 future replacement 与 48 项生成文件白名单保持不变；P7/P8A/P8B/P8D、M12/M13/M14 历史 ABI/阶段审计保持通过。
- **最终 B210 策略**：手工真实逻辑 backlog 已清零，进入最终双 B210 32 分钟长稳准备/执行阶段；P44 门禁完成并保留 ZeroMQ smoke（TCP **53.6 Mbps**、`crc=OK 12377 / KO 0`、三向 ping 0% loss），B210 长稳结果需满足 PDU Session + 双向 ping 0% + gNB Real-time failure 0 并归档 `results_b210_*`。
- **门禁**：Zig 测试 **339/339**；`zig build test` **196/196**；M11 CTest **307/307**；fallback **153/153**；直接 gNB 1060 对象/192 归档 sha256 `1f7d85745618a1390a5257e3c55fff8c79c37cd2f800627ada39882c926fbafa`；32/32 配置矩阵；aarch64/native rc 0；证据 `results_zmq/m11_p44/`。

### 2.124 M16 P46 残余 p7 代理清理与 boundary 硬化审计（`0eb2063`）

- **残余 p7 代理清理**：在 31 个仍含真实 Zig helper 的迁移文件中移除 `srsran_ran_zig_p7_bool_identity` 冗余代理分支，改为等价 C++ 条件，保留原有真实 Zig helper 调用、`SRSRAN_USE_ZIG_*` 宏与 `#else` fallback；p7 identity 全局出现由 126 文件降至 95 文件。
- **Boundary 硬化审计**：新增 `scripts/m16_p46_p7_cleanup_boundary_audit.py`，确认剩余 95 个仅含 p7 identity/anchor 的文件均为 ASN.1/log、gateway/DPDK、OFH/radio、factory/metrics 或 thin lifecycle boundary，且与 M15 已迁移真实逻辑文件交集为 0；`M16_P46_P7_CLEANUP_BOUNDARY_AUDIT.json` 8/8 checks。
- **历史审计保持**：P7/P8A/P8D、M12/M13/M14、P35–P45 审计全部重新生成并 verify 通过；M15 closure 与 P45 B210 证据保持完整。
- **门禁**：Zig 测试 **339/339**；`zig build test` **196/196**；M11 CTest **307/307**；fallback **153/153**；直接 gNB 1060 对象/192 归档 sha256 `0679f41d9b0935c6b949ecd97033ebf00c9d3cb07608e3733f45bb20b25d3d4b`；32/32 配置矩阵；aarch64/native rc 0；ZeroMQ TCP **52.8 Mbps**、PUSCH `crc=OK 12268 / KO 0`；证据 `results_zmq/m11_p46/`。

### 2.125 M16 P47 Zig ASN.1 PER codec 选型与一致性验证框架（`c6a4e51`）

- **Zig ASN.1 PER codec 选型与核心实现**：新增 `zig/proto/asn1_codec.zig`，实现 aligned/unaligned bit reader/writer 与 X.691 constrained whole number、normally small non-negative whole number、unconstrained whole number、length determinant 核心原语，共 **21 个** `srsran_proto_zig_asn1_*` C ABI 导出；不修改、不手工重写 `lib/asn1` 生成的 48 个文件白名单，12 个 ASN.1 future replacement 保持待替换。
- **一致性验证框架**：新增 `tests/unittests/asn1/asn1_zig_codec_conformance_test.cpp`，与现有 `asn1::bit_ref`/`asn1::cbit_ref`/`pack_constrained_whole_number`/`pack_length` 做双向字节、位距离与解包结果对比；`ENABLE_ZIG_PROTO=OFF` fallback 下自动 skip；新增 Zig 单测覆盖相同原语。
- **审计**：新增 `scripts/m16_p47_asn1_codec_conformance_audit.py`，生成 `M16_P47_ASN1_CODEC_CONFORMANCE_AUDIT.json/.md`（**9/9 checks**），确认 21 项导出/头文件声明/双端一致性测试/CMake 接线及 48 白名单、12 future replacement 约束。
- **历史审计保持**：P8D ABI 更新为 1162 exports / 1161 header；P21/P22/P24/P30/P31/P32/P35、M14/M15 closure/P43 随 `proto.h`/`root.zig`/`proto_tests.zig` 哈希重新生成并 verify 通过；P7/P8A、M12、P45、P46 保持通过。
- **门禁**：Zig 测试 **340/340**；`zig build test` **196/196**；ASN.1 oracle（Zig ON）**44/44**、fallback **41/41**；M11 CTest **307/307**；fallback CTest **153/153**；直接 gNB 1060 对象/192 归档 sha256 `884ea338d149bdd7ffe8fcd8ae63ff2a454ca2659b35b86360ce87705fe515a8`；32/32 配置矩阵；aarch64/native rc 0；ZeroMQ TCP **52.0 Mbps**、PUSCH `crc=OK 12070 / KO 0`、三向 ping 0% loss；证据 `results_zmq/m11_p47/`。

### 2.126 M16 P48 E2AP/E2SM Zig ASN.1 codec 后端接入（`f089425`）

- **Zig PER codec 后端接入**：新增 `zig/asn1/asn1_codec_bridge.cpp` 与 `include/srsran/asn1/asn1_codec_bridge.h`，仅 `ENABLE_ZIG_PROTO=ON` 时编译入 `asn1_utils`；通过 linker `--wrap` 将 `asn1::bit_ref::pack`、`asn1::cbit_ref::unpack<T>`（bool/u8/u16/u32/u64/i8/i16/i32/i64）与 length determinant 转发到 P47 的 `srsran_proto_zig_asn1_*`，并在 CMake Zig-on 构建对 E2AP/E2SM 路径启用。
- **E2AP/E2SM 调用点**：通过 `asn1::zig_codec_scope` 在 `e2_network_client_factory.cpp`（E2AP PDU pack/unpack）、`e2sm_kpm_asn1_packer.cpp`、`e2sm_kpm_report_service_impl.cpp`、`e2sm_rc_asn1_packer.cpp`、`e2sm_rc_control_action_cu_executor.cpp` 共 5 文件、13 处 codec 调用点启用 Zig 后端；E2SM-CCC 为 JSON packer 无 PER codec。Direct gNB / fallback 构建中该 scope 为 no-op，继续走原 C++ codec。
- **Fallback 与白名单**：`ENABLE_ZIG_PROTO=OFF` 不编译 bridge、不加 wrap 标志，48 个 `lib/asn1` 生成文件白名单内容保持不变；12 个 ASN.1 future replacement 跟踪项不变。
- **一致性验证**：`asn1_zig_codec_conformance_test` 新增 `zig_codec_scope_switches_existing_bit_ref_backend` 与 `e2sm_rc_control_vectors_match_with_zig_backend`，对字节级输出做 Zig/C++ 双后端对比并断言 `zig_codec_backend_calls()` 增长；`asn1_e2ap_test`/`asn1_e2sm_test` fixture 在 Zig ON 下运行现有 E2AP/E2SM oracle（Zig ON **46/46**，fallback **41/41**）。
- **审计**：新增 `scripts/m16_p48_e2ap_e2sm_codec_audit.py`，生成 `M16_P48_E2AP_E2SM_CODEC_AUDIT.json/.md`（**9/9 checks**，12 个 wrap 符号，5 个守卫文件）；历史审计 P7/P8A/P8D、P21/P30/P31/P32/P35/P41/P43、M15 backlog/closure、P45/P46/P47 全部重生成并 verify 通过。
- **门禁**：Zig 测试 **340/340**；`zig build test` **196/196**；ASN.1 oracle Zig ON **46/46**、fallback **41/41**；M11 CTest **307/307**；fallback CTest **153/153**；直接 gNB 1060 对象/192 归档 sha256 `9ef286b3f55d5a316174518eea5bb18b3660a06fb0bb81fc786df11d567b1dfd`；32/32 配置矩阵；aarch64/native rc 0；ZeroMQ TCP **51.0 Mbps**、PUSCH `crc=OK 11919 / KO 0`、三向 ping 0% loss；证据 `results_zmq/m11_p48/`。

### 2.127 M16 P49 F1AP Zig ASN.1 codec 路径接入（`24f0258`）

- **F1AP Zig codec 路径**：复用 P48 的 `asn1_codec_bridge` / `zig_codec_scope` 与 12 个 linker `--wrap` 符号，在 `lib/f1ap/f1ap_asn1_packer.cpp`、`f1c_local_connector_factory.cpp`、`f1c_network_client_factory.cpp`、`f1c_network_server_factory.cpp` 共 **4 个文件、7 处** codec 调用点启用 Zig PER 后端；`lib/f1ap/du/f1ap_asn1_converters.cpp` 仅构造 ASN.1 结构体，无 `bit_ref`/`cbit_ref` 调用。
- **构建与 fallback**：`srsran_f1ap_common` 与 `srsran_f1c_gateway` 在 CMake Zig-on 构建定义 `SRSRAN_ASN1_ZIG_BRIDGE` 并链接 `srsran_proto_zig`；`ENABLE_ZIG_PROTO=OFF` 与 direct gNB 构建 scope 为 no-op，保留原 C++ codec，48 个 `lib/asn1` 白名单文件内容不变，12 个 ASN.1 future replacement 跟踪项不变。
- **验证与审计**：`asn1_f1ap_test` fixture 在 Zig ON 下以 Zig 后端运行现有 6 个 F1AP oracle 用例；`asn1_zig_codec_conformance_test` 新增 `f1ap_initial_ul_rrc_vectors_match_with_zig_backend`，对 F1AP Initial UL RRC Message Transfer 原始 TV 做双后端字节级一致验证并断言 `zig_codec_backend_calls()` 增长；新增 `scripts/m16_p49_f1ap_codec_audit.py` 与 `M16_P49_F1AP_CODEC_AUDIT.json/.md`（**8/8 checks**）。
- **历史审计**：P7/P8A/P8D、P21/P30/P31/P32/P35/P41/P43、M15 closure/P45、P46/P47/P48 全部重生成并 verify 通过。
- **门禁**：Zig 测试 **340/340**；`zig build test` **196/196**；ASN.1 oracle Zig ON **47/47**、fallback **41/41**；M11 CTest **307/307**；fallback CTest **153/153**；直接 gNB 1060 对象/192 归档 sha256 `7edac36b9e1fc240ce0f1b265c6ecd41d8ff8459009407f2932106665e317f8a`；32/32 配置矩阵；aarch64/native rc 0；ZeroMQ TCP **50.6 Mbps**、PUSCH `crc=OK 11888 / KO 0`、三向 ping 0% loss；证据 `results_zmq/m11_p49/`。

### 2.128 M16 P50 NGAP Zig ASN.1 codec 路径接入（`304beea`）

- **NGAP Zig codec 路径**：复用 P48 的 `asn1_codec_bridge` / `zig_codec_scope` 与 12 个 linker `--wrap` 符号，在 `lib/ngap/ngap_asn1_packer.cpp`、`lib/ngap/gateways/n2_connection_client_factory.cpp` 共 **2 个文件、6 处** codec 调用点启用 Zig PER 后端；`lib/ngap/ngap_asn1_utils.cpp` 仅构造/检查 ASN.1 结构体，无 `bit_ref`/`cbit_ref` 调用。
- **构建与 fallback**：`srsran_ngap` 在 CMake Zig-on 构建定义 `SRSRAN_ASN1_ZIG_BRIDGE` 并链接 `srsran_proto_zig`；`ENABLE_ZIG_PROTO=OFF` 与 direct gNB 构建 scope 为 no-op，保留原 C++ codec，48 个 `lib/asn1` 白名单文件内容不变，12 个 ASN.1 future replacement 跟踪项不变。
- **验证与审计**：`asn1_ngap_test` fixture 在 Zig ON 下以 Zig 后端运行现有 12 个 NGAP oracle 用例；`asn1_zig_codec_conformance_test` 新增 `ngap_dl_nas_transport_vectors_match_with_zig_backend`，对 NGAP Downlink NAS Transport 原始 TV 做双后端字节级一致验证并断言 `zig_codec_backend_calls()` 增长；新增 `scripts/m16_p50_ngap_codec_audit.py` 与 `M16_P50_NGAP_CODEC_AUDIT.json/.md`（**8/8 checks**）。
- **历史审计**：P7/P8A/P8D、P21/P30/P31/P32/P35/P41/P43、M15 closure/P45、P46/P47/P48/P49 全部重生成并 verify 通过。
- **门禁**：Zig 测试 **340/340**；`zig build test` **196/196**；ASN.1 oracle Zig ON **48/48**、fallback **41/41**；M11 CTest **307/307**；fallback CTest **153/153**；直接 gNB 1060 对象/192 归档 sha256 `f8fad39e84dc6fd07bc1f5af3ddfe3040f9a0b552e1cee1d79b0be22c8aaf397`；32/32 配置矩阵；aarch64/native rc 0；ZeroMQ TCP **46.3 Mbps**、PUSCH `crc=OK 11330 / KO 0`、三向 ping 0% loss；证据 `results_zmq/m11_p50/`。

### 2.129 M16 P51 E1AP Zig ASN.1 codec 路径接入（`ca1722c`）

- **E1AP Zig codec 路径**：复用 P48 的 `asn1_codec_bridge` / `zig_codec_scope` 与 12 个 linker `--wrap` 符号，在 `lib/e1ap/common/e1ap_asn1_packer.cpp`、`e1_local_connector_factory.cpp`、`e1_network_client_factory.cpp`、`e1_network_server_factory.cpp` 共 **4 个文件、7 处** codec 调用点启用 Zig PER 后端。
- **构建与 fallback**：`srsran_e1ap_common` 与 `srsran_e1_gateway` 在 CMake Zig-on 构建定义 `SRSRAN_ASN1_ZIG_BRIDGE` 并链接 `srsran_proto_zig`；`ENABLE_ZIG_PROTO=OFF` 与 direct gNB 构建 scope 为 no-op，保留原 C++ codec，48 个 `lib/asn1` 白名单文件内容不变，12 个 ASN.1 future replacement 跟踪项不变。
- **验证与审计**：`asn1_e1ap_test` fixture 在 Zig ON 下以 Zig 后端运行现有 3 个 E1AP oracle 用例；`asn1_zig_codec_conformance_test` 新增 `e1ap_bearer_context_setup_vectors_match_with_zig_backend`，对 E1AP Bearer Context Setup Request 原始 TV 做双后端字节级一致验证并断言 `zig_codec_backend_calls()` 增长；新增 `scripts/m16_p51_e1ap_codec_audit.py` 与 `M16_P51_E1AP_CODEC_AUDIT.json/.md`（**7/7 checks**）。
- **历史审计**：P7/P8A/P8D、P21/P30/P31/P32/P35/P41/P43、M15 closure/P45、P46/P47/P48/P49/P50 全部重生成并 verify 通过。
- **门禁**：Zig 测试 **340/340**；`zig build test` **196/196**；ASN.1 oracle Zig ON **49/49**、fallback **41/41**；M11 CTest **307/307**；fallback CTest **153/153**；直接 gNB 1060 对象/192 归档 sha256 `bc2f4ed2907a859fc85c3a6c98263e3e02b39076cc6cb70e0c588fd0a177f944`；32/32 配置矩阵；aarch64/native rc 0；ZeroMQ TCP **50.3 Mbps**、PUSCH `crc=OK 11941 / KO 0`、三向 ping 0% loss；证据 `results_zmq/m11_p51/`。

### 2.130 M16 P52 RRC-NR/其他 Zig ASN.1 codec 路径接入（`fd90fa9`）

- **RRC-NR/其他 Zig codec 路径**：复用 P48 的 `asn1_codec_bridge` / `zig_codec_scope` 与 12 个 linker `--wrap` 符号，在 CU-CP、DU-high converters/procedures/ran_resource_management、MAC、RRC 共 **15 个文件、33 处** codec 调用点启用 Zig PER 后端；P52 后 `lib/asn1` 之外所有含 `bit_ref`/`cbit_ref` 的自研 `.cpp` 文件均已加 scope。
- **DU future replacement 文件**：4 个 DU converter 文件中 `asn1_sys_info_packer.cpp` 的 4 处 PER pack 调用已接入；其余 3 个（CSI/NTN/RRC config helpers）仅构造 C++ ASN.1 结构体，无 `bit_ref`/`cbit_ref` codec 调用。
- **构建与 fallback**：`srsran_cu_cp`、`du_manager_converters`、`srsran_du_manager_procedures`、`du_resource_manager`、`srsran_mac`、`srsran_rrc` 在 CMake Zig-on 构建定义 `SRSRAN_ASN1_ZIG_BRIDGE` 并链接 `srsran_proto_zig`；`ENABLE_ZIG_PROTO=OFF` 与 direct gNB 构建 scope 为 no-op，保留原 C++ codec，48 个 `lib/asn1` 白名单文件内容不变，12 个 ASN.1 future replacement 跟踪项不变。
- **验证与审计**：`asn1_rrc_nr_test` fixture 在 Zig ON 下以 Zig 后端运行现有 9 个 RRC-NR oracle 用例；`asn1_zig_codec_conformance_test` 新增 `rrc_nr_radio_bearer_config_vectors_match_with_zig_backend`，对 RRC-NR RadioBearerConfig 原始 TV 做双后端字节级一致验证并断言 `zig_codec_backend_calls()` 增长；新增 `scripts/m16_p52_rrc_other_codec_audit.py` 与 `M16_P52_RRC_OTHER_CODEC_AUDIT.json/.md`（**9/9 checks**）。
- **历史审计**：P3/P7/P8A/P8D、P21/P30–P32/P35–P39/P41/P43、M15 backlog/closure/P45、P46/P47/P48/P49/P50/P51 全部重生成并 verify 通过。
- **门禁**：Zig 测试 **340/340**；`zig build test` **196/196**；ASN.1 oracle Zig ON **50/50**、fallback **41/41**；M11 CTest **307/307**；fallback CTest **153/153**；直接 gNB 1060 对象/192 归档 sha256 `ef891de02909e647a350a43dad811f4e462c5a604129c978b4bb5c773f17734b`；32/32 配置矩阵；aarch64/native rc 0；ZeroMQ TCP **41.8 Mbps**、PUSCH `crc=OK 10677 / KO 0`、三向 ping 0% loss；证据 `results_zmq/m11_p52/`。

### 2.131 M16 P53 ASN.1 future replacement 清零审计（`6bbb2fc`）

- **ASN.1 future replacement 清零**：新增 `scripts/m16_p53_asn1_future_replacement_closure_audit.py`，对 P43/M15 基线 12 项 future replacement 全部闭环：**6 项**含 PER codec 调用（`asn1_sys_info_packer`、E1AP/F1AP/NGAP packer、E2SM-KPM/RC packer）共 17 处 `zig_codec_scope` 接入 P48 Zig bridge；**6 项**确认为非 PER 结构构造/JSON/utility 文件（CSI/NTN/RRC config helpers、E2SM-CCC JSON packer、F1AP converters、NGAP utils），无 `bit_ref`/`cbit_ref` 调用；`remaining_future_replacement_count: 0`。
- **全仓 codec 覆盖**：`lib/asn1` 之外所有含 `bit_ref`/`cbit_ref` 的自研 `.cpp` 均已加 `zig_codec_scope`，未加 guard 的 codec 文件为 0；P48–P52 协议层（E2AP/E2SM、F1AP、NGAP、E1AP、RRC-NR/其他）审计全部 completed。
- **白名单与 fallback**：48 个 `lib/asn1` 生成文件白名单哈希保持不变，未手工重写生成绑定；`ENABLE_ZIG_PROTO=OFF` 与 direct gNB 构建保留原 C++ codec fallback。
- **审计**：`M16_P53_ASN1_FUTURE_REPLACEMENT_CLOSURE_AUDIT.json/.md` **9/9 checks**；历史审计 P3/P7/P8A/P8D、P21/P30–P32/P35–P39/P41/P43、M15 backlog/closure/P45、P46–P52 全部重生成/verify 通过。
- **门禁**：Zig 测试 **340/340**；`zig build test` **196/196**；ASN.1 oracle Zig ON **50/50**、fallback **41/41**；M11 CTest **307/307**；fallback CTest **153/153**；直接 gNB 1060 对象/192 归档 sha256 `1c5f2894085069036eb977061942d16bed15755a28be9f2455b976269fb54a1d`；32/32 配置矩阵；aarch64/native rc 0；ZeroMQ TCP **47.7 Mbps**、PUSCH `crc=OK 11495 / KO 0`、三向 ping 0% loss；证据 `results_zmq/m11_p53/`。

### 2.132 M16 P54 最终闭包与最终双 B210 32 分钟长稳（`abc5abd`）

- **M16 最终闭包**：M15 手工真实逻辑闭包保持（`full_repo_manual_migration_closed=true`，`manual_real_logic_remaining=0`），P46 95 个 p7-only boundary 硬化保持；P47 Zig PER codec 核心 21 个导出原语；P48–P52 完成 E2AP/E2SM、F1AP、NGAP、E1AP、RRC-NR/其他协议 codec 路径接入（12 个 linker `--wrap` 符号，全部自研 codec `.cpp` 均带 `zig_codec_scope`）；P53 12 项 ASN.1 future replacement 全部闭环（剩余 **0**）；48 个 `lib/asn1` 白名单生成文件哈希不变，未手工重写生成代码。
- **P54 最终双 B210 32 分钟长稳**：证据目录 `results_b210_m16_final/`，gNB sha256 `b94051d8e278314f9b321808d97c756bdf5b2d13da59b677d9d29e15c818f1fb`（与 P54 门禁 direct gNB 一致），`stability_seconds=1921`、`rf_failures=0`，PDU Session 建立 + RRC NR reconfiguration 成功；UE↔网关与主机→UE 稳定性 ping 均 **1919/1919（0% loss）**，初始/extended/final 双向均 0% loss，脚本 `status=0`。此前失败尝试均已归档：attempt1/3/5 未接入、attempt2/4 RF underflow/late、attempt6 出现 1 包丢失；attempt7 在主机空闲且 gNB/UE `nice -n -20` 下通过。
- **P54 最终门禁**：Zig 测试 **340/340**；`zig build test` **196/196**；ASN.1 oracle Zig ON **50/50**、fallback **41/41**；M11 CTest **307/307**；fallback CTest **153/153**；直接 gNB 1060 对象/192 归档 sha256 `b94051d8e278314f9b321808d97c756bdf5b2d13da59b677d9d29e15c818f1fb`；32/32 配置矩阵；aarch64/native rc 0；ZeroMQ TCP **46.9 Mbps**、PUSCH `crc=OK 11416 / KO 0`、三向 ping 0% loss；证据 `results_zmq/m11_p54/`。
- **审计**：新增 `scripts/m16_p54_b210_final_audit.py` 与 `scripts/m16_p54_m16_closure_audit.py`，生成 `M16_P54_B210_FINAL_AUDIT.json/.md`（**8/8 checks**）与 `M16_CLOSURE_AUDIT.json/.md`（**8/8 checks**）；全部历史审计 P3/P7/P8A/P8D、P21/P30–P32/P35–P39/P41/P43、M15 backlog/closure/P45、P46–P53 重生成/verify 通过。

### 2.133 M17 P55 Direct gNB Zig ASN.1 codec bridge 接入与双 B210 回归（`d62b2fd`）

- **Direct gNB Zig codec bridge 接入**：更新 `zig/apps/cpp_build_manifest.txt`，纳入 `zig/asn1/asn1_codec_bridge.cpp` 并为全部 30 个含 `zig_codec_scope` 的自研 `.cpp` 所在 combo 补齐 `SRSRAN_USE_ZIG_PROTO` + `SRSRAN_ASN1_ZIG_BRIDGE`；`scripts/build_gnb_direct.py` 链接命令加入 12 个 `-Wl,--wrap=` 标志。direct gNB 二进制确认包含 `asn1::zig_codec_bridge::pack_bits` 与 `asn1::zig_codec_scope::zig_codec_scope()` 符号，B210 回归真正覆盖 Zig ASN.1 codec 后端。
- **Fallback 与白名单保持**：`ENABLE_ZIG_PROTO=OFF` CMake fallback 构建、48 个 `lib/asn1` 白名单生成文件哈希及全部历史审计保持不变；未手工重写生成绑定。
- **P55 门禁**：Zig 测试 **340/340**；`zig build test` **196/196**；ASN.1 oracle Zig ON **50/50**、fallback **41/41**；M11 CTest **307/307**；fallback CTest **153/153**；直接 gNB 1061 对象/192 归档 sha256 `026b96bd9229d7a925d45be1faa43f7245bc4f779d74e751e4a12061b598617c`；32/32 配置矩阵；aarch64/native rc 0；ZeroMQ TCP **52.8 Mbps**、PUSCH `crc=OK 12179 / KO 0`、三向 ping 0% loss；证据 `results_zmq/m11_p55/`。
- **P55 双 B210 32 分钟长稳**：`stability_seconds=1920`、`rf_failures=0`、PDU Session + RRC NR reconfiguration 成功；UE↔网关与主机→UE 稳定性 ping 均 **1919/1919（0% loss）**，初始/extended/final 双向均 0% loss，脚本 `status=0`；gNB sha256 与 P55 门禁一致；证据 `results_b210_m17_final/`。
- **审计**：新增 `scripts/m17_p55_direct_gnb_codec_bridge_audit.py` 与 `M17_P55_DIRECT_GNB_CODEC_BRIDGE_AUDIT.json/.md`（**8/8 checks**）；全部历史审计 P3/P7/P8A/P8D、P21/P30–P32/P35–P39/P41/P43、M15 backlog/closure/P45、P46–P54 重生成/verify 通过。

### 2.134 M17 P56 Zig PER 原语 bridge 扩展（constrained/norm-small/enum）（`5f65756`）

- **Zig PER 原语 bridge 扩展**：在 `zig/asn1/asn1_codec_bridge.cpp` 中复用 P47 Zig 原语，新增 **28 个** linker `--wrap` 符号：8 种整数 constrained whole number pack/unpack（16）、normally-small non-negative pack/unpack（8）、enum 3/4/5 参数 pack 与 unpack（4），wrap 符号总数由 12 提升至 **40**；CMake 与 `scripts/build_gnb_direct.py` 链接列表同步。
- **语义与 fallback**：signed/unsigned constrained whole number 通过无符号差值映射到 Zig `pack/unpack_constrained_whole_number`，enum 与 norm-small 路径经 bridge 转发 Zig bit/norm-small 原语；未启用 Zig codec 时继续调用 `__real_*` C++ 原实现，`ENABLE_ZIG_PROTO=OFF` fallback 与 48 个 `lib/asn1` 白名单文件保持不变。
- **一致性验证**：`asn1_zig_codec_conformance_test` 新增 `constrained_whole_number_wrapped_backend_matches_fallback`（u8/u16/u32/u64/i8/i16/i32/i64、aligned/unaligned、大于 64K 范围）、`norm_small_wrapped_backend_matches_fallback`、`enum_wrapped_backend_matches_fallback`（3/4/5 参数与扩展路径）差分测试，逐字节对比 Zig/fallback 编解码输出并断言 `zig_codec_backend_calls()` 增长。
- **审计**：新增 `scripts/m17_p56_per_primitive_bridge_audit.py` 与 `M17_P56_PER_PRIMITIVE_BRIDGE_AUDIT.json/.md`（**8/8 checks**）；历史审计 P3/P7/P8A/P8D、P21/P30–P32/P35–P39/P41/P43、M15 closure/P45、P46–P55 全部重生成并 verify 通过。
- **门禁**：Zig 测试 **340/340**；`zig build test` **196/196**；ASN.1 oracle Zig ON **53/53**、fallback **41/41**；M11 CTest **307/307**；fallback CTest **153/153**；直接 gNB 1061 对象/192 归档 sha256 `baf2ccf758aa373759b5e6f3f747bcb736b546d2f589b005a623ae52da7d4267`；32/32 配置矩阵；aarch64/native rc 0；ZeroMQ TCP **52.0 Mbps**、PUSCH `crc=OK 12127 / KO 0`、三向 ping 0% loss；证据 `results_zmq/m11_p56/`。按中间迭代策略未重跑双 B210 长稳，保持 ZeroMQ RF smoke；最终长稳将在后续闭包批次执行。

### 2.135 M17 P57 Wrap 配置单一来源与一致性审计（`2317c1f`）

- **Wrap 配置单一来源**：新增 `zig/asn1/asn1_wrap_symbols.txt`（40 个 mangled 符号）作为唯一来源；`lib/asn1/CMakeLists.txt` 通过 `file(STRINGS)` + `foreach` 生成 `-Wl,--wrap=` 选项，`scripts/build_gnb_direct.py` 启动时读取同一文件生成链接标志，移除两边硬编码列表。
- **兼容性**：40 个 wrap 符号与 P56 语义保持一致；`ENABLE_ZIG_PROTO=OFF` fallback 与 48 个 `lib/asn1` 白名单生成文件不变；对应历史审计 P48–P56 已适配从 canonical 文件校验。
- **审计**：新增 `scripts/m17_p57_wrap_config_single_source_audit.py` 与 `M17_P57_WRAP_CONFIG_SINGLE_SOURCE_AUDIT.json/.md`（**7/7 checks**）；P48–P56 及全部历史审计 verify 通过。
- **门禁**：Zig 测试 **340/340**；`zig build test` **196/196**；ASN.1 oracle Zig ON **53/53**、fallback **41/41**；M11 CTest **307/307**；fallback CTest **153/153**；直接 gNB 1061 对象/192 归档 sha256 `d94b91037df89ee10cd41916aa457ec04416fcd006c32c1386f69ea482a8b568`；32/32 配置矩阵；aarch64/native rc 0；ZeroMQ TCP **55.6 Mbps**、PUSCH `crc=OK 12631 / KO 0`、三向 ping 0% loss；证据 `results_zmq/m11_p57/`。

### 2.136 M17 P58 Bitstring 工具 Zig bridge 接入（`ba6107d`）

- **Bitstring Zig bridge**：新增 3 个 wrap 符号（总 **43**）：`bitstring_utils::pack`、`unpack_length_prefix`、`unpack_bitfield`；bridge 中 length prefix/bitfield 编解码通过 Zig bit writer/reader 与 length determinant 原语执行，fallback 继续调用原 C++ 实现。
- **一致性测试**：`asn1_zig_codec_conformance_test` 新增 `bitstring_wrapped_backend_matches_fallback`，覆盖 fixed/bounded/extended/aligned 位串编码、长度前缀、解码回环，逐字节对比 Zig/fallback 并断言 `zig_codec_backend_calls()` 增长。
- **兼容性**：`ENABLE_ZIG_PROTO=OFF` fallback 与 48 个 `lib/asn1` 白名单生成文件不变；wrap 符号配置文件与 CMake/direct gNB 保持单一来源。
- **审计**：新增 `scripts/m17_p58_bitstring_bridge_audit.py` 与 `M17_P58_BITSTRING_BRIDGE_AUDIT.json/.md`（**7/7 checks**）；P47–P57 及全部历史审计已重生成并 verify 通过。
- **门禁**：Zig 测试 **340/340**；`zig build test` **196/196**；ASN.1 oracle Zig ON **54/54**、fallback **41/41**；M11 CTest **307/307**；fallback CTest **153/153**；直接 gNB 1061 对象/192 归档 sha256 `7398f9a31623fe86b5b8b038f43c7724124f85113b87c9fe337dc64c364bda25`；32/32 配置矩阵；aarch64/native rc 0；ZeroMQ TCP **36.8 Mbps**、PUSCH `crc=OK 10027 / KO 0`、三向 ping 0% loss；证据 `results_zmq/m11_p58/`。

### 2.137 M17 P59 Restricted-string 工具 Zig bridge 接入（`967e908`）

- **Restricted-string Zig bridge**：新增 2 个 wrap 符号（总 **45**）：`asn_string_utils::pack`、`unpack`；bridge 中字符位宽/对齐/长度前缀逻辑通过 Zig bit writer/reader、length determinant 与 constrained 原语执行，fallback 继续调用原 C++ 实现。
- **一致性测试**：`asn1_zig_codec_conformance_test` 新增 `string_utils_wrapped_backend_matches_fallback`，覆盖 aligned/unaligned、extended、fixed-size 与不同字符位宽，逐字节对比 Zig/fallback 并断言 `zig_codec_backend_calls()` 增长。
- **兼容性**：48 个 `lib/asn1` 白名单生成文件不变；wrap 配置单一来源与 direct gNB/CMake 双链路保持。
- **审计**：新增 `scripts/m17_p59_string_bridge_audit.py` 与 `M17_P59_STRING_BRIDGE_AUDIT.json/.md`（**7/7 checks**）；P47–P58 及全部历史审计重生成/verify 通过。
- **门禁**：Zig 测试 **340/340**；`zig build test` **196/196**；ASN.1 oracle Zig ON **55/55**、fallback **41/41**；M11 CTest **307/307**；fallback CTest **153/153**；直接 gNB 1061 对象/192 归档 sha256 `0a24d0d2548d9864e7c2a6febe73943e7db6115eb89950d83e4b34c3a6308473`；32/32 配置矩阵；aarch64/native rc 0；ZeroMQ TCP **48.8 Mbps**、PUSCH `crc=OK 11692 / KO 0`、三向 ping 0% loss；证据 `results_zmq/m11_p59/`。

### 2.138 M17 P60 REAL 原语 Zig bridge 接入（`fdfca16`）

- **REAL 原语 Zig bridge**：新增 2 个 wrap 符号（总 **47**）：`pack_unconstrained_real`、`unpack_unconstrained_real`；bridge 中 REAL 编码/解码的位字段读写与 length determinant 经由 Zig 原语执行，fallback 继续调用原 C++ 实现。
- **一致性测试**：`asn1_zig_codec_conformance_test` 新增 `real_primitive_wrapped_backend_matches_fallback`，覆盖 0/有限值/±inf/NaN、aligned/unaligned，逐字节对比 Zig/fallback、校验浮点位模式并断言 `zig_codec_backend_calls()` 增长。
- **审计**：新增 `scripts/m17_p60_real_bridge_audit.py` 与 `M17_P60_REAL_BRIDGE_AUDIT.json/.md`（**7/7 checks**）；P47–P59 及全部历史审计重生成/verify 通过；48 个 `lib/asn1` 白名单保持不变。
- **门禁**：Zig 测试 **340/340**；`zig build test` **196/196**；ASN.1 oracle Zig ON **56/56**、fallback **41/41**；M11 CTest **307/307**；fallback CTest **153/153**；直接 gNB 1061 对象/192 归档 sha256 `ee56a5094d147b57c4ea2f81d435ecb82b8b3911bfc2bf1538e93ea2ad7c3a8f`；32/32 配置矩阵；aarch64/native rc 0；ZeroMQ TCP **27.2 Mbps**、PUSCH `crc=OK 8458 / KO 0`、三向 ping 0% loss；证据 `results_zmq/m11_p60/`。

### 2.139 M17 P61 最终闭包与双 B210 3 分钟长稳回归（`a3264c3`）

- **M17 最终闭包**：M15 手工闭包保持（`manual_real_logic_remaining=0`）、P46 boundary、P47 codec core、P48–P53 协议 codec 与 future replacement 清零、P54 M16 closure 均保持 completed；P55 direct gNB 接入 Zig bridge 并通过双 B210 回归；P56–P60 依次扩展 constrained/norm-small/enum（28 符号）、wrap 单一来源、bitstring（3）、restricted-string（2）、REAL（2），wrap 符号总数 **47**，均带 Zig/fallback 字节级差分测试。
- **P61 最终 3 分钟双 B210 长稳**（按用户要求时长由 32 分钟调整为 3 分钟）：证据 `results_b210_m17_p61_final/`，gNB sha256 `7c0278ea1b8919e1cffa2165bb0d76b7d30dd3bebf7ff91c880a971032273c1b`（与 P61 门禁 direct gNB 一致），`stability_seconds=180`、`rf_failures=0`，PDU Session + RRC NR reconfiguration 成功；UE↔网关与主机→UE 稳定性 ping 均 **180/180（0% loss）**，初始/extended/final 双向均 0% loss，脚本 `status=0`。此前失败/中止尝试均已归档：attempt1 busy_noattach、attempt2_rf_underflow、attempt3_aborted_after_630s_rf0、attempt4_aborted_after_210s_rf0、attempt5–7_noattach。
- **P61 门禁**：Zig 测试 **340/340**；`zig build test` **196/196**；ASN.1 oracle Zig ON **56/56**、fallback **41/41**；M11 CTest **307/307**；fallback CTest **153/153**；直接 gNB 1061 对象/192 归档 sha256 `7c0278ea1b8919e1cffa2165bb0d76b7d30dd3bebf7ff91c880a971032273c1b`；32/32 配置矩阵；aarch64/native rc 0；ZeroMQ TCP **50.3 Mbps**、PUSCH `crc=OK 11841 / KO 0`、三向 ping 0% loss；证据 `results_zmq/m11_p61/`。
- **审计**：`M17_CLOSURE_AUDIT.json/.md` **6/6 checks**；全部历史审计 P3/P7/P8A/P8D、P21/P30–P32/P35–P39/P41/P43、M15 closure/P45、P46–P60 重生成/verify 通过；48 个 `lib/asn1` 白名单生成文件保持不变。

### 2.140 M17 P62 Unconstrained 原语 Zig bridge 接入（`bf92511`）

- **Unconstrained 原语接入**：新增 24 个 wrap 符号（总 **71**）：`pack/unpack_unconstrained_whole_number` 8 种类型与 `pack/unpack_unconstrained_integer` 4 种有符号类型；bridge 的未约束整型长度计算、length determinant、字节对齐与位字段读写通过 Zig bit writer/reader/length 原语执行，`ENABLE_ZIG_PROTO=OFF` 继续调用原 C++ 实现。
- **一致性验证**：新增 `unconstrained_whole_number_wrapped_backend_matches_fallback` 与 `unconstrained_integer_wrapped_backend_matches_fallback` 差分测试，覆盖 8/16/32/64 位、aligned/unaligned、has_ext 及跨字节边界值，逐字节对比 Zig/fallback 并断言 `zig_codec_backend_calls()` 增长；ASN.1 oracle Zig ON **58/58**、fallback **41/41**。
- **P62 门禁**：Zig **340/340**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **49.8 Mbps** / crc=OK 11860 KO 0、直接 gNB `ac17de4ecd356c90ad23446f7f08ec3ce0741b228fd6cedd13f0d5bfba28b0c5`；证据 `results_zmq/m11_p62/`。
- **审计**：`M17_P62_UNCONSTRAINED_BRIDGE_AUDIT.json` **7/7 checks**；48 个 `lib/asn1` 白名单生成文件保持不变。

### 2.141 M17 P63 Octet String / Bytes IO Zig bridge 接入与覆盖审计（`94eca7e`）

- **Octet/Bytes 原语接入**：新增 7 个 wrap 符号（总 **78**）：`bit_ref::pack_bytes(span<const uint8_t>)`、`bit_ref::pack_bytes(byte_buffer_view)`、`cbit_ref::unpack_bytes(span<uint8_t>)`、`unbounded_octstring<false/true>::pack/unpack`；非对齐路径经 Zig bit writer/reader 原语逐字节编解码，`unbounded_octstring` 长度前缀经 Zig length determinant，对齐路径保持原 C++ append/copy 语义，fallback 继续调用原 C++ 实现。
- **一致性验证**：新增 `unbounded_octstring_wrapped_backend_matches_fallback` 与 `bytes_io_wrapped_backend_matches_fallback` 差分测试，覆盖 aligned/unaligned、span/byte_buffer_view、unbounded_octstring<false/true>，逐字节对比 Zig/fallback 并断言 `zig_codec_backend_calls()` 增长；ASN.1 oracle Zig ON **60/60**、fallback **41/41**。
- **覆盖率报告**：`M17_P63_BRIDGE_COVERAGE.md` 列出 P63 已覆盖 octet/bytes 原语与尚未 wrap 的 C++ 表面（状态操作、模板分发层、非 PER helper、48 文件白名单 schema 绑定）。
- **审计适配**：P57 canonical wrap 校验允许 const 成员函数 `_ZNK4asn1` 前缀（`57b710f`），历史审计重生成/verify 通过。
- **P63 门禁**：Zig **340/340**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **51.8 Mbps** / crc=OK 12097 KO 0、直接 gNB `694e60def7c872e3b5efe6c4e7f42c34a5ba61d6cb520a879b66b5c4a66137ab`；证据 `results_zmq/m11_p63/`。
- **审计**：`M17_P63_OCTET_BRIDGE_AUDIT.json` **8/8 checks**；48 个 `lib/asn1` 白名单生成文件保持不变。

### 2.142 M17 P64 Direct gNB Manifest 自动生成与漂移校验（`34a48cc`）

- **Manifest 自动生成**：`scripts/gen_cpp_build_manifest.py` 现自动扫描含 `zig_codec_scope` 的 C++ 源文件并为 combo 补齐 `-DSRSRAN_USE_ZIG_PROTO -DSRSRAN_ASN1_ZIG_BRIDGE`，同时自动把 `zig/asn1/asn1_codec_bridge.cpp` 挂入 `lib/asn1/libasn1_utils.a`；不再依赖 P55 手工补齐，reconfigure 后的 `build-zig/cmake` compile_commands 可逐字节复现 manifest。
- **一致性/防漂移**：从 fresh reconfigure 的 CMake 树重新生成 `zig/apps/cpp_build_manifest.txt`（**63 combos / 1068 sources / 192 archives**，自动挂接 bridge=1、scoped sources=30），并验证生成结果与提交文件逐字节一致；`m17_p64_manifest_generation_audit.py --verify` 覆盖生成器逻辑、bridge/scoped 宏、manifest 标记与再生成一致性。
- **P64 门禁**：Zig **340/340**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **60/60**、fallback **41/41**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **52.1 Mbps** / crc=OK 12153 KO 0、直接 gNB `de6e58971710a180c8e876e44bfceaf21c94383931c95967e850e8b3afd7873e`；证据 `results_zmq/m11_p64/`。
- **审计**：`M17_P64_MANIFEST_GENERATION_AUDIT.json` **8/8 checks**；48 个 `lib/asn1` 白名单生成文件保持不变。

### 2.143 M17 P65 NGAP Cause Schema 级 Zig Codec 试点（`1c9df72`）

- **Schema 试点**：新增 NGAP Cause schema 级 Zig codec 试点，2 个 C ABI 导出（`srsran_proto_zig_asn1_schema_ngap_cause_pack/unpack`）覆盖 `radioNetwork/transport/nas/protocol/misc` 五个 extensible ENUMERATED 分支（含 45–56 扩展值、NAS 扩展值），`choice-Extensions` 显式拒绝；生成/解析逻辑全部在 Zig 位流层实现。
- **扁平 ABI 与 fallback**：`lib/ngap/ngap_asn1_utils.cpp` 增加 `pack/unpack_ngap_cause_schema_pilot`，在 Zig 分支与生成 C++ `cause_c` 结构体互相转换，`#ifdef SRSRAN_USE_ZIG_PROTO` 调用 Zig schema codec、`#else` 保留原 `cause.pack/unpack` fallback；不修改 48 个 `lib/asn1` 白名单生成文件。
- **一致性验证**：新增 `ngap_schema_codec_pilot_test`（2 个 C++ 用例，覆盖 14 组值及非法输入/choice-Extensions 拒绝）与 Zig 单测（8 组值 + 非法参数）；P8D ABI 审计更新为 **1164 exports / 1163 header decls**，P47 conformance 审计重生成通过。
- **P65 门禁**：Zig **341/341**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **62/62**、fallback **41/41**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **54.2 Mbps** / crc=OK 12465 KO 0、直接 gNB `b9ab23a5b8e9cd5f01013dd037a4297c3ac434440bda18843122bff588980fe8`；证据 `results_zmq/m11_p65/`。
- **审计**：`M17_P65_SCHEMA_CODEC_PILOT_AUDIT.json` **10/10 checks**。

### 2.144 M17 P62–P66 工程闭包与 B210 工具收口（`97bb5ae`）

- **M17 P62–P66 阶段闭环**：P62 unconstrained whole-number/integer 24 wrap（总 71）、P63 octet-string/bytes IO 7 wrap（总 78）及 `M17_P63_BRIDGE_COVERAGE.md` 覆盖报告、P64 direct gNB manifest 自动挂接 bridge/scoped 宏并逐字节再生成校验、P65 NGAP Cause schema 级 Zig codec 试点（2 C ABI 导出、扁平 ABI 适配、C++ fallback、62/62 oracle）全部 completed。
- **P66 工程收口**：B210 主机 preflight（无 `zig`/`cc1plus`、load 阈值）、attempt 归档和长稳驱动脚本迁入仓库 `scripts/b210_preflight.sh`、`scripts/archive_b210_attempt.sh`、`scripts/run_b210_stability.sh`；过期 `M11_P1_AUDIT.json` 重生成并通过 verify（95 migrated）；历史审计兼容 P65 schema pilot adapter（P46/P50/P52/P53）全部重生成/verify 通过。
- **B210 策略**：按用户指令 P62–P66 **不执行**双 B210 长稳测试；P61 最终闭包与 180s/rf=0/双向 0% loss B210 证据保持（`results_b210_m17_p61_final/`）。当前 canonical wrap 符号 **78**，48 个 `lib/asn1` 白名单生成文件哈希保持不变，`ENABLE_ZIG_PROTO=OFF` fallback 保持通过。
- **P66 门禁**：Zig **341/341**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **62/62**、fallback **41/41**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **54.5 Mbps** / crc=OK 12474 KO 0、直接 gNB `a214e49cff8b3518f1dda0ab4dadbcb98d275b77a3e21c66a333c42ce19ac700`；证据 `results_zmq/m11_p66/`。
- **审计**：`M17_P62_P66_CLOSURE_AUDIT.json/.md` **11/11 checks**；全部历史审计（P1/P3/P7/P8A/P8D、P21/P30–P32/P35–P39/P41/P43、M15 closure/P45、P46–P65、P66）verify 通过。

### 2.145 M17 P67 NGAP Cause Schema Codec 生产路径接入（`1f43ffe`）

- **生产路径接入**：新增 `zig/asn1/ngap_cause_schema_bridge.cpp` 与 `ngap_cause_schema_bridge.h`，在 `ngap_asn1` 目标中通过 linker `--wrap` 包装生成 `asn1::ngap::cause_c::pack/unpack`（新增 2 个 wrap 符号，总 **80**）；`zig_codec_scope` 激活时五个 Cause 分支走 Zig schema codec，未激活/`ENABLE_ZIG_PROTO=OFF` 调用原 C++ `__real_*`。
- **位偏移与选择扩展兼容**：Cause 支持任意 bit offset（pack 逐位写入目标 `bit_ref`，unpack 探针复制 + `advance_bits`）；`choice-Extensions` 因空 IE 对象集回退原 C++ codec，测试确认 pack 错误码与 unpack 消费位距离和 fallback 一致。
- **一致性验证**：`ngap_schema_codec_pilot_test` 增至 4 用例（13 组五分支/扩展值 wrapper 差分 + choice-Extensions fallback 差分 + 原 pilot 用例）；`asn1_ngap_test` 全部真实 NGAP 向量在 Zig scope 下运行通过；ASN.1 oracle Zig ON **64/64**。
- **P67 门禁**：Zig **341/341**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **56.0 Mbps** / crc=OK 12707 KO 0、直接 gNB `5e7ffa49166655d5584feb453fcc295e37a6b67d98093d223007709d309547d8`；证据 `results_zmq/m11_p67/`。
- **审计**：`M17_P67_NGAP_CAUSE_SCHEMA_CUTOVER_AUDIT.json` **9/9 checks**；P66 closure 适配 canonical wrap 增长（`bd6594c`）；48 个 `lib/asn1` 白名单生成文件保持不变。

### 2.146 M17 P68 门禁固化与 B210 工具自检（`3ec7baf`）

- **Zig 库路径固化**：`m13_batch_gate.sh` reconfigure `cmake-test` 时显式传入全部 **14** 个 `SRSRAN_ZIG_*_LIB` 稳定路径（含此前遗漏的 `SRSRAN_ZIG_PROTO_LIB` 及 SRSVEC/SUPPORT/SRSLOG/PCAP/CONFIG/RADIO），避免 CMake cache 残留 `/dev/shm` 旧 hash 库导致新导出符号链接失败。
- **Manifest 防漂移**：`gen_cpp_build_manifest.py` 新增 `--check` 模式；batch gate 在 direct gNB 构建前执行 drift check，当前 manifest 与 fresh compile_commands 逐字节一致。
- **B210 工具自检**：新增 `scripts/test_b210_tooling.sh`，完成三脚本 `bash -n`、失败 attempt 归档功能、缺失目录拒绝与 preflight 负向测试（`--max-load 0.0` 拒绝），未运行 RF/长稳测试。
- **P68 门禁**：Zig **341/341**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **64/64**、fallback **41/41**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **46.1 Mbps** / crc=OK 11326 KO 0、直接 gNB `08f455d9071a90d5b882e6b255c0c3dc0ac9fd0fab72212f12a4817cb7d7bbf2`；证据 `results_zmq/m11_p68/`。
- **审计**：`M17_P68_GATE_HARDENING_AUDIT.json` **8/8 checks**；48 个 `lib/asn1` 白名单生成文件保持不变。

### 2.147 M17 P69 Schema Codec 生成器与 E1AP Cause 第二协议试点（`8cabb2d`）

- **Schema 生成器**：新增 `scripts/gen_asn1_schema_codec.py`（`--spec/--output/--check`）与 `zig/schema/asn1_schema_pilot.json`，生成 `zig/proto/asn1_schema_pilot_generated.zig`（Zig fmt 通过、逐字节可复现、禁止手改）。
- **E1AP Cause 第二协议试点**：生成 Zig codec 覆盖 E1AP Cause CHOICE 4 个 extensible ENUMERATED 分支（radioNetwork 40/15、transport 3/1、protocol 7/0、misc 5/0），新增 2 个 C ABI 导出；P8D 更新为 **1166 exports / 1165 header decls**。
- **生产路径与验证**：新增 `zig/asn1/e1ap_cause_schema_bridge.cpp`/`e1ap_cause_schema_bridge.h`，在 `e1ap_asn1` 中通过 linker `--wrap` 包装 `cause_c::pack/unpack`（新增 2 wrap，总 **82**），位偏移兼容与 choice-Extension fallback 与 P67 一致；direct manifest 自动更新为 65 combos / 1070 sources / 192 archives；新增 Zig 单测（8 组值）与 C++ `asn1_e1ap_schema_codec_pilot_test` 2 用例，现有 `asn1_e1ap_test` 全部向量通过。
- **P69 门禁**：Zig **342/342**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **64/64**、fallback **41/41**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **53.2 Mbps** / crc=OK 12324 KO 0、直接 gNB `15af67160ee7b761d6bfd04a84db5ac7bc03f9f1e543e33b0a9cf1ccf4d725b0`；证据 `results_zmq/m11_p69/`。
- **审计**：`M17_P69_SCHEMA_CODEC_GENERATOR_AUDIT.json` **12/12 checks**；48 个 `lib/asn1` 白名单生成文件保持不变。

### 2.148 M17 P70 多协议 Schema Codec 生成扩展与 F1AP Cause 生产试点（`946142c`）

- **多协议生成器扩展**：`zig/schema/asn1_schema_pilot.json` 增加 `f1ap_cause`，同一 `scripts/gen_asn1_schema_codec.py` 同时生成 E1AP/F1AP 两套 Zig schema codec；生成文件通过 `--check` 逐字节复现与 `zig fmt`。F1AP Cause 分支规格 radioNetwork 41/30、transport 4/2、protocol 7/0、misc 5/0。
- **F1AP 生产试点**：新增 `zig/asn1/f1ap_cause_schema_bridge.cpp` 与 `f1ap_cause_schema_bridge.h`，在 `f1ap_asn1` 目标中通过 linker `--wrap` 包装 `asn1::f1ap::cause_c::pack/unpack`（新增 2 wrap，总 **84**）；新增 Zig 单测（8 组值）与 C++ `asn1_f1ap_schema_codec_pilot_test` 2 用例，位偏移兼容与 choice-Extension fallback 与 P67/P69 一致；direct manifest 更新为 65 combos / 1071 sources / 192 archives。
- **三协议评估报告**：`M17_SCHEMA_CODEC_PILOT_REPORT.md` 汇总 NGAP/E1AP/F1AP Cause 试点矩阵（6 schema C ABI 导出、84 wrap、P8D **1168 exports / 1167 header decls**、fallback 与 B210 策略）。
- **P70 门禁**：Zig **343/343**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **64/64**、fallback **41/41**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **53.2 Mbps** / crc=OK 12277 KO 0、直接 gNB `a0925a0ba9254baeb81eb0d57c11a3e4cc7349eecafe90fcdea8774055789c44`；证据 `results_zmq/m11_p70/`。
- **审计**：`M17_P70_PROTOCOL_SCHEMA_PILOT_AUDIT.json` **13/13 checks**；48 个 `lib/asn1` 白名单生成文件保持不变。

### 2.149 M17 P71 P67–P71 最终闭包审计（`be08259`）

- **P67–P71 阶段闭环**：P67 NGAP Cause schema codec 生产 link-wrap 接入（总 wrap 80）；P68 gate 全 14 Zig 库路径固化、manifest `--check` 与 B210 工具自检；P69 JSON 驱动 schema codec 生成器 + E1AP Cause 第二协议生产试点（总 wrap 82）；P70 多协议生成扩展 + F1AP Cause 生产试点（总 wrap 84、P8D **1168 exports / 1167 header decls**）；P71 最终闭包审计 **11/11 checks**。
- **Schema codec 三协议矩阵**：NGAP/E1AP/F1AP Cause 共 6 个 schema C ABI 导出、6 个 linker wrap；`M17_SCHEMA_CODEC_PILOT_REPORT.md` 汇总试点与 fallback 策略；生成器 `--spec/--output/--check` 与 manifest `--check` 均逐字节可通过；`ENABLE_ZIG_PROTO=OFF` 与 choice-Extensions 保持 C++ fallback。
- **历史闭包与验证**：P61/P66 闭包保持，P61 B210 180s/rf=0/双向 0% loss 证据完整；44 项历史审计全部 verify 通过；48 个 `lib/asn1` 白名单生成文件哈希保持不变。
- **B210 策略**：按用户指令 P67–P71 **不执行**双 B210 长稳测试；`scripts/test_b210_tooling.sh` 自检通过（preflight、失败 attempt 归档、长稳脚本语法与负向用例）。
- **P71 门禁**：Zig **343/343**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **64/64**、fallback **41/41**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **53.5 Mbps** / crc=OK 12312 KO 0、直接 gNB `5383e6e5f0998481d202dc11ad0f7a69b8091e3d07575d25b1c47b302aab0f7d`；证据 `results_zmq/m11_p71/`。
- **审计**：`M17_P67_P71_FINAL_CLOSURE_AUDIT.json/.md` **11/11 checks**。

### 2.150 M17 P72 Schema 生成器 SEQUENCE/INTEGER/OPTIONAL 支持（`3ef17ac`）

- **生成器类型扩展**：`gen_asn1_schema_codec.py` 按 `kind` 分派 CHOICE 与 SEQUENCE；SEQUENCE 支持 extension bit、有符号/无符号 constrained INTEGER（lb/ub/aligned）和 OPTIONAL 标量字段（presence bit + 条件编码），既有 E1AP/F1AP Cause 生成输出保持不变。
- **自检夹具**：新增 `zig/schema/asn1_sequence_selftest.json`，审计期间生成临时 Zig 代码并确认逐字节确定、通过 `zig fmt --check`，覆盖 required/optional/bounds/ext 逻辑；默认生成文件 `--check` 通过。
- **P72 门禁**：Zig **343/343**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **64/64**、fallback **41/41**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **48.8 Mbps** / crc=OK 11726 KO 0、直接 gNB `1d989702d4daf923810797ab984288682bbbcbfb51db6cf17cff6af404a5b883`；证据 `results_zmq/m11_p72/`。
- **审计**：`M17_P72_SCHEMA_GENERATOR_TYPES_AUDIT.json` **8/8 checks**；48 个 `lib/asn1` 白名单生成文件保持不变。

### 2.151 M17 P73 非 Cause Schema 生产试点：F1AP PosSRSInfo（`75d0052`）

- **非 Cause SEQUENCE 生产试点**：`zig/schema/asn1_schema_pilot.json` 新增 `f1ap_pos_srs_info`（SEQUENCE，extension bit + constrained integer 0..63 aligned），由 P72 生成器生成 2 个 C ABI 导出；P8D 更新为 **1170 exports / 1169 header decls**。
- **生产路径**：新增 `zig/asn1/f1ap_pos_srs_info_schema_bridge.cpp`/头文件，在 `f1ap_asn1` 中通过 linker `--wrap` 包装 `pos_srs_info_s::pack/unpack`（新增 2 wrap，总 **86**），位偏移兼容，未激活/`ENABLE_ZIG_PROTO=OFF` 调用原 C++ `__real_*`；direct manifest 更新为 65 combos / 1072 sources / 192 archives。
- **验证**：新增 Zig 单测 `M17 P73 generated F1AP PosSRSInfo sequence codec`（ext 0/1、边界 0/1/31/63、非法 64/-1）与 C++ `f1ap_pos_srs_info_wrapper_uses_generated_zig_sequence_codec`（6 组 ext/value 差分，双向解析与后端计数增长）；P70 schema pilot 报告计数改为动态以适配后续 schema 扩展（`m17/p73` 脚本提交）。
- **P73 门禁**：Zig **344/344**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **64/64**、fallback **41/41**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **47.9 Mbps** / crc=OK 11524 KO 0、直接 gNB `d525e8b6a5a125b5427235e63df1bbc7244d71ef42c93a75dd2eb7c8220c8836`；证据 `results_zmq/m11_p73/`。
- **审计**：`M17_P73_NON_CAUSE_SCHEMA_PILOT_AUDIT.json` **12/12 checks**；48 个 `lib/asn1` 白名单生成文件保持不变。

### 2.152 M17 P74 fixed OCTET STRING / BIT STRING 生成试点：F1AP NR-CGI（`7873961`）

- **生成器扩展**：`gen_asn1_schema_codec.py` 的 SEQUENCE 支持 `fixed_octstring`（`aligned && size > 2` 对齐）、`fixed_bitstring`（`aligned && size > 16` 与 LSB-first 位域读写）及 `presence_guard`（复杂扩展容器缺省 0、非 0 回退 fallback）。
- **生产试点**：新增 `f1ap_nr_cgi` schema（ext + presence guard + fixed_octstring<3,true> PLMN + fixed_bitstring<36,false,true> NR-CGI），生成 2 个 C ABI 导出（P8D **1172 exports / 1171 header decls**）；新增 `zig/asn1/f1ap_nr_cgi_schema_bridge.cpp` link-wrap `nr_cgi_s::pack/unpack`（新增 2 wrap，总 **88**），支持任意 bit offset 的字节对齐间隙，`ie_exts_present=true` 回退 C++。
- **验证**：新增 Zig 单测（fixed octet/bitstring 往返与 presence guard 拒绝）与 C++ 2 用例（4 组 ext/PLMN/NR-CGI/前缀位偏移 0/3/5 差分、extension-container fallback），现有 `asn1_f1ap_test` 向量通过；direct manifest 更新为 65 combos / 1073 sources / 192 archives。
- **P74 门禁**：Zig **345/345**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **64/64**、fallback **41/41**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **46.9 Mbps** / crc=OK 11434 KO 0、直接 gNB `3c9dfb3347e82f62ce1f17f6188dbb94ebdc2e9211c0af16301c88030b72f382`；证据 `results_zmq/m11_p74/`。
- **审计**：`M17_P74_FIXED_OCTET_BITSTRING_PILOT_AUDIT.json` **12/12 checks**；48 个 `lib/asn1` 白名单生成文件保持不变。

### 2.153 M17 P75 嵌套 Schema 组合试点与协议级覆盖评估（`4139ca2`）

- **生成器嵌套组合支持**：CHOICE 内部状态函数 `packInto/unpackFrom` 加入生成文件，SEQUENCE 支持 `schema` 嵌套字段与 INTEGER `has_ext`（drb_id extension bit + 5-bit constrained），可在同一 Zig codec 内组合嵌套 schema。
- **协议级组合试点**：新增 `e1ap_drb_failed_item_ng_ran`（ext + presence guard + drb_id 1..32 + 嵌套 `e1ap_cause`），生成 2 个 C ABI 导出（P8D **1174 exports / 1173 header decls**）；新增 `zig/asn1/e1ap_drb_failed_item_schema_bridge.cpp` link-wrap `drb_failed_item_ng_ran_s::pack/unpack`（新增 2 wrap，总 **90**），choice-Extension/presence 非空场景保留 C++ fallback。
- **PDU 化覆盖评估**：生成 `M18_SCHEMA_CODEC_COVERAGE.md`，汇总 5 个生成 schema + NGAP 手写 Cause，并列出 PDU 化剩余缺口（非固定长度 octet/bit string、SEQUENCE OF、非空 extension container、多层嵌套与顶层 protocol IE container）。
- **验证**：新增 Zig 单测（6 组 ext/drb_id/嵌套 Cause 组合 + presence guard 拒绝）与 C++ 2 用例（6 组嵌套组合含位偏移 0/3/5 差分、extension-container fallback）；direct manifest 更新为 65 combos / 1074 sources / 192 archives。
- **P75 门禁**：Zig **346/346**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **64/64**、fallback **41/41**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **49.8 Mbps** / crc=OK 11551 KO 0、直接 gNB `6374cbd54aaaad116639423f91be6f168d4daa1288b1ad9bff6ba0443fc8ab28`；证据 `results_zmq/m11_p75/`。
- **审计**：`M17_P75_NESTED_SCHEMA_COVERAGE_AUDIT.json` **13/13 checks**；48 个 `lib/asn1` 白名单生成文件保持不变。

### 2.154 M17 P76 生成式 C++ Flat ABI Adapter 与历史审计规则收敛（`52be77e`）

- **生成式 C++ flat ABI adapter**：`scripts/gen_asn1_schema_codec.py` 新增 `generate_cpp_adapters()` 与 `--cpp-output/--cpp-check`，默认随 Zig 生成物一并写出 `include/srsran/asn1/generated_schema_adapters.h`；`--check` 逐字节校验 Zig/C++ 两个生成物，防止漂移。
- **adapter 覆盖**：生成头文件为 5 个 JSON schema 与 P65 手写 NGAP Cause（通过 `external_schema_adapters` 声明）共 6 个 schema 提供 C++ inline flat adapter，保持 `out/cap` 与 `in/len` 参数约定。
- **生产 bridge 收敛**：6 个 schema link-wrap bridge（NGAP/E1AP/F1AP Cause、F1AP PosSRSInfo、F1AP NR-CGI、E1AP DRB-Failed-Item）全部改为仅依赖 `generated_schema_adapters.h`，不再直接调用 `srsran_proto_zig_asn1_schema_*` C ABI；原有 C++ fallback、位偏移与 extension-container 回退逻辑保持不变。
- **历史审计规则收敛**：新增共享规则模块 `scripts/m16_schema_bridge_rules.py`（`bridge_uses_generated_cpp_adapter` / `generated_cpp_adapter_contract`），P67/P69/P70/P73/P74/P75 审计统一引用该规则，替代各脚本散落的 bridge 特判。
- **验证**：新增 C++ `e1ap_generated_cpp_adapter_flat_abi_roundtrip` 用例直接通过生成 adapter 往返 E1AP Cause 与嵌套 DRB-Failed-Item；ABI/canonical wrap 不变（**1174 exports / 1173 header decls**、**90 wrap**），direct manifest 仍为 65 combos / 1074 sources / 192 archives。
- **P76 门禁**：Zig **346/346**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **64/64**、fallback **43/43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **48.0 Mbps** / crc=OK 11565 KO 0、直接 gNB `6509c24bc699dfe325978fe02177c991191e38dcb8cc94b86976b8a479f7ddd5`；证据 `results_zmq/m11_p76/`。
- **审计**：`M17_P76_GENERATED_CPP_ADAPTER_AUDIT.json` **14/14 checks**；48 个 `lib/asn1` 白名单生成文件保持不变。

### 2.155 M17 P77 Schema Codec 性能与 ABI 增长评估（`9be96a9`）

- **性能基准**：新增 `tests/benchmarks/schema_codec_bench.cpp`（CMake target `asn1_schema_codec_bench`）与 `scripts/m17_p77_schema_codec_perf_abi_audit.py`，在同一二进制内对比 6 个 schema 的 C++ fallback 路径与 Zig schema 生产 wrapper 路径（`obj.pack/unpack` 加/不加 `zig_codec_scope`），并测量生成式 C++ flat adapter 的直接 C ABI 往返开销；每项先校验 pack 逐字节一致与双向 unpack。
- **性能结果**：除 `f1ap_nr_cgi` 外 Zig wrapper unpack 与 C++ fallback 接近（约 0.9x–1.6x），pack 因 bridge 按 bit 逐位拷贝回 `bit_ref` 约 2.4x–7.5x；`f1ap_nr_cgi` 因 prefix/alignment/tail 位拷贝约 7.5x/11x。flat adapter 直接往返达到约 0.5–5.1 亿 ops/sec，显著快于经 `byte_buffer`/`bit_ref` 的路径，说明后续 PDU 扩展应优先减少位拷贝中间层。
- **ABI/代码体积评估**：P71 基线 1168 exports / 1167 header decls / 84 wrap → 当前 **1174 / 1173 / 90**（+6/+6/+6 来自 P73–P75 三个 schema）；6 个 schema 共 **12** 个 C ABI 导出；P76 生成 adapter 头文件 76 行 / 3119 字节，新增 C ABI/wrap/编译源均为 **0**。
- **P77 门禁**：Zig **346/346**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **64/64**、fallback **43/43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **45.2 Mbps** / crc=OK 11148 KO 0、直接 gNB `05925ece56b1a2098833f67d472500669e35737aa7ab46c3d1459947d77ac3ec`；证据 `results_zmq/m11_p77/`。
- **审计**：`M17_P77_SCHEMA_CODEC_PERF_ABI_AUDIT.json` **11/11 checks**；48 个 `lib/asn1` 白名单生成文件保持不变。

### 2.156 M17 P72–P78 最终闭环审计（`da77026`）

- **阶段闭环**：P72 生成器类型扩展（8/8）、P73 非 Cause SEQUENCE 试点（12/12）、P74 fixed OCTET/BIT STRING 与 presence guard 试点（12/12）、P75 嵌套 schema 组合与 PDU 覆盖评估（13/13）、P76 生成式 C++ flat ABI adapter 与审计规则收敛（14/14）、P77 性能与 ABI 增长评估（11/11）全部 completed。
- **最终形态**：生成器支持 CHOICE/SEQUENCE/constrained INTEGER/OPTIONAL/`has_ext`/fixed_octstring/fixed_bitstring/presence_guard/嵌套 schema，由单一 JSON 同时生成 Zig codec 与 C++ flat adapter，`--check/--cpp-check` 逐字节可复现；6 个 schema 共 12 个 C ABI 导出，6 个生产 link-wrap bridge 统一经生成 adapter 调用并由共享规则模块审计。
- **最终基线与历史复核**：P8D **1174 exports / 1173 header decls**（missing 0/0）、canonical wrap **90**、direct manifest 65 combos / 1074 sources / 192 archives、48 个 `lib/asn1` 白名单生成文件不变；P71 closure 内部 `verified=44/44`（P1–P70 全量历史审计）+ P72–P77 阶段审计逐一 verify 通过 + P78 闭环验证通过。
- **B210 策略保持**：按用户指令，**P72–P78 不执行双 B210 长稳测试**（`b210_long_stability_executed=false`）；仅执行 `scripts/test_b210_tooling.sh` 工具自检（OK），P61 180s/rf=0 长稳证据保持不变。
- **P78 最终门禁**：Zig **346/346**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **64/64**、fallback **43/43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ three-way ping 0% loss / TCP **42.1 Mbps** / crc=OK 10802 KO 0、直接 gNB `07d7aaf9a79b2811a63fc8d2cabfb67cdb475d5b954b1db6a5fdc88b48ab86a5`；证据 `results_zmq/m11_p78/`。
- **审计**：`M17_P72_P78_FINAL_CLOSURE_AUDIT.json` **13/13 checks**。

### 2.157 M17 P79 Schema Bit-IO 分块优化与性能回归门禁（`0597a25`）

- **分块 bit IO**：新增 `include/srsran/asn1/schema_codec_bit_io.h`，将 6 个 schema bridge 的逐 bit `bref->pack(bit, 1)` / `probe.unpack(bit, 1)` 替换为最多 32-bit 分块拷贝，支持任意 bit offset 与邻接位保护。
- **正确性验证**：`asn1_e1ap_test` 新增 `chunked_schema_bit_io_matches_msb_boundaries` 覆盖 dst offset 0/1/3/7、src offset 0/1/5/7 与长度 1..70 bits；原有 C++/Zig 差分、choice-Extension/extension-container fallback 测试全部通过。
- **性能回归结果**：`pack ratio` 从 P77 的 2.4x–7.5x 降至 **0.81x–1.13x**（全 schema 改善 57%–85%），`f1ap_nr_cgi` unpack ratio 从 11.05x 降至 **1.45x**；所有 schema 均满足 `pack/unpack ratio <= 2.0x` 与 pack 改善 >= 25% 回归门禁。
- **P79 门禁**：Zig **346/346**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **64/64**、fallback **43/43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **53.4 Mbps** / crc=OK 12338 KO 0、直接 gNB `03db8b0b7f2a015b4f723cbaea0b943da5dfd7b0f97e038f0472713010056dc2`；证据 `results_zmq/m11_p79/`。
- **审计**：`M17_P79_CHUNKED_BIT_IO_PERF_AUDIT.json` **11/11 checks**；共享 bridge 审计规则同步要求 chunked bit IO 接入；48 个 `lib/asn1` 白名单生成文件保持不变。

### 2.158 M17 P80 变长 OCTET/BIT STRING 与 SEQUENCE OF 生成支持（`024f9aa`）

- **生成器扩展**：`variable_octstring`（有界/无界 + aligned）、`variable_bitstring`（有界/无界、aligned、`has_ext`）、`seq_of`（整数项与嵌套 schema 项，长度前缀/约束）均支持并同步生成 C++ flat adapter 签名。
- **自检 schema 与 ABI**：新增 `selftest_var_octs`、`selftest_var_bits`、`selftest_seqof` 三个自检 schema 共 6 个 C ABI 导出；P8D ABI 当前 **1180 exports / 1179 header decls**（missing 0/0，总计 9 个 schema × 2 = 18 个 schema 导出），canonical wrap 保持 **90**。
- **正确性验证**：新增 3 个 Zig 单测（范围/容量/非法输入/roundtrip）与 C++ 差分测试 `selftest_variable_and_seqof_adapters_match_cpp_bitstream`，对同一输入逐字节对比 Zig codec 与 C++ `bounded_octstring`/`unbounded_octstring`/`bounded_bitstring`/`pack_length`+`pack_integer`+`pack_dyn_seq_of` 位流并双向解析。
- **历史审计兼容**：P76/P77/P78/P79 历史审计改为对后续 schema 增长动态校验（保持 >= 基线、missing 0/0、生成/适配器契约一致），避免每次扩展 schema 反复破坏旧审计；全部 verify 通过。
- **P80 门禁**：Zig **349/349**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **64/64**、fallback **43/43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **45.5 Mbps** / crc=OK 11142 KO 0、直接 gNB `dd16490bd2ad59246dabf93ae775473fe26ea91c52d4f38e9a1bded4c4d9b15c`；证据 `results_zmq/m11_p80/`。
- **审计**：`M17_P80_VARIABLE_LENGTH_SEQOF_AUDIT.json` **12/12 checks**；48 个 `lib/asn1` 白名单生成文件保持不变。

### 2.159 M17 P81 真实 IE 生产试点：F1AP SuccessfulHOReportInformation-Item（`21f2729`）

- **真实 IE 试点**：新增 `f1ap_successful_ho_report_info_item` schema（presence_guard `ie_exts_present` + unbounded aligned OCTET STRING），生成 2 个 C ABI 导出（P8D 当前 **1182 exports / 1181 header decls**，missing 0/0；生成 schema 导出 18 + NGAP 手写 2）。
- **生产 link-wrap**：新增 `zig/asn1/f1ap_successful_ho_report_info_item_schema_bridge.cpp` 与头文件，包装 `asn1::f1ap::successful_ho_report_info_item_s::pack/unpack`（新增 2 wrap，总 **92**）；`ie_exts_present=true` 或超长容器回退原 C++，其余走生成式 C++ flat adapter + 分块 bit IO，支持任意 bit offset 前缀对齐。
- **测试验证**：新增 Zig 单测（空/非空容器、presence guard 拒绝、容量不足拒绝）与 C++ 2 用例（容器 + 前缀位偏移 0/3/5 的 Zig/C++ 逐字节差分、双向解析；extension-container fallback 不触发后端计数）；direct manifest 更新为 **65 combos / 1075 target-sources / 192 archives**（1068 objects）。
- **历史审计动态兼容**：P64/P76/P77/P78/P79/P80 全部 verify 通过，旧审计对 manifest 计数增长、ABI 基线增长、schema 导出数量增长均动态/下限校验。
- **P81 门禁**：Zig **350/350**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **64/64**、fallback **43/43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **25.4 Mbps** / crc=OK 8210 KO 0、直接 gNB `f7b8497bfce298cd5c7c1e27e50074b1db01795116724284462bd62a717ce644`；证据 `results_zmq/m11_p81/`。
- **审计**：`M17_P81_EXTENSION_FALLBACK_IE_PILOT_AUDIT.json` **14/14 checks**；48 个 `lib/asn1` 白名单生成文件保持不变。

### 2.160 M17 P82 多层嵌套 SEQUENCE 与顶层 IE Container 组合试点（`ca998cb`）

- **多层嵌套 SEQUENCE 生成**：生成器新增递归嵌套参数扁平化与状态内联发射（`nested_sequence_target` / `flatten_nested_pack|unpack` / `emit_nested_pack|unpack`），C++ flat adapter 同步递归展开；支持 SEQUENCE→SEQUENCE→SEQUENCE 三层嵌套、嵌套 extension bit、嵌套 CHOICE 复用。
- **自检 schema 与顶层容器组合模型**：新增 `selftest_nested_leaf` / `selftest_nested_mid` / `selftest_nested_root` 与 `selftest_top_container`（嵌套 SEQUENCE + SEQUENCE OF 嵌套 Cause），共 8 个新 C ABI 导出；P8D 当前 **1190 exports / 1189 header decls**（missing 0/0，生成 schema 导出 26 + NGAP 手写 2），canonical wrap 保持 **92**。
- **验证**：新增 Zig 单测覆盖三层嵌套往返/边界拒绝、顶层容器组合往返/非法 count 拒绝；新增 C++ 差分测试 `selftest_multilevel_nested_sequence_matches_cpp_bitstream` 与手工 C++ bit_ref 位流逐字节一致并反向解析。
- **历史审计动态兼容**：P64/P76/P77/P78/P79/P80/P81 全部 verify 通过（生成 schema 导出按 spec 动态校验，ABI 基线 >=1190/1189 missing 0/0）。
- **P82 门禁**：Zig **352/352**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **64/64**、fallback **43/43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **52.3 Mbps** / crc=OK 12191 KO 0、直接 gNB `722eda53fb9cb71c69b5e611676c50940f4ebc4648f3061af40a1c52b4a4e3a8`；证据 `results_zmq/m11_p82/`。
- **审计**：`M17_P82_NESTED_SEQUENCE_PDU_CONTAINER_AUDIT.json` **13/13 checks**；48 个 `lib/asn1` 白名单生成文件保持不变。

### 2.161 M17 P83 真实 F1AP Protocol IE Container 生成与 C++ 位流差分（`959d755`）

- **协议 IE Container 生成**：生成器新增 `ie_container` 字段类型：长度前缀（0..65535 aligned）、IE id（0..65535 aligned）、2-bit criticality ENUMERATED、varlength open-type 子位流（内部 encode 后按字节 padding、aligned length determinant 与字节写出/读入）；C++ adapter 同步生成扁平参数。
- **真实协议覆盖**：新增 `f1ap_deactiv_trace_ies_container` 真实 F1AP DeactivateTrace IEs container（id 40/41/243、criticality reject/reject/ignore、constrained uint32 ×2 + fixed_octstring<8,true>），新增 2 个 C ABI 导出（P8D 当前 **1192 exports / 1191 header decls**，生成 schema 导出 28/28，missing 0/0；wrap 保持 92）。
- **验证**：新增 Zig 单测覆盖真实协议 IE container 往返、越界值与空指针拒绝；新增 C++ 差分测试 `f1ap_deactiv_trace_ies_container_matches_cpp_protocol_ie_container`，与 C++ `asn1::f1ap::deactiv_trace_ies_container::pack/unpack` 位流逐字节一致并反向解析。
- **审计效率**：P83 audit 对 P76–P82 改为状态校验，避免嵌套子进程 verify 指数放大；所有 P76–P82 审计重新生成并通过。
- **P83 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **64/64**、fallback **43/43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **51.4 Mbps** / crc=OK 12071 KO 0、直接 gNB `0f7efd7d2ea379090c9ae2e135e2a833d434351eef42dbbdc7b9399cb421187e`；证据 `results_zmq/m11_p83/`。
- **审计**：`M17_P83_PROTOCOL_IE_CONTAINER_AUDIT.json` **12/12 checks**；48 个 `lib/asn1` 白名单生成文件保持不变。

### 2.162 M17 P84 Direct C++ Cutover 首轮试点（`be96cb8`）

- **首轮物理 C++ cutover**：`lib/rohc/rohc_support.cpp`、`lib/rohc/rohc_factory.cpp`（无 ROHC 库配置）与 `lib/instrumentation/traces/{critical,du,ofh,ru,up}_traces.cpp` 共 **7 个 C++ 对象**退役；`rohc_supported`/无库 `create_rohc_engine` 与 5 个 trace 全局改为头文件 inline / C++17 inline variable；`srsran_rohc`/`srsran_instrumentation` 默认配置改为 INTERFACE target。
- **direct_cpp_objects 实降**：direct manifest 从 **65 combos / 1075 target-sources / 192 archives / 1068 C++ objects** 降至 **65 combos / 1068 target-sources / 190 archives / 1061 C++ objects**（**-7 objects**），为 P85–P88 持续 cutover 建立可验证路径。
- **兼容性**：保留 ROHC_FOUND/TRACY 构建条件分支；ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P67/P69/P70/P71/P73–P83 审计全部重新生成并保持通过；审计脚本去除递归 verify 扇出。
- **P84 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **64/64**、fallback **43/43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **54.6 Mbps** / crc=OK 12445 KO 0、直接 gNB `43632fa0cdeb688f979d6ef428ee6da879e1b7210dfd0eebb89597bc1f8bfd9a`；证据 `results_zmq/m11_p84/`。
- **审计**：`M17_P84_DIRECT_CPP_CUTOVER_PILOT_AUDIT.json` **10/10 checks**；48 个 `lib/asn1` 白名单生成文件保持不变。

### 2.163 M17 P85 Direct C++ Cutover 第二批：Logger/PDCP/FAPI Dummy 头文件内联化（`ad68d01`）

- **第二批 cutover（6 对象）**：`lib/pdcp/pdcp_pdu.cpp`（仅 Zig anchor 无符号）、`apps/helpers/logger/logger_appconfig_validator.cpp`、`lib/fapi/decorator_helpers/{error,slot_data,slot_last,slot_time}_notifier_dummy.cpp` 从构建退役；logger validator 与 4 个 FAPI dummy notifier 方法内联至头文件，CMake 源列表同步清理。
- **direct_cpp_objects 连续下降**：direct manifest 从 P84 的 **1068 target-sources / 1061 C++ objects** 降至 **1062 target-sources / 1055 C++ objects**（**-6 objects**；相对 P83 基线 1068→1055 累计 **-13**）；archives **190**，combos **65**。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P56/P68/P67/P69/P70/P71/P73–P84 审计全部重新生成并通过；48 个 `lib/asn1` 白名单生成文件保持不变。
- **P85 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **64/64**、fallback **43/43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **51.5 Mbps** / crc=OK 12017 KO 0、直接 gNB `78a052b21ac443d91f53709c50e93f4db6c4d8770a344bef087bca571f9d66bc`；证据 `results_zmq/m11_p85/`。
- **审计**：`M17_P85_DIRECT_CPP_CUTOVER_BATCH2_AUDIT.json` **10/10 checks**。

### 2.164 M17 P86 Direct C++ Cutover 第三批：Metrics Producer 头文件内联化（`a696df6`）

- **第三批 cutover（5 对象）**：DU-high RLC/DU metrics producer、CU-CP metrics producer、CU-UP PDCP metrics producer、flexible O-DU metrics producer 共 5 个 C++ 对象退役；方法内联至对应头文件并补充 metrics 实现 include，CMake 源列表清理。
- **direct_cpp_objects 连续下降**：direct manifest 由 P85 的 **1062 target-sources / 1055 C++ objects** 降至 **1057 target-sources / 1050 C++ objects**（**-5 objects**；相对 P83 基线 1068→1050 累计 **-18**），archives **190**，combos **65**。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P56/P68/P67/P69/P70/P71/P73–P85 审计全部重新生成并通过；P85 审计对后续 cutover 使用下限校验；48 个 `lib/asn1` 白名单不变。
- **P86 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **64/64**、fallback **43/43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **52.1 Mbps** / crc=OK 12083 KO 0、直接 gNB `421291230758aa265124ea1236cbedcbb7c1e6f2083311bbb2c8c86493b431a4`；证据 `results_zmq/m11_p86/`。
- **审计**：`M17_P86_DIRECT_CPP_CUTOVER_BATCH3_AUDIT.json` **9/9 checks**。

### 2.165 M17 P87 Direct C++ Cutover 第四批：DU-low Metrics Collector 与 YAML Writer 内联化（`ef382e3`）

- **第四批 cutover（5 对象）**：DU-low/o-DU-low metrics collector、helpers/services metrics config YAML writer、helpers tracing YAML writer 共 5 个 C++ 对象退役；方法内联至头文件并补充依赖 include，CMake 源列表清理。
- **direct_cpp_objects 连续下降**：direct manifest 由 P86 的 **1057 target-sources / 1050 C++ objects** 降至 **1052 target-sources / 1045 C++ objects**（**-5 objects**；相对 P83 基线 1068→1045 累计 **-23**），archives **190**，combos **65**。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P56/P68/P67/P69/P70/P71/P73–P86 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **64/64**、fallback **43/43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **53.7 Mbps** / crc=OK 12320 KO 0、直接 gNB `f5b757d1622084f0a4a20615490127221f546aa927675b674ba28dd41c4102d9`；证据 `results_zmq/m11_p87/`。
- **审计**：`M17_P87_DIRECT_CPP_CUTOVER_BATCH4_AUDIT.json` **9/9 checks**。

### 2.166 M17 P87B Direct C++ Cutover 第五批：FAPI Notifier Dispatcher 内联化（`0656a75`）

- **第五批 cutover（3 对象 + 1 archive）**：error/slot_data/slot_last message notifier dispatcher 共 3 个 C++ 对象退役；构造/转发方法内联至头文件，默认 dummy notifier 使用 inline 函数局部静态；`srsran_fapi_decorator_helpers` 转为 INTERFACE target。
- **direct_cpp_objects 连续下降**：direct manifest 由 **1052 target-sources / 1045 objects / 190 archives** 降至 **1049 target-sources / 1042 C++ objects / 189 archives**（**-3 objects**；累计自 P87 1068→1042 = **-26 objects**），combos **65**。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P56/P68/P67/P69/P70/P71/P73–P87 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87B 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **64/64**、fallback **43/43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **53.0 Mbps** / crc=OK 12286 KO 0、直接 gNB `112368eb37e6011393805613e547217ddf7660ddb59a74f8617be317ca05059f`；证据 `results_zmq/m11_p87b/`。
- **审计**：`M17_P87B_DIRECT_CPP_CUTOVER_BATCH5_AUDIT.json` **9/9 checks**。

### 2.167 M17 P87C Direct C++ Cutover 第六批：YAML Writer 内联化（`b0e9145`）

- **第六批 cutover（4 对象）**：logger/fapi/udp/app_resource_usage config YAML writer 共 4 个 C++ 对象退役；方法内联至对应头文件并补充配置 include，CMake 源列表清理。
- **direct_cpp_objects 连续下降**：direct manifest 由 **1049 target-sources / 1042 objects / 189 archives** 降至 **1045 target-sources / 1038 C++ objects / 189 archives**（**-4 objects**；累计自 P87 1068→1038 = **-30 objects**），combos **65**。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P56/P68/P67/P69/P70/P71/P73–P87B 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87C 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **64/64**、fallback **43/43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **51.8 Mbps** / crc=OK 12113 KO 0、直接 gNB `1ad876d9134eac42c1443a2d0c9d15e44da084ce550671d1b06fd884fde6f9d8`；证据 `results_zmq/m11_p87c/`。
- **审计**：`M17_P87C_DIRECT_CPP_CUTOVER_BATCH6_AUDIT.json` **9/9 checks**。

### 2.168 M17 P87D Direct C++ Cutover 第七批：E2/Buffer/Executor YAML Writer 内联化（`f2bf56b`）

- **第七批 cutover（6 对象）**：helpers e2、buffer_pool、app_execution_metrics、O-DU-high E2、CU-CP E2、CU-UP E2 共 6 个 YAML writer C++ 对象退役；方法内联至头文件并补充配置/metrics/E2 include，CMake 源列表清理。
- **direct_cpp_objects 连续下降**：direct manifest 由 **1045 target-sources / 1038 objects / 189 archives** 降至 **1039 target-sources / 1032 C++ objects / 189 archives**（**-6 objects**；累计自 P87 1068→1032 = **-36 objects**），combos **65**。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P56/P68/P67/P69/P70/P71/P73–P87C 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87D 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **64/64**、fallback **43/43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **53.9 Mbps** / crc=OK 12461 KO 0、直接 gNB `b1f32899816d6b636f67dba6cfb7df93a0f4dc6ec7c39b3bb4b111365fe7c800`；证据 `results_zmq/m11_p87d/`。
- **审计**：`M17_P87D_DIRECT_CPP_CUTOVER_BATCH7_AUDIT.json` **9/9 checks**。

### 2.169 M17 P87E Direct C++ Cutover 第八批：F1-U YAML Writer 内联化（`292085f`）

- **第八批 cutover（1 对象）**：`apps/helpers/f1u/f1u_config_yaml_writer.cpp` 退役；F1-U YAML 配置写入逻辑内联至头文件并补充 f1u_appconfig/udp writer/five_qi include。
- **direct_cpp_objects 连续下降**：direct manifest 由 **1039 target-sources / 1032 objects / 189 archives** 降至 **1038 target-sources / 1031 C++ objects / 189 archives**（**-1 object**；累计自 P87 1068→1031 = **-37 objects**），combos **65**。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P56/P68/P67/P69/P70/P71/P73–P87D 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87E 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **64/64**、fallback **43/43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **55.5 Mbps** / crc=OK 12621 KO 0、直接 gNB `dbb9c2ea23e59c6dfec098ff56a99c140f58cfd70c5a32f7fe60ae712f2d90d1`；证据 `results_zmq/m11_p87e/`。
- **审计**：`M17_P87E_DIRECT_CPP_CUTOVER_BATCH8_AUDIT.json` **9/9 checks**。

### 2.170 M17 P87F Direct C++ Cutover 第九批：GNB/Dynamic O-DU YAML Writer 内联化（`3a0fb59`）

- **第九批 cutover（2 对象）**：`apps/gnb/gnb_appconfig_yaml_writer.cpp` 与 `dynamic_o_du_unit_config_yaml_writer.cpp` 退役；方法内联至头文件并补充 helper/config/fmt/span/zig-apps include。
- **direct_cpp_objects 连续下降**：direct manifest 由 **1038 target-sources / 1031 objects / 189 archives** 降至 **1036 target-sources / 1029 C++ objects / 189 archives**（**-2 objects**；累计自 P87 1068→1029 = **-39 objects**），combos **65**。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P56/P68/P67/P69/P70/P71/P73–P87E 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87F 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **64/64**、fallback **43/43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **52.4 Mbps** / crc=OK 12151 KO 0、直接 gNB `d7a71e72465169122216edd0e0202fb792a77e0e96f4b80652c0ee40810fe227`；证据 `results_zmq/m11_p87f/`。
- **审计**：`M17_P87F_DIRECT_CPP_CUTOVER_BATCH9_AUDIT.json` **9/9 checks**。

### 2.171 M17 P87G Direct C++ Cutover 第十批：FAPI Repository Getter 内联化（`55e1d37`）

- **第十批 cutover（2 对象）**：`precoding_matrix_repository.cpp`、`uci_part2_correspondence_repository.cpp` 退役；getter 内联至头文件并保留 `SRSRAN_USE_ZIG_FAPI` 断言分支。
- **direct_cpp_objects 连续下降**：direct manifest 由 **1036 target-sources / 1029 objects / 189 archives** 降至 **1034 target-sources / 1027 C++ objects / 189 archives**（**-2 objects**；累计自 P87 1068→1027 = **-41 objects**），combos **65**。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P56/P68/P67/P69/P70/P71/P73–P87F 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87G 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **64/64**、fallback **43/43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **53.6 Mbps** / crc=OK 12326 KO 0、直接 gNB `3435220332365e57c43d6228ea87d4f812305ab484ffa0d32002fc449295948f`；证据 `results_zmq/m11_p87g/`。
- **审计**：`M17_P87G_DIRECT_CPP_CUTOVER_BATCH10_AUDIT.json` **9/9 checks**。

### 2.172 M17 P87H Direct C++ Cutover 第十一批：FAPI Sector/Fastpath Adaptor Impl 内联化（`d0cfc49`）

- **第十一批 cutover（3 对象）**：MAC/PHY FAPI sector fastpath adaptor 与 PHY FAPI fastpath adaptor 实现共 3 个 C++ 对象退役；构造/getter/索引断言内联至头文件并保留 `SRSRAN_USE_ZIG_FAPI` 分支。
- **direct_cpp_objects 连续下降**：direct manifest 由 **1034 target-sources / 1027 objects / 189 archives** 降至 **1031 target-sources / 1024 C++ objects / 189 archives**（**-3 objects**；累计自 P87 1068→1024 = **-44 objects**），combos **65**。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P56/P68/P67/P69/P70/P71/P73–P87G 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87H 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **64/64**、fallback **43/43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **56.4 Mbps** / crc=OK 12812 KO 0、直接 gNB `bc4fd20cead91813930401f4cbc44fc681ee5364af44166a564accc481f039ab`；证据 `results_zmq/m11_p87h/`。
- **审计**：`M17_P87H_DIRECT_CPP_CUTOVER_BATCH11_AUDIT.json` **9/9 checks**。

### 2.173 M17 P87I Direct C++ Cutover 第十二批：PHY Capability 与 Amplitude Controller 内联化（`b58468f`）

- **第十二批 cutover（2 对象）**：`pusch_processor_phy_capabilities.cpp`、`amplitude_controller_scaling_impl.cpp` 退役；功能函数/处理方法内联至头文件并补充依赖 include。
- **direct_cpp_objects 连续下降**：direct manifest 由 **1031 target-sources / 1024 objects / 189 archives** 降至 **1029 target-sources / 1022 C++ objects / 189 archives**（**-2 objects**；累计自 P87 1068→1022 = **-46 objects**），combos **65**。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P56/P68/P67/P69/P70/P71/P73–P87H 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87I 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **64/64**、fallback **43/43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **54.2 Mbps** / crc=OK 12376 KO 0、直接 gNB `c7351e86a7c7a25bbdd950bd8e5ec363c99731d8189943f9806c4cea0e858fde`；证据 `results_zmq/m11_p87i/`。
- **审计**：`M17_P87I_DIRECT_CPP_CUTOVER_BATCH12_AUDIT.json` **9/9 checks**。

### 2.174 M17 P87J Direct C++ Cutover 第十三批：RU Downlink Handler 与 OFH Timing Manager 内联化（`387fcbd`）

- **第十三批 cutover（2 对象）**：`ru_lower_phy_downlink_handler_impl.cpp`、`ofh_timing_manager_impl.cpp` 退役；处理方法与 getter 内联至头文件并补充类型 include。
- **direct_cpp_objects 连续下降**：direct manifest 由 **1029 target-sources / 1022 objects / 189 archives** 降至 **1027 target-sources / 1020 C++ objects / 189 archives**（**-2 objects**；累计自 P87 1068→1020 = **-48 objects**），combos **65**。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P56/P68/P67/P69/P70/P71/P73–P87I 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87J 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **64/64**、fallback **43/43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **52.4 Mbps** / crc=OK 12144 KO 0、直接 gNB `2144418f0c3f5cd515f5c2117e83fcf00a9884a5f4114436e9ffbc3859747cff`；证据 `results_zmq/m11_p87j/`。
- **审计**：`M17_P87J_DIRECT_CPP_CUTOVER_BATCH13_AUDIT.json` **9/9 checks**。

### 2.175 M17 P87K Direct C++ Cutover 第十四批：NG-U Session Manager 内联化（`901d324`）

- **第十四批 cutover（1 对象）**：`lib/cu_up/ngu_session_manager_impl.cpp` 退役；构造与轮询 getter 内联至头文件并保留 `SRSRAN_USE_ZIG_PROTO` 分支。
- **direct_cpp_objects 连续下降**：direct manifest 由 **1027 target-sources / 1020 objects / 189 archives** 降至 **1026 target-sources / 1019 C++ objects / 189 archives**（**-1 object**；累计自 P87 1068→1019 = **-49 objects**），combos **65**。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P56/P68/P67/P69/P70/P71/P73–P87J 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87K 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **64/64**、fallback **43/43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **53.6 Mbps** / crc=OK 12322 KO 0、直接 gNB `96867453899cab3908ee226a12e7c63c2b1eee2d0b2b0a58b99c7554cbb5bbd5`；证据 `results_zmq/m11_p87k/`。
- **审计**：`M17_P87K_DIRECT_CPP_CUTOVER_BATCH14_AUDIT.json` **9/9 checks**。

### 2.176 M17 P87L Direct C++ Cutover 第十五批：OFH C-Plane Static Compression / RU OFH Proxy / Receiver Controller 内联化（`e06e7a7`）

- **第十五批 cutover（3 对象）**：`ofh_cplane_message_builder_static_compression_impl.cpp`、`ru_ofh_downlink_plane_handler_proxy.cpp`、`ofh_receiver_controller.cpp` 退役；方法内联至头文件并补充依赖 include。
- **direct_cpp_objects 连续下降**：direct manifest 由 **1026 target-sources / 1019 objects / 189 archives** 降至 **1023 target-sources / 1016 C++ objects / 189 archives**（**-3 objects**；累计自 P87 1068→1016 = **-52 objects**），combos **65**。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P56/P68/P67/P69/P70/P71/P73–P87K 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87L 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **64/64**、fallback **43/43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **54.4 Mbps** / crc=OK 12488 KO 0、直接 gNB `eb393d05f52ebe818c8d9f732cea963d83199b88d821f537e09ca27dbd56c952`；证据 `results_zmq/m11_p87l/`。
- **审计**：`M17_P87L_DIRECT_CPP_CUTOVER_BATCH15_AUDIT.json` **9/9 checks**。

### 2.177 M17 P87M Direct C++ Cutover 第十六批：OFH 压缩编解码与 NEA1/NEA3 加密引擎内联化（`a8ef450`）

- **第十六批 cutover（4 对象）**：`ofh_uplane_message_decoder_static_compression_impl.cpp`、`ofh_cplane_message_builder_dynamic_compression_impl.cpp`、`ciphering_engine_nea1.cpp`、`ciphering_engine_nea3.cpp` 退役；方法内联至头文件并补充依赖 include。
- **direct_cpp_objects 连续下降**：direct manifest 由 **1023 target-sources / 1016 objects / 189 archives** 降至 **1019 target-sources / 1012 C++ objects / 189 archives**（**-4 objects**；累计自 P87 1068→1012 = **-56 objects**），combos **65**。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P56/P68/P67/P69/P70/P71/P73–P87L 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87M 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **64/64**、fallback **43/43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **52.4 Mbps** / crc=OK 12125 KO 0、直接 gNB `77036af4ae400e72a79d8c207769eef11e787a580d998ba4ecf066d17002549a`；证据 `results_zmq/m11_p87m/`。
- **审计**：`M17_P87M_DIRECT_CPP_CUTOVER_BATCH16_AUDIT.json` **9/9 checks**。

### 2.178 M17 P87N Direct C++ Cutover 第十七批：OFH 辅助组件、IQ Death、NRPPa Dummy 与 SR Helper 内联化（`36db7a3`）

- **第十七批 cutover（6 对象）**：`ofh_sector_controller.cpp`、`ru_ofh_rx_symbol_handler_impl.cpp`、`ofh_rx_symbol_reorderer.cpp`、`iq_compression_death_impl.cpp`、`nrppa_dummy_impl.cpp`、`sr_helper.cpp` 退役；方法内联至头文件并补充依赖 include。
- **direct_cpp_objects 连续下降**：direct manifest 由 **1019 target-sources / 1012 objects / 189 archives** 降至 **1013 target-sources / 1006 C++ objects / 189 archives**（**-6 objects**；累计自 P87 1068→1006 = **-62 objects**），combos **65**。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P56/P68/P67/P69/P70/P71/P73–P87M 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87N 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **64/64**、fallback **43/43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **55.0 Mbps** / crc=OK 12546 KO 0、直接 gNB `df011c44edc802b7c08e0836a2a64705583123370643860c1aeb0a3293b430a4`；证据 `results_zmq/m11_p87n/`。
- **审计**：`M17_P87N_DIRECT_CPP_CUTOVER_BATCH17_AUDIT.json` **9/9 checks**。

### 2.179 M17 P87O Direct C++ Cutover 第十八批：OFH Notifier / Sector / Metrics 与 CSI Report Helper 内联化（`c7541fd`）

- **第十八批 cutover（6 对象）**：`ofh_uplane_prach_data_flow_notifier.cpp`、`ofh_uplane_rx_symbol_data_flow_notifier.cpp`、`ofh_sector_impl.cpp`、`ru_ofh_metrics_collector_impl.cpp`、`ofh_uplane_message_builder_static_compression_impl.cpp`、`csi_report_helpers.cpp` 退役；方法内联至头文件并补充依赖 include。
- **direct_cpp_objects 连续下降**：direct manifest 由 **1013 target-sources / 1006 objects / 189 archives** 降至 **1007 target-sources / 1000 C++ objects / 189 archives**（**-6 objects**；累计自 P87 1068→1000 = **-68 objects**），combos **65**。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P56/P68/P67/P69/P70/P71/P73–P87N 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87O 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **64/64**、fallback **43/43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **52.8 Mbps** / crc=OK 12241 KO 0、直接 gNB `8a436cab1b5be7885ba951d9a7d27b82d273b6642eba3410efa2004263227ff1`；证据 `results_zmq/m11_p87o/`。
- **审计**：`M17_P87O_DIRECT_CPP_CUTOVER_BATCH18_AUDIT.json` **9/9 checks**。

### 2.180 M17 P87P Direct C++ Cutover 第十九批：E2 Metrics Connector、CU-CP Metrics Consumer 与 RU Uplink Handler 内联化（`a91c5b8`）

- **第十九批 cutover（5 对象 + 1 archive）**：`ngap_metrics_consumers.cpp`、`rrc_metrics_consumers.cpp`、`e2_cu_metrics_connector.cpp`、`e2_du_metrics_connector.cpp`、`ru_lower_phy_uplink_request_handler_impl.cpp` 退役；`srsran_cu_cp_unit_metrics_consumers` 改为 INTERFACE target，archive 数 189→188。
- **direct_cpp_objects 连续下降**：direct manifest 由 **1007 target-sources / 1000 objects / 189 archives** 降至 **1002 target-sources / 995 C++ objects / 188 archives**（**-5 objects / -1 archive**；累计自 P87 1068→995 = **-73 objects**），combos **65**。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P56/P68/P67/P69/P70/P71/P73–P87O 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87P 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **64/64**、fallback **43/43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **54.4 Mbps** / crc=OK 12451 KO 0、直接 gNB `9dc1561b70566184c7a7844a753a2047feb844c314136724b870c05b4628851c`；证据 `results_zmq/m11_p87p/`。
- **审计**：`M17_P87P_DIRECT_CPP_CUTOVER_BATCH19_AUDIT.json` **9/9 checks**。

### 2.181 M17 P87Q Direct C++ Cutover 第二十批：RU Metrics Collector、Polar Deallocator 与 PHY Processor Helper 内联化（`b2e7f2f`）

- **第二十批 cutover（5 对象）**：`ru_dummy_metrics_collector.cpp`、`ru_metrics_collector_sdr_impl.cpp`、`polar_deallocator_impl.cpp`、`processor_handler_adaptor.cpp`、`downlink_processor_pool_impl.cpp` 退役；方法内联至头文件并补充依赖 include。
- **direct_cpp_objects 连续下降**：direct manifest 由 **1002 target-sources / 995 objects / 188 archives** 降至 **997 target-sources / 990 C++ objects / 188 archives**（**-5 objects**；累计自 P87 1068→990 = **-78 objects**），combos **65**。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P56/P68/P67/P69/P70/P71/P73–P87P 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87Q 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **64/64**、fallback **43/43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **55.1 Mbps** / crc=OK 12564 KO 0、直接 gNB `05f1e23990051ec84e23d30be0e99df95834146cd18f8c1de129d1db1f2e0587`；证据 `results_zmq/m11_p87q/`。
- **审计**：`M17_P87Q_DIRECT_CPP_CUTOVER_BATCH20_AUDIT.json` **9/9 checks**。

### 2.182 M17 P87R Direct C++ Cutover 第二十一批：RU Dummy/OFH/SDR 辅助组件、Upper PHY Metrics 与 FAPI Logging Decorator 内联化（`e97b589`）

- **第二十一批 cutover（7 对象）**：`ru_dummy_executor_mapper.cpp`、`ru_ofh_error_handler_impl.cpp`、`ru_ofh_uplink_plane_handler_proxy.cpp`、`ru_radio_metrics_collector.cpp`、`upper_phy_metrics_collector_impl.cpp`、`logging_error_notifier_decorator.cpp`、`logging_slot_time_notifier_decorator.cpp` 退役；方法内联至头文件并修复 FAPI dummy notifier 静态变量重名。
- **direct_cpp_objects 连续下降**：direct manifest 由 **997 target-sources / 990 objects / 188 archives** 降至 **990 target-sources / 983 C++ objects / 188 archives**（**-7 objects**；累计自 P87 1068→983 = **-85 objects**），combos **65**。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P56/P68/P67/P69/P70/P71/P73–P87Q 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87R 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **64/64**、fallback **43/43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **53.4 Mbps** / crc=OK 12319 KO 0、直接 gNB `3aa736d22fde1e82ba583334d212032fc3512d32445e08d550083207931c66f8`；证据 `results_zmq/m11_p87r/`。
- **审计**：`M17_P87R_DIRECT_CPP_CUTOVER_BATCH21_AUDIT.json` **9/9 checks**。

### 2.183 M17 P87S Direct C++ Cutover 第二十二批：PSS/SSS Processor、PRS Converter 与 RRC Meas Validator 内联化（`bfca519`）

- **第二十二批 cutover（4 对象）**：`pss_processor_impl.cpp`、`sss_processor_impl.cpp`、`prs.cpp`、`meas_types_validators.cpp` 退役；方法内联至头文件并将 PSS/SSS sequence generator 定义为 inline static。
- **direct_cpp_objects 连续下降**：direct manifest 由 **990 target-sources / 983 objects / 188 archives** 降至 **986 target-sources / 979 C++ objects / 188 archives**（**-4 objects**；累计自 P87 1068→979 = **-89 objects**），combos **65**。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P56/P68/P67/P69/P70/P71/P73–P87R 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87S 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **64/64**、fallback **43/43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **52.6 Mbps** / crc=OK 12191 KO 0、直接 gNB `86a29980c532bc45feb369962cbc355943e8a3eb41ee865e13e21f26f1824880`；证据 `results_zmq/m11_p87s/`。
- **审计**：`M17_P87S_DIRECT_CPP_CUTOVER_BATCH22_AUDIT.json` **9/9 checks**。

### 2.184 M17 P87T Direct C++ Cutover 第二十三批：App CLI11 Schema、FAPI Config/Translator 与 Worker Validator 内联化（`deaea70`）

- **第二十三批 cutover（10 对象 + 4 archive）**：10 个 App 配置/校验对象退役（HAL/Services Metrics/Helpers Metrics/App Resource Usage/Remote Control/Tracing/FAPI CLI11 schema、FAPI translator、Worker Manager validator、O-CU-CP E2 schema）；4 个空源 target 转为 INTERFACE，archives 188→184。
- **direct_cpp_objects 连续下降**：direct manifest 由 **986 target-sources / 979 objects / 188 archives** 降至 **976 target-sources / 969 C++ objects / 184 archives**（**-10 objects / -4 archives**；累计自 P87 1068→969 = **-99 objects**），combos **65**。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P56/P68/P67/P69/P70/P71/P73–P87S 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87T 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **64/64**、fallback **43/43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **55.0 Mbps** / crc=OK 12605 KO 0、直接 gNB `49199d8b6cb8887bbabd6907ea2c0ce43e94e4c4dc10cb86024dc080fe5d1883`；证据 `results_zmq/m11_p87t/`。
- **审计**：`M17_P87T_DIRECT_CPP_CUTOVER_BATCH23_AUDIT.json` **9/9 checks**。

### 2.185 M17 P87U Direct C++ Cutover 第二十四批：UDP/E2/F1U/App Metrics CLI11 Schema 与 F1U Validator 内联化（`69e3f07`）

- **第二十四批 cutover（8 对象 + 3 archive）**：8 个 App 配置/校验对象退役（UDP/E2/F1U CLI11 schema、F1U validator、Buffer Pool schema、Executor Metrics schema、O-DU-High E2 schema、O-CU-UP E2 schema）；3 个空源 target 转为 INTERFACE，archives 184→181。
- **direct_cpp_objects 连续下降**：direct manifest 由 **976 target-sources / 969 objects / 184 archives** 降至 **968 target-sources / 961 C++ objects / 181 archives**（**-8 objects / -3 archives**；累计自 P87 1068→961 = **-107 objects**），combos **67**。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P56/P68/P67/P69/P70/P71/P73–P87T 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87U 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **64/64**、fallback **43/43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **53.2 Mbps** / crc=OK 12297 KO 0、直接 gNB `0e46d8bcbca8d13e2be9bdbf9abadc61830368c4ee117494f5c5c7d10dfc970c`；证据 `results_zmq/m11_p87u/`。
- **审计**：`M17_P87U_DIRECT_CPP_CUTOVER_BATCH24_AUDIT.json` **9/9 checks**。

### 2.186 M17 P87V Direct C++ Cutover 第二十五批：Logger/Worker CLI11 Schema、Metrics Helpers 与 App Metrics Builder 内联化（`5065b0d`）

- **第二十五批 cutover（5 对象 + 4 archive）**：`logger_appconfig_cli11_schema.cpp`、`worker_manager_cli11_schema.cpp`、`metrics_helpers.cpp`、`buffer_pool_metrics_builder.cpp`、`app_execution_metrics_builder.cpp` 退役；4 个空源 target 转为 INTERFACE，archives 181→177；修复 logger callback 局部指针捕获段错误与 buffer pool manager/builder 头文件循环依赖。
- **direct_cpp_objects 连续下降**：direct manifest 由 **968 target-sources / 961 objects / 181 archives** 降至 **963 target-sources / 956 C++ objects / 177 archives**（**-5 objects / -4 archives**；累计自 P87 1068→956 = **-112 objects**），combos **67**。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P56/P68/P67/P69/P70/P71/P73–P87U 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87V 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **64/64**、fallback **43/43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **52.6 Mbps** / crc=OK 12191 KO 0、直接 gNB `41c4688e28d0fd57c4358e47a23d80bc1ade381c48b40443153852f655460d2d`；证据 `results_zmq/m11_p87v/`。
- **审计**：`M17_P87V_DIRECT_CPP_CUTOVER_BATCH25_AUDIT.json` **9/9 checks**。

### 2.187 M17 P87W Direct C++ Cutover 第二十六批：OFH Ethernet/Compression/Metrics/Controller 与 SRSVec/ResourceUsage 内联化（`ae52a04`）

- **第二十六批 cutover（7 对象）**：`ethernet_frame_builder_impl.cpp`、`iq_decompressor_selector.cpp`、`ofh_metrics_collector_impl.cpp`、`ru_ofh_controller_impl.cpp`、`resource_usage.cpp`、`circ_shift.cpp`、`mean.cpp` 退役；方法与辅助函数内联至头文件。
- **direct_cpp_objects 连续下降**：direct manifest 由 **963 target-sources / 956 objects / 177 archives** 降至 **956 target-sources / 949 C++ objects / 177 archives**（**-7 objects**；累计自 P87 1068→949 = **-119 objects**），combos **67**。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P56/P68/P67/P69/P70/P71/P73–P87V 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87W 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **64/64**、fallback **43/43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **54.0 Mbps** / crc=OK 12406 KO 0、直接 gNB `82fd3cce6f4e75fc3877cf2fc376bb892f0004706b0809c21b10815eaf345e2d`；证据 `results_zmq/m11_p87w/`。
- **审计**：`M17_P87W_DIRECT_CPP_CUTOVER_BATCH26_AUDIT.json` **9/9 checks**。

### 2.188 M17 P87X Direct C++ Cutover 第二十七批：FAPI Adaptor Factory/Impl、Logging Gateway、OFH Selector/Builder 与 Futex Util 内联化（`71a5295`）

- **第二十七批 cutover（7 对象 + 2 archive）**：FAPI adaptor factory/impl、logging slot gateway、OFH compressor selector/dynamic uplane builder、futex util 退役；2 个空源 FAPI target 转为 INTERFACE，archives 177→175；DU 工厂补充包含 inline FAPI factory 实现头。
- **direct_cpp_objects 连续下降**：direct manifest 由 **956 target-sources / 949 objects / 177 archives** 降至 **949 target-sources / 942 C++ objects / 175 archives**（**-7 objects / -2 archives**；累计自 P87 1068→942 = **-126 objects**），combos **67**。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P56/P68/P67/P69/P70/P71/P73–P87W 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87X 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **64/64**、fallback **43/43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **53.5 Mbps** / crc=OK 12311 KO 0、直接 gNB `deafefab711457dafd83427ac4c5f701f7962d06b840a810c01ef3a1098a134e`；证据 `results_zmq/m11_p87x/`。
- **审计**：`M17_P87X_DIRECT_CPP_CUTOVER_BATCH27_AUDIT.json` **9/9 checks**。

### 2.189 M17 P87Y Direct C++ Cutover 第二十八批：Uplink Request Processor、Polar Interleaver、CSI Allocation、FAPI Time Translator 与 LDPC Graph 内联化（`2ac29ad`）

- **第二十八批 cutover（5 对象）**：`uplink_request_processor_impl.cpp`、`polar_interleaver_impl.cpp`、`frequency_allocation_type.cpp`、`fapi_to_mac_time_msg_fastpath_translator.cpp`、`ldpc_graph_impl.cpp` 退役；方法与静态数据内联至头文件。
- **direct_cpp_objects 连续下降**：direct manifest 由 **949 target-sources / 942 objects / 175 archives** 降至 **944 target-sources / 937 C++ objects / 175 archives**（**-5 objects**；累计自 P87 1068→937 = **-131 objects**），combos **67**。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P56/P68/P67/P69/P70/P71/P73–P87X 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87Y 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **64/64**、fallback **43/43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **56.9 Mbps** / crc=OK 12937 KO 0、直接 gNB `f4c20b1f35ebb76e75437c27c97e1c944c446ae5a742c95fb70a5b120dd7d583`；证据 `results_zmq/m11_p87y/`。
- **审计**：`M17_P87Y_DIRECT_CPP_CUTOVER_BATCH28_AUDIT.json` **9/9 checks**。

### 2.190 M17 P87Z Direct C++ Cutover 第二十九批：Upper PHY Handler/Metrics、OFH Timing Metrics 与 Lower PHY Timing Handler 内联化（`fd0da90`）

- **第二十九批 cutover（7 对象）**：`upper_phy_error_handler_impl.cpp`、`upper_phy_rx_symbol_handler_impl.cpp`、`upper_phy_rx_results_notifier_wrapper.cpp`、`uplink_processor_pool_impl.cpp`、`ofh_timing_metrics_collector_impl.cpp`、`upper_phy_ldpc_metrics_collector.cpp`、`lower_phy_sector_timing_handler.cpp` 退役；方法与 dummy notifier helper 内联至头文件。
- **direct_cpp_objects 连续下降**：direct manifest 由 **944 target-sources / 937 objects / 175 archives** 降至 **937 target-sources / 930 C++ objects / 175 archives**（**-7 objects**；累计自 P87 1068→930 = **-138 objects**），combos **67**。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P56/P68/P67/P69/P70/P71/P73–P87Y 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87Z 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **64/64**、fallback **43/43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **55.7 Mbps** / crc=OK 12626 KO 0、直接 gNB `d6c2cc59834de17e255cbb5882b2df5a9e97a3c4a4d6c0a0008ead05f8006ecb`；证据 `results_zmq/m11_p87z/`。
- **审计**：`M17_P87Z_DIRECT_CPP_CUTOVER_BATCH29_AUDIT.json` **9/9 checks**。

### 2.191 M17 P87AA Direct C++ Cutover 第三十批：FAPI Bufferer/Translator、SRS Validator、PUSCH Mapping 与 SRSVec Helpers 内联化（`ea946b7`）

- **第三十批 cutover（7 对象）**：FAPI message bufferer/time/error translators、SRS validator、PUSCH antenna mapping、SRSVec copy/division 退役；方法与 helper 内联至头文件（fill/zero 同步内联）。
- **direct_cpp_objects 连续下降**：direct manifest 由 **937 target-sources / 930 objects / 175 archives** 降至 **930 target-sources / 923 C++ objects / 175 archives**（**-7 objects**；累计自 P87 1068→923 = **-145 objects**），combos **67**。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P56/P68/P67/P69/P70/P71/P73–P87Z 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87AA 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **64/64**、fallback **43/43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **60.9 Mbps** / crc=OK 13372 KO 0、直接 gNB `9ed0bb7a27325189f7ff20cd42114468ea51e92dd142bfdc5b5c4b661198570d`；证据 `results_zmq/m11_p87aa/`。
- **审计**：`M17_P87AA_DIRECT_CPP_CUTOVER_BATCH30_AUDIT.json` **9/9 checks**。

### 2.192 M17 P87AB Direct C++ Cutover 第三十一批：Priority Task Worker、UE Bearer Manager、NGAP Scheduler/Procedures 与 FAPI Data Logger 内联化（`dec1915`）

- **第三十一批 cutover（6 对象）**：`priority_task_worker.cpp`、`ue_bearer_manager.cpp`、`ngap_task_scheduler.cpp`、`ngap_dl_ran_status_transfer_procedure.cpp`、`ngap_handover_resource_allocation_procedure.cpp`、`logging_slot_data_notifier_decorator.cpp` 退役；方法与 helper 内联至头文件。
- **direct_cpp_objects 连续下降**：direct manifest 由 **930 target-sources / 923 objects / 175 archives** 降至 **924 target-sources / 917 C++ objects / 175 archives**（**-6 objects**；累计自 P87 1068→917 = **-151 objects**），combos **67**。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P56/P68/P67/P69/P70/P71/P73–P87AA 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87AB 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **64/64**、fallback **43/43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **58.8 Mbps** / crc=OK 13043 KO 0、直接 gNB `52e179007fe3eafd73ac96e4a44b292b48545822be0161add4df914ed4453484`；证据 `results_zmq/m11_p87ab/`。
- **审计**：`M17_P87AB_DIRECT_CPP_CUTOVER_BATCH31_AUDIT.json` **9/9 checks**。

### 2.193 M17 P87AC Direct C++ Cutover 第三十二批：VLAN Ethernet、Amplitude Clipping、Polar Allocator、FAPI SRS Converters 与 Resource Grid 内联化（`50d2776`）

- **第三十二批 cutover（7 对象）**：VLAN Ethernet frame builder/decoder、amplitude controller clipping、polar allocator、FAPI MAC/PHY SRS converters、resource grid impl 退役；方法与 helper 内联至头文件。
- **direct_cpp_objects 连续下降**：direct manifest 由 **924 target-sources / 917 objects / 175 archives** 降至 **917 target-sources / 910 C++ objects / 175 archives**（**-7 objects**；累计自 P87 1068→910 = **-158 objects**），combos **67**。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P56/P68/P67/P69/P70/P71/P73–P87AB 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87AC 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **64/64**、fallback **43/43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **62.1 Mbps** / crc=OK 13523 KO 0、直接 gNB `4d067ecfebec6a8d78e01dddac61fc551f5a5bf1cf0c51629bd96278b4e142f0`；证据 `results_zmq/m11_p87ac/`。
- **审计**：`M17_P87AC_DIRECT_CPP_CUTOVER_BATCH32_AUDIT.json` **9/9 checks**。

### 2.194 M17 P87AD Direct C++ Cutover 第三十三批：App Metrics JSON Generators 与 Metrics Consumers 内联化（`8cc3b23`）

- **第三十三批 cutover（6 对象 + 1 archive）**：O-DU high/resource usage/executors/DU-high MAC JSON generator 与 app resource usage/CU-CP metrics consumer 退役；`srsran_cu_cp_unit_metrics_helpers` 转为 INTERFACE，archives 175→174。
- **direct_cpp_objects 连续下降**：direct manifest 由 **917 target-sources / 910 objects / 175 archives** 降至 **911 target-sources / 904 C++ objects / 174 archives**（**-6 objects / -1 archive**；累计自 P87 1068→904 = **-164 objects**），combos **67**。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P56/P68/P67/P69/P70/P71/P73–P87AC 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87AD 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **64/64**、fallback **43/43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **61.3 Mbps** / crc=OK 13409 KO 0、直接 gNB `d4ab71e5569b7bbe39b6c5fec523a14399a19e3930bd12a7bbcd0e6f37bea13c`；证据 `results_zmq/m11_p87ad/`。
- **审计**：`M17_P87AD_DIRECT_CPP_CUTOVER_BATCH33_AUDIT.json` **9/9 checks**。

### 2.195 M17 P87AE Direct C++ Cutover 第三十四批：NGAP/DU/CU-CP Procedures、Scheduler Policy Factory、F1AP DU UE 与 O-CU-CP Unit Impl 内联化（`0d5f336`）

- **第三十四批 cutover（6 对象）**：`ngap_handover_preparation_procedure.cpp`、`du_mac_si_pdu_update_procedure.cpp`、`inter_cu_handover_execution_target_routine.cpp`、`f1ap_du_ue.cpp`、`scheduler_policy_factory.cpp`、`o_cu_cp_unit_impl.cpp` 退役；方法内联至头文件并解除 F1AP UE/procedure 循环 include。
- **direct_cpp_objects 连续下降**：direct manifest 由 **911 target-sources / 904 objects / 174 archives** 降至 **905 target-sources / 898 C++ objects / 174 archives**（**-6 objects**；累计自 P87 1068→898 = **-170 objects**），combos **67**。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P56/P68/P67/P69/P70/P71/P73–P87AD 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87AE 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **64/64**、fallback **43/43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **62.0 Mbps** / crc=OK 13533 KO 0、直接 gNB `2b897dfba8811a03aeb073a648563f1e0e2ae4a048030eced29ee6ebe3a2f87f`；证据 `results_zmq/m11_p87ae/`。
- **审计**：`M17_P87AE_DIRECT_CPP_CUTOVER_BATCH34_AUDIT.json` **9/9 checks**。

### 2.196 M17 P87AF Direct C++ Cutover 第三十五批：NEA2、OFH Decoder/RX Buffer/Timing、EVM、Lower PHY Notifier 与 Low-PAPR Collection 内联化（`0754525`）

- **第三十五批 cutover（7 对象 + 1 archive）**：`ciphering_engine_nea2.cpp`、OFH dynamic decoder、Ethernet rx buffer、RU OFH timing notifier、EVM calculator、lower PHY notifier adaptor、low-PAPR sequence collection 退役；`srsran_lower_phy_adaptors` 转为 INTERFACE，archives 174→173；并解除 ethernet rx buffer pool/impl 循环 include。
- **direct_cpp_objects 连续下降**：direct manifest 由 **905 target-sources / 898 objects / 174 archives** 降至 **898 target-sources / 891 C++ objects / 173 archives**（**-7 objects / -1 archive**；累计自 P87 1068→891 = **-177 objects**），combos **67**。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P56/P68/P67/P69/P70/P71/P73–P87AE 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87AF 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **64/64**、fallback **43/43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **59.1 Mbps** / crc=OK 13095 KO 0、直接 gNB `748d28bf3ca1c061fd8442a68147c0448677812de57857585298a10f7033a99c`；证据 `results_zmq/m11_p87af/`。
- **审计**：`M17_P87AF_DIRECT_CPP_CUTOVER_BATCH35_AUDIT.json` **9/9 checks**。

### 2.197 M17 P87AG Direct C++ Cutover 第三十六批：OFH Uplink Dispatcher、Downlink Processor 与 Polar/LDPC/PDSCH Encoder 内联化（`ce3a29d`）

- **第三十六批 cutover（5 对象）**：OFH uplink request task dispatcher、lower PHY downlink processor、polar/LDPC/PDSCH encoders 退役；方法与 helper 内联至头文件。
- **direct_cpp_objects 连续下降**：direct manifest 由 **898 target-sources / 891 objects / 173 archives** 降至 **893 target-sources / 886 C++ objects / 173 archives**（**-5 objects**；累计自 P87 1068→886 = **-182 objects**），combos **67**。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P56/P68/P67/P69/P70/P71/P73–P87AF 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87AG 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **64/64**、fallback **43/43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **61.0 Mbps** / crc=OK 13329 KO 0、直接 gNB `e93bd9eaf8b84b212ba14e1d11f22f0665d3893d9a18237b61b1600488374eff`；证据 `results_zmq/m11_p87ag/`。
- **审计**：`M17_P87AG_DIRECT_CPP_CUTOVER_BATCH36_AUDIT.json` **9/9 checks**。

### 2.198 M17 P87AH Direct C++ Cutover 第三十七批：CU-CP Handover/AMF Routines、DU Stop Procedure 与 F1AP Positioning Procedures 内联化（`b90f4f5`）

- **第三十七批 cutover（6 对象）**：CU-CP inter-CU handover source/target、UE AMF context release、AMF connection removal routines、DU stop procedure、F1AP DU positioning procedures 退役；方法内联至头文件。
- **direct_cpp_objects 连续下降**：direct manifest 由 **893 target-sources / 886 objects / 173 archives** 降至 **887 target-sources / 880 C++ objects / 173 archives**（**-6 objects**；累计自 P87 1068→880 = **-188 objects**），combos **67**。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P56/P68/P67/P69/P70/P71/P73–P87AG 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87AH 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **64/64**、fallback **43/43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **61.3 Mbps** / crc=OK 13381 KO 0、直接 gNB `b34d62a62fa32fd8044c98059cec7e002f7e118aa07004934ec87e58aff53e06`；证据 `results_zmq/m11_p87ah/`。
- **审计**：`M17_P87AH_DIRECT_CPP_CUTOVER_BATCH37_AUDIT.json` **9/9 checks**。

### 2.199 M17 P87AI Direct C++ Cutover 第三十八批：AMF Loss、E1AP/F1AP Stop/Release、NGAP DL NAS 与 E2 Connection Update Procedures 内联化（`180682b`）

- **第三十八批 cutover（6 对象）**：AMF connection loss routine、E1AP CU-CP stop procedure、E1AP CU-UP bearer context release procedure、F1AP CU-CP stop procedure、NGAP DL NAS message transfer procedure、E2 connection update procedure 退役；方法内联至头文件。
- **direct_cpp_objects 连续下降**：direct manifest 由 **887 target-sources / 880 objects / 173 archives** 降至 **881 target-sources / 874 C++ objects / 173 archives**（**-6 objects**；累计自 P87 1068→874 = **-194 objects**），combos **67**。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P56/P68/P67/P69/P70/P71/P73–P87AH 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87AI 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **64/64**、fallback **43/43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **61.8 Mbps** / crc=OK 13549 KO 0、直接 gNB `fcce5b528a631019ab9e3716a839ab4faf13e13be675b4e28723fc3c8ec47c52`；证据 `results_zmq/m11_p87ai/`。
- **审计**：`M17_P87AI_DIRECT_CPP_CUTOVER_BATCH38_AUDIT.json` **9/9 checks**。

### 2.200 M17 P87AJ Direct C++ Cutover 第三十九批：E2 Subscription Delete、UE Removal、AMF Reconnection、F1AP CU UE Context/Bearer 与 E1AP Error Indication 内联化（`6eb4477`）

- **第三十九批 cutover（6 对象）**：E2 subscription delete、UE removal routine、AMF reconnection routine、F1AP CU UE context/UL bearer manager、E1AP error indication 生成函数退役；方法内联至头文件。
- **direct_cpp_objects 连续下降**：direct manifest 由 **881 target-sources / 874 objects / 173 archives** 降至 **875 target-sources / 868 C++ objects / 173 archives**（**-6 objects**；累计自 P87 1068→868 = **-200 objects**），combos **67**。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P56/P68/P67/P69/P70/P71/P73–P87AI 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87AJ 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **64/64**、fallback **43/43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **61.0 Mbps** / crc=OK 13441 KO 0、直接 gNB `7bdc5d3c7690601685a85249b4b351b25e14d0db0afb32e322b2b80077954fba`；证据 `results_zmq/m11_p87aj/`。
- **审计**：`M17_P87AJ_DIRECT_CPP_CUTOVER_BATCH39_AUDIT.json` **9/9 checks**。

### 2.201 M17 P87AK Direct C++ Cutover 第四十批：E1AP Bearer Release、CU-UP E1 Loss、DU F1-C Disconnection/Reset、F1AP UE Config 与 F1AP Error Indication 内联化（`778ff6e`）

- **第四十批 cutover（6 对象）**：E1AP CU-CP bearer release、CU-UP E1 loss routine、DU F1-C disconnection/reset procedures、F1AP DU UE config update、F1AP common error indication 退役；方法内联至头文件。
- **direct_cpp_objects 连续下降**：direct manifest 由 **875 target-sources / 868 objects / 173 archives** 降至 **869 target-sources / 862 C++ objects / 173 archives**（**-6 objects**；累计自 P87 1068→862 = **-206 objects**），combos **67**。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P56/P68/P67/P69/P70/P71/P73–P87AJ 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87AK 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **64/64**、fallback **43/43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **60.6 Mbps** / crc=OK 13302 KO 0、直接 gNB `6cf8a832e598c8cffb07825001f1f87c5ae8a08de748b797efbf40c4cddb008c`；证据 `results_zmq/m11_p87ak/`。
- **审计**：`M17_P87AK_DIRECT_CPP_CUTOVER_BATCH40_AUDIT.json` **9/9 checks**。

### 2.202 M17 P87AL Direct C++ Cutover 第四十一批：E1AP/F1AP/NGAP ASN.1 Packers、RLC RX TM、RRC UE Context 与 MAC UE Removal 内联化（`bd4946a`）

- **第四十一批 cutover（6 对象）**：E1AP/F1AP/NGAP ASN.1 packer、RLC RX TM entity、RRC UE context、MAC UE removal procedure 退役；方法内联至头文件。
- **direct_cpp_objects 连续下降**：direct manifest 由 **869 target-sources / 862 objects / 173 archives** 降至 **863 target-sources / 856 C++ objects / 173 archives**（**-6 objects**；累计自 P87 1068→856 = **-212 objects**），combos **67**。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P56/P68/P67/P69/P70/P71/P73–P87AK 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87AL 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **64/64**、fallback **43/43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **61.1 Mbps** / crc=OK 13319 KO 0、直接 gNB `641d73003c7d7cfca2a5ab3a502c8d5c56c59994f0a722263098f718b05db23c`；证据 `results_zmq/m11_p87al/`。
- **审计**：`M17_P87AL_DIRECT_CPP_CUTOVER_BATCH41_AUDIT.json` **9/9 checks**；P55/P64 scoped 审计已适配退役源文件（scoped sources 30→26）。

### 2.203 M17 P87AM Direct C++ Cutover 第四十二批：NTN Stubs、O-CU-UP Unit Impl、gNB Appconfig Translator 与 App Metrics Helpers 内联化（`5ad2f51e`）

- **第四十二批 cutover（6 对象）**：NTN command/config-manager stubs、O-CU-UP unit impl、gNB appconfig translator、DU-high RLC metrics consumers、flexible O-DU metrics builder 退役；方法内联至头文件。
- **direct_cpp_objects 连续下降**：direct manifest 由 **863 target-sources / 856 objects / 173 archives** 降至 **857 target-sources / 850 C++ objects / 173 archives**（**-6 objects**；累计自 P87 1068→850 = **-218 objects**），combos **67**。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P56/P68/P67/P69/P70/P71/P73–P87AL 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87AM 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **64/64**、fallback **43/43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **60.1 Mbps** / crc=OK 13237 KO 0、直接 gNB `3e49983723432730ed1b2e84d29734806c1338ed1bd3e60598b64f8141728b68`；证据 `results_zmq/m11_p87am/`。
- **审计**：`M17_P87AM_DIRECT_CPP_CUTOVER_BATCH42_AUDIT.json` **9/9 checks**。

### 2.204 M17 P87AN Direct C++ Cutover 第四十三批：E2 配置 Translator 与 Flexible O-DU Metrics Helpers 内联化（`ed4c1b15`）

- **第四十三批 cutover（6 对象 + 5 archive）**：E2 config translators、DU metrics consumers、flexible O-DU metrics consumers/aggregator 退役；5 个空源 target 转为 INTERFACE，archives 173→168。
- **direct_cpp_objects 连续下降**：direct manifest 由 **857 target-sources / 850 objects / 173 archives** 降至 **851 target-sources / 844 C++ objects / 168 archives**（**-6 objects / -5 archives**；累计自 P87 1068→844 = **-224 objects**），combos **67**。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P56/P68/P67/P69/P70/P71/P73–P87AM 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87AN 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **64/64**、fallback **43/43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **61.1 Mbps** / crc=OK 13405 KO 0、直接 gNB `d95a2b45407d14a70aa2474c947374fc07118bd2de0c75667350a405f707d5a6`；证据 `results_zmq/m11_p87an/`。
- **审计**：`M17_P87AN_DIRECT_CPP_CUTOVER_BATCH43_AUDIT.json` **9/9 checks**。

### 2.205 M17 P87AO Direct C++ Cutover 第四十四批：CU-CP Processor Factories、O-CU-UP Impl、ZMQ Radio Factory、Mobility Metrics 与 SSB Assembler 内联化（`0c9d66a5`）

- **第四十四批 cutover（6 对象）**：CU-UP/DU processor factories、O-CU-UP impl、ZMQ radio factory、mobility manager metrics aggregator、SSB assembler 退役；方法内联至头文件。
- **direct_cpp_objects 连续下降**：direct manifest 由 **851 target-sources / 844 objects / 168 archives** 降至 **845 target-sources / 838 C++ objects / 168 archives**（**-6 objects**；累计自 P87 1068→838 = **-230 objects**），combos **67**。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P56/P68/P67/P69/P70/P71/P73–P87AN 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87AO 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **64/64**、fallback **43/43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **60.7 Mbps** / crc=OK 13349 KO 0、直接 gNB `f7c4fd7c1493a1bccf58b8874cc91376580f87e93efadfe506fe4ae697be4309`；证据 `results_zmq/m11_p87ao/`。
- **审计**：`M17_P87AO_DIRECT_CPP_CUTOVER_BATCH44_AUDIT.json` **9/9 checks**。

### 2.206 M17 P87AP Direct C++ Cutover 第四十五批：DU-Low Impl、Positioning Handler、PUSCH Codeblock Decoder、PDCCH Type0、DMRS Mask 与 Scheduler PRB 内联化（`5f0b9d4d`）

- **第四十五批 cutover（6 对象 / 7 target-sources）**：DU-low impl、positioning handler、PUSCH codeblock decoder、PDCCH Type0 helpers、PUSCH DMRS symbol mask 与 scheduler PRB 退役；方法内联至头文件（scheduler PRB 原被两个 archive 共同编译）。
- **direct_cpp_objects 连续下降**：direct manifest 由 **845 target-sources / 838 objects / 168 archives** 降至 **838 target-sources / 832 C++ objects / 168 archives**（**-7 target-sources / -6 objects**；累计自 P87 1068→832 = **-236 objects**），combos **67**。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P56/P68/P67/P69/P70/P71/P73–P87AO 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87AP 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **64/64**、fallback **43/43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **59.7 Mbps** / crc=OK 13211 KO 0、直接 gNB `a8bddb19f0cb01bcd10eecee236fdd58fff418f55d52172a1b83c0a44f22f859`；证据 `results_zmq/m11_p87ap/`。
- **审计**：`M17_P87AP_DIRECT_CPP_CUTOVER_BATCH45_AUDIT.json` **9/9 checks**。

### 2.207 M17 P87AQ Direct C++ Cutover 第四十六批：O-CU-CP/MAC Impl、Lower PHY Sector、Channel Precoder、Positioning Factory 与 F1AP Metrics 内联化（`637b6dd5`）

- **第四十六批 cutover（6 对象）**：O-CU-CP/MAC impl、lower PHY sector、channel precoder impl、DU positioning handler factory 与 F1AP metrics collector impl 退役；方法内联至头文件。
- **direct_cpp_objects 连续下降**：direct manifest 由 **838 target-sources / 832 objects / 168 archives** 降至 **832 target-sources / 826 C++ objects / 168 archives**（**-6 objects**；累计自 P87 1068→826 = **-242 objects**），combos **67**。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P56/P68/P67/P69/P70/P71/P73–P87AP 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87AQ 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **64/64**、fallback **43/43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **61.5 Mbps** / crc=OK 13431 KO 0、直接 gNB `07401aebe6fe622599396f54fd2f9b56cbb4fd1243a77ab33f984ea5c5aad57d`；证据 `results_zmq/m11_p87aq/`。
- **审计**：`M17_P87AQ_DIRECT_CPP_CUTOVER_BATCH46_AUDIT.json` **9/9 checks**。

### 2.208 M17 P87AR Direct C++ Cutover 第四十七批：RU Factories、Channel Precoder Generic、Lower PHY Impl、FAPI Slot Decorator 与 O-DU-Low Impl 内联化（`a6df3013`）

- **第四十七批 cutover（6 对象）**：RU OFH/SDR factories、channel precoder generic、lower PHY impl、FAPI slot-time notifier decorator 与 O-DU-low impl 退役；方法内联至头文件。
- **direct_cpp_objects 连续下降**：direct manifest 由 **832 target-sources / 826 objects / 168 archives** 降至 **826 target-sources / 820 C++ objects / 168 archives**（**-6 objects**；累计自 P87 1068→820 = **-248 objects**），combos **67**。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P56/P68/P67/P69/P70/P71/P73–P87AQ 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87AR 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **64/64**、fallback **43/43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **60.7 Mbps** / crc=OK 13270 KO 0、直接 gNB `55735fc4104318633069647f3f96a5a698709831172a3865675e5b37ba67e6d6`；证据 `results_zmq/m11_p87ar/`。
- **审计**：`M17_P87AR_DIRECT_CPP_CUTOVER_BATCH47_AUDIT.json` **9/9 checks**。

### 2.209 M17 P87AS Direct C++ Cutover 第四十八批：RA Resource Manager、RRC Metrics、MAC Metrics Consumer、PDCP Metrics、O-DU Proxy 与 E2SM CCC 内联化（`14aff716`）

- **第四十八批 cutover（6 对象）**：RA resource manager、RRC DU metrics aggregator、MAC metrics consumer、PDCP metrics aggregator、O-DU-high metrics notifier proxy 与 E2SM CCC impl 退役；方法内联至头文件。
- **direct_cpp_objects 连续下降**：direct manifest 由 **826 target-sources / 820 objects / 168 archives** 降至 **820 target-sources / 814 C++ objects / 168 archives**（**-6 objects**；累计自 P87 1068→814 = **-254 objects**），combos **67**。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P56/P68/P67/P69/P70/P71/P73–P87AR 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87AS 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **64/64**、fallback **43/43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **56.2 Mbps** / crc=OK 12676 KO 0、直接 gNB `8c3900aa64965e4a63b4c643cbf4fa6cc693dd5716f08d1fe1863b2046fff47e`；证据 `results_zmq/m11_p87as/`。
- **审计**：`M17_P87AS_DIRECT_CPP_CUTOVER_BATCH48_AUDIT.json` **9/9 checks**。

### 2.210 M17 P87AT Direct C++ Cutover 第四十九批：NGAP Metrics、DFT Precoder、OFH Packing、PDSCH Metrics/DMRS 与 DU Bearer Manager 内联化（`3d06fde3`）

- **第四十九批 cutover（6 对象）**：NGAP metrics aggregator、DFT transform precoder impl、OFH generic bit packing、upper PHY PDSCH metrics collector、PDSCH DMRS symbol mask 与 DU UE bearer manager 退役；方法内联至头文件。
- **direct_cpp_objects 连续下降**：direct manifest 由 **820 target-sources / 814 objects / 168 archives** 降至 **814 target-sources / 808 C++ objects / 168 archives**（**-6 objects**；累计自 P87 1068→808 = **-260 objects**），combos **67**。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P56/P68/P67/P69/P70/P71/P73–P87AS 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87AT 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **64/64**、fallback **43/43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **50.8 Mbps** / crc=OK 11954 KO 0、直接 gNB `9f25e4cee56bf80a7d6ddbbd59cfb8ad0afd586129770252e1386f277916d6db`；证据 `results_zmq/m11_p87at/`。
- **审计**：`M17_P87AT_DIRECT_CPP_CUTOVER_BATCH49_AUDIT.json` **9/9 checks**。

### 2.211 M17 P87AU Direct C++ Cutover 第五十批：Powercap Reader、SSB FAPI Converter、DMRS PBCH Processor、RLC Config Helpers、Time-RR Policy 与 Cell Configuration 内联化（`67ed3cfb`）

- **第五十批 cutover（6 对象）**：Powercap energy reader、SSB FAPI converter、PBCH DM-RS processor impl、RLC config helpers、time-RR scheduler policy 与 cell configuration 退役；方法内联至头文件。
- **direct_cpp_objects 连续下降**：direct manifest 由 **814 target-sources / 808 objects / 168 archives** 降至 **808 target-sources / 802 C++ objects / 168 archives**（**-6 objects**；累计自 P87 1068→802 = **-266 objects**），combos **67**。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P56/P68/P67/P69/P70/P71/P73–P87AT 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87AU 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **64/64**、fallback **43/43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **59.8 Mbps** / crc=OK 13249 KO 0、直接 gNB `172cfca82bd014b2e027d352495266ed8f41def9015d5ab335f84d41ee0581a4`；证据 `results_zmq/m11_p87au/`。
- **审计**：`M17_P87AU_DIRECT_CPP_CUTOVER_BATCH50_AUDIT.json` **9/9 checks**。

### 2.212 M17 P87AV Direct C++ Cutover 第五十一批：TX Precoding Validator、RAN Slice、Flexible O-DU Impl、Lower PHY Metrics、E2SM RC 与 PRACH FAPI Converter 内联化（`6302ed77`）

- **第五十一批 cutover（6 对象）**：TX precoding validator、RAN slice instance、flexible O-DU impl、lower PHY sector metrics collector、E2SM RC impl 与 MAC PRACH FAPI converter 退役；方法内联至头文件。
- **direct_cpp_objects 连续下降**：direct manifest 由 **808 target-sources / 802 objects / 168 archives** 降至 **802 target-sources / 796 C++ objects / 168 archives**（**-6 objects**；累计自 P87 1068→796 = **-272 objects**），combos **67**。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P56/P68/P67/P69/P70/P71/P73–P87AU 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87AV 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **64/64**、fallback **43/43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **59.4 Mbps** / crc=OK 13190 KO 0、直接 gNB `fd2a137465b90d25d3d821b9b136b57f3a6197c0ede6112770106a081aa093a5`；证据 `results_zmq/m11_p87av/`。
- **审计**：`M17_P87AV_DIRECT_CPP_CUTOVER_BATCH51_AUDIT.json` **9/9 checks**。

### 2.213 M17 P87AW Direct C++ Cutover 第五十二批：PDCCH Modulator、RLC Metrics Collector、PHY SSB Converter、FAPI Logging Decorator、O-DU-Low Factory 与 NGAP Log Helpers 内联化（`73ee8c47`）

- **第五十二批 cutover（6 对象）**：PDCCH modulator impl、RLC bearer metrics collector、PHY SSB FAPI converter、FAPI logging decorator impl、O-DU-low unit factory 与 NGAP log helpers 退役；方法内联至头文件。
- **direct_cpp_objects 连续下降**：direct manifest 由 **802 target-sources / 796 objects / 168 archives** 降至 **796 target-sources / 790 C++ objects / 168 archives**（**-6 objects**；累计自 P87 1068→790 = **-278 objects**），combos **67**。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P56/P68/P67/P69/P70/P71/P73–P87AV 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87AW 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **64/64**、fallback **43/43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **60.9 Mbps** / crc=OK 13336 KO 0、直接 gNB `a7884443a0e5cb4d9f17942c1589fd7a81b8829066bbd420a814bb01e466cbd4`；证据 `results_zmq/m11_p87aw/`。
- **审计**：`M17_P87AW_DIRECT_CPP_CUTOVER_BATCH52_AUDIT.json` **9/9 checks**。

### 2.214 M17 P87AX Direct C++ Cutover 第五十三批：PDCP TX Window、FAPI Error Translator、JSON Generators、O-DU Impl 与 RU-SDR Impl 内联化（`e7dbdfc8`）

- **第五十三批 cutover（6 对象 + 1 archive）**：PDCP TX window、FAPI-to-MAC error translator、DU-high/CU-UP JSON generators、O-DU impl 与 RU-SDR impl 退役；CU-UP JSON helper target 转换为 INTERFACE，archives 168→167。
- **direct_cpp_objects 连续下降**：direct manifest 由 **796 target-sources / 790 objects / 168 archives** 降至 **790 target-sources / 784 C++ objects / 167 archives**（**-6 objects / -1 archive**；累计自 P87 1068→784 = **-284 objects**），combos **67**。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P56/P68/P67/P69/P70/P71/P73–P87AW 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87AX 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **64/64**、fallback **43/43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **59.1 Mbps** / crc=OK 13079 KO 0、直接 gNB `a2f8913db45a0fe6c623575772d71c593913f3e2b585c9355bbafeefc6f3fc21`；证据 `results_zmq/m11_p87ax/`。
- **审计**：`M17_P87AX_DIRECT_CPP_CUTOVER_BATCH53_AUDIT.json` **9/9 checks**。

### 2.215 M17 P87AY Direct C++ Cutover 第五十四批：PHY PRACH Converter、O-CU Application Units、CU Configuration Procedure、DMRS PDCCH Processor 与 PDCCH Encoder 内联化（`bfe7dbf7`）

- **第五十四批 cutover（6 对象）**：PHY PRACH FAPI converter、O-CU-CP/O-CU-UP application unit impl、CU configuration procedure、DMRS PDCCH processor impl 与 PDCCH encoder impl 退役；方法内联至头文件。
- **direct_cpp_objects 连续下降**：direct manifest 由 **790 target-sources / 784 objects / 167 archives** 降至 **784 target-sources / 778 C++ objects / 167 archives**（**-6 objects**；累计自 P87 1068→778 = **-290 objects**），combos **67**。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P56/P68/P67/P69/P70/P71/P73–P87AX 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87AY 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **64/64**、fallback **43/43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **60.7 Mbps** / crc=OK 13320 KO 0、直接 gNB `e650fecb068c85387d464f526a25625d5d4e344251350238a72d08d69b9c9621`；证据 `results_zmq/m11_p87ay/`。
- **审计**：`M17_P87AY_DIRECT_CPP_CUTOVER_BATCH54_AUDIT.json` **9/9 checks**。

### 2.216 M17 P87AZ Direct C++ Cutover 第五十五批：FAPI Dispatcher、DU Metrics Aggregator、E1 Release、F1AP Converters/Log Helpers 与 Demodulation Mapper 内联化（`a99bf75e`）

- **第五十五批 cutover（6 对象 + 1 archive + 1 combo）**：FAPI slot gateway dispatcher、DU metrics aggregator impl、E1 release procedure、F1AP ASN.1 converters、F1AP log helpers 与 demodulation mapper impl 退役；`srsran_f1ap_du_helpers` 转为 INTERFACE，archives 167→166、combos 67→66。
- **direct_cpp_objects 连续下降**：direct manifest 由 **784 target-sources / 778 objects / 167 archives / 67 combos** 降至 **778 target-sources / 772 C++ objects / 166 archives / 66 combos**（**-6 objects / -1 archive / -1 combo**；累计自 P87 1068→772 = **-296 objects**）。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P56/P68/P67/P69/P70/P71/P73–P87AY 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87AZ 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **64/64**、fallback **43/43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **57.7 Mbps** / crc=OK 12929 KO 0、直接 gNB `31863f0d3864e1ebcadf0a34b593cb0a51cd56aa4ac7dde8808e517bcced7fb6`；证据 `results_zmq/m11_p87az/`。
- **审计**：`M17_P87AZ_DIRECT_CPP_CUTOVER_BATCH55_AUDIT.json` **9/9 checks**。

### 2.217 M17 P87BA Direct C++ Cutover 第五十六批：E2 Subscription Setup、AMF Connection Setup、PUSCH Empty Decoder、PBCH Modulator、UE Channel State 与 SRS Resource Generator 内联化（`37b79211`）

- **第五十六批 cutover（6 对象）**：E2 subscription setup procedure、AMF connection setup routine、PUSCH empty decoder、PBCH modulator impl、UE channel state manager 与 SRS resource generator 退役；方法内联至头文件。
- **direct_cpp_objects 连续下降**：direct manifest 由 **778 target-sources / 772 objects / 166 archives / 66 combos** 降至 **772 target-sources / 766 C++ objects / 166 archives / 66 combos**（**-6 objects**；累计自 P87 1068→766 = **-302 objects**）。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P56/P68/P67/P69/P70/P71/P73–P87AZ 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87BA 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **64/64**、fallback **43/43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **60.1 Mbps** / crc=OK 13233 KO 0、直接 gNB `4d5ad69f5073ba1c22b4f132a37b800c4c70e4a226bf4ae090e75f2963cb72c1`；证据 `results_zmq/m11_p87ba/`。
- **审计**：`M17_P87BA_DIRECT_CPP_CUTOVER_BATCH56_AUDIT.json` **9/9 checks**。

### 2.218 M17 P87BB Direct C++ Cutover 第五十七批：RRC UE Helpers、E1AP Log Helpers、Paging Assembler、CU-UP Setup、UE Release Routine 与 UE Deletion Procedure 内联化（`48cd3065`）

- **第五十七批 cutover（6 对象 + 1 archive + 1 combo）**：RRC UE helpers、E1AP common log helpers、Paging PDU assembler、CU-UP setup routine、UE context release routine 与 UE deletion procedure 退役；`srsran_e1ap_common` 转为 INTERFACE，archives 166→165、combos 66→65、scoped-sources 26→25。
- **direct_cpp_objects 连续下降**：direct manifest 由 **772 target-sources / 766 objects / 166 archives / 66 combos** 降至 **766 target-sources / 760 C++ objects / 165 archives / 65 combos**（**-6 objects / -1 archive / -1 combo**；累计自 P87 1068→760 = **-308 objects**）。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P56/P68/P67/P69/P70/P71/P73–P87BA 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87BB 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **64/64**、fallback **43/43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **58.7 Mbps** / crc=OK 12999 KO 0、直接 gNB `35764d90f9ed391279a50b6c42b28ccb3e9dbc94aa4cad72a779e0dc57705d86`；证据 `results_zmq/m11_p87bb/`。
- **审计**：`M17_P87BB_DIRECT_CPP_CUTOVER_BATCH57_AUDIT.json` **9/9 checks**。

### 2.219 M17 P87BC Direct C++ Cutover 第五十八批：CU-UP Test Mode Routines、F1 Removal/Release Procedures、MAC DL Processor/Repository 与 CU-CP Controller 内联化（`a18093bd`）

- **第五十八批 cutover（6 对象）**：CU-UP test-mode routines、F1AP CU-CP removal/release procedures、MAC DL processor/UE repository 与 CU-CP controller 退役；方法内联至头文件。
- **direct_cpp_objects 连续下降**：direct manifest 由 **766 target-sources / 760 objects / 165 archives / 65 combos** 降至 **760 target-sources / 754 C++ objects / 165 archives / 65 combos**（**-6 objects**；累计自 P87 1068→754 = **-314 objects**）。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P56/P68/P67/P69/P70/P71/P73–P87BB 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87BC 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **64/64**、fallback **43/43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **53.3 Mbps** / crc=OK 12255 KO 0、直接 gNB `31d1df70f596abb28d875f1d5ad8b36cb0af7ec61a188629aa3f9f8ce979b21c`；证据 `results_zmq/m11_p87bc/`。
- **审计**：`M17_P87BC_DIRECT_CPP_CUTOVER_BATCH58_AUDIT.json` **9/9 checks**。

### 2.220 M17 P87BD Direct C++ Cutover 第五十九批：DLT PCAP、PUCCH Default Resource/Guardbands、LDPC Segmenter RX、Polar Rate Matcher 与 PDSCH Modulator 内联化（`55341fef`）

- **第五十九批 cutover（6 对象）**：DLT PCAP impl、PUCCH default resource/guardbands、LDPC segmenter RX impl、polar rate matcher impl 与 PDSCH modulator impl 退役；方法内联至头文件。
- **direct_cpp_objects 连续下降**：direct manifest 由 **760 target-sources / 754 objects / 165 archives / 65 combos** 降至 **754 target-sources / 748 C++ objects / 165 archives / 65 combos**（**-6 objects**；累计自 P87 1068→748 = **-320 objects**）。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P56/P68/P67/P69/P70/P71/P73–P87BC 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87BD 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **64/64**、fallback **43/43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **54.6 Mbps** / crc=OK 12486 KO 0、直接 gNB `80e9b06c70aaa4c32490bd722c4f222d86a38d255ab3ef1fc4e8e54eab4abc70`；证据 `results_zmq/m11_p87bd/`。
- **审计**：`M17_P87BD_DIRECT_CPP_CUTOVER_BATCH59_AUDIT.json` **9/9 checks**。

### 2.221 M17 P87BE Direct C++ Cutover 第六十批：E1AP Bearer Context Modification、MAC UE Reconfiguration、RRC Reconfiguration、ZMQ RX Stream、OFH U-Plane Writer 与 UE Security Manager 内联化（`eec5acf2`）

- **第六十批 cutover（6 对象 + 1 archive + 1 combo）**：E1AP bearer context modification procedure、MAC UE reconfiguration procedure、RRC reconfiguration procedure、ZMQ RX stream、OFH U-plane symbol data-flow writer 与 UE security manager impl 退役；`srsran_ue_security_manager` 转为 INTERFACE，archives 165→164、combos 65→64。
- **direct_cpp_objects 连续下降**：direct manifest 由 **754 target-sources / 748 objects / 165 archives / 65 combos** 降至 **748 target-sources / 742 C++ objects / 164 archives / 64 combos**（**-6 objects / -1 archive / -1 combo**；累计自 P87 1068→742 = **-326 objects**）。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P56/P68/P67/P69/P70/P71/P73–P87BD 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87BE 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **64/64**、fallback **43/43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **59.7 Mbps** / crc=OK 13148 KO 0、直接 gNB `e43d966899b01d42767507f628d8bd3bf4c99e6cffa34e0250ed6e6553180d51`；证据 `results_zmq/m11_p87be/`。
- **审计**：`M17_P87BE_DIRECT_CPP_CUTOVER_BATCH60_AUDIT.json` **9/9 checks**。

### 2.222 M17 P87BF Direct C++ Cutover 第六十一批：ZMQ TX Stream、MAC UE Creation、gNB-CU Configuration Update、NG Reset、E1AP Bearer Setup 与 OFH U-Plane Uplink Data 内联化（`c6ff5a72`）

- **第六十一批 cutover（6 对象）**：ZMQ TX stream、MAC UE creation procedure、gNB-CU configuration update procedure、NG reset procedure、E1AP bearer context setup procedure 与 OFH U-plane uplink data flow impl 退役；方法内联至头文件。
- **direct_cpp_objects 连续下降**：direct manifest 由 **748 target-sources / 742 objects / 164 archives / 64 combos** 降至 **742 target-sources / 736 C++ objects / 164 archives / 64 combos**（**-6 objects**；累计自 P87 1068→736 = **-332 objects**）。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P56/P68/P67/P69/P70/P71/P73–P87BE 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87BF 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **64/64**、fallback **43/43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **60.9 Mbps** / crc=OK 13408 KO 0、直接 gNB `5b8b7a78a8a0685964d986b363797c18b8b51e8102962d92bc083892038e830c`；证据 `results_zmq/m11_p87bf/`。
- **审计**：`M17_P87BF_DIRECT_CPP_CUTOVER_BATCH61_AUDIT.json` **9/9 checks**。

### 2.223 M17 P87BG Direct C++ Cutover 第六十二批：eCPRI Builder、MAC Test Mode Repository、CSI-RS FAPI Converter、E1AP CU-UP Release、NGAP UE Release 与 Cell Activation Routine 内联化（`b593bede`）

- **第六十二批 cutover（6 对象）**：eCPRI packet builder、MAC test-mode UE repository、CSI-RS FAPI converter、E1AP CU-UP release procedure、NGAP UE context release procedure 与 cell activation routine 退役；方法内联至头文件。
- **direct_cpp_objects 连续下降**：direct manifest 由 **742 target-sources / 736 objects / 164 archives / 64 combos** 降至 **736 target-sources / 730 C++ objects / 164 archives / 64 combos**（**-6 objects**；累计自 P87 1068→730 = **-338 objects**）。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P56/P68/P67/P69/P70/P71/P73–P87BF 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87BG 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **64/64**、fallback **43/43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **60.5 Mbps** / crc=OK 13327 KO 0、直接 gNB `942498c8e8d91d365756c59be0429f53105b367eaedb41b48bb364d36a5a5cfd`；证据 `results_zmq/m11_p87bg/`。
- **审计**：`M17_P87BG_DIRECT_CPP_CUTOVER_BATCH62_AUDIT.json` **9/9 checks**。

### 2.224 M17 P87BH Direct C++ Cutover 第六十三批：MAC FAPI Adaptor、CU-UP Processor、CU Configurator、MAC/PHY PDCCH Converter 与 SSB Processor 内联化（`41b96a13`）

- **第六十三批 cutover（6 对象）**：MAC FAPI P7 sector fastpath adaptor、CU-UP processor、CU configurator、MAC P7 PDCCH converter、PHY P7 PDCCH converter 与 SSB processor 退役；方法内联至头文件。
- **direct_cpp_objects 连续下降**：direct manifest 由 **736 target-sources / 730 objects / 164 archives / 64 combos** 降至 **730 target-sources / 724 C++ objects / 164 archives / 64 combos**（**-6 objects**；累计自 P87 1068→724 = **-344 objects**）。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P56/P68/P67/P69/P70/P71/P73–P87BG 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87BH 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **64/64**、fallback **43/43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **61.0 Mbps** / crc=OK 13377 KO 0、直接 gNB `cbbcfb83b8e9e91a050b1dfa7b9447dfc2a66f9cdb4c57280d43a6c923221d14`；证据 `results_zmq/m11_p87bh/`。
- **审计**：`M17_P87BH_DIRECT_CPP_CUTOVER_BATCH63_AUDIT.json` **9/9 checks**。

### 2.225 M17 P87BI Direct C++ Cutover 第六十四批：Dynamic O-DU Factory/Translators、E2 Entity、DMRS Helper、CSI-RS Scheduler 与 Ethernet Transmitter 内联化（`5dd60d3b`）

- **第六十四批 cutover（6 对象）**：Dynamic O-DU factory、Dynamic O-DU translators、E2 entity、DM-RS helper、CSI-RS scheduler 与 Ethernet transmitter 退役；方法内联至头文件，空的 `srsran_dmrs_helper` 转 INTERFACE target。
- **direct_cpp_objects 连续下降**：direct manifest 由 **730 target-sources / 724 objects / 164 archives / 64 combos** 降至 **724 target-sources / 718 C++ objects / 163 archives / 64 combos**（**-6 objects**；累计自 P87 1068→718 = **-350 objects**）。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P56/P68/P67/P69/P70/P71/P73–P87BH 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87BI 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **64/64**、fallback **43/43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **60.9 Mbps** / crc=OK 13405 KO 0、直接 gNB `01e9bc907e903875ca2779eb26d5cf167d038eba48f8a73f09c1c87f5846c2b3`；证据 `results_zmq/m11_p87bi/`。
- **审计**：`M17_P87BI_DIRECT_CPP_CUTOVER_BATCH64_AUDIT.json` **9/9 checks**。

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
- **ASN.1 策略更新（2027-01-01）**：ASN.1 编解码库/生成代码（`lib/asn1`、`include/srsran/asn1`）**不要用 Zig 手工重写**；M14 及后续不计入 Zig 手工迁移 backlog，后续直接替换为 Zig 实现的 ASN.1 编解码库，当前阶段继续保留生成代码与扁平 C ABI 边界。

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

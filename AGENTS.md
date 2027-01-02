<!-- SPDX-License-Identifier: CC-BY-4.0 -->

# AGENTS.md — srsRAN Project Zig Migration

## 背景与约束

- 活跃开发分支是 `zig-migration`，上游 `main` 已归档；不要向 `main` 合并或推送。
- 目标是把自研 C/C++ 逐步迁移到 Zig（见 `ZIG_MIGRATION_PLAN.md`）。第三方库、ASN.1 编解码库/生成代码（`lib/asn1`、`include/srsran/asn1`）保留，**不要用 Zig 手工重写 ASN.1 编解码库/生成代码**；后续会直接替换成 Zig 实现的 ASN.1 编解码库。当前协议/控制面遵循 `docs/migration/M6_ASN1_BOUNDARY.md` 的扁平 C ABI 边界方案。
- 采用绞杀者模式：Zig 实现纯算法/状态机/决策，C++ 保留薄适配层和现有 executor/定时器框架。每个迁移点必须保留 `#ifdef SRSRAN_USE_ZIG_*` 与 `#else` 路径，并保证全部 `ENABLE_ZIG_*=OFF` 可构建。
- 新文件保留仓库 AGPL-3.0 版权/SPDX 头；不要删除或改写生成文件。
- P45 最终双 B210 32 分钟长稳已通过：`results_b210_m15_final/`（1920s、`rf_failures=0`、双向 ping 0% loss、PDU Session + RRC NR reconfiguration 成功，gNB sha256 `1f7d8574...`）；审计 `docs/migration/M15_P45_B210_FINAL_AUDIT.json` 7/7 checks。
- 迁移进度与证据以 `docs/migration/TEST_MATRIX.md`、`docs/migration/M*_REPORT.md`、`docs/migration/DEV_WORKFLOW.md` 为准。M9 已通过；M10 已通过；M11 已完成（P0–P8d），M17 P85 完成第二批 cutover，direct_cpp_objects 1061→1055（-6），累计 -13；10/10 audit 通过、M17 P84 完成首轮物理 C++ cutover，direct_cpp_objects 1068→1061（-7），ROHC/trace 头文件内联化、M17 P83 完成真实 F1AP DeactivateTrace protocol IE container 生成与 C++ 位流差分（1192/1191 ABI、353/353 Zig、12/12 audit）、M17 P82 完成多层嵌套 SEQUENCE 递归生成与顶层 IE container 组合 schema 试点（1190/1189 ABI、352/352 Zig、13/13 audit）、M17 P81 完成 F1AP SuccessfulHOReportInformation-Item 生产 wrap（unbounded OCTET STRING + extension 回退，92 wrap、1182/1181 ABI、350/350 Zig）、M17 P80 完成生成器变长 OCTET/BIT STRING 与 SEQUENCE OF 支持及 Zig/C++ 差分验证（349/349 Zig、1180/1179 ABI、12/12 audit）、M17 P79 完成 schema bridge 32-bit 分块 bit IO 优化，pack ratio 降至 0.81x–1.13x、nr_cgi unpack 降至 1.45x，回归门禁 11/11 通过、M17 P72–P78 最终闭环完成：schema codec 生成器/嵌套/PDU 试点、生成式 C++ adapter、性能/ABI 评估全部通过；按指令不运行长稳、M17 P77 完成 schema codec Zig/C++ 性能与 flat adapter 对比及 ABI/代码体积增长评估（6 schema、1174/1173 ABI、90 wrap）、M17 P76 完成生成式 C++ flat schema adapter 与 6 个 bridge 统一接入、历史桥接审计规则收敛（ABI 1174/1173、wrap 90）、M17 P75 完成嵌套 schema 组合生成与 E1AP DRB-Failed-Item 组合试点（90 wrap、1174/1173 ABI、PDU 差距评估）、M17 P74 完成 fixed OCTET STRING/BIT STRING/presence-guard 生成支持与 F1AP NR-CGI 生产试点（88 wrap、1172/1171 ABI）、M17 P73 完成首个非 Cause SEQUENCE 生成 schema 的生产 link-wrap 接入（86 wrap、1170/1169 ABI）、M17 P72 完成 schema 生成器 SEQUENCE/constrained INTEGER/OPTIONAL 支持与自检夹具（既有 CHOICE 输出不变）、M17 P67–P71 完成三协议 schema codec 生产试点与生成器闭环（84 wrap、1168/1167 ABI、44 历史审计通过，无新增长稳测试）、M17 P70 完成多协议 schema codec 生成器扩展与 F1AP Cause 生产试点（84 wrap、1168/1167 ABI）、M17 P69 完成 JSON 驱动 schema codec 生成器与 E1AP Cause 第二协议生产试点（82 wrap、1166/1165 ABI）、M17 P68 固化 gate 全 14 Zig 库路径、manifest --check 防漂移和 B210 工具自检、M17 P67 完成 NGAP Cause schema codec link-wrap 生产路径接入（choice-Extensions fallback、64/64 oracle）、M17 P62–P66 完成 primitive 补齐至 78 wrap、manifest 自动生成、NGAP Cause schema codec 试点与 B210 工具入库（无新增长稳测试）、M17 P65 完成 NGAP Cause schema 级 Zig codec 试点（2 导出、扁平适配与 C++ fallback、62/62 oracle）、M17 P64 完成 direct gNB manifest 自动挂接 bridge/scoped 宏与逐字节再生成校验、M17 P63 完成 octet-string/bytes IO 7 个 wrap 符号接入（总 78）与 bridge 覆盖报告、M17 P62 完成 unconstrained whole-number/integer 24 个 wrap 符号接入（总 71）与差分测试、M17 P61 已完成最终闭包审计与双 B210 3 分钟长稳回归（180s、rf_failures=0、双向 180/180 0% loss，47 wrap 单一来源），M17 全部收口、M17 P60 完成 REAL 原语 2 个 wrap 符号（总 47）接入 Zig bit/length 原语与差分测试，ASN.1 oracle 56/56 双边，48 白名单不变、M17 P59 完成 restricted-string 2 个 wrap 符号（总 45）接入 Zig bit/length/constrained 原语与差分测试，ASN.1 oracle 55/55 双边，48 白名单不变、M17 P58 完成 bitstring_utils 3 个 wrap 符号（总 43）接入 Zig bit/length 原语与差分测试，ASN.1 oracle 54/54 双边，48 白名单不变、M17 P57 已完成 40 个 wrap 符号配置单一来源（canonical 文件驱动 CMake 与 direct gNB），历史审计与全门禁通过、M17 P56 完成 Zig PER constrained/norm-small/enum 原语 bridge 扩展（新增 28 个 wrap 符号，总计 40），ASN.1 oracle 53/53 双边，48 白名单保持不变、M17 P55 已完成 direct gNB Zig codec bridge 接入（manifest/bridge/wrap 全链路，直接 gNB 真正启用 Zig codec）并完成双 B210 1920s/rf=0/双向 1919/1919 0% loss 回归、M16 P54 已完成最终闭包审计与双 B210 32 分钟长稳回归（1921s、rf_failures=0、双向 1919/1919 0% loss，ASN.1 future replacement 剩余 0），M16 全部收口、M16 P53 已完成 ASN.1 future replacement 清零审计（12/12 闭环、0 剩余，6 项 PER 文件 17 处 scope，48 白名单保持不变）、M16 P52 已完成 RRC-NR/其他 Zig PER codec 路径接入（15 文件 33 处 scope，ASN.1 oracle 50/50 双边），48 白名单与 12 future replacement 保持不变、M16 P51 已完成 E1AP Zig PER codec 路径接入（4 文件 7 处 scope，ASN.1 oracle 49/49 双边），48 白名单与 12 future replacement 保持不变、M16 P50 已完成 NGAP Zig PER codec 路径接入（2 文件 6 处 scope，ASN.1 oracle 48/48 双边），48 白名单与 12 future replacement 保持不变、M16 P49 已完成 F1AP Zig PER codec 路径接入（4 文件 7 处 scope，ASN.1 oracle 47/47 双边），48 白名单与 12 future replacement 保持不变、M16 P48 已完成 E2AP/E2SM Zig PER codec 后端接入（12 个 wrap 符号、5 文件 13 处 scope，ASN.1 oracle 46/46 双边），48 白名单与 12 future replacement 保持不变、M16 P47 已完成 Zig ASN.1 PER codec 核心（21 个导出原语）与双向一致性验证框架（ASN.1 oracle 44/44 双边），48 白名单与 12 future replacement 保持不变、M16 P46 已清理 31 个迁移文件的 p7 identity 代理分支，并完成 95 个 p7-only boundary 文件硬化审计（8/8 checks）、M15 P35–P44 已完成：131 残余候选全部对账（79 migrated + 52 boundary），manual real logic remaining=0，full_repo_manual_migration_closed=true、M15 P43 已完成 131 候选对账：79 migrated + 52 boundary + 0 manual remaining（9/9 checks）、M15 P42 已完成 E1AP/F1AP/F1U/CU-UP 12 个候选文件迁移（oracle 121/121 双边），3 个 lifecycle wrapper 归类 boundary、M15 P41 已完成 E2/NGAP/RRC 共 13 个 helper 与 16 个候选文件迁移（oracle 124/124 双边），3 个 NG handover stub 归类 boundary、M15 P40 已完成 CU-CP controller/processor/repository/security 共 13 个 helper 与 16 个候选文件迁移（oracle 104/104 双边）、M15 P39 已完成 CU-CP routines/mobility 共 11 个 helper 与 5 个候选文件迁移（oracle 61/61 双边），4 文件归类 boundary、M15 P38 已完成 DU-high wiring/executor/converter 共 10 个 helper 与 8 个候选文件迁移（oracle 35/35 双边）、M15 P37 已完成 DU-high procedures/test-mode 共 19 个 helper 与 12 个候选文件迁移（oracle 30/30 双边），3 文件归类 boundary、M15 P36 已完成 DU-high 资源/UE 核心、RLF 与 UE capability 共 19 个 helper 迁移（DU-high oracle 80/80 双边）、M15 P35 已完成 SNOW3G Zig 实现（NEA1/NIA1 标准向量通过）与 131 残余 backlog 精分（93 手工目标 / 37 boundary / 1 已迁移）、M14 P27–P34 已完成：276 proxy backlog 精分、6 个迁移批次与全仓闭包审计，剩余 131 手工真实逻辑候选、12 ASN.1 未来替换项，full_repo_manual_migration_closed=false、M14 P33 已完成 DU PUCCH/PUSCH 配置、NGAP metrics 与 F1AP test-mode 6 个 helper 迁移（oracle 27/27 双边）、M14 P32 已完成 ZUC keystream 完整 Zig 实现及 integrity/MAC ctrl/scheduler 10 个 helper 迁移（security+MAC oracle 136/136 双边）、M14 P31 已完成 F1AP-DU/CU-CP 的 5 个通知/epoch/transaction-loss helper 迁移（F1AP oracle 39/39 双边）、M14 P30 已完成 E2SM-KPM/RC/CCC 的 10 个校验/聚合 helper 迁移（E2 oracle 30/30 双边）、M14 P29 已完成 DU-high clock rollover/skipped-subframe 与 MAC test-mode RNTI/cell helper 迁移（3 个 Zig helper，du clock/test-mode oracle 2/2）、M14 P28 已完成 DU-high SRS bandwidth/frequency-shift 与 RA CFRA helper 迁移（3 个 Zig helper，du resource oracle 33/33）、M14 P27 已完成 276 proxy backlog 精分（153 real candidates / 12 ASN.1 future replacement / 111 boundary）与 ASN.1 替换策略基线、M13 P26 已完成全仓阶段收口审计（782 real / 276 proxy backlog，full_repo_migration_closed=false，M14 继续）、M13 P25 已完成 MAC metrics/RU OFH timing helper 迁移与 RU-SDR/RU-OFH/DU-low 30 个 wrapper 分类（5 个 Zig helper，mac oracle 8/8）、M13 P24 已完成 security NIA2 子密钥/填充与 engine 选择 helper 迁移（4 个 Zig helper，security oracle 59/59）、M13 P23 已完成 GTP-U demux 与 ZMQ channel 决策 helper 迁移（7 个 Zig helper，gtpu/zmq oracle 7/7）、M13 P22 已完成 CU-CP paging 与 F1AP-DU reset 决策 helper 迁移（4 个 Zig helper，paging/f1 reset oracle 8/8）、M13 P21 已完成 E2SM-KPM NTP 与指标计算 helper 迁移（5 个 Zig helper，E2SM-KPM oracle 13/13）、M13 P20 已完成 DU-high CBS encoder 核心编码算法迁移（4 个 Zig helper，cbs_encoder_test 1203/1203）、M13 P19 已完成全仓真实逻辑进度基线（770 real/288 proxy 等 1095 文件分类）与批次门禁/归档自动化、M12 P18 已完成 OFH 全目录收口审计（`556fa8a`，66 文件：29 real / 6 SIMD routed / 7 transport / 1 error stub / 23 thin orchestration，unmigrated_real_logic=0，`M12_OFH_CLOSURE.json` 8/8 checks、Zig 317/317、M11 307/307、fallback 153/153、ZeroMQ 52.8 Mbps/crc=OK 12198）、M12 P17 已完成 OFH SIMD 压缩路径收口决策与 Zig generic 路由（`262a30d`，Zig 317/317、compression/integration CTest Zig ON/fallback 各 5/5、`M11_P17_OFH_SIMD_BOUNDARY_AUDIT.json` 5/5 checks、ZeroMQ 56.2 Mbps/crc=OK 12684）、M12 P16 已完成 OFH realtime timing worker 计算逻辑迁移（`25883c7`，Zig 316/316、timing 相邻 oracle Zig ON/fallback 各 29/29、`M11_P16_OFH_TIMING_AUDIT.json` 4/4 checks、ZeroMQ 53.6 Mbps/crc=OK 12406）、M12 P15 已完成 OFH 接收端报文过滤与分发逻辑迁移（`7687e5b`，Zig 315/315、接收端 oracle Zig ON/fallback 各 64/64、`M11_P15_OFH_MESSAGE_RECEIVER_AUDIT.json` 5/5 checks、ZeroMQ 52.8 Mbps/crc=OK 12216）、M12 P14 已完成 OFH 发射端 uplink-request/downlink data-flow 决策迁移（`3fb4735`，Zig 314/314、transmitter oracle Zig ON/fallback 各 21/21、`M11_P14_OFH_TX_DATAFLOW_AUDIT.json` 5/5 checks、ZeroMQ 55.1 Mbps/crc=OK 12522）、M12 P13 已完成 OFH 发射端 C-Plane 调度 PRACH SCS/频率偏移与 eCPRI control seq_id 逻辑迁移（`0e07ec1`，Zig 313/313、transmitter oracle Zig ON/fallback 各 21/21、`M11_P13_OFH_CPLANE_SCHEDULING_AUDIT.json` 6/6 checks、ZeroMQ 51.7 Mbps/crc=OK 12068）、M12 P12 已完成 OFH 接收端报文过滤与 PRB/符号校验逻辑迁移（`c31ff4f`，Zig 312/312、uplink data/prach data-flow 测试 Zig ON/fallback 各 29/29、`M11_P12_OFH_RX_FILTER_AUDIT.json` 7/7 checks、ZeroMQ 52.1 Mbps/crc=OK 12155）、M12 P11 已完成 OFH 接收端 U-plane/PRACH writer PRB/RE 窗口裁剪逻辑迁移（`bad5afd`，Zig 311/311、接收端 writer/data-flow 测试 Zig ON/fallback 各 61/61、`M11_P11_OFH_RX_WRITER_AUDIT.json` 6/6 checks、ZeroMQ 52.8 Mbps/crc=OK 12249）、M12 P10c 已完成 OFH U-plane builder udCompLen 与 PRB 载荷大小决策迁移（`d5e4509`，Zig 310/310、OFH serdes 7 个 oracle Zig ON/fallback 56/56、`M11_P10C_OFH_UPLANE_BUILDER_AUDIT.json` 5/5 checks、ZeroMQ 51.3 Mbps/crc=OK 12070）、M12 P10b 已完成 OFH U-plane 解码压缩长度与 PRB IQ 大小逻辑迁移（`625b149`，Zig 309/309、OFH serdes 7 个 oracle Zig ON/fallback 56/56、`M11_P10B_OFH_UPLANE_DECODE_AUDIT.json` 5/5 checks、ZeroMQ 55.2 Mbps/crc=OK 12540）、M12 P10a 已完成 OFH serdes dynamic compression header 编码/解码逻辑迁移（`cc0b6fe`，Zig 308/308、OFH serdes 7 个 oracle Zig ON/fallback 56/56、`M11_P10A_OFH_SERDES_AUDIT.json` 6/6 checks、ZeroMQ 53.5 Mbps/crc=OK 12302）、M12 P9c 已完成 OFH compression factory/selector 真实决策逻辑迁移（`eab22c3`，Zig 307/307、`ofh_compression_helpers_test` Zig ON/fallback 4/4、`M11_P9C_OFH_SELECTOR_AUDIT.json` 7/7 checks、ZeroMQ 54.6 Mbps/crc=OK 12476）、M12 P9b 已完成 OFH none 每 PRB 量化/解压真实算法迁移（`268a26b`，Zig 306/306、`ofh_compression_helpers_test` Zig ON/fallback 4/4、`M11_P9B_OFH_NONE_AUDIT.json` 6/6 checks、ZeroMQ 52.7 Mbps/crc=OK 12212）、M12 P9a 已完成 OFH BFP 每 PRB 压缩/解压真实算法迁移（`37fd911`，Zig 305/305、`ofh_compression_helpers_test` Zig ON/fallback 4/4、`M11_P9A_OFH_BFP_AUDIT.json` 7/7 checks、ZeroMQ 52.9 Mbps/crc=OK 12197）：lib+apps 1095 个自研 `.cpp` 全部含 `SRSRAN_USE_ZIG_*` 分支与 `#else` OFF fallback，48 个 `lib/asn1` 生成文件白名单；`M11_P7_AUDIT.json` 1095/0/48，`M11_P8A_FINAL_WHITELIST.json` total=1143/migrated=1095/whitelist=48/unbranched=0/missing_calls=0，`M11_P8B_CLOSURE.json` status=completed，`M11_P8C_THIRD_PARTY_AUDIT.json` 5/5 checks，`M11_P8D_ABI_AUDIT.json` 1192 exports/1191 header decls 5/5 checks；最终门禁 Zig 304/304、M11 CTest 307/307、fallback 153/153、直接 gNB 1060 对象/192 归档 sha256 `7324fba6...`、ZeroMQ 53.7 Mbps/crc=OK 12331、双 B210 32 分钟长稳 `results_b210_m11_stability_p6/`（1920s、rf_failures=0、1919/1919 双向 0% 丢包）；A 类逻辑迁移 + 冻结白名单完成，B 类物理 C++ 删除按 OFF fallback 约束保留。详见 `docs/migration/M11_COVERAGE_REVIEW.md`。
- M11 迁移加速方案已采纳并**强制适用于全部后续迭代与每一个迁移批次**，详见 `docs/migration/M11_REPORT.md` §5（含 §5.6）、`docs/migration/M11_COVERAGE_REVIEW.md` §4（含 §4.5）、`docs/migration/DEV_WORKFLOW.md` §5、`docs/migration/TEST_MATRIX.md` 与 `docs/migration/M11_APP_COMPATIBILITY.md`：每个批次必须按模块批次（5–20 个相关逻辑单元）设计、统一 C ABI、执行自动化差分/布局检查、按分层门禁验证、评估并推进 fallback cutover，避免仅增加 `#ifdef` 分支而不减少 C++ 对象；具体执行仍以满足 M11 退出条件为准。
- 双 B210 长稳策略（2026-12-31 更新）：中间迁移迭代一律不跑双 B210 长稳测试，仅保留 ZeroMQ 快速 RF 回归；等全部自研代码迁移到 Zig 后再跑最终双 B210 长稳门禁。

## 目录与接线

- Zig 模块：`zig/<module>/root.zig`；C ABI 头：`include/srsran/zig/<module>.h`；Zig 测试：`zig/tests/<module>_tests.zig`。
- 顶层构建入口是 `build.zig`；每个模块的 library、test module、`test`/`test-fast` step 和 CMake configure flags 都要在这里登记。
- 新增 CMake 开关需同时改根 `CMakeLists.txt`（选项、`SRSRAN_ZIG_*_LIB`、`add_library(... STATIC IMPORTED GLOBAL)`）和目标库的 `CMakeLists.txt`（`SRSRAN_USE_ZIG_*` + `target_link_libraries`）。
- 现有 C++ 单测是行为 oracle；不要用 Zig 测试替换它们。先固定 C++ 行为，再补 Zig 边界/golden 测试。

## 常用命令

```bash
cd /data/workspace/srs/srsRAN_Project

# 快速 TDD 红绿循环（格式检查 + Zig 单测 + C++ ABI smoke）
./scripts/zig-fast.sh build test-fast

# 提交门禁（含 CMake/C++ oracle 测试）
./scripts/zig-fast.sh build test

# 只生成 native 静态库（不重配 CMake）
./scripts/zig-fast.sh build -Dcmake=false

# gNB 链接验证
./scripts/zig-fast.sh build gnb

# aarch64 交叉构建
./scripts/zig-fast.sh build -Dcmake=false -Dtarget=aarch64-linux-gnu
```

- 需要 Zig 0.17.1；先跑 `zig version` 确认。若 `zig` 不在 PATH，先恢复工具链。
- 必须使用 `scripts/zig-fast.sh`（把 Zig 缓存放到 `/dev/shm`）；直接 `zig` 在 XFS 上单次编译可能从约 7 秒退化为 60+ 秒。
- `build-zig/cmake-test` 的 Zig imported library 可能缓存旧的 `/dev/shm/...` 路径。改完 Zig 后先 `./scripts/zig-fast.sh build -Dcmake=false`，再用 `$PWD/zig-out/lib/libsrsran_*_zig.a` 重新配置 CMake（加 `-DENABLE_ZIG_PROTO=ON` 等所有需要的开关）。
- **顺序陷阱**：最后执行 aarch64 构建会把 `zig-out/lib/libsrsran_*_zig.a` 覆盖成 AArch64；之后要构建 native CMake 目标前，必须先重新执行 native `./scripts/zig-fast.sh build -Dcmake=false` 并重配 CMake。

构建与测试目录固定：

- `build/`：原 C++ CMake 构建目录，不要用 `build-zig/` 覆盖它。
- `build-zig/cmake` / `build-zig/cmake-test`：Zig 集成 CMake 构建目录；产物目录 `zig-out/`、`build-zig/`、`.zig-cache/` 不入库。
- 当前 M9/M10/M11 回归门禁示例：

```bash
ctest --test-dir build-zig/cmake-test \
  -L 'phy' \
  --output-on-failure -j 8

ctest --test-dir build-zig/cmake-test \
  -R '^(ecpri_|vlan_ethernet|ethernet_frame_pool|slot_symbol_point|ofh_|ru_ofh_config_validator|sequence_identifier_generator|radio_zmq_validator|radio_uhd_validator|RadioZmqValidatorTest|radio_zmq_loopback|worker_manager_cpu_affinity_test|ru_ofh_config_validator_app_test|du_high_scheduler_cell_metrics_consumer_stdout_test)' \
  --output-on-failure -j 4
```

- PHY test vector 需要从 `release_25_10/phy_testvectors.tar` 提取 `tests/**/*.tar.gz` 后用 `-DUSE_PHY_TESTVECTORS=ON` 重配构建；外部 archive 早于当前 PRACH 测试表，`prach_detector_vectortest` 对缺失/尺寸不匹配的向量用例显式 skip（日志归档 `results_zmq/m9_final4/vector_skip/`），运行后清理提取的未跟踪文件并恢复 `USE_PHY_TESTVECTORS=OFF`。ASAN/UBSAN 可配置 `build-zig/cmake-asan`（需在 `LD_LIBRARY_PATH` 提供 `libasan.so.8`/`libubsan.so.1` 软链）。

- 回退构建必须显式把所有 `ENABLE_ZIG_*=OFF`（`SUPPORT/SRSLOG/PCAP/CONFIG/RAN/FAPI/PROTO/UP/MAC/PHY/OFH/RADIO/APPS` 以及后续新增模块），并构建受影响目标（至少包含 `srsran_security`、`srsran_ngap`、`srsran_f1ap_*`、`srsran_e1ap_*`、`srsran_e2`、`srsran_rrc`、`srsran_cu_cp*`、`srsran_pdcp`、`srsran_rlc`、`srsran_sdap`、`srsran_gtpu`、`srsran_nru`、`srsran_psup`、`srsran_f1u_*`、`srsran_gateway`、`srsran_rohc`、`srsran_cu_up`、`srsran_pcap`、`sched_support`、`sched_cell`、`sched_ue_context`、`srsran_sched`、`srsran_mac`、`du_resource_manager`、`du_ue`、`srsran_du_config_validators`、`srsran_du_manager`、`srsran_du_high`、`srsran_o_du_high`、`log_likelihood_ratio`、`srsran_polar`、`srsran_crc_calculator`、`srsran_short_block`、`srsran_phy_support`、`srsran_channel_coding`、`srsran_sequence_generators`、`srsran_pdsch_processor`、`srsran_pdcch_processor`、`srsran_pusch_processor`、`srsran_pucch_processor`、`srsran_prach_detector`、`srsran_channel_modulation`、`srsran_ofh_compression`、`srsran_ofh_ecpri`、`srsran_ofh_ethernet`、`srsran_ofh_message_serdes`、`srsran_ofh_transmitter`、`srsran_ofh_receiver`、`srsran_ofh`、`srsran_ru_ofh`、`srsran_radio_zmq`、`srsran_radio_uhd`、`srsran_radio` 等）。

## 代码约定与坑

- C ABI 只允许 C 标量、C 结构体和 `(ptr, len)`；不跨边界传 C++ 类型、STL 容器、异常或 Zig error/panic。Zig 侧显式 allocator；热路径不得隐式分配、加锁或启动线程；边界函数校验空指针/长度并返回错误码。
- 每次新增 Zig export 要同步：`zig/<module>/root.zig` 实现、`include/srsran/zig/<module>.h` 声明、`zig/tests/*_tests.zig` 测试，以及 C++ `#ifdef SRSRAN_USE_ZIG_*` 接线与 `#else` 原逻辑。
- 协程陷阱：不要在 `CORO_BEGIN` 作用域的 `case`/`CORO_AWAIT` 之间声明会跨越跳转的局部变量（会报 `jump to case label`/`crosses initialization`）；改为直接调用或限制在紧邻块内。
- 协议/控制面代码大量依赖 ASN.1 生成类型；如需在 C++ 侧转换，薄封装保留在 C++，不要把生成类型搬进 C ABI。**ASN.1 编解码库本身不纳入当前 Zig 迁移重写范围，后续直接替换为 Zig 实现的 ASN.1 编解码库。**
- 不要用 `build-zig/cmake-test` 的旧产物判断代码是否生效；怀疑时先 native rebuild + CMake reconfigure。
- 提交前至少跑 `test-fast`、受影响 CTest、fallback；每个独立绿灯切片立即 commit + push 到 `zig-migration`（文档证据可单独提交）。

## 端到端验证环境

- ZeroMQ E2E：`/data/workspace/srs/run_zero_zmq_e2e.sh`，配置在 `../configs/gnb_zmq*.yaml` 与 `ue_zmq*.conf`，证据归档 `results_zmq/` 或 `results/`。
- 双 B210 E2E：配置 `../configs/gnb_b210_n3.yaml`、`../configs/ue_b210.conf`；当前主机两块 B210 直连（gNB `jiagui_11`，srsUE `jiagui_22`），本地 Docker Open5GS 容器 `open5gs_5gc` 使用 `10.53.1.0/24`（AMF `10.53.1.2`、gNB bind `10.53.1.1`）；不要假设还有 PVE/QEMU 中转。`gnb` 用 CPU 0-7、`srsUE` 用 CPU 8-15，运行前创建 `ue1` netns 并添加 host 路由 `10.45.0.0/16 via 10.53.1.2`。M10 起使用 `/data/workspace/srs/run_b210_stability_m10.sh` 做 30 分钟以上连续双向 ping 长稳验收（证据归档 `results_b210_m10_stability/`），M11 阶段脚本为 `run_b210_stability_m11.sh`；但按当前策略**中间迭代不跑双 B210 长稳**，只在全部自研代码迁移到 Zig 后最终执行。长稳运行期间不要在主机上跑重编译/并行测试，以免干扰 RF 时序。
- B210 门禁不能只看 ZeroMQ/CTest：必须看到 `Random Access Complete`、`RRC Connected`、`PDU Session Establishment successful`、双向 ping 0% 丢包且 gNB `Real-time failure` 计数为 0，并把日志/脚本文本归档到 `results_b210_*`。该门禁保留为最终验收，不作为中间迁移迭代的提交阻塞项。
- 运行 `gnb`/`srsUE` 后记得清理进程与 `ue1` netns；`pkill -f <脚本名>` 会误杀当前 shell 命令行，清理时用精确进程名。

# M10 覆盖率与缺口人工评审

- 日期：2026-12-31
- 范围：`zig/ofh`（OFH 压缩、eCPRI、Ethernet、C/U-Plane、分片、序列号状态机、接收窗口、OTA 前符号、RU validator）与 `zig/radio`（ZMQ/UHD 配置校验）；radio factory/plugin、UHD/DPDK/ZeroMQ transport 与 OFH 管线编排薄适配
- 结论：射频/RU/OFH 纯逻辑、协议字节级编解码与配置决策已迁入 Zig；真实 RF 数据面执行器、第三方 UHD/DPDK/ZeroMQ、SIMD 压缩快速路径和容器/序列化框架保留 C++ 薄适配；关键门禁通过，无高风险未覆盖分支。

## 1. 已有验证

- Zig 测试声明 **208/208**（原有 198 + `ofh_tests.zig` 8 个测试组 + `radio_tests.zig` 2 个测试组，覆盖 25 个 M10 导出）；
- `./scripts/zig-fast.sh build test-fast`：Debug 与 ReleaseSafe 均 exit 0；
- `./scripts/zig-fast.sh build test`：196/196 通过；
- M10 相关 CTest：**159/159** 通过（Zig ON），覆盖：
  - eCPRI builder/decoder 8、Ethernet 3、serdes 56、receiver 49、transmitter 23、OFH/RU 17（含 `ofh_integration_test` 与新增 compression helpers/RU validator），以及 `radio_zmq_validator_test`（24 项）、`radio_uhd_validator_test`（16 项）、`radio_zmq_loopback_test`（32 项）；
  - 新增 C++ oracle：`ofh_compression_helpers_test` 4 项、`ru_ofh_config_validator_test` 4 项、`radio_uhd_validator_test` 1 项；
- 回退重建（全 `ENABLE_ZIG_*=OFF`）：受影响库与测试目标构建通过；同一组 CTest **159/159** 通过（与 Zig ON 语义一致）；
- `zig-fast build gnb` 通过（链接包含 `srsran_ofh_zig`/`srsran_radio_zig` 符号）；aarch64 交叉构建通过；
- ASAN+UBSAN：15/15 OFH/RU/radio 测试 rc=0，无 sanitizer 报错；修复 `quantizer::sign_extend` 负值左移 UB 与 BFP/none 调试 RMS int32 溢出；
- ZeroMQ 与双 B210 32 分钟长稳证据：`results_zmq/m10_final1/`、`results_b210_m10_stability/`。

## 2. 分支评审表

| 范围 | 风险 | 说明与处置 |
|---|---|---|
| IQ 位打包/BFP exponent | 低 | `pack_bits`/`unpack_bits` MSB-first、宽度 1–16、尾位清零、空/越界参数迁入 Zig；generic BFP/none 压缩-解压误差界与零输入在 `ofh_compression_helpers_test` 及 Zig 测试覆盖；AVX2/AVX512/NEON 快速路径保留 C++，不重写。 |
| eCPRI 报文 | 低 | header 构建、revision/concat/payload size/类型解码、payload offset/len 与错误码迁入 Zig；C++ 仅保留日志格式化；原 builder/decoder 测试 8 项通过；`ecpri_packet_decoder` 派生类保留 out-of-line stub 以维持 vtable。 |
| Ethernet/VLAN 帧头 | 低 | MAC/TPID/TCI/EtherType、VLAN/非 VLAN 构建与最小帧长/解析迁入 Zig；原 3 项测试通过；帧池/接收 buffer 保留 C++。 |
| C-Plane 类型 0/1/3 | 低 | 字段位打包、方向/过滤/帧结构/时间偏移/频率偏移/section fields 与扩展字节迁入 Zig；静态/动态压缩头由 C++ 虚函数 hook 生成单字节/双字节后传入；全部 cplane 测试（含 dynamic/static）通过。 |
| U-Plane 报头/段头/peeker | 低 | 4+4 字节报头与可选压缩头/udCompLen 构造、header/section 解码、peek filter/slot-symbol 迁入 Zig；C++ 保留 IQ 解压、section 遍历与错误日志；全部 uplane builder/decoder 测试通过。 |
| OFH 分片计算 | 低 | PRB 字节数表、分片状态转移与 `calculate_nof_segments` 迁入 Zig；原有 `ofh_uplane_packet_segment_calculator_test` 7 项通过。 |
| eAxC sequence id 状态机 | 低 | 首包/连续/回绕/未来包/丢包/多 eAxC 状态转移迁入 Zig，C++ 仅保留接口与数组存储；原 `ofh_sequence_id_checker_test` 全部通过。注：发送侧 `sequence_identifier_generator` 使用 `std::atomic` 热路径，保留 C++ 以维持无锁并发。 |
| 接收窗口与 OTA 时序 | 低 | 环绕距离与早/准时/晚分类迁入 Zig，窗口参数/统计原子计数器保留 C++；`ofh_rx_window_checker_test` 8 项与下行/上行请求处理器测试中 `calculate_nof_symbols_before_ota` 全部通过。 |
| RU OFH 配置校验 | 低 | 压缩类型/BFP 位宽/eAxC 范围判定迁入 Zig，诊断文本与顺序保留 C++；新增 `ru_ofh_config_validator_test` 4 项（Zig ON/fallback）通过；app 层 RU 配置装配校验收敛在 M11 apps。 |
| ZMQ/UHD radio 配置校验 | 低 | 全部校验决策与首个错误码/offending args 迁入 Zig，C++ 保留原 stdout 诊断文本；ZMQ 24 项既有测试 + 新增 UHD 16 项测试 Zig ON/fallback 均通过；`radio_zig_validation.h` 仅做 POD 展平，无 C++ 类型跨 C ABI。 |
| Radio factory/plugin ABI 与 UHD/ZeroMQ transport | 保留薄适配 | 动态库插件加载、factory 选择、UHD C++/C API shim、ZeroMQ socket/线程/实时执行器与 radio session 仍由 C++ 薄封装承担；通过 `radio_zmq_loopback_test`、ZeroMQ E2E 与 B210 32 分钟长稳验证；UHD/ZeroMQ 编译选项保持可选。 |
| DPDK/HAL 可选加速后端 | 保留第三方 | DPDK EAL/mbuf/bbdev/ethernet 后端保持原有 C API 封装与 `ENABLE_DPDK` 可选构建，不引入必需依赖；默认 `ENABLE_DPDK=OFF` 构建通过。无 DPDK 硬件环境，无法做真实 DPDK 运行验证。 |
| OFH 管线/executor/容器 | 保留薄适配 | OFH timing worker、tx/rx task dispatcher、message transmitter/receiver 编排、网卡/内存池与 network-order serializer 保留 C++；`ofh_integration_test` 1000 slot 无 malformed/missing 包且长稳无 RF failure。 |
| 真实 aarch64 运行 | 保留 | 仅完成 Zig aarch64 交叉编译与跨目标构建；无真实 aarch64 硬件。 |
| 双 B210 长稳 | 通过 | `results_b210_m10_stability`：1920 s（32 分钟）连续双向 ping 各 1919/1919 0% 丢包，PDU Session `10.45.1.2`，65 个检查点全程存活，RF failure=0；证据与脚本归档。 |

## 3. 结论

M10 射频/RU/OFH/HAL 纯逻辑与决策迁移、Zig 单测（Debug/ReleaseSafe）、OFH/RU/radio CTest 与 integration test、新增 C++ oracle、压缩 helper/validator 校验、回退构建、aarch64 交叉构建、gNB 链接、ZeroMQ 回归及双 B210 32 分钟长稳门禁全部通过；保留项仅为明确的第三方/硬件/优化边界、发送侧原子序列号生成器、DPDK 可选后端与真实 aarch64/DPDK 硬件限制。

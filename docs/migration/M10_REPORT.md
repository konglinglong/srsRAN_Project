# M10 完成报告：射频 / RU / OFH / HAL

- 状态：Completed（实现、Zig/C++ 单测与集成测试、回退/跨架构构建、ZeroMQ 与双 B210 32 分钟长稳门禁全部通过）
- 日期：2026-12-31
- 分支：`zig-migration`
- 代码提交：`c8cbd9c`、`a456550`（文档与验证证据单独提交）
- 范围：OFH 压缩打包/BFP 指数、eCPRI 报文构建与解码、VLAN/非 VLAN 以太网帧头、C-Plane 类型 0/1/3、U-Plane 报头/段头/peeker、OFH 分片计算、eAxC 序列号检查状态机、接收窗口判定、OTA 前符号数计算、RU OFH 配置校验、ZMQ/UHD radio 配置校验；新增 `zig/ofh`、`zig/radio` 模块与 `srsran_ofh_zig`、`srsran_radio_zig` 静态库

## 1. 边界与接线

- 新增扁平 C ABI：
  - `include/srsran/zig/ofh.h`（23 个导出）与 `zig/ofh/root.zig`、`zig/tests/ofh_tests.zig`、`libsrsran_ofh_zig.a`；
  - `include/srsran/zig/radio.h`（2 个导出）与 `zig/radio/root.zig`、`zig/tests/radio_tests.zig`、`libsrsran_radio_zig.a`。
- 顶层 CMake 新增 `ENABLE_ZIG_OFH`/`SRSRAN_ZIG_OFH_LIB` 与 `ENABLE_ZIG_RADIO`/`SRSRAN_ZIG_RADIO_LIB`；`build.zig` 增加两个 Zig module/library/test、`test-fast`/`test` 依赖，以及 `build-zig/cmake{-test}` 配置参数与库路径。
- 目标接线：
  - `srsran_ofh_compression`、`srsran_ofh_ecpri`、`srsran_ofh_ethernet`、`srsran_ofh_message_serdes`、`srsran_ofh_transmitter`、`srsran_ofh_receiver`、`srsran_ofh`、`srsran_ru_ofh` 通过 `SRSRAN_USE_ZIG_OFH` 接入 Zig，同时保留原 C++ `#else` 路径；
  - `srsran_radio_zmq` 与 `srsran_radio_uhd` 通过 `SRSRAN_USE_ZIG_RADIO` 接入 Zig，同时保留原 C++ `#else` 路径；
  - 新增 `ofh_compression_helpers_test`、`ru_ofh_config_validator_test`、`radio_uhd_validator_test` C++ oracle 测试；`tests/unittests/ofh` 与 `tests/integrationtests/ofh` 下测试编译开启 `SRSRAN_USE_ZIG_OFH` 覆盖 Zig 路径。
- C ABI 仅传标量、`(ptr, len)` 与 POD `extern struct`；Zig 侧检查空指针/长度/枚举范围，返回字节数或错误码；所有导出路径无动态分配、无锁、无线程。
- 保留薄适配边界：UHD/DPDK/ZeroMQ 第三方与 transport，radio factory/plugin 加载 ABI，网络字节序 serializer/deserializer 容器，OFH 管线编排与 executor/timing worker，x86 AVX2/AVX512/ARM NEON 压缩优化实现与配置结构体由 C++ 承担。

## 2. 迁移内容

### 2.1 OFH 数据面与压缩

- IQ 位打包/解包（MSB-first、宽度 1–16 bit、尾位清零、边界校验）与 BFP exponent 判定迁入 Zig；C++ 标量 generic 压缩路径调用 Zig，AVX2/AVX512/NEON 快速路径保留 C++；
- eCPRI 报文头构造与完整解码（revision、concatenation、payload size、IQ/RT control 类型字段、use/ignore header payload size 两种模式、截断/非法类型/非法长度错误码）迁入 Zig；C++ 保留日志格式化；
- VLAN 与非 VLAN 以太网帧头构造/解析（MAC、TPID、TCI、EtherType、最小帧长与 payload offset）迁入 Zig；
- C-Plane 类型 0/1/3 完整字节序列化（含 section fields、扩展、频率偏移、压缩头 hook）迁入 Zig，静态/动态压缩头字节由 C++ 薄 hook 计算；
- U-Plane 报头/段头构造、报头/段头解码、`peek_filter_index`/`peek_slot_symbol_point` 迁入 Zig；C++ 保留 IQ 解压器与 section 遍历；
- uplane fragment calculator 的 PRB 字节数、分片状态转移与段数计算迁入 Zig；
- eAxC sequence identifier checker 状态机（首包、连续、回绕、丢包/未来包、多 eAxC 表）迁入 Zig，C++ 保留接口与断言。

### 2.2 OFH/RU 时序、窗口与配置

- 接收窗口距离计算 `rx_window_distance` 与早/准时/晚分类 `rx_window_classify` 迁入 Zig；C++ 保留原子统计与指标采集；
- `calculate_nof_symbols_before_ota` 的符号时长、处理时间换算与最大最小窗口参数计算迁入 Zig；
- RU OFH sector 配置校验（压缩类型 none/BFP、BFP 位宽 8/9/12/14/16、eAxC 范围 [0,31]）迁入 Zig，保留原有诊断消息与校验顺序。

### 2.3 Radio 配置校验

- ZMQ validator 全链路判定迁入 Zig（时钟/同步源、stream 数、空 stream/channel、中心频率/LO/增益、TCP socket 参数语法、stream 参数、采样率、OTW、传输模式、功率爬坡），返回首个错误码与 offending args，C++ 保持原有 stdout 诊断文本；
- UHD validator 全链路判定迁入 Zig（clock/sync 枚举、stream 数/空 channel、TX/RX 中心频率、gain、UHD args 语法、B2x0 天线数一致性、采样率、OTW 枚举、功率爬坡），C++ 保持原有诊断顺序与文本；
- `lib/radio/radio_zig_validation.h` 负责把配置结构体展平为 C ABI POD 数组，C++ 侧不传 STL 类型。

## 3. 验证证据

### Zig 与 C++ 单测

- `./scripts/zig-fast.sh build test-fast`：exit 0（Debug 与 `-Dtest-optimize=ReleaseSafe` 均通过）
  - Zig 测试声明：**208/208**（原有 198 + `ofh_tests.zig` 8 个测试组 + `radio_tests.zig` 2 个测试组）
  - 新增导出：ofh 23 个，radio 2 个
- `./scripts/zig-fast.sh build test`：**196/196** 通过
- M10 相关 CTest（OFH/RU/radio 全部目标，Zig ON 与 fallback OFF 均 **159/159**）通过，包含：
  - `ecpri_*` 8、`ethernet` 3、`serdes` 56、`receiver` 49、`transmitter` 23、`ofh` 17（含 `ofh_integration_test`、`ofh_compression_helpers_test`、`ru_ofh_config_validator_test`）及 `radio_zmq_validator_test`、`radio_uhd_validator_test`、`radio_zmq_loopback_test`；
  - 原有 OFH C++ 测试作为行为 oracle 全部通过；ZMQ validator 24 项 stdout/退出码与旧实现一致；新增 compression helper 4 项、RU validator 4 项、UHD validator 1 项。
- 回退路径（全部 `ENABLE_ZIG_*=OFF`）：
  - OFH/RU/radio 受影响库与测试目标构建 **exit 0**；
  - 同一组 CTest **159/159** 通过（与 Zig ON 结果一致）。
- `ofh_compression_helpers_test` 在 Zig ON 与 fallback OFF 均验证 pack/unpack、BFP exponent、BFP/none generic 压缩-解压误差界与零输入 roundtrip。
- `ru_ofh_config_validator_test` 在 Zig ON 与 fallback OFF 均验证合法/非法 compression type、BFP width、eAxC。
- `radio_uhd_validator_test` 在 Zig ON 与 fallback OFF 均验证 16 项合法/非法配置及 stdout 文本。

### 构建与 sanitizer

- `./scripts/zig-fast.sh build gnb`：**exit 0**（gNB 链接包含 `srsran_ofh_zig` 与 `srsran_radio_zig` 符号）
- `./scripts/zig-fast.sh build -Dcmake=false -Dtarget=aarch64-linux-gnu`：**exit 0**
- ASAN+UBSAN（`build-zig/cmake-asan`，`ENABLE_ASAN=ON ENABLE_UBSAN=ON`）：15/15 OFH/RU/radio 测试 rc=0，无 AddressSanitizer/LeakSanitizer/UBSAN 输出；修复 UBSAN 暴露的既有问题：`quantizer::sign_extend` 负值左移使用位掩码实现、BFP/none 调试 RMS 使用 int64 累加避免 int32 溢出（证据 `results_zmq/m10_final1/asan/`）。
- DPDK 保持可选：`ENABLE_DPDK=OFF` 默认构建不受影响，DPDK 后端仍为第三方 C API 封装；`UHD`/`ZEROMQ` 保持原有编译选项可选（见 `M10_VALIDATION.txt` 的 OFF 配置验证）。

### 系统验证

- ZeroMQ（`/data/workspace/srs/results_zmq/m10_final1/zmq/`，最终二进制 sha256 `b22cd8f0...`）：通过：RACH、RRC Connected、PDU Session `10.45.1.2`、RRC NR reconfiguration 成功；UE→网关、host→UE、UE→host ping 均 5/5 0% 丢包；iPerf3 上行 UDP 10 Mbps receiver 9.94 Mbps（0/8632 丢包）、下行 UDP 10 Mbps receiver 9.94 Mbps（0/8632 丢包）、上行 UDP 3 Mbps receiver 2.98 Mbps（0/2590 丢包）、上行 TCP receiver 51.7 Mbps；gNB info 日志 PUSCH `crc=OK 12154`、`crc=KO 0`。证据：`gnb_info.log.gz`、`gnb_pusch_crc_summary.txt`、`ue.log`、`ping_*.txt`、`iperf3_*.log`、`run_stdout.log`、配置副本。
- 双 B210 长稳门禁（`/data/workspace/srs/results_b210_m10_stability/`）：通过：`run_b210_stability_m10.sh` 连续运行 **1920 s（32 分钟）**；RACH、RRC Connected、PDU Session `10.45.1.2`、RRC NR reconfiguration 成功；初始 ping 5/5 与 10/10 双向 0% 丢包；持续双向 ping 各 **1919/1919（0% 丢包）**；结束双向 ping 5/5 0% 丢包；65 个周期检查点全程 `gnb_alive=1 ue_alive=1 rf_failures=0`，`gnb_b210.log` 为空（`Real-time failure` 计数 0）。证据：`gnb_b210.log`/`.gz`、`ue_stdout.log`、`ue_summary.log`、`ping_*.log`、`stability_status.log`、`stability_summary.txt`、`run_stdout.log`、脚本与配置副本、二进制 sha256 与 Zig 符号检查。

## 4. 退出条件核对

| 退出条件 | 结果 |
|---|---|
| radio/OFH/RU 相关单测和集成测试通过 | 通过：Zig 208/208；M10 CTest 159/159（含 `ofh_integration_test`、`radio_zmq_loopback_test`）；新增 C++ oracle 全部通过 |
| ZeroMQ RF 快速回归通过 | 通过：`results_zmq/m10_final1/zmq/`，PDU Session、三向 ping 与 iPerf3 0% 丢包，PUSCH crc=OK/ KO=0 |
| 双 USRP B210 真实链路稳定运行，RF failure=0，双向 ping 0% 丢包 | 通过：`results_b210_m10_stability/`，PDU Session `10.45.1.2`，持续双向 ping 1919/1919 0% 丢包，RF failure=0 |
| 30 分钟以上稳定性测试通过（纳入发布门禁） | 通过：`STABILITY_MINUTES=32`（1920 s），65 个检查点全程存活，持续双向 ping 各 1919/1919 0% 丢包，RF failure=0 |
| UHD/DPDK/ZeroMQ 仍按原有编译选项可选 | 通过：`ENABLE_DPDK=OFF` 默认构建、UHD/ZMQ 关闭配置构建验证见 `M10_VALIDATION.txt` |
| Zig/C++ 回退、aarch64 交叉与 gNB 链接 | 通过：全 `ENABLE_ZIG_*=OFF` 构建与测试、aarch64 交叉构建、`zig-fast build gnb` 均 exit 0 |

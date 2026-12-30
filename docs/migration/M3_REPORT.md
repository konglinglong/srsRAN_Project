# M3 完成报告：support 与 srslog 基础库迁移

- 状态：Completed（ZeroMQ RF 快速回归通过；双 B210 抽检受实验室 RF 链路状态阻塞，详见第 4 节）
- 日期：2026-12-30
- 分支：`zig-migration`
- 范围：`lib/support`、`lib/srslog` 及对应的 Zig C ABI/单元测试

## 1. 完成内容

本阶段新增 `zig/support` 与 `zig/srslog` 两个 Zig 模块，并新增 C ABI 头文件 `include/srsran/zig/support.h`、`include/srsran/zig/srslog.h`。CMake 新增 `ENABLE_ZIG_SUPPORT` / `ENABLE_ZIG_SRSLOG` 开关及 `SRSRAN_ZIG_SUPPORT_LIB` / `SRSRAN_ZIG_SRSLOG_LIB` 导入静态库路径；关闭开关即可回退到原 C++ 实现。

### 1.1 `support` 迁移内容

| 模块 | Zig 实现内容 | 验证 |
|---|---|---|
| `math_utils` | `prime_greater_than` / `prime_lower_than` 素数表与查找状态机 | Zig 单测 + `math_test` |
| `bit_encoding` | bit encoder pack（跨字节、64-bit 边界、掩码/移位）、decoder advance/unpack bits/unpack bytes、游标状态回调 | Zig 单测 + `bit_encoding_test` |
| `transport_layer_address` | IPv4/IPv6 字符串解析为 sockaddr、32/128-bit bitstring 解析/生成、相等/排序比较 | Zig 单测 + `network_test` |
| `sockets` | `getnameinfo`、sockaddr IP/port 提取、reuseaddr/绑定接口/接收超时/非阻塞/类型名 | Zig 单测 + `network_test` |
| `rate_limiting/token_bucket` | token 消费、补充、上限截断、停止状态迁移 | Zig 单测 + `rate_limiting_test` |
| `byte_buffer` | 十六进制字符串解码（`make_byte_buffer` 核心） | Zig 单测 + `byte_buffer_test` |
| `byte_buffer_chain` | 内存块切片对齐地址计算（构造初始化核心） | Zig 单测 + `byte_buffer_test` |
| `timers` | timeout 计算与 time-wheel 索引计算（前端/后端共享 helper） | Zig 单测 + `timer_test` |
| `io_broker_epoll` | epoll 事件错误/挂起/可读分类决策 | Zig 单测 + `network_test` |
| `sctp_socket` | `SCTP_NODELAY` 选项设置 helper | Zig 单测 + 编译链接 |
| `executors/execution_context_description` | thread-local worker 数/worker index 存取 | Zig 单测 + `task_worker_test` |
| `executors/task_worker`、`task_worker_pool` | 阻塞任务工作循环（pop/task 驱动、停止退出） | Zig 单测 + `task_worker_test` |

保留为薄 C++ 适配层的部分（按 ADR-0001 边界不跨语言传递 C++ 类型/线程对象）：

- `config_yaml`：按计划继续以第三方 yaml-cpp/CLI11 为后端，保留 C++ `CLI::Config` 虚接口适配层，不重写 YAML 解析器。
- `byte_buffer` 的 segment/pool 内联容器与引用计数、`priority_task_queue` 的模板并发队列实现、`task_execution_manager` 的 `unordered_map` 装配逻辑保留 C++ 容器胶水；其可验证核心算法已逐步下沉到 Zig C ABI。
- `io_broker_epoll`/`sctp_socket` 的 fd/回调/事件队列包装保持原有线程与所有权模型，Zig 负责事件分类和 sockopt 决策。

### 1.2 `srslog` 迁移内容

- `text_formatter` / `contextual_text_formatter`：时间戳、日志名/标签/上下文/标签前缀和经典 hex dump 排版迁移到 Zig。
- `json_formatter`：JSON hex_dump 字段格式化迁移到 Zig。
- `srslog.cpp`：日志 channel ID 去除 `#` 的字符串清洗迁移到 Zig（`srslog_zig_remove_sharp_chars`）。
- `backend_worker.cpp`：后台 worker 运行循环（运行状态检查、队列处理、空闲休眠、结束前清空 outstanding entries）迁移到 Zig 回调驱动循环。
- `event_trace.cpp`：本地时间格式化（`srslog_zig_format_trace_time`）与 complete-event 阈值判断迁移到 Zig。

保留为薄 C++ 适配层的部分：

- `srslog_c.cpp` 含 C 变参接口（`va_list`/`vsnprintf`），按 ABI 约定保留为 C++ 薄适配层。
- 日志前端 C++ 模板（`log_channel`/`logger`/`context`）按计划保留为薄前端，最终随 M11 清理。
- fmt 动态参数格式化与 sink/file/syslog/UDP 的设备 IO 边界保留 C++ 第三方/系统调用封装，Zig 通过 append 回调写入 `fmt::memory_buffer`。

## 2. 测试与构建证据

最终门禁命令与结果：

```bash
./scripts/zig-fast.sh build test
```

- Zig 单测：**59/59 通过**（`srsvec` 44 + `support` 10 + `srslog` 5）。
- CTest（Zig 构建配置）：**53/53 通过**（现有 srsvec oracle + support/srslog 主要 target，包括新增到 `zig build test` 的 support/srslog 测试集合）。
- 完整 support 标签测试：

```bash
ctest --test-dir build-zig/cmake-test -L '^support$' --output-on-failure -j 4
```

结果：**541/541 通过**（包含 gtest discover 的 task worker / execution manager 并发测试）。

- srslog 全套测试：**11/11 通过**（`srslog_test`、`log_channel_test`、`log_backend_test`、`logger_test`、`any_test`、`file_sink_test`、`file_utils_test`、`tracer_test`、`text_formatter_test`、`json_formatter_test`、`context_test`）。
- 完整 gNB 链接：

```bash
./scripts/zig-fast.sh build gnb
```

结果：**成功**。

CMake 回退开关：

- `ENABLE_ZIG_SUPPORT=OFF`：恢复原 `support` C++ 实现。
- `ENABLE_ZIG_SRSLOG=OFF`：恢复原 `srslog` C++ 实现。
- `ENABLE_ZIG_SRSVEC=OFF` 继续可用。

## 3. 覆盖率缺口评审

与 M2 相同，Zig 0.17.1 CLI 无覆盖率/profile 插桩选项；已完成人工分支评审，记录未覆盖分支、原因与风险，详见：

- `docs/migration/M3_COVERAGE_REVIEW.md`

## 4. 集成与验证

### ZeroMQ RF 快速回归

使用当前 Zig 构建的 `build-zig/cmake/apps/gnb/gnb` 与本地 srsUE 在 loopback ZMQ 下完成：

- `Random Access Complete` → `RRC Connected` → `PDU Session Establishment successful. IP: 10.45.1.2` → `RRC NR reconfiguration successful.`
- PUSCH 汇总：`crc=OK 46`，无 `crc=KO`。
- UE→网关、VM→UE ping：均 **5/5 收到，0% 丢包**。

详细记录与证据路径见 `docs/migration/M3_ZMQ_SMOKE.md`，原始证据位于 `/data/workspace/srs/results_zmq/m3_final/`。

### 双 B210 抽检说明

本阶段修改了 task worker/backend worker 等执行路径，已按计划尝试使用新 Zig gNB 做 B210 抽检。本次实验室共享 PVE/B210 链路在启动后出现 PBCH-MIB CRC failed 与 RF real-time underflow/late；为排除 Zig 回归，使用未迁移的旧 C++ gNB 基线二进制复测，同样出现 PBCH/RACH 失败与 `Scheduling request failed`，确认当前 RF 环境不稳定而非 Zig 迁移回归。旧 B210 基线结果仍保留在 `/data/workspace/srs/results_b210/` 未覆盖；待 RF 实验室环境恢复后需重新执行双 B210 抽检。

## 5. M3 退出条件核对

| 退出条件 | 结果 |
|---|---|
| `support` / `srslog` 相关单测、线程/竞态测试通过 | 通过：support 541/541、srslog 11/11、`zig build test` 53/53 |
| 热路径无隐式分配、无新增锁竞争 | 新增 Zig 路径无隐式堆分配；保留原线程/锁模型，worker loop 以栈上回调驱动 |
| 日志格式、级别、sink 行为与基线一致 | 通过：formatter/backend/channel/logger/file/context 全套测试通过 |
| ZeroMQ 端到端快速回归通过 | 通过：RACH/RRC/PDU Session/ping 0% 丢包/PUSCH crc=OK 46 |
| 若修改实时执行器/线程路径，增加 B210 抽检且 RF failure=0 | 已执行新旧二进制对比复测；当前实验室 B210 环境对基线同样失败，记录为环境阻塞，待 RF 窗口恢复补测 |
| 保留回退开关 | 保留 `ENABLE_ZIG_SUPPORT=OFF`、`ENABLE_ZIG_SRSLOG=OFF`、`ENABLE_ZIG_SRSVEC=OFF` |

## 6. 后续

- 进入 M4：应用配置、工具与 `pcap`；先利用 Zig C ABI 封装 yaml-cpp/CLI11 适配层，逐步迁移 `*_appconfig*`。
- 待 B210 实验室环境稳定后补跑 M3 双 B210 抽检并记录结果。

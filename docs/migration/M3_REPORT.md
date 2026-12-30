# M3 完成报告：support 与 srslog 基础库迁移

- 状态：Completed
- 日期：2026-12-30
- 分支：`zig-migration`
- 最终代码提交：`4b6d650`（M3 功能与测试）、`654d0a4`、`9c29723`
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
| `byte_buffer` | 十六进制字符串解码（`make_byte_buffer`）、`trim_head` 段链裁剪循环、`linearize` 段合并/销毁循环 | Zig 单测 + `byte_buffer_test` |
| `byte_buffer_chain` | 内存块切片数组对齐地址与最大切片数布局计算（`byte_buffer_chain::create` 核心） | Zig 单测 + `byte_buffer_test` |
| `timers` | timeout 计算与 time-wheel 索引计算（前端/后端共享 helper） | Zig 单测 + `timer_test` |
| `io_broker_epoll` | epoll 事件错误/挂起/可读分类决策 | Zig 单测 + `network_test` |
| `sctp_socket` | `SCTP_NODELAY` 选项设置 helper | Zig 单测 + 编译链接 |
| `executors/execution_context_description` | thread-local worker 数/worker index 存取 | Zig 单测 + `task_worker_test` |
| `executors/task_worker`、`task_worker_pool` | 阻塞任务工作循环（pop/task 驱动、停止退出） | Zig 单测 + `task_worker_test` |
| `executors/priority_task_queue` | 优先级队列 `try_pop` / `try_pop_bulk` 按优先级遍历与批量填充决策 | Zig 单测 + `task_worker_test` |
| `executors/task_execution_manager` | 添加 execution context 的校验、executor 插入、重复时回滚事务 | Zig 单测 + 现有 manager 测试 |
| `config_yaml` | YAML map/sequence/scalar/null 树到 `CLI::ConfigItem` 展平与标记（`++`/`--`）emit 流程 | Zig 单测 + `validator_helpers_test` + gNB 配置启动 |
| `byte_buffer` 缓冲区辅助 | `align_next` 对齐、hex decode | Zig 单测 + `byte_buffer_test` |

保留为薄 C++ 适配层的部分（按 ADR-0001 边界不跨语言传递 C++ 类型/线程对象）：

- `config_yaml`：按计划继续以第三方 yaml-cpp/CLI11 为后端，保留节点访问/虚接口适配层（Zig 驱动展平算法）；不重写 YAML 解析器。
- `byte_buffer` 的 segment/pool 内联容器与引用计数、`byte_buffer_chain` 的切片容器与模板迭代器、`priority_task_queue` 的模板并发队列存储、`task_execution_manager` 的 `unordered_map` 装配逻辑保留 C++ 容器胶水；其可验证核心算法已逐步下沉到 Zig C ABI。
- `io_broker_epoll`/`sctp_socket` 的 fd/回调/事件队列包装保持原有线程与所有权模型，Zig 负责事件分类和 sockopt 决策。

### 1.2 `srslog` 迁移内容

- `text_formatter` / `contextual_text_formatter`：时间戳、日志名/标签/上下文/标签前缀、经典 hex dump 排版，以及 context/one-line/metric/list/set 的结构化文本排版迁移到 Zig。
- `json_formatter`：JSON hex_dump、context/set/list/metric/scope 的结构化 JSON 排版迁移到 Zig（动态 fmt 参数格式化仍保留 C++/fmt 适配层）。
- `srslog.cpp`：日志 channel ID 去除 `#` 的字符串清洗迁移到 Zig（`srslog_zig_remove_sharp_chars`）。
- `backend_worker.cpp`：后台 worker 运行循环（运行状态检查、队列处理、空闲休眠、结束前清空 outstanding entries）迁移到 Zig 回调驱动循环。
- `event_trace.cpp`：本地时间格式化（`srslog_zig_format_trace_time`）与 complete-event 阈值判断迁移到 Zig。
- `sinks/stream_sink.h`：stdio 写入/刷新经由 Zig helper（`srslog_zig_stream_write` / `srslog_zig_stream_flush`）。
- `sinks/file_sink.h`：文件大小累计与轮转阈值判断迁移到 Zig（`srslog_zig_file_update_size`）。
- `sinks/syslog_sink.h`：日志级别关键字到 syslog priority 的分类迁移到 Zig（`srslog_zig_syslog_category`）。
- `sinks/file_utils.h`：文件名/扩展名拆分与轮转索引文件名生成迁移到 Zig（`srslog_zig_split_filename_extension` / `srslog_zig_build_filename_with_index`）。
- `srslog_c.cpp`：C API 日志级别枚举到内部级别的转换经由 Zig helper（`srslog_zig_convert_c_level`）。

保留为薄 C++ 适配层的部分：

- `srslog_c.cpp` 含 C 变参接口（`va_list`/`vsnprintf`），按 ABI 约定保留为 C++ 薄适配层；其枚举转换逻辑已下沉 Zig。
- 日志前端 C++ 模板（`log_channel`/`logger`/`context`）按计划保留为薄前端，最终随 M11 清理。
- fmt 动态参数格式化（`fmt::vformat_to` 及 C++ 类型擦除参数 store）、文件 open/close 及 sink/repository 所有权边界保留 C++ 第三方/系统调用封装；Zig 负责确定性行/字段排版与状态决策。

## 2. 测试与构建证据

最终门禁命令与结果：

```bash
./scripts/zig-fast.sh build test
```

- Zig 单测：**67/67 通过**（`srsvec` 44 + `support` 15 + `srslog` 8）。
- CTest（Zig 构建配置）：**53/53 通过**（srsvec oracle + support/srslog 主要 target）。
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

Zig 0.17.1 CLI 无覆盖率/profile 插桩选项；已完成人工分支评审，记录未覆盖分支、原因与风险，详见：

- `docs/migration/M3_COVERAGE_REVIEW.md`

## 4. 集成与验证

### ZeroMQ RF 快速回归

使用当前 Zig 构建的 `build-zig/cmake/apps/gnb/gnb` 与本地 srsUE 在 loopback ZMQ 下完成：

- `Random Access Complete` → `RRC Connected` → `PDU Session Establishment successful. IP: 10.45.1.2` → `RRC NR reconfiguration successful.`
- PUSCH 汇总：`crc=OK 45`，无 `crc=KO`。
- UE→网关、VM→UE ping：均 **5/5 收到，0% 丢包**。

详细记录与证据路径见 `docs/migration/M3_ZMQ_SMOKE.md`，原始证据位于 `/data/workspace/srs/results_zmq/m3_final_current/`。

### 双 B210 抽检

本阶段修改了 task worker/backend worker 等执行路径，已按计划使用最终 Zig gNB 和 srsUE 双 B210 完成抽检：

- gNB：`build-zig/cmake/apps/gnb/gnb`（当前 Zig 构建），B210 在 VM 150 中运行。
- srsUE：B210 在 PVE host 上运行，PDU Session 建立成功，IP `10.45.1.2`。
- 双向 ping：UE→网关、VM→UE 均 **5/5 收到，0% 丢包**。
- gNB 日志 `/tmp/gnb_b210.log` 中 `Real-time failure` 计数为 **0**（B210 日志为空，没有任何 warning/error 级 RF failure 记录）。
- 说明：接入初期出现过一次 `Scheduling request failed` 后 UE 重新随机接入成功，最终 RRC/PDU/ping 全部通过。

证据保存在 `/data/workspace/srs/results_b210_m3/`（`ue_stdout.log`、`gnb_b210.log`、`ping_ue_to_gw.log`、`ping_vm_to_ue.log`、`ping_watch.log`、`version.txt` 等）；此前环境不稳定时的旧基线结果仍保留在 `/data/workspace/srs/results_b210/` 未覆盖。

## 5. M3 退出条件核对

| 退出条件 | 结果 |
|---|---|
| `support` / `srslog` 相关单测、线程/竞态测试通过 | 通过：support 541/541、srslog 11/11、`zig build test` 53/53、Zig 单测 67/67 |
| 热路径无隐式分配、无新增锁竞争 | 新增 Zig 路径无隐式堆分配；保留原线程/锁模型，worker loop/byte_buffer/formatter 以栈上回调驱动 |
| 日志格式、级别、sink 行为与基线一致 | 通过：formatter/backend/channel/logger/file/context 全套测试通过 |
| ZeroMQ 端到端快速回归通过 | 通过：RACH/RRC/PDU Session/ping 0% 丢包/PUSCH crc=OK 45 |
| 若修改实时执行器/线程路径，增加 B210 抽检且 RF failure=0 | 通过：双 B210 抽检成功，双向 ping 0% 丢包，RF failure=0（`results_b210_m3`） |
| 保留回退开关 | 保留 `ENABLE_ZIG_SUPPORT=OFF`、`ENABLE_ZIG_SRSLOG=OFF`、`ENABLE_ZIG_SRSVEC=OFF` |

## 6. 后续

- 进入 M4：应用配置、工具与 `pcap`；先利用 Zig C ABI 封装 yaml-cpp/CLI11 适配层，逐步迁移 `*_appconfig*`。

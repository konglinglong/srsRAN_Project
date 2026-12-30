# M3 覆盖率缺口人工评审

- 日期：2026-12-30
- 范围：`zig/support/root.zig`、`zig/srslog/root.zig`、C ABI `include/srsran/zig/{support,srslog}.h` 及现有 C++ support/srslog 测试
- 结论：工具链无 Zig 行/分支覆盖率 CLI 选项，采用人工分支评审 + 全量 C++/Zig 单测执行；未发现高风险未覆盖业务分支，接受并跟踪下列缺口。

## 1. 工具链限制

`zig test --help` / `zig build --help` 无 coverage/profile 选项；无法为本环境生成可信 Zig 行/分支覆盖率。采用：

- 67 个 Zig 单元测试（srsvec 44 + support 15 + srslog 8）
- `ctest -L '^support$'`：541/541 通过
- srslog 全套：11/11 通过
- `zig build test`：53/53 通过

## 2. 分支评审表

| 范围 / 未覆盖或部分覆盖分支 | 风险 | 原因与处置 |
|---|---|---|
| `support` C ABI 的空指针/`len==0`/非法参数分支 | 低 | 逐函数尚未全部构造空指针用例；C++ 封装在进入 C ABI 前已有 assert/参数校验，Zig 内部有统一防御检查。后续用表驱动 ABI 测试补齐。 |
| `bit_encoding` 的 `writer.append` 失败回滚路径 | 低 | 仅在内存池失败时触发；Zig 返回失败但已部分修改的字节模拟原 C++ 非事务语义；由现有 pool 压力测试间接覆盖。 |
| `transport_layer_address` 的非法 IP/bitstring 输入路径 | 低 | 现有测试覆盖合法 IPv4/IPv6/bitstring；非法输入在 C++ assert 处终止，属于配置错误路径。 |
| `sockets` / `sctp_socket` 的 setsockopt/fcntl 错误分支 | 低 | 需要故障注入/无权限环境；Zig helper 返回 errno，C++ 日志路径覆盖正常路径；错误返回值逻辑已逐行审查。 |
| `timers` 的 timeout 溢出/最大 duration assert | 低 | 现有 timer_test 覆盖单线程、随机多线程、取消/重启/过期；`next_timeout` 使用 u32 回绕，输入 duration 前置断言约束在合法范围。 |
| `task_worker` / `task_worker_pool` 回调循环的队列关闭/异常退出分支 | 低 | 现有 task_worker_test/execution_manager 测试覆盖正常停止/等待/多生产者；队列关闭后的阻塞路径属于异常退出，Zig 循环只在 `pop_fn` 返回 0 时退出，行为与旧循环一致。 |
| `priority_task_queue` 批量填充恰好填满/空队列分支 | 低 | Zig 单测覆盖按序尝试、批量填充与提前停止；并发存储仍由 C++ 模板队列提供并由 task_worker_test 覆盖。 |
| `task_execution_manager` 重复 context/executor 回滚分支 | 低 | Zig 单测显式覆盖第二个 executor 插入失败时回滚已插入 executor 与 context；C++ 侧错误日志路径经现有测试覆盖。 |
| `config_yaml` 展平非法 YAML、非 map 根节点、空 map/sequence 分支 | 低/保留 | Zig 单测覆盖 scalar/map/sequence/null 与 `++`/`--` 标记；解析异常由 yaml-cpp 薄适配层转换为 `CLI::FileError`，属于 ABI 边界保留项。 |
| `byte_buffer` `trim_head`/`linearize` 多段边界 | 低 | Zig 单测覆盖跨段 trim 与多段合并/销毁；`byte_buffer_test` 覆盖真实 pool/segment 组合、trim/contiguous/to_span。 |
| `byte_buffer_chain` 对齐/容量计算 | 低 | Zig 单测覆盖非对齐内存和容量计算；`byte_buffer_test` 的 chain 测试覆盖实际 pool memory block 布局。 |
| `srslog` backend loop 的空闲睡眠分支 | 低 | 单元测试与实际 ZMQ 日志流覆盖空队列/有队列两种路径；`usleep(100)` 行为与旧 `sleep_for(100us)` 一致。 |
| `srslog` 格式化器 context/metric/list/JSON 组合分支 | 低 | `text_formatter_test` / `json_formatter_test` 覆盖 one-line、context dump、metric set/list、hex dump 与 JSON 输出逐字节一致。 |
| `srslog` sink 文件轮转、文件名拆分、syslog 分类 | 低 | Zig 单测覆盖文件名边界与格式化片段；`file_utils_test` / `file_sink_test` / syslog 集成路径覆盖文件 IO 和分类正常路径；错误注入分支保留给后续故障测试。 |
| `srslog_c.cpp` 的 C 变参和空指针 assert 分支 | 低/保留 | Zig 不能直接实现 C 变参函数，保留 C++ 薄适配层；由 srslog_test 与日志集成调用覆盖。 |
| 非 x86_64/非 Linux 目标 | 中/保留 | `support` 中 socket/getnameinfo/TLA/sctp 等系统 ABI helper 面向 Linux x86_64；跨平台目标保留 C++ 回退并需在后续平台验证。 |

## 3. 评审结论

- 已覆盖纯逻辑、边界、异常数值、并发线程启停、配置展平、段链操作与日志格式 golden；
- 未覆盖项集中在系统调用故障注入、非法配置/空 ABI 参数、第三方 C++ 适配层及非 Linux 目标，已保留 C++ 回退开关并记录后续测试项；
- M3 评审通过。

# M3 覆盖率缺口人工评审

- 日期：2026-12-30
- 范围：`zig/support/root.zig`、`zig/srslog/root.zig`、C ABI `include/srsran/zig/{support,srslog}.h` 及现有 C++ support/srslog 测试
- 结论：工具链无 Zig 行/分支覆盖率 CLI 选项，采用人工分支评审 + 全量 C++/Zig 单测执行；未发现高风险未覆盖业务分支，接受并跟踪下列缺口。

## 1. 工具链限制

`zig test --help` / `zig build --help` 无 coverage/profile 选项；无法为本环境生成可信 Zig 行/分支覆盖率。采用：

- 59 个 Zig 单元测试（srsvec 44 + support 10 + srslog 5）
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
| `srslog` backend loop 的空闲睡眠分支 | 低 | 单元测试与实际 ZMQ 日志流覆盖空队列/有队列两种路径；`usleep(100)` 行为与旧 `sleep_for(100us)` 一致。 |
| `srslog` 格式化器的非法格式字符串异常路径 | 低 | 依赖 fmt 异常行为，保留 C++ try/catch 薄适配层；测试覆盖正常 metadata/message/hex/context 输出逐字节一致。 |
| `srslog_c.cpp` 的 C 变参和空指针 assert 分支 | 低/保留 | Zig 不能直接实现 C 变参函数，保留 C++ 薄适配层；由 srslog_test 与日志集成调用覆盖。 |
| `config_yaml` 适配层分支 | 保留例外 | 由第三方 yaml-cpp/CLI11 的 C++ 虚接口承载；计划明确本阶段不重写 YAML 解析器，后续 M4 在配置迁移中统一覆盖解析/校验错误路径。 |
| 非 x86_64/非 Linux 目标 | 中/保留 | `support` 中 socket/getnameinfo/TLA/sctp 等系统 ABI helper 面向 Linux x86_64；跨平台目标保留 C++ 回退并需在后续平台验证。 |

## 3. 评审结论

- 已覆盖 Python/asm 无关的纯逻辑、边界、异常数值、并发线程启停与日志格式 golden；
- 未覆盖项集中在系统调用故障注入、非法配置/空 ABI 参数及非 Linux 目标，已保留 C++ 回退开关并记录后续测试项；
- M3 评审通过。

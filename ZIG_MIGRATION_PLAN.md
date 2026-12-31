# srsRAN Project → Zig 迁移计划

- 状态：已对齐，待执行
- 基线：`main` 分支（当前本地基线 `59777f3`）
- 目标工具链：Zig 0.17.1（当前环境已安装，执行阶段必须固定版本）
- 目标平台：Linux x86_64（当前 B210 验证平台），保持 aarch64 可移植性
- 许可证：AGPL-3.0，新增/迁移文件必须保留仓库既有许可证与 SPDX 头

## 1. 已对齐的决策

| 决策项 | 结论 |
|---|---|
| 迁移范围 | gNB 自研 C/C++ 代码全部迁移到 Zig；第三方库和 ASN.1 生成代码保留，不重写 |
| 迁移方式 | 绞杀者渐进迁移：保持现有工程可持续构建、测试和交付，按模块替换旧实现 |
| 构建系统 | `zig build` 作为顶层入口；过渡期由 `build.zig` 调用 CMake 构建剩余 C++，逐阶段减少 CMake 职责 |
| 首个落点 | 构建骨架 + 基础库；先打通 Zig/C++ 互操作，再迁 `srsvec`、`support`、`srslog` 等 |
| 互操作边界 | `extern "C"` + opaque handle + 函数表/回调；不跨边界抛异常，不使用 Zig error union 作为 C ABI |
| 运行时模型 | 保留现有线程、执行器、任务优先级和实时模型；Zig 侧显式传入 allocator，不引入新异步运行时 |
| Zig 代码质量 | 严格遵循 Zig 语言规范与官方最佳实践；通过 `zig fmt --check`、`zig test`、Debug/ReleaseSafe 检查，禁止无依据的 unsafe 转换和隐式分配 |
| 测试与开发方式 | 测试驱动开发（TDD）：先建立行为基线并写失败测试，再实现、重构；每个模块都要有完善的单测、边界/错误、属性、ABI、并发和集成测试 |
| 分支与验收 | 独立 `zig-migration` 分支；每阶段编译、单测、集成测试、配置兼容检查；关键里程碑和最终验收使用双 USRP B210 端到端回归 |
| 提交与推送 | 按独立可验证的进展小步提交并推送 `zig-migration`：文档/基线、构建骨架、每个 TDD 绿灯切片、阶段里程碑分别提交并立即推送，保持远端可审查、可回退 |
| 参考实现优先级 | 软件架构问题优先参考 `/data/workspace/gNB_SW`，其次参考 `/data/workspace/openairinterface5g`；实现细节问题也可参考这两个库；行为兼容性仍以 srsRAN 基线和测试门禁为准 |
| 验证路径 | 日常与中间迭代使用 ZeroMQ RF 快速验证；历史里程碑 M6–M11 已归档双 USRP B210 证据。按 2026-12-31 策略，后续中间迁移迭代不跑双 B210 长稳，仅在全部自研代码迁移到 Zig 后执行最终双 B210 长稳门禁 |

### 非目标

- 不重写 UHD、DPDK、FFTW/MKL/ARMPL、ZeroMQ、yaml-cpp、mbedTLS、fmt、nlohmann/json、CLI11、GoogleTest、ROHC 等第三方依赖。
- 不重写 ASN.1 生成代码（`lib/asn1` 与 `include/srsran/asn1`），而是通过自动生成的薄 C ABI 适配层隔离；是否替换 ASN.1 代码生成器另行立项。
- 不在迁移过程中改变 gNB 的 CLI、YAML 配置语义、日志字段、指标名称、FAPI/NGAP/F1AP/E1AP 协议行为。
- 不把迁移当作性能优化项目；第一阶段以功能与性能等价为目标，性能优化单独排期。
- 不改变现有 CU/DU 部署形态、Open5GS 联调方式和真实 B210 射频链路。

## 2. 工程现状基线

当前仓库约有：

- 1,591,220 行 `.c/.cpp/.h/.hpp` 代码。
- 2,888 个 `.h`、1,812 个 `.cpp`、6 个 `.c`、5 个 `.hpp`。
- 741 个 CMake 的 `add_library`/`add_executable` 目标。
- `lib/asn1` + `include/srsran/asn1` 约 79.6 万行，属于保留/自动适配范围。
- 剔除 ASN.1 后，自研 C/C++ 仍约 79.5 万行；这是一次长期迁移，不是短期重写。

主要自研模块规模（仅统计 `lib/<module>` 源文件与对应 include，单位为千行，粗估）：

| 模块组 | 主要目录 | 规模 | 迁移难度 |
|---|---|---:|---|
| 基础库 | `srsvec`、`srslog`、`support`、`pcap` | ~14k | 低到中 |
| 领域模型/消息 | `ran`、`fapi`、`fapi_adaptor` | ~29k | 中 |
| 控制面协议 | `ngap`、`f1ap`、`e1ap`、`e2`、`rrc`、`nrppa` | ~44k | 中到高 |
| 用户面协议 | `gtpu`、`pdcp`、`rlc`、`sdap`、`f1u`、`nru`、`gateways`、`psup`、`rohc` | ~35k | 中到高 |
| CU/DU 高层 | `cu_cp`、`cu_up`、`du`、`mac`、`scheduler` | ~113k | 高 |
| PHY | `lib/phy` 与 `include/srsran/phy` | ~91k | 很高 |
| 射频/RU/OFH | `radio`、`ru`、`ofh`、`hal` | ~41k | 很高 |
| 其他 | `security`、`instrumentation`、`apps`、`tests`、`utils` 等 | — | 随模块推进 |

现有基线命令（M0 会在干净环境重新执行并记录结果）：

```bash
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release -DBUILD_TESTING=On
cmake --build build -j"$(nproc)"
ctest --test-dir build --output-on-failure
```

真实 B210 端到端基线复用 `../run_b210_e2e.sh` 和 `../configs/gnb_b210_n3.yaml`、`../configs/ue_b210.conf`，验收标准为：

- UE `Random Access Complete`、`RRC Connected`、PDU Session 建立成功；
- `tun_srsue` 获取 `10.45.1.2/24`，默认路由指向 `10.45.1.1`；
- UE ↔ 网关、VM ↔ UE 双向 ping 0% 丢包；
- gNB 日志中 RF real-time failure 为 0。

## 3. 目标架构与边界约定

### 3.1 目录布局

```text
build.zig                         # 顶层构建入口
build.zig.zon                     # Zig 依赖与包描述
zig/
  srsvec/                         # 每个模块对应一个 Zig package/library
  support/
  srslog/
  ran/
  ...
  c_abi/                          # 导出的纯 C ABI 头文件
  tests/                          # Zig 单元测试与边界测试
include/srsran/zig/<module>.h     # 对 C++ 可见的稳定 C ABI 头
```

迁移后的模块实现放在 `zig/<module>/`，模块对外仍保留原有 C++ 头文件与类型。C++ 侧通过薄的 RAII 包装调用 C ABI，使现有调用方、测试和上层模块在迁移期间不需改写。

### 3.2 C ABI 规则

1. 跨语言边界只使用 `extern "C"` 函数和 C 兼容结构体。
2. 对象生命周期用不透明句柄（`struct srsran_xxx*`）表达；Zig 内部不暴露 C++ 类型、模板、STL 容器或异常。
3. 所有可能失败的边界函数返回错误码或状态枚举，不使用 `error{}` 直接穿越 ABI；Zig panic 必须在边界处捕获或通过构建策略禁止（ReleaseFast/ReleaseSafe 分别验证）。
4. 构造时传入显式 allocator 或由 Zig 侧拥有内存；明确每个 API 的内存所有权、释放函数和线程归属。
5. 回调使用 `fn(ctx, ...)` + `void* ctx` 形式；文档记录可重入性、调用线程和禁止阻塞要求。
6. 数组/缓冲区使用 `(ptr, len)` 传递；边界函数校验空指针、长度和对齐。
7. C ABI 带版本号/能力查询；结构布局变化通过编译期 `static_assert` 和 ABI 测试保护。
8. 热路径不得隐式分配内存、锁或启动线程；需要预分配的对象在初始化阶段创建。

### 3.3 构建过渡方案

- M1 起 `zig build` 是官方入口，默认执行：
  1. 构建 Zig 库和 Zig 测试；
  2. 调用 CMake 子构建剩余 C++ 目标；
  3. 由 CMake 链接当前 `gnb`，或由 Zig 链接已切换的模块；
  4. 保持产物路径和启动方式兼容，直到 M11 切换到 `zig-out/bin/gnb`。
- 使用独立构建目录（例如 `build-zig/` 与 `build-zig/cmake/`），不覆盖现有开发者 `build/`。
- 过渡期 CMake 构建仍必须可用，便于二分定位和回退；任何模块只有在 Zig 路径通过门禁后才能移除 C++ 实现。
- Zig 版本固定为 0.17.1，CI 与开发文档使用同一版本；升级 Zig 版本必须单独提交并通过完整回归。

### 3.4 Zig 语言规范与最佳实践

所有新增和迁移的 Zig 代码必须符合 Zig 0.17.1 语言规范，并遵守以下最佳实践：

1. **格式与组织**：所有 `.zig` 文件必须通过 `zig fmt --check`；模块划分清晰，公共 API 最小化，避免无必要的 `pub` 和全局可变状态。
2. **错误处理**：可恢复错误使用 error union 和 `try`/`catch`；资源获取后使用 `defer`/`errdefer` 配对释放；禁止用 `unreachable` 处理外部输入或可恢复错误；跨 C ABI 不传播 Zig error/panic。
3. **内存与所有权**：显式传入 `std.mem.Allocator`，测试使用 `std.testing.allocator` 检查泄漏；热路径预分配、零隐式分配；除必要的 FFI 外不直接调用 `malloc`/`free`。
4. **类型与安全**：优先使用安全的 Zig 操作；必须使用 `@ptrCast`、`@intCast`、`@bitCast` 等转换时，先验证范围、对齐和别名并写明原因；无充分理由不使用 `undefined`；不能依赖关闭安全检查来掩盖未定义行为。
5. **数据建模**：优先使用 `enum`/tagged union、显式宽度整数、切片和清晰的领域类型；`comptime` 用于编译期配置和泛型，不滥用 `anytype` 或宏式代码。
6. **并发与实时性**：共享状态必须有明确的同步策略和线程归属说明；实时/热路径不新增锁、分配和系统调用；保留现有任务优先级和停止顺序。
7. **测试**：每个模块至少包含 Zig 单元测试，覆盖正常路径、边界值、错误路径和生命周期；执行器/网络代码增加并发或压力测试。
8. **文档与审查**：公共类型和函数写清用途、所有权和线程约束；非平凡设计记录 ADR；代码审查必须检查上述规范，CI 强制执行格式化和测试。
9. **向量化与性能优化**：先保证标量实现与 C++/golden 结果一致，再使用 Zig 内置向量操作优化热点 kernel，例如 `@Vector`、`@shuffle`、`@select`、`@reduce`、`@mulAdd`、饱和算术（`+|`、`-|`、`*|`）以及 `@bitReverse`/`@popCount`/`@clz`/`@ctz` 等内建函数；按目标平台（x86_64/aarch64）选择合适向量宽度、对齐和编译期目标特性（`std.Target`/`std.simd`），必要时提供运行时特性分派与标量回退。向量化不得引入隐式分配、锁或未对齐访问，必须通过标量/向量 bit-exact 或严格误差对比、sanitizer 与每 kernel 基准验证性能收益；不能为追求向量化牺牲可移植性、可读性或安全边界。

### 3.5 测试驱动开发（TDD）与测试完备性

默认采用测试驱动开发，按“红—绿—重构—集成”迭代：

1. **先建立行为基线**：阅读现有 C++ 实现和测试，补充 characterization/golden 测试固定当前行为（包括边界和错误路径）。现有 C++ 测试作为 oracle 保留，不先删除或盲目重写。
2. **先写失败测试（Red）**：在写 Zig 实现前，先为待迁移函数/模块添加 Zig 测试或 C++ 互操作测试，确认测试因功能尚未实现而失败。
3. **最小实现通过测试（Green）**：只写让测试通过的最小 Zig 实现，优先保证正常路径、错误路径和资源释放正确。
4. **重构与补全（Refactor）**：在测试保护下改善类型、命名、`comptime` 使用和性能；每次重构后重新运行测试。
5. **跨层验证**：补充 ABI、属性/随机、并发、集成和性能测试；每个切片执行 ZeroMQ RF 快速回归。按 2026-12-31 策略，中间迁移迭代不跑双 B210 长稳，最终全量迁移到 Zig 后执行双 B210 端到端与长稳验收。

每个被迁移模块的测试用例至少覆盖：

- 正常路径和典型配置；
- 边界值、空输入、极值、溢出/截断、对齐和长度不匹配；
- 非法输入、错误码、超时、重试、部分失败和资源释放（错误注入）；
- 状态机迁移、重复调用、乱序和对象生命周期（创建/使用/销毁）；
- 浮点/定点数值精度、NaN/Inf、与 C++ 基线的 bit-exact 或误差对比；
- 多线程启动/停止、竞态、优先级、背压和压力场景；
- C ABI 布局、符号、所有权、线程约束和跨语言调用；
- 协议 golden vector、畸形包、模糊测试，以及日志/指标兼容；
- 性能基准和回归阈值。

覆盖率要求：基础库和纯算法核心的行覆盖率目标 ≥ 90%、分支覆盖率目标 ≥ 80%；协议、状态机、并发等难以完全覆盖的模块必须列出未覆盖分支、原因和风险，并由代码审查确认。覆盖率不能替代断言质量和边界用例，禁止为追求覆盖率编写无意义测试。缺陷修复必须先添加可复现的回归测试（红），再修复（绿）。

TDD 不要求机械地为已有代码补写形式化测试；对无法直接 TDD 的大块机械迁移，也必须先有 characterization/golden 测试和明确的验收断言，再开始替换。

### 3.6 提交与推送节奏

所有迁移工作都在 `zig-migration` 分支进行，按可独立验证的进展有节奏地提交并推送到 `origin`：

1. **按切片提交**：文档/基线、构建骨架、依赖/边界适配、每个 TDD 绿灯功能切片、每个阶段里程碑分别提交，禁止把多个无关模块或大段行为变更塞进一个提交。
2. **行为变更测试同提交**：实现与其先行测试放在同一提交中；TDD 红灯先在本地确认，完成实现转绿后再提交推送，保持远端分支随时可构建、可测试、可回退。
3. **及时推送**：每个本地绿灯提交完成后立即 `git push` 到 `origin/zig-migration`，不积压多个阶段后再推送；推送前至少通过受影响的 Zig 测试和 `zig fmt --check`。
4. **阶段里程碑打标签**：每个阶段满足退出条件和统一门禁后提交里程碑总结并创建标签（例如 `zig-m0`、`zig-m1`），标签和提交一起推送。
5. **不提交生成物**：`build/`、`build-zig/`、`.zig-cache/`、`zig-out/` 等构建产物不入库；提交前检查 `git status`。
6. **保护共享历史**：不随意 force-push `zig-migration`；需要重写历史时先同步确认。`main` 保持稳定基线，迁移通过评审后按阶段合并。

### 3.7 开发反馈加速

- 开发迭代使用 `scripts/zig-fast.sh`，将 Zig 本地/全局缓存放到 `/dev/shm`，避免 XFS 上每次编译的长时间 I/O 等待；`/dev/shm` 不可用时回退默认缓存。
- TDD 红绿循环使用 `zig build test-fast`（格式检查 + Zig 单测 + C++ ABI 冒烟，不触发 CMake）；提交门禁使用 `zig build test`（包含现有 C++ oracle/CTest）；完整链接验证使用 `zig build gnb`。
- 同类、低耦合纯函数按 2–4 个组成一个 TDD 切片，先写失败测试，全部绿灯后统一提交推送，避免每个函数重复触发 CMake 重配置和编译。
- 更多命令与注意事项见 `docs/migration/DEV_WORKFLOW.md`。

### 3.8 参考实现优先级与使用规则

迁移中遇到软件架构、模块划分、接口、线程模型、状态机或数据流设计问题时，按以下顺序参考：

1. **首选参考**：`/data/workspace/gNB_SW`（重点参考 `common/`、`gNB_CU/`、`gNB_DU/`、`gtpuPacketRelay/` 的架构分层、接口边界和实现组织）。
2. **次选参考**：`/data/workspace/openairinterface5g`（重点参考 `openair1/`、`openair2/`、`openair3/`、`fronthaul/`、`radio/`、`common/` 的分层、算法、协议流程和测试方法）。
3. **实现细节**：算法、缓冲区、调度、协议状态机、DSP、测试用例设计和实时性处理遇到具体实现问题时，也可以参考上述两个库，优先级同样是先 `gNB_SW`、后 `openairinterface5g`。

使用规则：

- 参考架构或实现后，在 ADR、提交说明或模块文档中记录参考路径、借鉴内容以及为适配 srsRAN 所做的差异说明。
- 只借鉴架构思路、接口设计和算法，不直接复制许可证不兼容的代码；引入任何外部代码片段前必须确认许可证兼容性并保留原版权/许可证信息。
- 参考实现与 srsRAN 现有接口、配置、协议行为或测试冲突时，以 srsRAN 的兼容性基线和本计划门禁为准；确需改变行为时单独写 ADR 并明确批准。
- 参考库是设计参考，不是新的构建依赖；不把 `/data/workspace/gNB_SW` 或 `/data/workspace/openairinterface5g` 引入编译期/运行期依赖。

## 4. 分阶段路线图

工期为初步估算（人周），用于排序和资源评估，M2 结束后根据实测速度重新校准。

### M0 基线、分支与观测体系（2–3 人周）

工作：

- 从 `main` 创建 `zig-migration` 分支，并打基线标签。
- 生成模块/目标依赖清单，标记第三方、ASN.1 生成代码、自研代码。
- 在干净环境完成 CMake 全量构建、单测、集成测试和 ZeroMQ RF 端到端基线记录；归档已有双 USRP B210 基线结果与配置，作为后续真实 RF 回归参照（M0 不要求重新跑 B210）。
- 建立基线指标：构建时间、测试列表、关键 benchmark、CPU/内存占用、ZeroMQ 链路 ping 延迟和丢包率，以及已有 B210 的 RF failure 计数。
- 盘点现有测试覆盖和缺口，为每个模块建立测试矩阵、TDD 切入点、golden vector/oracle 来源和覆盖率目标。
- 建立 ADR 目录，记录本计划的边界、错误处理、线程、所有权、测试策略和 Zig 代码规范约定。

退出条件：

- 基线报告、测试矩阵和可复现命令已提交；
- 覆盖率目标和未覆盖风险清单已评审；
- ZeroMQ 快速验证入口可重复执行；
- 后续每一阶段都能对比同一组指标；
- 无任何产品行为改动。

### M1 Zig 构建骨架与 C ABI 打通（4–6 人周）

工作：

- 增加 `build.zig`、`build.zig.zon` 和 Zig 工具链固定文件。
- 让 `zig build` 成功编排现有 CMake 构建，并生成与当前一致的 `gnb` 产物。
- 增加 `zig build test`，先运行 Zig 测试和现有 CTest 的选定子集。
- 创建一个最小 Zig 静态库，导出 C ABI，由 C++ 测试和 `gnb` 链接验证。
- 建立 TDD 测试基础设施：Zig 单测、C++ GTest 互操作测试、golden vector/错误注入/属性测试入口和覆盖率报告（在工具链支持范围内）。
- 用最小 Zig 模块演示一次完整的“先写失败测试 → 最小实现 → 重构”TDD 流程。
- 落地 ABI 头文件规范、符号可见性、panic/错误处理、allocator 传递的示例代码。
- 接入 CI：`zig fmt --check`、构建、Zig 测试、现有单测和 ZeroMQ RF 烟雾测试。

退出条件：

- `zig build` 一条命令可构建当前 gNB；
- 新增 Zig 代码通过 `zig fmt --check`，无 allocator 泄漏；
- TDD 红绿流程示例和测试基础设施可用，新增公共 API 均有先行测试；
- C++ 调用 Zig、Zig 调用 C++ 的测试均通过；
- 关闭 Zig 集成开关可完全回退到原 CMake 构建；
- 现有 gNB 功能和 ZeroMQ 端到端结果无变化。

### M2 基础库试点：`srsvec`（6–10 人周）——已完成

> 完成证据、测试、覆盖率人工评审、性能与 ZeroMQ 冒烟记录见 `docs/migration/M2_REPORT.md`、`docs/migration/M2_BENCH_RESULTS.txt`、`docs/migration/M2_COVERAGE_REVIEW.md` 与 `docs/migration/M2_ZMQ_SMOKE.md`。

选择 `srsvec` 作为首个业务模块，因为它以纯计算为主、无线程/IO、已有较完整的单测和测试向量，并且是后续 PHY 的基础。

工作：

- 按依赖和风险从小到大分组迁移：`bit`、`compare`、`clip` → `add`、`subtract`、`accumulate` → `prod`、`sc_prod`、`dot_prod`、`modulus_square` → `conversion`、`convolution`、`division`、`unwrap`。
- 保留现有 C++ 函数签名，用内联包装将 `span` 转成 `(ptr, len)` 调用 Zig 实现。
- 每个函数按 TDD 迭代：先保留/补充 C++ 行为对比测试，再编写会失败的 Zig 测试，随后实现使其通过，最后重构和优化。
- 每个函数覆盖正常、空/非对齐/极值/溢出、NaN/Inf、别名、错误路径和生命周期；补充 Zig 单测、属性测试和与 C++ 的差分测试。
- 建立标量与 SIMD 路径；先保证标量结果和边界行为完全一致，再启用 `@Vector`/目标特性优化。
- 记录 x86_64 AVX2 与通用路径的性能对比；确认浮点精度、NaN/Inf、对齐和别名行为。

退出条件：

- `srsvec` 全部现有单测在 Zig 实现下通过；
- 所有新增/迁移公共函数都有先行测试，覆盖正常、边界和错误路径；
- 数值结果与 C++ 基线逐项对比通过（按模块约定 bit-exact 或误差阈值）；
- 覆盖率达到 3.5 目标，或对未覆盖分支记录原因并评审通过；
- 热点性能不回退超过 5%，否则先优化再移除旧实现；
- 保留一个里程碑的 C++ 回退开关，确认稳定后再删除 C++ 源文件。

### M3 基础库：`support` 与 `srslog`（10–16 人周）——已完成

> 完成证据、测试、覆盖率人工评审、ZeroMQ 冒烟与双 B210 抽检记录见 `docs/migration/M3_REPORT.md`、`docs/migration/M3_COVERAGE_REVIEW.md` 与 `docs/migration/M3_ZMQ_SMOKE.md`。

工作：

- `support` 先迁无状态工具和缓冲区：`byte_buffer`、`byte_buffer_chain`、`bit_encoding`、`math_utils`、`timers`、`rate_limiting/token_bucket`、`config_yaml` 适配层。
- 再迁网络与执行器：`sockets`、`io_broker_epoll`、`sctp_socket`、`transport_layer_address`、`task_worker`、`priority_task_queue`、`task_worker_pool`、`task_execution_manager`。逐项验证线程亲和性、优先级、停止顺序和错误路径。
- 最后迁 `srslog`：后端 worker、sink、formatter、`srslog_c` C API；C++ 模板式日志前端在 C++ 模块存在期间作为薄适配层保留，最终随 M11 一起移除。
- `config_yaml` 继续以 yaml-cpp 为第三方依赖，Zig 侧通过 C ABI 包装访问；不在本阶段重写 YAML 解析器。

退出条件：

- `support`/`srslog` 相关单测、线程/竞态测试通过；
- 热路径无隐式堆分配，无新增锁竞争；
- 日志格式、级别、sink 行为与基线一致；
- ZeroMQ 端到端快速回归通过；若本阶段修改实时执行器/线程路径，增加一次双 USRP B210 抽检且 gNB RF failure 仍为 0。

### M4 应用配置、工具与 `pcap`（6–10 人周）——已完成

> 完成证据、配置矩阵与退出条件核对见 `docs/migration/M4_REPORT.md`、`docs/migration/M4_CONFIG_MATRIX.txt` 与 `docs/migration/M4_INVALID_CONFIG_DIAGNOSTICS.txt`。

工作：

- 迁移 `apps/gnb`、`apps/cu`、`apps/du` 的 `*_appconfig*`：YAML 读取/写出、CLI schema、验证器、translator。
- 用 golden YAML 测试覆盖默认值、别名、缺省字段、错误提示和序列化顺序；CLI11 与 yaml-cpp 仍作为第三方库保留。
- 迁移 `pcap` 与 `utils` 中无实时依赖的工具代码。
- `gnb.cpp` 主流程暂留 C++，只替换它调用的配置/工具实现。

退出条件：

- 全量示例配置可解析、校验并生成等价结果；
- 非法配置的诊断信息与退出码通过基线对比；
- B210 配置 `../configs/gnb_b210_n3.yaml` 在 Zig 配置路径下解析/校验结果与基线一致；使用对应 ZeroMQ 配置完成启动和接入验证。

### M5 RAN 领域模型与 FAPI 消息（8–12 人周）——已完成

> 完成证据、覆盖率人工评审与验证记录见 `docs/migration/M5_REPORT.md`、`docs/migration/M5_COVERAGE_REVIEW.md` 与 `docs/migration/M5_VALIDATION.txt`。

工作：

- 迁移 `ran`：TBS 计算、PRACH/SSB/CSI-RS 配置、PDCCH/PUCCH/PUSCH/PDSCH 辅助计算、资源分配和 QoS 映射等。
- 迁移 `fapi`/`fapi_adaptor` 的纯数据结构和打包/解包逻辑，保留 C ABI 布局并用 `static_assert` 锁定大小、偏移和对齐。
- 为协议/PHY 共用的结构体建立不依赖 C++ 的对齐、字节序和版本兼容规则。

退出条件：

- `ran` 和 FAPI 相关单测、golden vector 测试全部通过；
- 结构体 ABI 断言通过，跨 x86_64/aarch64 构建通过；
- 不引入对 C++ STL 类型的运行时依赖。

### M6 协议栈与控制面（20–30 人周）——已完成

> 完成证据、ASN.1 边界决策、覆盖率评审与验证记录见 `docs/migration/M6_REPORT.md`、`docs/migration/M6_ASN1_BOUNDARY.md`、`docs/migration/M6_COVERAGE_REVIEW.md` 与 `docs/migration/M6_VALIDATION.txt`。

先做 **ASN.1 边界技术验证**，再开始大规模迁移：

- 方案 A（默认）：保留 ASN.1 生成代码，增加自动生成的薄 C ABI shim，将 PDU 编解码和字段访问包装成稳定 C 接口。
- 方案 B：用 ASN.1 工具生成 C 代码，由 Zig 直接调用。
- 方案 C：自研 Zig 代码生成器；仅在 A/B 均无法满足性能或维护要求时启动，独立立项。

迁移顺序：

1. `security`（mbedTLS 保留，包装密钥、加密、完整性接口）；
2. `ngap`、`f1ap`、`e1ap`、`e2`、`rrc`、`nrppa` 的手写逻辑与状态机；
3. `cu_cp`、`cu_up` 控制面部分；
4. 协议编解码、日志、指标、定时器、PDU 处理等与 ASN.1 shim 对接。

退出条件：

- NGAP/F1AP/E1AP/E2/RRC 单测、编解码 golden vector、异常包/模糊测试通过；
- 先用 ZeroMQ RF 完成与 Open5GS 的注册、鉴权、PDU Session 建立和 ping 快速验证；
- 退出前完成首次双 USRP B210 里程碑验证（gNB B210 + srsUE B210），通过 `../run_b210_e2e.sh` 等价流程验证接入、PDU Session 和双向 ping；
- PCAP 与日志中的协议行为无回归；
- ASN.1 生成代码和 shim 被明确标记为第三方/生成代码，不纳入手工迁移范围。

### M7 用户面与传输（20–30 人周）

迁移顺序：

1. 统一缓冲区/零拷贝约定，完成 `gtpu`、`pdcp`、`rlc`、`sdap`、`f1u`、`nru`；
2. `gateways`、`psup`、`rohc`（ROHC 第三方库保留）；
3. `cu_up` 用户面数据路径和转发逻辑。

重点验证：

- 缓冲区所有权、引用计数和释放路径；
- 定时器、重排序、重传、流控、背压和拥塞场景；
- 多 UE/多承载下的吞吐、时延和丢包；
- 线程模型与现有 executor 的兼容性。

退出条件：

- 用户面单测、集成测试和内存/线程检查通过；
- 先用 ZeroMQ RF 完成端到端 ping 快速验证，ping 无丢包，吞吐/时延不回退超过约定阈值；
- 双 USRP B210 真实链路回归通过，RF failure 为 0。

### M8 调度器、MAC 与 DU 高层（30–45 人周）

这是控制面之后风险最高、状态最复杂的部分。

工作：

- 迁移顺序：`du` 配置与管理 → `scheduler` 策略/资源分配/UE 管理 → `mac` → `fapi_adaptor` → 剩余 `du` 高层逻辑。
- 保留并扩充现有 `tests/unittests/{scheduler,mac,du_high,du_manager}`、`tests/integrationtests/du_high*`。
- 建立 slot/slot-indication 时序检查，记录每个 tick 的调度延迟与超时计数。
- 对每条调度策略保留 golden 配置与可比较输出，避免 Zig 实现细节改变资源分配结果。

退出条件：

- 调度器、MAC、DU 单元/集成测试全部通过；
- FAPI 时序与现有行为一致，无新增 late indication；
- ZeroMQ RF 快速回归通过，再完成双 USRP B210 多 UE/长时间运行回归，RF real-time failure 保持 0。

### M9 PHY（40–60 人周）

PHY 依赖 `srsvec`、`support`、`ran` 和基础数学库，放在后段以降低整体风险。

迁移顺序：

1. `phy/support`、metrics、upper/lower 的控制与编排逻辑；
2. 通用函数：OFDM、调制解调、信道编码、加扰、速率匹配、序列生成；
3. PDSCH、PUSCH、PUCCH、PRACH、CSI、SSB 等处理链；
4. FFT 接口封装：FFTW/MKL/ARMPL 继续作为第三方库，不重写。

性能与数值要求：

- 先标量实现对齐测试向量，再逐步引入 Zig 向量化；不能一开始就重写 SIMD 优化。
- 优先使用 Zig 内置向量操作（`@Vector`、`@reduce`、`@select`、`@shuffle`、`@mulAdd`、饱和算术及位操作内建函数）实现可移植向量化，结合目标平台特性生成高效代码；热点路径需与标量路径做数值对比和 benchmark，必要时保留标量回退。
- 每个 PHY kernel 必须有 bit-exact 或严格误差范围的对比测试。
- 记录每 kernel 的 CPU 周期/吞吐、缓存和内存分配；热路径禁止运行时分配。
- 保留按目标 CPU 特性选择的编译期/运行期路径，x86_64 与 aarch64 分别跑测试。

退出条件：

- PHY 全量单测、test vector、集成测试通过；
- 关键链路 CPU 占用和吞吐在约定阈值内，无新增实时失败；
- ZeroMQ RF 快速回归通过，再完成双 USRP B210 端到端接入和 ping，gNB RF failure 为 0。

### M10 射频、RU/OFH 与 HAL（25–40 人周）

工作：

- `radio`：radio factory、plugin ABI、ZMQ、UHD 路径。UHD 保留为第三方，优先使用 UHD 的稳定 C API 或自动生成的 C++ shim。
- `ru`、`ofh`：OpenFrontHaul 数据面/控制面、时序和窗口检查。
- `hal`：DPDK 等可选加速后端通过 C API 封装，保持构建可选。
- 先 ZMQ 快速验证协议和时序；历史阶段已按双 B210 门禁验证并归档。按 2026-12-31 策略，后续中间迁移迭代仅跑 ZeroMQ 回归，最终全量迁移到 Zig 后再切真实 B210 UHD 路径完成最终验收。

退出条件：

- radio/OFH/RU 相关单测和集成测试通过；
- ZeroMQ RF 快速回归通过；
- 双 USRP B210 真实链路连续运行稳定，RF failure 为 0，双向 ping 0% 丢包；
- 30 分钟以上稳定性测试通过（纳入发布门禁）；
- UHD/DPDK/ZeroMQ 仍按原有编译选项可选。

### M11 应用装配与 C++ 下线（15–25 人周）

> 当前状态（2026-12-31）：**In Progress**。已落地 `zig/apps`/`srsran_apps_zig`（20 个导出，覆盖 affinity、RU OFH/DU low/SDR RU 应用配置校验、RU OFH 转换、MAC 解析、slice 推导、资源/能耗指标、信号处理、生命周期/cmdline）与无 CMake 的 `zig build gnb` 直接构建/链接路径；但自研 C++ 应用装配/main/CLI11/YAML/unit 编排与约 1143 个自研 `.cpp` 尚未物理删除，M11 退出条件未满足。按 2026-12-31 策略，中间迭代只跑 ZeroMQ，最终双 B210 长稳在全量自研代码迁移到 Zig 后执行。详见 `docs/migration/M11_REPORT.md`、`M11_COVERAGE_REVIEW.md`。

工作：

- 迁移 `apps/gnb`、`apps/cu`、`apps/cu_cp`、`apps/cu_up`、`apps/du`、`apps/du_low`、`apps/services`、`apps/units`、`apps/helpers`、`apps/examples`。
- 由 Zig 接管 `main`、信号处理、进程生命周期、配置、日志、指标和组件装配。
- 用 `zig build` 直接生成最终 `gnb`，更新安装/打包路径和启动脚本；保留必要兼容符号或包装，但不再有手写 C++ 实现。
- 清理所有临时兼容开关、双实现、死代码和 C++ 测试中的自研产品依赖。
- 明确最终保留的 C/C++ 边界：第三方库、ASN.1 生成代码/自动 shim、可选的系统 C API；将其放入明确目录并纳入 SBOM/许可证检查。

退出条件：

- 仓库中不再有自研产品 C++ 模块（第三方和生成代码除外）；
- `zig build` 独立完成构建，不需要调用 CMake 构建自研 C++；
- 全量单测、集成测试、ZeroMQ 快速回归、双 USRP B210 端到端和稳定性测试通过；
- 产物路径、启动方式、配置和日志/指标兼容说明已更新。

### M12 收尾与发布（4–6 人周）

工作：

- 长时间稳定性、压力、异常恢复和升级/回滚测试。
- 性能对照报告、内存/CPU/实时性报告、许可证与 SBOM 更新。
- 更新 README、构建文档、开发者指南和故障排查文档。
- 打正式迁移版本标签，保留旧 C++ 版本的构建/回退说明。

退出条件：

- 发布门禁全部通过；
- 双 USRP B210 环境完成最终验收；
- 迁移计划、ADR、已知限制和后续优化项归档。

## 5. 阶段汇总

| 阶段 | 内容 | 估算（人周） | 关键门禁 |
|---|---|---:|---|
| M0 | 基线/分支/观测 | 2–3 | 基线可复现（ZMQ + 已有 B210 归档） |
| M1 | Zig 构建骨架/C ABI | 4–6 | `zig fmt`/`zig build` 可用、可回退 |
| M2 | `srsvec` 试点 | 6–10 | 数值/性能等价 + Zig 规范检查 |
| M3 | `support` + `srslog` | 10–16 | 线程/日志/ZMQ 回归 |
| M4 | 配置/工具/`pcap` | 6–10 | CLI/YAML 兼容 |
| M5 | `ran` + FAPI 消息 | 8–12 | ABI/golden vector |
| M6 | 协议与控制面 | 20–30 | Open5GS 接入 + 首次双 B210 |
| M7 | 用户面与传输 | 20–30 | 吞吐/时延/零拷贝 + 双 B210 |
| M8 | 调度/MAC/DU | 30–45 | 调度时序/集成测试 + 双 B210 |
| M9 | PHY | 40–60 | 向量/性能/实时性 + 双 B210 |
| M10 | 射频/RU/OFH | 25–40 | 双 B210 RF failure=0 |
| M11 | 应用装配/C++ 下线 | 15–25 | 无自研 C++、独立构建；最终全量 Zig 后双 B210 长稳 |
| M12 | 收尾发布 | 4–6 | 全量验收（含双 B210 长稳） |
| **合计** |  | **190–293** | 约 **44–67 人月**，含 20–30% 缓冲约 **53–88 人月** |

说明：

- 按 2–3 名全职工程师估算，整体约 2–3 年量级；实际取决于团队对 Zig、srsRAN 协议栈和实时 PHY 的熟悉程度。
- M6/M7、M8/M9 在基础库完成后可部分并行，但共享模块（如 `ran`、FAPI、缓冲区约定）必须先完成。
- 验证节奏：M0–M5 以 ZeroMQ RF 快速验证为主；M6–M11 历史里程碑双 B210 证据已归档。按 2026-12-31 策略，后续中间迭代一律不跑双 B210 长稳，仅保留 ZeroMQ 快速回归；最终双 B210 长稳与验收在全部自研代码迁移到 Zig 后执行。
- 每个阶段结束时根据实际吞吐、缺陷率和性能数据重新估算后续阶段，不以本表作为固定交付承诺。

## 6. 每阶段统一验收门禁

任何阶段只有同时满足以下条件才能合并到 `zig-migration` 并继续下一阶段：

1. **构建门禁**：`zig build` 成功；过渡期原 CMake 构建仍成功；Debug、ReleaseSafe、ReleaseFast 至少覆盖测试和发布配置。
2. **Zig 规范与 TDD 门禁**：`zig fmt --check` 通过；代码审查确认符合 3.4 的语言规范与最佳实践；`zig build test` 通过且 `std.testing.allocator` 无泄漏；新增/修改公共 API 必须先有测试，缺陷修复必须带先行的回归测试，不接受先实现后补测试的合并请求。
3. **测试完备性门禁**：被迁移模块的既有测试全部通过，新增 Zig 测试通过，并覆盖 3.5 要求的正常、边界、错误、生命周期、数值、并发、ABI 和性能类别；达到覆盖率目标或对未覆盖分支记录原因并评审通过；测试稳定可重复，无 flaky，不删除有效测试覆盖。
4. **集成与验证门禁**：相关 integration test 和 ZeroMQ RF 快速回归通过。历史 M0–M11 双 B210 按原阶段门禁执行并归档；按 2026-12-31 策略，后续中间迁移迭代不跑双 B210 长稳（仅 ZeroMQ），最终双 B210 长稳与验收在全部自研代码迁移到 Zig 后执行。
5. **兼容门禁**：CLI、YAML、日志格式、指标名称、协议消息和对外头文件语义无未声明变更。
6. **性能门禁**：关键路径性能回退不超过约定阈值（初始目标 5%，PHY 数值按测试向量要求）；热路径无新增隐式分配/锁；实时任务无新增 missed deadline。
7. **安全与正确性门禁**：边界输入校验、错误路径、ASAN/UBSAN/TSAN 适用检查通过；不跨 C ABI 传播 panic/异常。
8. **文档与回退门禁**：所有权/线程/生命周期说明已更新；保留至少一个里程碑的回退开关或旧实现，除非已通过完整发布门禁。

## 7. 验证策略

### 7.1 测试先行与现有 C++ 测试作为行为基准

迁移期间保留现有 C++ 测试作为行为 oracle，不先删除或盲目重写。每个模块按 3.5 的 TDD 流程迭代：先用 characterization/golden 测试固定 C++ 基线，再编写失败的 Zig 测试，随后实现使其通过，最后在测试保护下重构和优化。新增 Zig 测试是模块完成的必要条件，C++ 测试不能替代 Zig 单元测试；只有在 Zig 实现稳定并被下一阶段依赖后，才逐步把测试迁移为 Zig 测试或黑盒测试。

### 7.2 分层验证

- **单元/属性级**：函数级 golden vector、边界值、异常输入、错误注入、生命周期、随机/属性测试；新增公共 API 必须有先行测试。
- **ABI 级**：C 头文件由 C 和 Zig 双方编译；结构体大小/偏移/对齐断言；句柄生命周期、所有权、错误码和跨语言调用测试。
- **并发与性能级**：线程/竞态、优先级、背压、压力/长稳测试，benchmark 和性能阈值。
- **模块集成**：保留原 `tests/integrationtests`，逐步增加 Zig 侧集成测试。
- **系统级（快速）**：Open5GS + gNB + srsUE 的 ZeroMQ RF 链路，验证接入、PDU Session、路由和 ping。
- **系统级（真实 RF）**：双 USRP B210 双向 ping、PDU Session、RRC 流程、吞吐和 30 分钟稳定性。
- **非功能**：CPU/内存、调度延迟、RF failure 计数、日志/指标一致性、sanitizer、fuzz 和覆盖率报告。

### 7.3 ZeroMQ RF 快速验证（默认、高频）

M0–M5 优先使用 ZeroMQ RF 方式验证，不依赖两块 USRP B210，避免 USB/QEMU 实时抖动干扰迁移迭代。ZeroMQ 路径用于：

- 每次提交、每日构建和每个阶段的快速回归；
- M6 及之后双 B210 验证前的预检查；
- 配置、协议、控制面和用户面改动的快速验证。

验证内容：gNB 启动并连接 Open5GS AMF；UE 完成 RACH、RRC Connected、PDU Session 建立并获得 `10.45.1.2`；`tun_srsue` 默认路由可用；UE ↔ `10.45.1.1` 双向 ping 0% 丢包。

ZeroMQ 结果不能替代最终真实 RF 验收，但可以作为进入 B210 门禁的前置条件。

### 7.4 双 USRP B210 真实 RF 回归

真实 RF 验证使用两块 B210：gNB 侧 `serial=jiagui_11`，srsUE 侧 `serial=jiagui_22`，优先复用 `../run_b210_e2e.sh`、`../configs/gnb_b210_n3.yaml` 和 `../configs/ue_b210.conf`。

验证节奏：

- **M0**：归档已有双 B210 基线结果，不重复执行。
- **M1–M5**：默认只跑 ZeroMQ；历史 B210 抽检结果已归档。
- **M6–M11**：历史里程碑已按原计划完成并归档双 B210/长稳证据（M10、M11 见 `results_b210_m10_stability/`、`results_b210_m11_stability_13669a3/`）。
- **策略更新（2026-12-31）**：后续所有中间迁移迭代不跑双 B210 长稳，仅保留 ZeroMQ 快速回归；最终双 B210 端到端与长稳在全部自研代码迁移到 Zig 后执行。

每次双 B210 回归必须记录：

- `gnb` 启动与 AMF 连接；
- UE RACH、RRC Connected、PDU Session IP `10.45.1.2`；
- `tun_srsue` 默认路由；
- UE ↔ `10.45.1.1`、VM ↔ UE 双向 ping 0% 丢包；
- gNB RF real-time failure 计数为 0；
- 连续运行至少 30 分钟无异常。

结果保存到 `results_b210/` 或独立迁移测试报告目录，并附构建 commit 和配置差异。

## 8. 风险与应对

| 风险 | 影响 | 应对 |
|---|---|---|
| 规模大（约 80 万行自研代码） | 周期长、容易失去节奏 | 严格按模块绞杀；每个里程碑可独立交付/回退；M2 后校准估算 |
| ASN.1 生成代码与 C++ 类型深度耦合 | 协议层迁移被阻塞 | M6 前做 A/B/C 方案 spike；默认保留生成代码并自动生成 C ABI shim；不手写大量 C++ 桥接 |
| C ABI 生命周期/所有权错误 | 崩溃、泄漏、难以定位 | 句柄+显式 allocator；所有权文档化；ABI/生命周期测试；ASAN/TSAN |
| 实时性能回退 | RF underflow、丢包、调度 miss | 热路径预分配；性能门禁；先用 ZeroMQ 高频回归，M6 起关键里程碑和 M10/M12 跑双 USRP B210 验证 |
| 线程/执行器语义变化 | 死锁、优先级反转、停止顺序错误 | 先迁纯函数和工具，后迁 executors；保留原线程模型；压力/时序测试 |
| Zig 规范执行不一致 | 可维护性/安全性下降，边界未定义行为 | `zig fmt --check` 与 `zig build test` 纳入 CI；按 3.4 审查；Debug/ReleaseSafe/sanitizer 验证 |
| Zig 版本与生态变化 | 构建漂移 | 固定 Zig 0.17.1；CI 镜像统一；升级单独评审 |
| 模板/异常/RTTI 边界复杂 | 互操作层膨胀 | 只在模块边界暴露 C ABI；C++ 侧 RAII 适配；禁止跨边界传递 STL/异常 |
| SIMD/FFTW/MKL 性能差异 | PHY 吞吐下降 | 先标量正确，再使用 Zig 内置向量操作（`@Vector` 等）逐步向量化；FFTW/MKL 保留；每 kernel benchmark 并保留标量回退 |
| 测试滞后/覆盖不足 | 隐性回归，迁移结果不可信 | 强制 TDD（先失败测试后实现）；C++ 测试作为 oracle；覆盖率目标与未覆盖分支审查；缺陷先补回归测试；golden/属性/模糊/并发测试 |
| 许可证/合规 | 发布风险 | 所有新文件保留 AGPL/SPDX 头；第三方与生成代码清单/SBOM 管理；参考实现只借鉴架构/算法，不复制不兼容许可证代码并记录来源 |

## 9. 前 90 天执行清单

### 第 1–2 周：M0

- [ ] 创建 `zig-migration` 分支和基线标签。
- [ ] 完成 CMake 全量构建、单测、集成测试和 ZeroMQ RF 基线记录。
- [ ] 归档已有双 USRP B210 基线结果与配置（不要求在本阶段重跑 B210）。
- [ ] 产出模块依赖清单与第三方/生成代码分类表。
- [ ] 产出测试矩阵、测试缺口、golden vector/oracle 来源和覆盖率目标。
- [ ] 建立 ADR-0001：C ABI 边界、错误处理、allocator、线程归属、TDD 流程和 Zig 代码规范。

### 第 3–5 周：M1

- [ ] 提交 `build.zig` / `build.zig.zon` 骨架，`zig build` 调用 CMake 构建现有 gNB。
- [ ] 打通 Zig 静态库 → C ABI → C++ 测试的最小链路。
- [ ] 建立 Zig 单测、C++ GTest 互操作、golden/错误注入/属性测试入口和覆盖率报告。
- [ ] 用最小 Zig 模块完成一次“失败测试 → 实现 → 重构”的 TDD 示例。
- [ ] 增加 `zig fmt --check`、`zig build test` 与 CI 基础任务。
- [ ] 接入 ZeroMQ RF 烟雾测试；验证关闭开关可回退到 CMake 路径。

### 第 6–12 周：M2 试点

- [ ] 迁移 `srsvec` 第一批：`bit`、`compare`、`clip`、`add`、`subtract`、`accumulate`。
- [ ] 每个迁移函数先补/写失败测试，再实现，保留 C++ 测试并全部通过。
- [ ] 增加 Zig 单测、边界/错误/生命周期/属性测试，覆盖率达到 3.5 目标或完成豁免评审。
- [ ] Zig 代码通过 `zig fmt --check`，`std.testing.allocator` 无泄漏。
- [ ] 记录与 C++ 基线的性能对比。
- [ ] 完成 M1/M2 复盘，决定是否按计划进入 `srsvec` 剩余函数和 M3。

首个 90 天结束时必须能演示：

```bash
zig fmt --check .
zig build
zig build test
# ZeroMQ RF 快速端到端流程可运行且结果不回退；双 B210 基线结果已归档
```

## 10. 执行原则

1. **先保可用，再换实现**：任何时刻 `zig-migration` 都必须可构建、可测试、可回退。
2. **先边界后内部**：每个模块先确定 C ABI 和所有权，再迁内部实现。
3. **先正确后性能**：先通过现有测试和数值对比，再优化 SIMD/内存布局。
4. **小步提交**：一个提交只做一类可验证变更，避免同时修改构建、行为和接口。
5. **测试先行，TDD 迭代**：先建立行为基线并写失败测试，再实现、重构；现有 C++ 测试作为 oracle 保留，不盲目重写；缺陷修复先补回归测试。
6. **先 ZMQ 后 B210**：中间迁移迭代统一用 ZeroMQ RF 快速验证功能；全部自研代码迁移到 Zig 后，再以双 USRP B210 真实链路和长稳结果作为最终验收依据。
7. **符合 Zig 规范**：所有 Zig 代码必须符合 3.4 的语言规范与最佳实践，通过 `zig fmt --check`、测试和代码审查。
8. **小步提交、及时推送**：每个可验证的绿灯进展独立提交并立即推送到 `origin/zig-migration`，阶段里程碑打标签；不积压本地提交，不推送构建产物。
9. **架构参考有优先级**：软件架构问题先查 `/data/workspace/gNB_SW`，再查 `/data/workspace/openairinterface5g`；实现问题也可按此顺序参考，但保持 srsRAN 行为兼容和许可证合规。

## 11. 计划批准后的第一批动作

1. 在 `zig-migration` 分支提交并推送本计划，创建 `docs/migration/` 下的基线报告、测试矩阵、参考实现索引和 ADR。
2. 执行 M0 基线采集，建立 ZeroMQ RF 快速回归基线并归档已有双 B210 结果；盘点测试缺口并确定覆盖率目标；M6 前不强制重复 B210 验证；完成后提交并推送。
3. 创建 M1 的 `build.zig` 骨架、TDD 测试基础设施和 C ABI 冒烟测试，并接入 `zig fmt --check` / `zig build test`；测试绿灯后提交并推送。
4. 从 `srsvec` 的最小函数组开始 M2 试点，按 TDD 流程和 Zig 语言规范/最佳实践执行；每个绿灯切片提交并推送，达到阶段门禁后打标签。

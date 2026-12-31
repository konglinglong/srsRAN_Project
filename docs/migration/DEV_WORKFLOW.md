# 迁移开发工作流与反馈加速

## 1. 已定位的瓶颈

本机根分区和 `/data` 使用 XFS，Zig 默认缓存目录落在 XFS 上。实测一个最小 Zig 测试：

- XFS 缓存：约 63 秒
- tmpfs（`/dev/shm`）缓存：约 7 秒；缓存预热后项目测试编译约 0.8 秒

因此开发循环优先使用 `scripts/zig-fast.sh`，将 `ZIG_LOCAL_CACHE_DIR` / `ZIG_GLOBAL_CACHE_DIR` 放到 `/dev/shm`。`/dev/shm` 不可用时脚本会自动退回默认缓存路径。

注意：系统重启后 `/dev/shm` 会被清空，首次编译需要重新预热缓存；此后迭代会明显加快。

## 2. 推荐命令

快速 TDD 红绿循环（只跑格式检查、Zig 单测和 C++ ABI 冒烟，不触发 CMake 重配置）：

```bash
./scripts/zig-fast.sh build test-fast
```

提交门禁（包含现有 C++ oracle 测试，通过 CTest 运行）：

```bash
./scripts/zig-fast.sh build test
```

完整 gNB 链接验证（增量构建）：

```bash
./scripts/zig-fast.sh build gnb
```

首次构建或 CMake 配置变更时会更慢；后续增量构建会复用 ccache 和构建目录。

## 3. 迭代节奏

1. **红灯**：先为一个切片补充 Zig 失败测试或 characterization/golden 测试，运行 `test-fast` 确认失败。
2. **绿灯**：实现该切片，运行 `test-fast`。
3. **C++ 集成与 oracle**：接入 C++ 包装并加入现有 C++ 测试，运行 `build test`。
4. **提交推送**：每个独立绿灯切片立即 commit + push，并运行 ZeroMQ 快速 RF 回归。按 2026-12-31 策略，**中间迁移迭代不跑双 B210 长稳测试**；双 B210 长稳（PDU Session + 双向 ping 0% + RF failure=0）只在全部自研代码迁移到 Zig 后作为最终验收运行。
5. **批量切片**：同类纯函数（例如 `modulus_square`、`prod`、`sc_prod`、`dot_prod`）可以一次迁移 2–4 个，共用一次 C++ oracle 构建和一次提交，减少重复的 CMake 配置/编译开销。

## 4. 注意事项

- 不要用 `zig build test -Dcmake=false` 取代提交前的 `zig build test`；前者只用于快速本地循环。
- `build/`、`build-zig/`、`zig-out/`、`.zig-cache/` 是构建产物，不入库。
- CI/其他机器如果 `/dev/shm` 较小或不可用，仍应能使用默认缓存路径；如需清理可删除 `/dev/shm/srsran-zig-*`。


## 5. M11 批次化迁移与加速工作流（已采纳，适用于全部迭代与批次）

> **执行口径更新**：本工作流不再仅作为建议，**所有剩余迁移迭代与每一个迁移批次必须按此执行**；批次范围、门禁分层、自动化验证、证据更新和 cutover 评估均为强制项，历史切片记录保持原样。

当前 M11 已完成大量小切片，但剩余 1143 个自研 `.cpp` / 1061 个直接构建 C++ 对象仍未减少；建议后续从“单 helper 切片”切换为“模块批次 + 分层门禁 + cutover”。

### 5.1 批次工作流
1. 选一个目录/公开接口组（建议 5–20 个相关逻辑单元，而不是单个 helper）；
2. 先列出该批次 C++ 测试 oracle、输入/输出 ABI、例外/错误语义与已知坑（位序、维度、截断、别名）；
3. 统一设计一个精简 C ABI facade（优先 `(ptr,len)`/POD/句柄，避免 STL 与复杂布局）；
4. Zig 侧实现 + 边界/属性测试；C++ 侧保留薄适配和 `#else` fallback；
5. 批次内快速验证：`zig fmt --check`、`test-fast`（Debug/ReleaseSafe）、目标 Zig/C++ 测试、目标 fallback 构建；
6. 批次完成后再跑完整门禁并单独提交文档/证据。

### 5.2 加速手段
- 用脚本自动抽取 C++ lookup 表/常量到 Zig，并保存输入 hash；
- 优先复用既有 C++ 测试套件，不必要为每个 helper 新建 C++ 测试可执行文件；
- 对数值/表/位图/解析器采用随机差分测试（Zig vs fallback）；
- 将 `zig/ran/root.zig`、`zig/mac/root.zig` 按域拆分，公共逻辑放入共享 Zig 模块（参考 `zig/shared/tbs.zig`），避免重复表与链接顺序问题；
- C ABI 结构体加入 `sizeof/offsetof` 静态检查，防止字段顺序/对齐/shadow 回归；
- 文档证据按批次汇总，避免每微切片更新 6 份文档。

### 5.3 门禁分层
- 批次提交：快速门禁 + 受影响测试/fallback；
- 模块/里程碑：M11 CTest、全 `ENABLE_ZIG_*=OFF` 全量相关测试、直接 `zig build gnb`、32 配置矩阵、aarch64 交叉 + native 恢复、ZeroMQ smoke；
- 最终：全部自研逻辑迁移并完成 fallback cutover 后执行最终双 B210 32 分钟长稳（中间迭代不跑双 B210，保持 2026-12-31 策略）。

### 5.4 退出与 cutover
- 每个模块通过等价验证后，安排 cutover：移除或排除旧 C++ fallback 完整实现，只保留最小 ABI 适配（或按冻结白名单保留第三方/薄层），并记录 `direct_cpp_objects` 与 `unbranched_cpp` 下降；
- 不以“是否有 `#ifdef` 分支”或“Zig 导出数”单独宣称进度；以真实迁入 Zig 的逻辑、覆盖测试与可观测的 C++ 对象/fallback 收敛为准。


### 5.5 全迭代/批次强制落地要求

- 每个批次都必须按 §5.1 的 6 步工作流执行，禁止跳过 oracle 盘点、统一 ABI 设计或批次综合测试；
- 每个批次都必须包含 §5.2 的自动化/共享模块/布局检查措施（表抽取 fingerprint、随机差分测试、C ABI 静态检查、共享纯 Zig 模块）；
- 每个批次都必须按 §5.3 分层门禁执行并保存日志；里程碑批次必须完成全 OFF fallback、直接 gNB、32 配置矩阵、aarch64/native 恢复与 ZeroMQ smoke；
- 每个批次都必须按 §5.4 评估 cutover 并记录 C++ 对象/fallback 收敛；不能以“有 `#ifdef` 分支”替代实际迁移与下线进度；
- 每个批次文档统一同步 `M11_REPORT.md`、`M11_COVERAGE_REVIEW.md`、`M11_VALIDATION.txt`、`TEST_MATRIX.md`、`M11_APP_COMPATIBILITY.md`、`AGENTS.md`，并归档 `results_zmq/m11_finalN/`。

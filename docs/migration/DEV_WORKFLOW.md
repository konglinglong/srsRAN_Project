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

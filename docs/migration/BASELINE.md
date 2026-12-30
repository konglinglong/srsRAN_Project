# 迁移基线报告（初始）

- 日期：2026-12-30
- 仓库：`/data/workspace/srs/srsRAN_Project`
- 迁移分支：`zig-migration`
- 基线提交：`59777f3`（`main`）
- 计划提交：`1784b21`（`docs: add Zig migration plan`）
- 验证策略：早期 ZeroMQ RF 快速验证；M6 起双 USRP B210 真实 RF 验证

## 1. 工具链与环境

| 项目 | 值 |
|---|---|
| OS | Ubuntu-Server 24.04.5 RNXT PlatOS v2.1 |
| 架构 | x86_64 |
| CPU / 内存 | 16 vCPU / 15 GiB |
| Zig | 0.17.1（`/opt/zig-0.17.1/zig`，固定版本写入 `.zigversion`） |
| CMake | 3.28.3 |
| C++ 编译器 | g++ 13.3.0 |
| 既有 gNB 构建目录 | `build/`（Release，`BUILD_TESTING=OFF`，UHD/ZMQ 开启） |
| 既往真实 B210 证据 | `../results_b210/`（已归档，M0 不重跑 B210） |

## 2. 代码规模

| 项目 | 数量 |
|---|---:|
| `.c/.cpp/.h/.hpp` 总行数 | 1,591,220 |
| `.h` / `.cpp` / `.c` / `.hpp` 文件数 | 2,888 / 1,812 / 6 / 5 |
| CMake `add_library`/`add_executable` 目标数 | 741 |
| 测试目录声明的可执行测试数 | 438 |
| ASN.1 生成代码行数 | 约 79.6 万 |
| 剔除 ASN.1 后自研 C/C++ 行数 | 约 79.5 万 |

主要模块规模与测试入口见 `docs/migration/TEST_MATRIX.md`。

## 3. 初始验证状态

- 现有 CMake Release gNB 产物：`build/apps/gnb/gnb`。
- 当前 `build/CMakeCache.txt` 中 `BUILD_TESTING=OFF`，因此该构建目录没有测试二进制。
- 真实 B210 基线已归档：UE 完成 RACH、RRC Connected、PDU Session（`10.45.1.2`），双向 ping 0% 丢包，gNB RF real-time failure 为 0；证据位于 `../results_b210/`。
- 迁移后的新构建入口使用独立目录 `build-zig/` 与 `zig-out/`，不修改既有 `build/`。
- ZeroMQ RF 快速验证入口将在 M0/M1 固化并纳入日常回归；M6 前不强制重复双 B210 验证。

## 4. M0 待办

- [ ] 在干净目录完成带 `BUILD_TESTING=ON` 的 CMake 全量测试构建并记录通过/失败基线。
- [ ] 固化 ZeroMQ RF 快速验证脚本和基线结果。
- [ ] 生成模块依赖图，补充第三方/生成代码分类表。
- [ ] 将测试矩阵中的覆盖率和豁免项提交评审。
- [ ] 完成 ADR-0001：C ABI 边界、错误处理、allocator、线程归属、TDD 流程和 Zig 代码规范。

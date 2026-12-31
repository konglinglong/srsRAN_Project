# M11 批次迁移模板（强制用于全部后续迭代/批次）

本模板是 `M11_REPORT.md` §5.6、`M11_COVERAGE_REVIEW.md` §4.5 与 `DEV_WORKFLOW.md` §5.5 的可执行版本。每个批次复制本清单并逐项完成，不允许跳过门禁、证据归档或 cutover 评估。

## 1. 批次定义与盘点

- [ ] 选择一个目录/公开接口组，规模建议 5–20 个相关逻辑单元；超出时拆子批次（`5a/5b`）。
- [ ] 列出该批次 C++ 文件、未迁移状态、既有 C++ oracle 测试与相关 M11 CTest。
- [ ] 盘点输入/输出 POD、错误码/错误文本、位序、截断、维度、溢出和别名边界。
- [ ] 确定统一 C ABI facade；避免 STL、异常、动态分配跨边界；状态型对象使用句柄式 ABI。

## 2. 实现与自动化约束

- [ ] Zig 侧实现真实算法/状态逻辑并导出 `srsran_<domain>_zig_*` C ABI；纯共享逻辑放入 `zig/shared/`（参考 `zig/shared/tbs.zig`），不得含 `export fn`。
- [ ] C++ `.cpp` 保留薄适配与 `#else` fallback；不删除 `.cpp`、不把实现搬进 `.h`。
- [ ] 领域 root 文件只做 facade/重导出，按域实现放在 `zig/ran/ran_*.zig`、`zig/mac/mac_*.zig`。
- [ ] C ABI 结构体同时添加：
  - Zig 侧 `@sizeOf` / `@offsetOf` 断言；
  - C++ 侧 `static_assert(sizeof/offsetof)`（参考 `zig/tests/cpp_abi_layout_smoke.cpp`）。
- [ ] 表/常量迁移使用 `scripts/zig_table_tool.py extract --cpp ... --symbol ... --emit-zig`，并把条目加入 `docs/migration/M11_TABLE_FINGERPRINTS.json`，通过 `verify`。
- [ ] 每个批次至少包含一个确定性/随机差分测试（模板见 §5）。

## 3. 分层门禁

批次快速门禁（每批次必跑）：

```bash
cd /data/workspace/srs/srsRAN_Project
zig fmt --check build.zig zig
./scripts/zig-fast.sh build test-fast
./scripts/zig-fast.sh build test-fast -Dtest-optimize=ReleaseSafe
./scripts/zig-fast.sh build test-cpp   # 或独立 zig build test（见下）
./scripts/zig-fast.sh build test
```

模块/里程碑完整门禁（达到模块边界时必跑）：

```bash
# CMake Zig ON 受影响目标 + M11 CTest（CMake 配置需指向最新 zig-out/lib 归档）
cmake -S . -B build-zig/cmake-test
ctest --test-dir build-zig/cmake-test -R '<M11 regex>' --output-on-failure
# 全 ENABLE_ZIG_*=OFF fallback 构建与测试
cmake -S . -B build-zig/cmake-fallback
cmake --build build-zig/cmake-fallback --target <affected targets> gnb --parallel 8
ctest --test-dir build-zig/cmake-fallback -R '<fallback regex>' --output-on-failure
# 直接构建 + 32 配置矩阵 + 交叉/native + ZeroMQ smoke
./scripts/zig-fast.sh build -Dcmake=false gnb
./scripts/zig-fast.sh build -Dcmake=false -Dtarget=aarch64-linux-gnu
./scripts/zig-fast.sh build -Dcmake=false
cd /data/workspace/srs && GNB_CONFIG_NAME=gnb_zmq_info.yaml UE_CONFIG_NAME=ue_zmq.conf SKIP_CORE=1 \
  bash /data/workspace/srs/run_zero_zmq_e2e.sh
```

## 4. 证据归档与提交

```bash
python3 scripts/m11_archive_evidence.py <tag> \
  NAME=LOG_PATH ... --note "batch note"
```

- [ ] 日志归档到 `/data/workspace/srs/results_zmq/m11_<tag>/`，自动生成 `archive_manifest.json`（含 sha256）。
- [ ] 代码提交与文档/证据提交分开并推送。
- [ ] 同步更新 `M11_REPORT.md`、`M11_COVERAGE_REVIEW.md`、`M11_VALIDATION.txt`、`TEST_MATRIX.md`、`M11_APP_COMPATIBILITY.md`、`AGENTS.md`。
- [ ] 记录 `unbranched_cpp`、`fallback_logic_cpp`、`direct_cpp_objects` 变化并评估 cutover。

## 5. 随机差分测试模板

C++ gtest 模板（固定 seed，同时调用 Zig C ABI 与 C++ oracle/独立参考实现，比较返回码/输出/错误语义）：

```cpp
TEST(MacSampleBatch, zig_vs_cpp_oracle_randomized)
{
  std::mt19937 rng(0xC0FFEEu);
  for (unsigned iter = 0; iter != 1000; ++iter) {
    const uint32_t a = rng();
    const uint32_t b = rng() % 4096;
    srsran_mac_zig_sample_out zig_out{};
    const int zig_rc = srsran_mac_zig_sample(a, b, &zig_out);
    const auto [cpp_rc, cpp_out] = cpp_reference_sample(a, b);
    EXPECT_EQ(zig_rc, cpp_rc) << "iter=" << iter;
    if (zig_rc == 0) {
      EXPECT_EQ(zig_out.value, cpp_out.value) << "iter=" << iter;
    }
  }
}
```

Zig 侧配套测试应覆盖边界（0、最大值、越界、截断、空指针）并保留固定 seed 复现；如需要跨进程比较 Zig ON 与全 OFF fallback 输出，可用相同 seed/输入生成器分别运行两边测试并比对 stdout/sha256 日志。

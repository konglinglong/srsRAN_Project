# M17 P68 门禁固化与 B210 工具自检审计

- **Zig 库路径固化**：`m13_batch_gate.sh` reconfigure `cmake-test` 时显式传入全部 **14** 个 `SRSRAN_ZIG_*_LIB` 稳定路径（含此前遗漏的 `SRSRAN_ZIG_PROTO_LIB` 及 SRSVEC/SUPPORT/SRSLOG/PCAP/CONFIG/RADIO），避免 CMake cache 残留 `/dev/shm` 旧 hash 库导致新导出符号链接失败。
- **Manifest 防漂移门禁**：`gen_cpp_build_manifest.py` 新增 `--check` 模式；batch gate 在 direct gNB 构建前执行 drift check，当前 manifest 与 fresh compile_commands 逐字节一致。
- **B210 工具自检**：新增 `scripts/test_b210_tooling.sh`，执行三脚本 `bash -n`、失败 attempt 归档功能、缺失目录拒绝和 preflight 负向测试（`--max-load 0.0` 拒绝），不运行 RF/长稳测试。
- **P68 门禁**：Zig **341/341**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **100% tests passed, 0 tests failed out of 64**、fallback **100% tests passed, 0 tests failed out of 43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **46.1 Mbps** / crc=OK 11326 KO 0、直接 gNB `08f455d9071a90d5b882e6b255c0c3dc0ac9fd0fab72212f12a4817cb7d7bbf2`；证据 `results_zmq/m11_p68/`。
- **审计**：`M17_P68_GATE_HARDENING_AUDIT.json` **8/8 checks**；48 个 `lib/asn1` 白名单生成文件保持不变。

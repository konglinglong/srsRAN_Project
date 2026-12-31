# M12 OFH 收口审计

## 结论

- 范围：`lib/ofh/**/*.cpp` 共 66 个文件，逐一分类并记录 SHA-256。
- 未迁移真实逻辑：0。
- 分类统计：
  - `zig_real_logic`：29 个（直接调用 `srsran_ofh_zig_*` C ABI，保留 `#else` fallback）
  - `zig_generic_routed_simd_boundary`：6 个（P17 决策：Zig OFH 下 AVX2/AVX512/NEON BFP/none 路由到 Zig-backed generic，原 SIMD 保留在 fallback）
  - `posix_or_dpdk_transport_boundary`：7 个（POSIX socket/DPDK 传输与 buffer 编排边界）
  - `error_stub_boundary`：1 个（`iq_compression_death_impl.cpp` 故意抛错的 death stub）
  - `thin_orchestration_or_factory`：23 个（factory/lifecycle/notifier/task 编排或静态压缩头转发，无独立算法逻辑）

## 覆盖链路

- 压缩算法与工厂：P9a/P9b/P9c（BFP generic、none、factory/selector）
- Serdes 与 U-plane 构建/解码：P10a/P10b/P10c
- 接收端 writer/filter/message pipeline：P11/P12/P15
- 发射端 C-Plane 调度与 uplink/downlink data-flow：P13/P14
- realtime timing worker：P16
- SIMD 架构边界：P17（`docs/migration/M12_OFH_SIMD_BOUNDARY.md`）

## 审计与门禁

- `scripts/m12_ofh_closure_audit.py --verify`：`M12_OFH_CLOSURE.json` checks 全部通过。
- 上游审计：P7、P8A、P8D、P9A–P9C、P10A–P10C、P11–P17 全部存在并验证。
- 本轮门禁：Zig 测试 317/317、`zig build test` 196/196、M11 CTest 307/307、fallback CTest 153/153、配置矩阵 32/32、aarch64/native、ZeroMQ（三向 ping 0% 丢包，TCP 52.8 Mbps，`crc=OK 12198 / KO 0`）。
- 直接 gNB：1060 对象 / 192 归档，sha256 `fbeda058eafe46373a462b6504bdd85be4a4a681111cecd49021b5a465ad9453`。
- B210 策略：本次为 OFH 中间收口，不重跑双 B210 长稳；按政策，最终双 B210 32 分钟长稳只在全部自研代码迁移完成后执行。

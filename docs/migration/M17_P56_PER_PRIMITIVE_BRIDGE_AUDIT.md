# M17 P56 Zig PER 原语 bridge 扩展（constrained/norm-small/enum）

- **扩展接入**：复用 P47 Zig PER 原语（`pack/unpack_constrained_whole_number`、`pack/unpack_norm_small_non_neg_whole_number`），通过 C++ bridge 新增 **28 个** linker `--wrap` 符号（8 种整数 constrained pack/unpack = 16、norm-small 4 种 pack/unpack = 8、enum pack/unpack = 4），总 wrap 符号数 **40**；CMake 与 direct gNB 链接列表保持一致。
- **语义保持**：signed/unsigned constrained whole number 通过无符号差值映射到 Zig 原语，enum 扩展/非扩展和 normally-small 路径在 bridge 中按 X.691 现有 C++ 语义转发到 Zig bit/norm-small 原语；fallback（`SRSRAN_USE_ZIG_PROTO`/`SRSRAN_ASN1_ZIG_BRIDGE` 未启用或 `ENABLE_ZIG_PROTO=OFF`）继续调用原 C++ 实现。
- **一致性验证**：`asn1_zig_codec_conformance_test` 新增 3 个差分测试（constrained whole number 多类型/对齐/大范围、norm-small、enum 3/4/5 参数与扩展路径），逐字节比较 Zig 与 fallback 输出，双向解码一致并断言 `zig_codec_backend_calls()` 增长；48 个 `lib/asn1` 白名单生成文件哈希保持不变。
- **P56 门禁**：Zig 测试 **340/340**；`zig build test` **196/196**；M11 CTest **307/307**；fallback CTest **153/153**；ASN.1 oracle Zig ON **100% tests passed, 0 tests failed out of 53**、fallback **100% tests passed, 0 tests failed out of 41**；32/32 配置矩阵；aarch64/native rc 0；ZeroMQ TCP **52.0 Mbps** / crc=OK 12127 KO 0；直接 gNB `baf2ccf758aa373759b5e6f3f747bcb736b546d2f589b005a623ae52da7d4267`；证据 `results_zmq/m11_p56/`。
- **审计**：`M17_P56_PER_PRIMITIVE_BRIDGE_AUDIT.json` **8/8 checks**。

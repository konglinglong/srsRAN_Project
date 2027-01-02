# M17 P64 Direct gNB Manifest 自动生成与漂移校验审计

- `scripts/gen_cpp_build_manifest.py` 现自动识别含 `zig_codec_scope` 的 C++ 源文件，为对应 combo 补齐 `-DSRSRAN_USE_ZIG_PROTO -DSRSRAN_ASN1_ZIG_BRIDGE`，并自动把 `zig/asn1/asn1_codec_bridge.cpp` 挂入 `lib/asn1/libasn1_utils.a`；不再依赖 P55 手工补丁。
- 从 reconfigure 后的 `build-zig/cmake` compile_commands 重新生成 manifest（**65 combos / 1023 sources / 189 archives**，scoped sources **30**，bridge 自动挂接=True），与提交版本逐字节一致。
- **P64 门禁**：Zig **340/340**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **100% tests passed, 0 tests failed out of 60**、fallback **100% tests passed, 0 tests failed out of 41**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **52.1 Mbps** / crc=OK 12153 KO 0、直接 gNB `de6e58971710a180c8e876e44bfceaf21c94383931c95967e850e8b3afd7873e`；证据 `results_zmq/m11_p64/`。
- **审计**：`M17_P64_MANIFEST_GENERATION_AUDIT.json` **8/8 checks**；48 个 `lib/asn1` 白名单保持不变。

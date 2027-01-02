# M17 P55 Direct gNB Zig ASN.1 codec bridge 接入与双 B210 回归

- **Direct gNB Zig codec 接入**：`zig/apps/cpp_build_manifest.txt` 纳入 `zig/asn1/asn1_codec_bridge.cpp`，为全部 30 个含 `zig_codec_scope` 的自研 `.cpp` 所在 combo 补齐 `SRSRAN_USE_ZIG_PROTO` + `SRSRAN_ASN1_ZIG_BRIDGE`，同时 `scripts/build_gnb_direct.py` 链接命令加入 12 个 `-Wl,--wrap=` 标志；direct gNB 二进制确认包含 `asn1::zig_codec_bridge::pack_bits` 与 `asn1::zig_codec_scope` 符号。
- **Fallback 保持**：`ENABLE_ZIG_PROTO=OFF` CMake fallback 构建与 48 个 `lib/asn1` 白名单生成文件不变；生成代码未手工重写。
- **P55 门禁**：Zig 测试 **340/340**、`zig build test` **196/196**、M11 CTest **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **50/50**、fallback **41/41**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **52.8 Mbps** / crc=OK 12179 KO 0；直接 gNB sha256 `026b96bd9229d7a925d45be1faa43f7245bc4f779d74e751e4a12061b598617c`。
- **P55 双 B210 长稳**：`1920s`、`rf_failures=0`、双向稳定性 ping 0% loss、PDU Session + RRC NR reconfiguration 成功、脚本 `status=0`；gNB sha256 与 P55 门禁一致；证据 `/data/workspace/srs/results_b210_m17_final`。
- **审计**：`M17_P55_DIRECT_GNB_CODEC_BRIDGE_AUDIT.json` **8/8 checks**。

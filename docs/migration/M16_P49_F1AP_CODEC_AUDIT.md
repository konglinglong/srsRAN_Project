# M16 P49 F1AP Zig ASN.1 codec 路径接入

- **F1AP 接入**：复用 P48 的 `asn1::zig_codec_scope` / linker `--wrap` bridge，在 F1AP packer 与 F1-C gateway 共 **4 个文件、7 处** codec 调用点启用 Zig PER 后端；`f1ap_asn1_converters.cpp` 仅构造 C++ ASN.1 结构体，无 `bit_ref`/`cbit_ref` PER codec 调用。
- **目标与 fallback**：`srsran_f1ap_common` 与 `srsran_f1c_gateway` 在 CMake Zig-on 构建定义 `SRSRAN_ASN1_ZIG_BRIDGE` 并链接 `srsran_proto_zig`；`ENABLE_ZIG_PROTO=OFF` 与 direct gNB 构建 scope 为 no-op，保留原 C++ codec，48 个 `lib/asn1` 白名单文件不变，12 个 ASN.1 future replacement 跟踪项不变。
- **验证**：`asn1_f1ap_test` fixture 在 Zig ON 下以 Zig 后端运行现有 6 个 F1AP oracle 用例；`asn1_zig_codec_conformance_test` 新增 `f1ap_initial_ul_rrc_vectors_match_with_zig_backend`，对 F1AP Initial UL RRC Message Transfer 原始 TV 做 Zig/C++ 双后端字节级对比，并断言 `zig_codec_backend_calls()` 增长。
- **审计**：`M16_P49_F1AP_CODEC_AUDIT.json` 8/8 checks；P48 bridge scope 保持，后续 P50–P53 继续按协议层接入并收口。

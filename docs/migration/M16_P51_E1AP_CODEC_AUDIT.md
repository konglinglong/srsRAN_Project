# M16 P51 E1AP Zig ASN.1 codec 路径接入

- **E1AP 接入**：复用 P48 的 `asn1::zig_codec_scope` / linker `--wrap` bridge，在 `e1ap_asn1_packer.cpp`、`e1_local_connector_factory.cpp`、`e1_network_client_factory.cpp`、`e1_network_server_factory.cpp` 共 **4 个文件、7 处** codec 调用点启用 Zig PER 后端。
- **目标与 fallback**：`srsran_e1ap_common` 与 `srsran_e1_gateway` 在 CMake Zig-on 构建定义 `SRSRAN_ASN1_ZIG_BRIDGE` 并链接 `srsran_proto_zig`；`ENABLE_ZIG_PROTO=OFF` 与 direct gNB 构建 scope 为 no-op，保留原 C++ codec，48 个 `lib/asn1` 白名单文件不变，12 个 ASN.1 future replacement 跟踪项不变。
- **验证**：`asn1_e1ap_test` fixture 在 Zig ON 下以 Zig 后端运行现有 3 个 E1AP oracle 用例；`asn1_zig_codec_conformance_test` 新增 `e1ap_bearer_context_setup_vectors_match_with_zig_backend`，对 E1AP Bearer Context Setup Request 原始 TV 做 Zig/C++ 双后端字节级对比，并断言 `zig_codec_backend_calls()` 增长。
- **审计**：`M16_P51_E1AP_CODEC_AUDIT.json` 7/7 checks；P50 bridge scope 保持，后续 P52–P53 继续按协议层接入并收口。

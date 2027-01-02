# M16 P50 NGAP Zig ASN.1 codec 路径接入

- **NGAP 接入**：复用 P48 的 `asn1::zig_codec_scope` / linker `--wrap` bridge，在 `ngap_asn1_packer.cpp` 与 `n2_connection_client_factory.cpp` 共 **2 个文件、6 处** codec 调用点启用 Zig PER 后端；`ngap_asn1_utils.cpp` 仅构造/检查 ASN.1 结构体，除 P65 schema pilot 适配 fallback 外无 `bit_ref`/`cbit_ref` PER codec 调用。
- **目标与 fallback**：`srsran_ngap` 在 CMake Zig-on 构建定义 `SRSRAN_ASN1_ZIG_BRIDGE` 并链接 `srsran_proto_zig`；`ENABLE_ZIG_PROTO=OFF` 与 direct gNB 构建 scope 为 no-op，保留原 C++ codec，48 个 `lib/asn1` 白名单文件不变，12 个 ASN.1 future replacement 跟踪项不变。
- **验证**：`asn1_ngap_test` fixture 在 Zig ON 下以 Zig 后端运行现有 12 个 NGAP oracle 用例；`asn1_zig_codec_conformance_test` 新增 `ngap_dl_nas_transport_vectors_match_with_zig_backend`，对 NGAP Downlink NAS Transport 原始 TV 做 Zig/C++ 双后端字节级对比，并断言 `zig_codec_backend_calls()` 增长。
- **审计**：`M16_P50_NGAP_CODEC_AUDIT.json` 8/8 checks；P49 bridge scope 保持，后续 P51–P53 继续按协议层接入并收口。

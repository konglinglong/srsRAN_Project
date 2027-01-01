# M16 P48 E2AP/E2SM Zig ASN.1 codec 后端接入

- **Codec 后端**：通过 `zig_codec_scope` 在 E2AP/E2SM 编解码调用点启用 Zig PER 后端；底层 `asn1::bit_ref::pack`、`asn1::cbit_ref::unpack<T>` 与 length determinant 经 linker `--wrap` 转发到 `srsran_proto_zig_asn1_*`（bit writer/reader + length determinant），其余高层生成绑定保持 C++ 接口。
- **Fallback**：默认不启用时调用原 `asn1_utils.cpp` 实现；`ENABLE_ZIG_PROTO=OFF` 构建完全不编译 bridge、不加 wrap 标志，48 个 `lib/asn1` 白名单文件内容不变。
- **E2AP/E2SM 范围**：E2AP PDU 网关 pack/unpack、E2SM-KPM packer/report service、E2SM-RC packer/control executor 共 5 个文件、13 个 codec 调用点加 `zig_codec_scope`；E2SM-CCC 走 JSON 无 PER codec。
- **验证**：`asn1_zig_codec_conformance_test` 新增 scope 切换 backend 字节级对比与 E2SM-RC control header/message 向量 Zig/C++ 双后端一致测试，并断言 `zig_codec_backend_calls()` 实际增长；`asn1_e2ap_test` / `asn1_e2sm_test` fixture 在 Zig ON 下以 Zig 后端运行现有 E2AP/E2SM oracle。
- **审计**：`M16_P48_E2AP_E2SM_CODEC_AUDIT.json` 9/9 checks；12 个 ASN.1 future replacement 跟踪项保持不变，待 P49–P53 按协议层继续接入并收口。

# M17 P83 真实 F1AP Protocol IE Container 生成与 C++ 位流差分

- **协议 IE Container 生成**：生成器新增 `ie_container` 字段类型，支持长度前缀（0..65535 aligned）、IE id（0..65535 aligned）、criticality（2-bit ENUMERATED）与 varlength open-type 子位流（自动按字节对齐 padding、长度 determinant aligned + 字节写出/读入），Zig/C++ adapter 同步生成扁平参数。
- **真实协议覆盖**：新增 `f1ap_deactiv_trace_ies_container`（真实 DeactivateTrace IEs container：id 40/41/243，criticality reject/reject/ignore，值类型 constrained uint32、constrained uint32、fixed_octstring<8,true>），新增 2 个 C ABI 导出（P8D 当前 **1192 exports / 1191 header decls**，生成 schema 导出 {meta['generated_exports']}/{meta['expected_generated_exports']}；wrap 保持 92）。
- **验证**：新增 Zig 单测覆盖真实容器往返/越界/空指针拒绝；新增 C++ 差分测试 `f1ap_deactiv_trace_ies_container_matches_cpp_protocol_ie_container`，与 C++ `asn1::f1ap::deactiv_trace_ies_container::pack/unpack` 逐字节一致并双向解析。
- **历史审计动态兼容**：P76/P77/P78/P79/P80/P81/P82 全部 verify 通过。
- **P83 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **100% tests passed, 0 tests failed out of 64**、fallback **100% tests passed, 0 tests failed out of 43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ three-way ping 0% loss / TCP **51.4 Mbps** / crc=OK 12071 KO 0、直接 gNB `0f7efd7d2ea379090c9ae2e135e2a833d434351eef42dbbdc7b9399cb421187e`；证据 `results_zmq/m11_p83/`。
- **审计**：`M17_P83_PROTOCOL_IE_CONTAINER_AUDIT.json` **12/12 checks**；48 个 `lib/asn1` 白名单生成文件保持不变。

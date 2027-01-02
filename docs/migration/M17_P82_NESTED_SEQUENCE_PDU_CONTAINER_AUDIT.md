# M17 P82 多层嵌套 SEQUENCE 与顶层 IE Container 组合试点

- **递归嵌套生成**：生成器新增嵌套 SEQUENCE 递归参数扁平化与状态内联发射（`nested_sequence_target` / `flatten_nested_pack|unpack` / `emit_nested_pack|unpack`），C++ adapater 同步递归扁平化签名；支持 SEQUENCE→SEQUENCE→SEQUENCE 多层嵌套与嵌套 CHOICE 复用。
- **自检 schema**：新增 `selftest_nested_leaf`、`selftest_nested_mid`、`selftest_nested_root`（三层嵌套 SEQUENCE，含嵌套 extension bit 与 constrained INTEGER）及 `selftest_top_container`（嵌套 SEQUENCE + SEQUENCE OF 嵌套 Cause 的顶层 IE container 组合模型），共 8 个新 C ABI 导出（P8D 当前 **1190 exports / 1189 header decls**，生成 schema 导出 {meta['generated_schema_exports']}；canonical wrap 保持 **92**）。
- **验证**：新增 Zig 单测覆盖三层嵌套往返/边界拒绝、顶层容器组合（嵌套 SEQUENCE + SEQUENCE OF 嵌套 Cause）往返与非法 count 拒绝；新增 C++ 差分测试 `selftest_multilevel_nested_sequence_matches_cpp_bitstream` 与手工 C++ bit_ref 位流逐字节比对并反向解析。
- **历史审计动态兼容**：P76/P77/P78/P79/P80/P81 全部 verify 通过；生成 schema 导出按 spec 动态校验（当前 28/28），ABI 基线 >= 1190/1189 missing 0/0。
- **P82 门禁**：Zig **352/352**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **100% tests passed, 0 tests failed out of 64**、fallback **100% tests passed, 0 tests failed out of 43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ three-way ping 0% loss / TCP **52.3 Mbps** / crc=OK 12191 KO 0、直接 gNB `722eda53fb9cb71c69b5e611676c50940f4ebc4648f3061af40a1c52b4a4e3a8`；证据 `results_zmq/m11_p82/`。
- **审计**：`M17_P82_NESTED_SEQUENCE_PDU_CONTAINER_AUDIT.json` **13/13 checks**；48 个 `lib/asn1` 白名单生成文件保持不变。

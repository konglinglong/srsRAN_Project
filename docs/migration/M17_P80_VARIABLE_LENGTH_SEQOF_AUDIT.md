# M17 P80 变长 OCTET/BIT STRING 与 SEQUENCE OF 生成支持

- **生成器扩展**：支持 `variable_octstring`（有界/无界 + aligned）、`variable_bitstring`（有界/无界、aligned、`has_ext`）、`seq_of`（整数项与嵌套 schema 项，含长度前缀/长度约束），并同步生成 C++ flat adapter 签名。
- **自检 schema**：新增 `selftest_var_octs`（有界/无界 OCTET STRING）、`selftest_var_bits`（unaligned/aligned+extensible BIT STRING）、`selftest_seqof`（整数列表 + 嵌套 `e1ap_cause` 列表），共 6 个新 C ABI 导出（P8D 当前 **1174 + 6 = 1180 exports / 1179 header decls**；canonical wrap 保持 **90**）。
- **验证**：新增 3 个 Zig 单测（范围/容量/非法输入/roundtrip）与 C++ 差分测试 `selftest_variable_and_seqof_adapters_match_cpp_bitstream`，对同一输入逐字节对比生成 Zig codec 与 C++ `bounded_octstring` / `unbounded_octstring` / `bounded_bitstring` / `pack_length`+`pack_integer`+`pack_dyn_seq_of` 位流，并双向解析验证。
- **schema 导出校验**：生成文件 schema C ABI 导出 **28**（期望 28，另含 NGAP 手写 Cause 2 个，总计 30）；P76/P77/P78/P79 历史审计已更新为对后续 schema 增长动态容忍并全部 verify 通过。
- **P80 门禁**：Zig **349/349**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **100% tests passed, 0 tests failed out of 64**、fallback **100% tests passed, 0 tests failed out of 43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ three-way ping 0% loss / TCP **45.5 Mbps** / crc=OK 11142 KO 0、直接 gNB `dd16490bd2ad59246dabf93ae775473fe26ea91c52d4f38e9a1bded4c4d9b15c`；证据 `results_zmq/m11_p80/`。
- **审计**：`M17_P80_VARIABLE_LENGTH_SEQOF_AUDIT.json` **12/12 checks**；48 个 `lib/asn1` 白名单生成文件保持不变。

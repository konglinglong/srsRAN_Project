# M16 P47 Zig ASN.1 PER codec 选型与一致性验证框架

- 选型：采用自研 Zig PER codec 核心 `zig/proto/asn1_codec.zig`，提供 aligned/unaligned bit reader/writer 与 X.691 constrained whole number、normally small non-negative whole number、unconstrained whole number、length determinant 原语；P48–P52 再按协议叠加 schema 适配层。
- 一致性框架：新增 `tests/unittests/asn1/asn1_zig_codec_conformance_test.cpp`，与现有 `lib/asn1` 的 `asn1::bit_ref`/`asn1::cbit_ref`/`pack_constrained_whole_number`/`pack_length` 做双向字节、位距离与解包结果对比；Zig 单测覆盖相同原语。
- 约束：不修改、不手工重写 `lib/asn1` 生成的 48 个文件白名单；12 个 ASN.1 future replacement 文件保持 future codec 替换标记。
- 导出 ABI：**21** 个 `srsran_proto_zig_asn1_*` 函数。

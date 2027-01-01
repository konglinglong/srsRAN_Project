# M16 P52 RRC-NR/其他 Zig ASN.1 codec 路径接入

- **RRC-NR/其他接入**：复用 P48 的 `asn1::zig_codec_scope` / linker `--wrap` bridge，在 CU-CP、DU-high converters/procedures/ran_resource_management、MAC、RRC 共 **15 个文件、33 处** codec 调用点启用 Zig PER 后端；P52 后 `lib/asn1` 之外所有含 `bit_ref`/`cbit_ref` 的自研 `.cpp` 文件均已加 scope。
- **DU future replacement 文件**：4 个 DU converter 文件中 `asn1_sys_info_packer.cpp` 有 4 处 PER pack 调用并已接入；其余 3 个（CSI/NTN/RRC config helpers）仅构造 C++ ASN.1 结构体，无 `bit_ref`/`cbit_ref` codec 调用。
- **目标与 fallback**：`srsran_cu_cp`、`du_manager_converters`、`srsran_du_manager_procedures`、`du_resource_manager`、`srsran_mac`、`srsran_rrc` 在 CMake Zig-on 构建定义 `SRSRAN_ASN1_ZIG_BRIDGE` 并链接 `srsran_proto_zig`；`ENABLE_ZIG_PROTO=OFF` 与 direct gNB 构建 scope 为 no-op，保留原 C++ codec，48 个 `lib/asn1` 白名单文件不变，12 个 ASN.1 future replacement 跟踪项不变。
- **验证与审计**：`asn1_rrc_nr_test` fixture 在 Zig ON 下以 Zig 后端运行现有 9 个 RRC-NR oracle 用例；`asn1_zig_codec_conformance_test` 新增 `rrc_nr_radio_bearer_config_vectors_match_with_zig_backend`，对 RRC-NR RadioBearerConfig 原始 TV 做双后端字节级一致验证并断言 `zig_codec_backend_calls()` 增长；新增 `scripts/m16_p52_rrc_other_codec_audit.py` 与 `M16_P52_RRC_OTHER_CODEC_AUDIT.json/.md`（**9/9 checks**）。

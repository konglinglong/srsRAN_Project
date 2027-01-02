# M17 P76 生成式 C++ Flat ABI Adapter 与历史审计规则收敛

- **生成式 C++ flat ABI adapter**：`scripts/gen_asn1_schema_codec.py` 新增 `generate_cpp_adapters()` 与 `--cpp-output/--cpp-check`，默认同时写出 `zig/proto/asn1_schema_pilot_generated.zig` 与 `include/srsran/asn1/generated_schema_adapters.h`；`--check` 逐字节校验两个生成物，防止手改漂移。
- **adapter 覆盖**：生成头文件为 5 个 JSON schema 与 P65 手写 NGAP Cause（通过 `external_schema_adapters` 声明）共 6 个 schema 提供 C++ inline flat adapter，保持 `out/cap` 与 `in/len` 的扁平 C ABI 参数顺序。
- **生产 bridge 收敛**：6 个 schema link-wrap bridge（NGAP/E1AP/F1AP Cause、F1AP PosSRSInfo、F1AP NR-CGI、E1AP DRB-Failed-Item）全部改为仅依赖 `generated_schema_adapters.h`，不再直接调用 `srsran_proto_zig_asn1_schema_*` C ABI；原有 C++ fallback、位偏移与 extension-container 回退逻辑保持不变。
- **历史审计规则收敛**：新增共享规则模块 `scripts/m16_schema_bridge_rules.py`（`bridge_uses_generated_cpp_adapter` / `generated_cpp_adapter_contract`），P67/P69/P70/P73/P74/P75 审计统一引用该规则，替代各自散落的 bridge 特判。
- **验证**：新增 C++ `e1ap_generated_cpp_adapter_flat_abi_roundtrip` 用例直接通过生成 adapter 往返 E1AP Cause 与嵌套 DRB-Failed-Item；ABI/canonical wrap 不变（**1174 exports / 1173 header decls**、**90 wrap**），direct manifest 仍为 65 combos / 1074 sources / 192 archives。
- **P76 门禁**：Zig **346/346**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **100% tests passed, 0 tests failed out of 64**、fallback **100% tests passed, 0 tests failed out of 43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **48.0 Mbps** / crc=OK 11565 KO 0、直接 gNB `6509c24bc699dfe325978fe02177c991191e38dcb8cc94b86976b8a479f7ddd5`；证据 `results_zmq/m11_p76/`。
- **审计**：`M17_P76_GENERATED_CPP_ADAPTER_AUDIT.json` **14/14 checks**；48 个 `lib/asn1` 白名单生成文件保持不变。

# M17 Schema Codec 试点评估报告

## 协议试点矩阵

| 协议 schema | 引入批次 | 实现方式 | 分支 | 生产路径 |
|---|---|---|---|---|
| NGAP Cause | P65/P67 | 手写 Zig schema codec + P67 link-wrap | radioNetwork/transport/nas/protocol/misc | `ngap_asn1` --wrap `cause_c::pack/unpack` |
| E1AP Cause | P69 | JSON 驱动生成器 + link-wrap | radioNetwork/transport/protocol/misc | `e1ap_asn1` --wrap `cause_c::pack/unpack` |
| F1AP Cause | P70 | 同一生成器 + link-wrap | radioNetwork/transport/protocol/misc | `f1ap_asn1` --wrap `cause_c::pack/unpack` |

## 量化基线

- Schema C ABI 导出：**6**（NGAP Cause 2 + E1AP Cause 2 + F1AP Cause 2）。
- P8D ABI 总计：**1168 exports / 1167 header decls**，missing_in_zig=0，missing_in_header=0。
- Canonical wrap 符号：**84**（含 NGAP/E1AP/F1AP Cause pack/unpack 共 6 个 schema wrap）。
- 生成器：`zig/schema/asn1_schema_pilot.json` → `scripts/gen_asn1_schema_codec.py` → `zig/proto/asn1_schema_pilot_generated.zig`，`--check` 逐字节校验。
- Fallback 策略：`ENABLE_ZIG_PROTO=OFF`/无 `zig_codec_scope` 使用原 C++ 生成 codec；`choice-Extensions` 空扩展集显式回退原 C++ codec；48 个 `lib/asn1` 白名单生成文件哈希保持不变。
- B210 策略：按用户指令 P67–P71 **不执行**双 B210 长稳测试；P61 180s/rf=0 最终证据与 B210 工具自检保留。

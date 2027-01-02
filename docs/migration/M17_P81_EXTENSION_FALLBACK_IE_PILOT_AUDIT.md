# M17 P81 真实 IE 生产试点：F1AP SuccessfulHOReportInformation-Item（unbounded OCTET STRING + extension 回退）

- **试点对象**：`f1ap_successful_ho_report_info_item`（presence_guard `ie_exts_present` + `unbounded_octstring<true>` aligned），新增 2 个 C ABI 导出（P8D 当前 **1182 exports / 1181 header decls**，missing 0/0；生成 schema 导出 {meta['generated_schema_exports']}）。
- **生产 link-wrap**：新增 `zig/asn1/f1ap_successful_ho_report_info_item_schema_bridge.cpp` 与头文件，包装 `asn1::f1ap::successful_ho_report_info_item_s::pack/unpack`（新增 2 个 canonical wrap，总 **92**）；`ie_exts_present=true` 或超长容器回退原 C++ codec，其余情况经生成式 C++ flat adapter + 分块 bit IO 解码，支持任意 bit offset 前缀。
- **验证**：新增 Zig 单测（空/非空容器、present guard 拒绝、容量不足拒绝）与 C++ 2 用例（4 组容器 + 前缀位偏移 0/3/5 的 Zig/C++ 逐字节差分与双向解析；extension-container fallback 不触发后端计数）；direct manifest 更新为 **65 combos / 1075 target-sources / 192 archives**。
- **历史审计动态兼容**：P64/P76/P77/P78/P79/P80 全部 verify 通过（manifest 计数允许增长、ABI 基线使用 >= 与 missing 0/0、schema 导出按 spec 动态校验）。
- **P81 门禁**：Zig **350/350**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **100% tests passed, 0 tests failed out of 64**、fallback **100% tests passed, 0 tests failed out of 43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ three-way ping 0% loss / TCP **25.4 Mbps** / crc=OK 8210 KO 0、直接 gNB `f7b8497bfce298cd5c7c1e27e50074b1db01795116724284462bd62a717ce644`；证据 `results_zmq/m11_p81/`。
- **审计**：`M17_P81_EXTENSION_FALLBACK_IE_PILOT_AUDIT.json` **14/14 checks**；48 个 `lib/asn1` 白名单生成文件保持不变。

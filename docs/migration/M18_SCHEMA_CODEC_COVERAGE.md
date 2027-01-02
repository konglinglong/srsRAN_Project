# M18 Schema Codec 覆盖与 PDU 化评估

## 已生成 schema（含 NGAP 手写 Cause 共 1 + 生成项）

- 生成 schemas：`e1ap_cause, f1ap_cause, f1ap_pos_srs_info, f1ap_nr_cgi, e1ap_drb_failed_item_ng_ran, selftest_var_octs, selftest_var_bits, selftest_seqof, f1ap_successful_ho_report_info_item, selftest_nested_leaf, selftest_nested_mid, selftest_nested_root, selftest_top_container, f1ap_deactiv_trace_ies_container`
- 嵌套组合：`e1ap_drb_failed_item_ng_ran` SEQUENCE 内嵌 `e1ap_cause` CHOICE，生成器内部状态函数复用嵌套 codec。
- 已支持类型：CHOICE、SEQUENCE、constrained INTEGER、OPTIONAL、`has_ext`、fixed/variable OCTET STRING、fixed/variable BIT STRING、presence_guard、嵌套 schema、SEQUENCE OF（整数与 schema 自检）。
- P8D ABI：**1192 exports / 1191 header decls**；canonical wrap 符号 **92**。

## 剩余 PDU 级缺口

- 非空 protocol extension container / choice-Extension 仍回退原 C++ codec。
- 多层嵌套 SEQUENCE 与顶层 PDU（含 protocol IE container）尚未纳入生成器。
- 当前为 IE/组合 IE 与 selftest schema 覆盖；下一步 P81–P85 扩展 extension container、真实 IE 与协议 PDU 覆盖，P86–P88 推进 direct C++ cutover 与最终长稳。

# M18 Schema Codec 覆盖与 PDU 化评估

## 已生成 schema（含 NGAP 手写 Cause 共 1 + 生成项）

- 生成 schemas：`e1ap_cause, f1ap_cause, f1ap_pos_srs_info, f1ap_nr_cgi, e1ap_drb_failed_item_ng_ran`
- 嵌套组合：`e1ap_drb_failed_item_ng_ran` SEQUENCE 内嵌 `e1ap_cause` CHOICE，生成器内部状态函数复用嵌套 codec。
- P8D ABI：**1174 exports / 1173 header decls**；canonical wrap 符号 **90**。

## 剩余 PDU 级缺口

- 非固定长度 OCTET STRING / BIT STRING 与 SEQUENCE OF 长度前缀尚未生成。
- 非空 protocol extension container / choice-Extension 仍回退原 C++ codec。
- 多层嵌套 SEQUENCE 与顶层 PDU（含 protocol IE container）尚未纳入生成器。
- 当前为 IE/组合 IE 生产试点；下一步应在 P76–P77 评估生成式 C++ adapter、性能与 PDU 化成本后再扩展。

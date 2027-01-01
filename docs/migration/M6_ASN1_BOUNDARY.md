# M6 ASN.1 边界技术验证与决策

- 日期：2026-12-30
- 范围：NGAP / F1AP / E1AP / E2AP / RRC / NRPPA 的 ASN.1 生成代码及 Zig/C++ 互操作边界
- 结论：采用**方案 A**——保留 ASN.1 生成代码，协议手写逻辑通过扁平 C ABI（标量、定长数组、数值枚举、显式标志位）与 `zig/proto` 交互；生成代码与 C++ 生成结构体不跨 C ABI。**ASN.1 编解码库本身不用 Zig 手工重写，后续直接替换为 Zig 实现的 ASN.1 编解码库。**

## 1. 现状测量

- `lib/asn1` + `include/srsran/asn1` 共 **101 个文件、796,297 行**。
- ASN.1 生成库：`ngap_asn1`、`f1ap_asn1`、`e1ap_asn1`、`e2ap_asn1`、`rrc_nr_asn1` 等，和 C++ `std::vector` / `static_vector` / `optional` 字段深度耦合。
- 手写协议逻辑大量依赖生成结构体字段提取、错误日志和容器生命周期。

## 2. 方案评估

| 方案 | 做法 | 评估结论 |
|---|---|---|
| A（采用） | 保留生成代码；在 Zig 边界使用自描述扁平结构和标量/枚举数值，C++ 薄适配层负责生成结构体字段搬运 | 风险最低、可渐进切片、保持现有 codec 行为和 PCAP/日志兼容；性能关键路径无额外分配 |
| B | 生成 C 代码供 Zig 直接调用 | 生成器与现有 C++ 类型系统不同，需同步改造全部上层代码和大批测试，M6 风险不可控 |
| C | 自研 Zig ASN.1 生成器 | 超出 M6 范围，需独立立项和长期维护；本轮不启动 |

## 3. 已实施的边界原型

- C ABI 头：`include/srsran/zig/proto.h`；Zig 模块：`zig/proto/root.zig`；静态库：`libsrsran_proto_zig.a`。
- CMake 开关：`ENABLE_ZIG_PROTO=ON/OFF`；关闭时保留原 C++ 回退实现。
- 已迁移的边界逻辑：
  - 安全：算法选择、Generic KDF（HMAC-SHA256）、`K_RRC_ENC/INT`、`K_UP_ENC/INT`、`K_NG-RAN*`、128-bit 截断、NEA2 nonce、NIA2 preamble、tail-bit mask；
  - NGAP：PDU Session Setup/Modify 重复 PSI、IPv4v6 不支持、非 GBR QoS 缺少 aggregate AMBR 校验；
  - F1AP/E1AP：Error Indication 可选 UE ID 归一化；
  - E2SM KPM：label/scope 字符串映射、label presence 优先级解析；
  - RRC：测量触发量配置校验、AMF Identifier 位域拆分、39+9 bit 5G-S-TMSI 拼接；
  - CU-CP：DRB ID 分配与 dirty 索引、serving cell 测量配置完整性；
  - CU-UP：NG-U round-robin 索引、security indication 是否需要返回 security result。
- ABI 规则：仅传 `uint*_t`、`int`、`float`、`double`、`extern struct`、`(ptr,len)`；不传 C++ 类型/STL/异常；所有可选字段用显式 present 标志；Zig 侧校验空指针和范围，不向 C ABI 传播 panic。

## 4. 验证

- Zig `proto` 单测覆盖 KDF 已知向量、算法选择/NIA0 拒绝、nonce/preamble/tail、NGAP 校验规则、E2SM 映射、RRC 位域、DRB 分配、round-robin 和 security indication。
- 关闭 `ENABLE_ZIG_PROTO` 后，受影响 C++ 库均编译通过（回退路径可用）。
- 全量 M6 相关 CTest/单测均通过，见 `docs/migration/M6_REPORT.md` 与 `M6_VALIDATION.txt`。

## 5. 后续边界约束

- 后续协议 procedure/状态机迁移继续采用相同模式：Zig 接收扁平描述符并返回结果或错误码，C++ 适配层只做 ASN.1 结构体读写、容器生命周期、日志和回调桥接。
- 如需进一步自动化，可在不改动生成代码的前提下，为生成结构体增加只读 C 访问器；在验证其 ABI 稳定性和生成器维护成本前不扩大生成 shim 范围。
- 第三方 ASN.1 生成代码仍按非目标处理，不手工重写、不纳入 Zig 覆盖率统计。

## 6. 策略更新（2027-01-01）

- **ASN.1 编解码库/生成代码不要用 Zig 手工重写**：`lib/asn1`、`include/srsran/asn1` 中的 ASN.1 编解码实现与生成代码继续保留在 C++ 边界内，不逐文件迁入 Zig。
- **后续替换路线**：后续会直接替换成独立的 Zig 实现的 ASN.1 编解码库；届时再统一重构协议层适配、C ABI 边界和构建链接方式，而不是在本次迁移中对现有生成库做手工翻译。
- **backlog 口径**：M14 及后续进度审计应将 ASN.1 编解码库/生成代码排除在“Zig 手工重写”候选之外，单列为“未来 Zig ASN.1 codec 替换项”。

# M16 P54 最终双 B210 32 分钟长稳审计

- 状态：**completed**
- 证据目录：`/data/workspace/srs/results_b210_m16_final`
- gNB sha256：`b94051d8e278314f9b321808d97c756bdf5b2d13da59b677d9d29e15c818f1fb`（与 P54 最终门禁 direct gNB 一致）
- 时长：**1921s**（32 分钟）
- gNB `Real-time failure`：**0**
- UE summary：`PDU Session Establishment successful. IP: 10.45.1.2` / `RRC NR reconfiguration successful.`

## Ping 结果
- host_to_ue_extended: 10 packets transmitted, 10 received, 0% packet loss, time 9008ms
- host_to_ue_final: 5 packets transmitted, 5 received, 0% packet loss, time 4004ms
- host_to_ue_initial: 5 packets transmitted, 5 received, 0% packet loss, time 4004ms
- host_to_ue_stability: 1919 packets transmitted, 1919 received, 0% packet loss, time 1919421ms
- ue_to_gw_extended: 10 packets transmitted, 10 received, 0% packet loss, time 9008ms
- ue_to_gw_final: 5 packets transmitted, 5 received, 0% packet loss, time 4004ms
- ue_to_gw_initial: 5 packets transmitted, 5 received, 0% packet loss, time 3999ms
- ue_to_gw_stability: 1919 packets transmitted, 1919 received, 0% packet loss, time 1919777ms

## 说明
- 本次为协议 ASN.1 codec 路径（E2AP/E2SM、F1AP、NGAP、E1AP、RRC-NR/其他）接入 Zig 后端后的 M16 最终双 B210 回归。
- 满足门禁：PDU Session 建立、RRC NR reconfiguration 成功、双向 ping 0% loss、gNB Real-time failure 0、持续 1920 秒。

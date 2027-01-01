# M15 P45 最终双 B210 32 分钟长稳审计

- 状态：**completed**
- 证据目录：`/data/workspace/srs/results_b210_m15_final`
- gNB sha256：`1f7d85745618a1390a5257e3c55fff8c79c37cd2f800627ada39882c926fbafa`（与 P44 门禁一致）
- 时长：**1920s**（32 分钟）
- gNB `Real-time failure`：**0**
- UE summary：`PDU Session Establishment successful. IP: 10.45.1.2` / `RRC NR reconfiguration successful.`

## Ping 结果
- host_to_ue_extended: 10 packets transmitted, 10 received, 0% packet loss, time 9009ms
- host_to_ue_final: 5 packets transmitted, 5 received, 0% packet loss, time 4005ms
- host_to_ue_initial: 5 packets transmitted, 5 received, 0% packet loss, time 4004ms
- host_to_ue_stability: 1919 packets transmitted, 1919 received, 0% packet loss, time 1919371ms
- ue_to_gw_extended: 10 packets transmitted, 10 received, 0% packet loss, time 9010ms
- ue_to_gw_final: 5 packets transmitted, 5 received, 0% packet loss, time 4003ms
- ue_to_gw_initial: 5 packets transmitted, 5 received, 0% packet loss, time 4004ms
- ue_to_gw_stability: 1919 packets transmitted, 1919 received, 0% packet loss, time 1919510ms

## 说明
- 前两次尝试在 gNB 正常启动但 srsUE 持续 `PBCH-MIB CRC failed` 后失败，分别归档到 `results_b210_m15_attempt1_noattach` / `results_b210_m15_attempt2_noattach`；对两台 B210 执行 USB unbind/bind 复位后第三次尝试成功接入并完成 32 分钟长稳。
- 最终长稳满足：PDU Session 建立、双向 ping 0% loss、gNB Real-time failure 0、持续 1920 秒。

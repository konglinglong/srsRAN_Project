# M3 ZeroMQ RF 快速冒烟记录

- 日期：2026-12-30（UTC）
- 被测 gNB：`build-zig/cmake/apps/gnb/gnb`（最终 Zig `srsvec` + `support` + `srslog` 启用）
- 被测 UE：`/data/workspace/srsRAN_4G/build/srsue/src/srsue`
- 配置：`/data/workspace/srs/results_zmq/m3_final_current/gnb_zmq_10mhz_info.yaml`、`ue_zmq_10mhz_info.conf`
- 证据目录：`/data/workspace/srs/results_zmq/m3_final_current/`
- 代码提交：`4b6d650`

## 结果

UE 接入：

```text
Random Access Complete.     c-rnti=0x4601, ta=0
RRC Connected
PDU Session Establishment successful. IP: 10.45.1.2
RRC NR reconfiguration successful.
```

tun 接口：

```text
tun_srsue: inet 10.45.1.2/24 scope global tun_srsue
```

用户面 ping：

```text
UE -> 10.45.1.1: 5 packets transmitted, 5 received, 0% packet loss
               rtt min/avg/max/mdev = 20.702/30.205/36.515/5.655 ms
VM -> 10.45.1.2: 5 packets transmitted, 5 received, 0% packet loss
               rtt min/avg/max/mdev = 17.348/28.344/40.665/8.512 ms
```

PUSCH 解码：

```text
crc=OK 45
crc=KO 0
```

## 证据文件

```text
m3_final_current/timestamp.txt
m3_final_current/commit.txt
m3_final_current/versions.txt
m3_final_current/ue_key_events.txt
m3_final_current/ue_tun_status.txt
m3_final_current/ping_ue_to_gw.log
m3_final_current/ping_vm_to_ue.log
m3_final_current/gnb_pusch_crc_summary.txt
m3_final_current/gnb_info.log
m3_final_current/ue_info.log
m3_final_current/gnb_stdout.log
m3_final_current/ue_stdout.log
```

## 双 B210 抽检

另已使用最终 Zig gNB 与 srsUE 双 B210 完成真实 RF 抽检，详见 `/data/workspace/srs/results_b210_m3/` 与 `docs/migration/M3_REPORT.md` 第 4 节：PDU Session 建立成功，双向 ping 0% 丢包，gNB RF failure 计数 0。

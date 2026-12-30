# M3 ZeroMQ RF 快速冒烟记录

- 日期：2026-12-30（UTC）
- 被测 gNB：`build-zig/cmake/apps/gnb/gnb`（Zig `srsvec` + `support` + `srslog` 启用）
- 被测 UE：`/data/workspace/srsRAN_4G/build/srsue/src/srsue`
- 配置：`/data/workspace/srs/results_zmq/m3_final/gnb_zmq_10mhz_info.yaml`、`ue_zmq_10mhz_info.conf`
- 证据目录：`/data/workspace/srs/results_zmq/m3_final/`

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
               rtt min/avg/max/mdev = 28.751/34.089/39.588/3.725 ms
VM -> 10.45.1.2: 5 packets transmitted, 5 received, 0% packet loss
               rtt min/avg/max/mdev = 17.241/21.527/26.887/3.112 ms
```

PUSCH 解码：

```text
crc=OK 46
```

无 `crc=KO`，UE 无 `Scheduling request failed`。

## 证据文件

```text
m3_final/timestamp.txt
m3_final/versions.txt
m3_final/ue_key_events.txt
m3_final/ue_tun_status.txt
m3_final/ping_ue_to_gw.log
m3_final/ping_vm_to_ue.log
m3_final/gnb_pusch_crc_summary.txt
m3_final/gnb_info.log
m3_final/ue_info.log
m3_final/gnb_stdout.log
m3_final/ue_stdout.log
```

## B210 抽检备注

另尝试以新 Zig gNB 与旧 C++ gNB 基线在当前 B210 实验室链路上做对比抽检；两者均遇到 PBCH-MIB CRC failed 与 RF real-time underflow/late，表明当前共享 RF 环境不稳定；旧 `results_b210/` 归档未覆盖，待 RF 窗口恢复后补跑并更新记录。

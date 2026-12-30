# M2 ZeroMQ RF 快速冒烟记录

- 日期：2026-12-30（UTC）
- 目的：验证迁移后的 `srsvec` 在真实 gNB 链路（ZeroMQ RF）中完成 RACH / RRC / PDU Session / 用户面收发，PUSCH 解码 CRC 正常。
- 被测 gNB：`build-zig/cmake/apps/gnb/gnb`（Zig `srsvec` 启用）
- 被测 UE：`/data/workspace/srsRAN_4G/build/srsue/src/srsue`
- 配置：`/data/workspace/srs/results_zmq/m2_final/gnb_zmq_10mhz_info.yaml` 与 `ue_zmq_10mhz_info.conf`（基于仓库示例的 10 MHz ZMQ loopback 配置）
- 证据目录：`/data/workspace/srs/results_zmq/m2_final/`

## 1. 启动与接入

启动前清理旧 `gnb`/`srsue` 进程与网络命名空间，使用 `ip netns add ue1` 启动 UE 侧 netns，等待 UE 日志出现 `PDU Session Establishment successful`。

关键事件：

```text
Random Access Complete.     c-rnti=0x4601, ta=0
RRC Connected
PDU Session Establishment successful. IP: 10.45.1.2
RRC NR reconfiguration successful.
```

接口状态：

```text
2: tun_srsue: <POINTOPOINT,MULTICAST,NOARP,UP,LOWER_UP> mtu 1500 ...
    inet 10.45.1.2/24 scope global tun_srsue
```

## 2. 用户面 ping

UE -> gNB 网关：

```text
5 packets transmitted, 5 received, 0% packet loss
rtt min/avg/max/mdev = 23.302/24.771/28.175/1.765 ms
```

VM -> UE：

```text
5 packets transmitted, 5 received, 0% packet loss
rtt min/avg/max/mdev = 17.765/26.174/38.521/6.892 ms
```

## 3. 基站 PUSCH 解码

从 gNB info 日志统计：

```text
crc=OK 45
```

无 `crc=KO`；UE 日志无 `Scheduling request failed`。

## 4. 证据文件

```text
m2_final/timestamp.txt
m2_final/versions.txt
m2_final/ue_key_events.txt
m2_final/ue_tun_status.txt
m2_final/ping_ue_to_gw.log
m2_final/ping_vm_to_ue.log
m2_final/gnb_pusch_crc_summary.txt
m2_final/gnb_info.log
m2_final/ue_info.log
m2_final/gnb_stdout.log
m2_final/ue_stdout.log
```

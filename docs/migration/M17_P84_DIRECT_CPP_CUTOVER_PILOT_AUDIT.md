# M17 P84 Direct C++ Cutover 首轮试点：ROHC/Trace 头文件内联化

- **cutover 对象**：`lib/rohc/rohc_support.cpp`、`lib/rohc/rohc_factory.cpp`（无 ROHC 库配置）与 `lib/instrumentation/traces/{critical,du,ofh,ru,up}_traces.cpp` 共 **7 个 C++ 对象**从构建中退役。
- **实现方式**：`rohc_supported()` 与无 ROHC 库的 `create_rohc_engine()` 改为头文件 inline；5 个 trace 全局改为 C++17 inline variable；`srsran_rohc`/`srsran_instrumentation` 在默认配置下改为 INTERFACE target（保留 ROHC_FOUND/TRACY 构建分支）。
- **直接构建指标**：direct manifest 从 **65 combos / 1075 target-sources / 192 archives / 1068 C++ objects** 降至 **65 combos / 1068 target-sources / 190 archives / 1061 C++ objects**（**-7 objects**），为 P85–P88 持续 cutover 的首个实降批次。
- **历史审计兼容**：P64/P76/P77/P78/P79/P80/P81/P82/P83 全部保持 completed；manifest 自动再生成 `--check` 通过；ABI/wrap 保持不变（1192 exports / 1191 header decls、92 wrap）。
- **P84 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **100% tests passed, 0 tests failed out of 64**、fallback **100% tests passed, 0 tests failed out of 43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ three-way ping 0% loss / TCP **54.6 Mbps** / crc=OK 12445 KO 0、直接 gNB `43632fa0cdeb688f979d6ef428ee6da879e1b7210dfd0eebb89597bc1f8bfd9a`；证据 `results_zmq/m11_p84/`。
- **审计**：`M17_P84_DIRECT_CPP_CUTOVER_PILOT_AUDIT.json` **10/10 checks**；48 个 `lib/asn1` 白名单生成文件保持不变。

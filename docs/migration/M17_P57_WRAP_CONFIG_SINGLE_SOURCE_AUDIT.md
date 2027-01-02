# M17 P57 Wrap 配置单一来源与一致性审计

- **单一来源**：新增 `zig/asn1/asn1_wrap_symbols.txt`（**80 个** mangled 符号）作为唯一 wrap 列表来源；`lib/asn1/CMakeLists.txt` 通过 `file(STRINGS)` + `foreach` 生成 `-Wl,--wrap=` 选项，`scripts/build_gnb_direct.py` 启动时读取同一文件生成链接标志，双方不再维护硬编码列表。
- **兼容性**：40 个 wrap 符号保持 P56 语义不变；`ENABLE_ZIG_PROTO=OFF` fallback 与 48 个 `lib/asn1` 白名单生成文件不变。
- **P57 门禁**：Zig 测试 **340/340**；`zig build test` **196/196**；M11 CTest **307/307**；fallback CTest **153/153**；ASN.1 oracle Zig ON **100% tests passed, 0 tests failed out of 53**、fallback **100% tests passed, 0 tests failed out of 41**；32/32 配置矩阵；aarch64/native rc 0；ZeroMQ TCP **55.6 Mbps** / crc=OK 12631 KO 0；直接 gNB `d94b91037df89ee10cd41916aa457ec04416fcd006c32c1386f69ea482a8b568`；证据 `results_zmq/m11_p57/`。
- **审计**：`M17_P57_WRAP_CONFIG_SINGLE_SOURCE_AUDIT.json` **7/7 checks**。

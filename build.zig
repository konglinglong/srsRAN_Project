// Copyright 2021-2026 Software Radio Systems Limited
// SPDX-License-Identifier: AGPL-3.0-or-later

const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.option(
        std.builtin.Optimize,
        "optimize",
        "Prioritize performance, safety, or binary size",
    ) orelse .fast;
    const test_optimize = b.option(
        std.builtin.Optimize,
        "test-optimize",
        "Optimization mode for Zig unit tests",
    ) orelse .debug;
    const enable_cmake = b.option(bool, "cmake", "Build and test the existing C++ targets with CMake") orelse true;

    const srsvec_mod = b.addModule("srsvec", .{
        .root_source_file = b.path("zig/srsvec/root.zig"),
        .target = target,
        .optimize = optimize,
        .pic = true,
    });

    const srsvec_lib = b.addLibrary(.{
        .name = "srsvec_zig",
        .linkage = .static,
        .root_module = srsvec_mod,
        .use_llvm = true,
    });
    b.installArtifact(srsvec_lib);

    const srsvec_test_impl_mod = b.createModule(.{
        .root_source_file = b.path("zig/srsvec/root.zig"),
        .target = target,
        .optimize = test_optimize,
        .pic = true,
    });
    const srsvec_test_mod = b.createModule(.{
        .root_source_file = b.path("zig/tests/srsvec_tests.zig"),
        .target = target,
        .optimize = test_optimize,
        .imports = &.{
            .{ .name = "srsvec", .module = srsvec_test_impl_mod },
        },
    });
    const srsvec_tests = b.addTest(.{
        .name = "srsvec_zig_tests",
        .root_module = srsvec_test_mod,
        .use_llvm = true,
    });
    const run_srsvec_tests = b.addRunArtifact(srsvec_tests);

    const support_mod = b.addModule("support", .{
        .root_source_file = b.path("zig/support/root.zig"),
        .target = target,
        .optimize = optimize,
        .pic = true,
        .link_libc = true,
    });

    const support_lib = b.addLibrary(.{
        .name = "srsran_support_zig",
        .linkage = .static,
        .root_module = support_mod,
        .use_llvm = true,
    });
    b.installArtifact(support_lib);

    const support_test_impl_mod = b.createModule(.{
        .root_source_file = b.path("zig/support/root.zig"),
        .target = target,
        .optimize = test_optimize,
        .pic = true,
        .link_libc = true,
    });
    const support_test_mod = b.createModule(.{
        .root_source_file = b.path("zig/tests/support_tests.zig"),
        .target = target,
        .optimize = test_optimize,
        .imports = &.{
            .{ .name = "support", .module = support_test_impl_mod },
        },
    });
    const support_tests = b.addTest(.{
        .name = "support_zig_tests",
        .root_module = support_test_mod,
        .use_llvm = true,
    });
    const run_support_tests = b.addRunArtifact(support_tests);

    const srslog_mod = b.addModule("srslog", .{
        .root_source_file = b.path("zig/srslog/root.zig"),
        .target = target,
        .optimize = optimize,
        .pic = true,
        .link_libc = true,
    });

    const srslog_lib = b.addLibrary(.{
        .name = "srslog_zig",
        .linkage = .static,
        .root_module = srslog_mod,
        .use_llvm = true,
    });
    b.installArtifact(srslog_lib);

    const srslog_test_impl_mod = b.createModule(.{
        .root_source_file = b.path("zig/srslog/root.zig"),
        .target = target,
        .optimize = test_optimize,
        .pic = true,
        .link_libc = true,
    });
    const srslog_test_mod = b.createModule(.{
        .root_source_file = b.path("zig/tests/srslog_tests.zig"),
        .target = target,
        .optimize = test_optimize,
        .imports = &.{
            .{ .name = "srslog", .module = srslog_test_impl_mod },
        },
    });
    const srslog_tests = b.addTest(.{
        .name = "srslog_zig_tests",
        .root_module = srslog_test_mod,
        .use_llvm = true,
    });
    const run_srslog_tests = b.addRunArtifact(srslog_tests);

    const pcap_mod = b.addModule("pcap", .{
        .root_source_file = b.path("zig/pcap/root.zig"),
        .target = target,
        .optimize = optimize,
        .pic = true,
    });

    const pcap_lib = b.addLibrary(.{
        .name = "srsran_pcap_zig",
        .linkage = .static,
        .root_module = pcap_mod,
        .use_llvm = true,
    });
    b.installArtifact(pcap_lib);

    const pcap_test_impl_mod = b.createModule(.{
        .root_source_file = b.path("zig/pcap/root.zig"),
        .target = target,
        .optimize = test_optimize,
        .pic = true,
    });
    const pcap_test_mod = b.createModule(.{
        .root_source_file = b.path("zig/tests/pcap_tests.zig"),
        .target = target,
        .optimize = test_optimize,
        .imports = &.{
            .{ .name = "pcap", .module = pcap_test_impl_mod },
        },
    });
    const pcap_tests = b.addTest(.{
        .name = "pcap_zig_tests",
        .root_module = pcap_test_mod,
        .use_llvm = true,
    });
    const run_pcap_tests = b.addRunArtifact(pcap_tests);

    const config_mod = b.addModule("config", .{
        .root_source_file = b.path("zig/config/root.zig"),
        .target = target,
        .optimize = optimize,
        .pic = true,
    });

    const config_lib = b.addLibrary(.{
        .name = "srsran_config_zig",
        .linkage = .static,
        .root_module = config_mod,
        .use_llvm = true,
    });
    b.installArtifact(config_lib);

    const config_test_impl_mod = b.createModule(.{
        .root_source_file = b.path("zig/config/root.zig"),
        .target = target,
        .optimize = test_optimize,
        .pic = true,
    });
    const config_test_mod = b.createModule(.{
        .root_source_file = b.path("zig/tests/config_tests.zig"),
        .target = target,
        .optimize = test_optimize,
        .imports = &.{
            .{ .name = "config", .module = config_test_impl_mod },
        },
    });
    const config_tests = b.addTest(.{
        .name = "config_zig_tests",
        .root_module = config_test_mod,
        .use_llvm = true,
    });
    const run_config_tests = b.addRunArtifact(config_tests);

    const ran_mod = b.addModule("ran", .{
        .root_source_file = b.path("zig/ran/root.zig"),
        .target = target,
        .optimize = optimize,
        .pic = true,
    });

    const ran_lib = b.addLibrary(.{
        .name = "srsran_ran_zig",
        .linkage = .static,
        .root_module = ran_mod,
        .use_llvm = true,
    });
    b.installArtifact(ran_lib);

    const ran_test_impl_mod = b.createModule(.{
        .root_source_file = b.path("zig/ran/root.zig"),
        .target = target,
        .optimize = test_optimize,
        .pic = true,
    });
    const ran_test_mod = b.createModule(.{
        .root_source_file = b.path("zig/tests/ran_tests.zig"),
        .target = target,
        .optimize = test_optimize,
        .imports = &.{
            .{ .name = "ran", .module = ran_test_impl_mod },
        },
    });
    const ran_tests = b.addTest(.{
        .name = "ran_zig_tests",
        .root_module = ran_test_mod,
        .use_llvm = true,
    });
    const run_ran_tests = b.addRunArtifact(ran_tests);

    const fapi_mod = b.addModule("fapi", .{
        .root_source_file = b.path("zig/fapi/root.zig"),
        .target = target,
        .optimize = optimize,
        .pic = true,
    });

    const fapi_lib = b.addLibrary(.{
        .name = "srsran_fapi_zig",
        .linkage = .static,
        .root_module = fapi_mod,
        .use_llvm = true,
    });
    b.installArtifact(fapi_lib);

    const fapi_test_impl_mod = b.createModule(.{
        .root_source_file = b.path("zig/fapi/root.zig"),
        .target = target,
        .optimize = test_optimize,
        .pic = true,
    });
    const fapi_test_mod = b.createModule(.{
        .root_source_file = b.path("zig/tests/fapi_tests.zig"),
        .target = target,
        .optimize = test_optimize,
        .imports = &.{
            .{ .name = "fapi", .module = fapi_test_impl_mod },
        },
    });
    const fapi_tests = b.addTest(.{
        .name = "fapi_zig_tests",
        .root_module = fapi_test_mod,
        .use_llvm = true,
    });
    const run_fapi_tests = b.addRunArtifact(fapi_tests);

    const proto_mod = b.addModule("proto", .{
        .root_source_file = b.path("zig/proto/root.zig"),
        .target = target,
        .optimize = optimize,
        .pic = true,
    });

    const proto_lib = b.addLibrary(.{
        .name = "srsran_proto_zig",
        .linkage = .static,
        .root_module = proto_mod,
        .use_llvm = true,
    });
    b.installArtifact(proto_lib);

    const proto_test_impl_mod = b.createModule(.{
        .root_source_file = b.path("zig/proto/root.zig"),
        .target = target,
        .optimize = test_optimize,
        .pic = true,
    });
    const proto_test_mod = b.createModule(.{
        .root_source_file = b.path("zig/tests/proto_tests.zig"),
        .target = target,
        .optimize = test_optimize,
        .imports = &.{
            .{ .name = "proto", .module = proto_test_impl_mod },
        },
    });
    const proto_tests = b.addTest(.{
        .name = "proto_zig_tests",
        .root_module = proto_test_mod,
        .use_llvm = true,
    });
    const run_proto_tests = b.addRunArtifact(proto_tests);

    const up_mod = b.addModule("up", .{
        .root_source_file = b.path("zig/up/root.zig"),
        .target = target,
        .optimize = optimize,
        .pic = true,
    });

    const up_lib = b.addLibrary(.{
        .name = "srsran_up_zig",
        .linkage = .static,
        .root_module = up_mod,
        .use_llvm = true,
    });
    b.installArtifact(up_lib);

    const up_test_impl_mod = b.createModule(.{
        .root_source_file = b.path("zig/up/root.zig"),
        .target = target,
        .optimize = test_optimize,
        .pic = true,
    });
    const up_test_mod = b.createModule(.{
        .root_source_file = b.path("zig/tests/up_tests.zig"),
        .target = target,
        .optimize = test_optimize,
        .imports = &.{
            .{ .name = "up", .module = up_test_impl_mod },
        },
    });
    const up_tests = b.addTest(.{
        .name = "up_zig_tests",
        .root_module = up_test_mod,
        .use_llvm = true,
    });
    const run_up_tests = b.addRunArtifact(up_tests);

    const mac_mod = b.addModule("mac", .{
        .root_source_file = b.path("zig/mac/root.zig"),
        .target = target,
        .optimize = optimize,
        .pic = true,
    });

    const mac_lib = b.addLibrary(.{
        .name = "srsran_mac_zig",
        .linkage = .static,
        .root_module = mac_mod,
        .use_llvm = true,
    });
    b.installArtifact(mac_lib);

    const mac_test_impl_mod = b.createModule(.{
        .root_source_file = b.path("zig/mac/root.zig"),
        .target = target,
        .optimize = test_optimize,
        .pic = true,
    });
    const mac_test_mod = b.createModule(.{
        .root_source_file = b.path("zig/tests/mac_tests.zig"),
        .target = target,
        .optimize = test_optimize,
        .imports = &.{
            .{ .name = "mac", .module = mac_test_impl_mod },
        },
    });
    const mac_tests = b.addTest(.{
        .name = "mac_zig_tests",
        .root_module = mac_test_mod,
        .use_llvm = true,
    });
    const run_mac_tests = b.addRunArtifact(mac_tests);

    const phy_mod = b.addModule("phy", .{
        .root_source_file = b.path("zig/phy/root.zig"),
        .target = target,
        .optimize = optimize,
        .pic = true,
    });

    const phy_lib = b.addLibrary(.{
        .name = "srsran_phy_zig",
        .linkage = .static,
        .root_module = phy_mod,
        .use_llvm = true,
    });
    b.installArtifact(phy_lib);

    const phy_test_impl_mod = b.createModule(.{
        .root_source_file = b.path("zig/phy/root.zig"),
        .target = target,
        .optimize = test_optimize,
        .pic = true,
    });
    const phy_test_mod = b.createModule(.{
        .root_source_file = b.path("zig/tests/phy_tests.zig"),
        .target = target,
        .optimize = test_optimize,
        .imports = &.{
            .{ .name = "phy", .module = phy_test_impl_mod },
        },
    });
    const phy_tests = b.addTest(.{
        .name = "phy_zig_tests",
        .root_module = phy_test_mod,
        .use_llvm = true,
    });
    const run_phy_tests = b.addRunArtifact(phy_tests);

    const ofh_mod = b.addModule("ofh", .{
        .root_source_file = b.path("zig/ofh/root.zig"),
        .target = target,
        .optimize = optimize,
        .pic = true,
    });

    const ofh_lib = b.addLibrary(.{
        .name = "srsran_ofh_zig",
        .linkage = .static,
        .root_module = ofh_mod,
        .use_llvm = true,
    });
    b.installArtifact(ofh_lib);

    const ofh_test_impl_mod = b.createModule(.{
        .root_source_file = b.path("zig/ofh/root.zig"),
        .target = target,
        .optimize = test_optimize,
        .pic = true,
    });
    const ofh_test_mod = b.createModule(.{
        .root_source_file = b.path("zig/tests/ofh_tests.zig"),
        .target = target,
        .optimize = test_optimize,
        .imports = &.{
            .{ .name = "ofh", .module = ofh_test_impl_mod },
        },
    });
    const ofh_tests = b.addTest(.{
        .name = "ofh_zig_tests",
        .root_module = ofh_test_mod,
        .use_llvm = true,
    });
    const run_ofh_tests = b.addRunArtifact(ofh_tests);

    const radio_mod = b.addModule("radio", .{
        .root_source_file = b.path("zig/radio/root.zig"),
        .target = target,
        .optimize = optimize,
        .pic = true,
    });

    const radio_lib = b.addLibrary(.{
        .name = "srsran_radio_zig",
        .linkage = .static,
        .root_module = radio_mod,
        .use_llvm = true,
    });
    b.installArtifact(radio_lib);

    const radio_test_impl_mod = b.createModule(.{
        .root_source_file = b.path("zig/radio/root.zig"),
        .target = target,
        .optimize = test_optimize,
        .pic = true,
    });
    const radio_test_mod = b.createModule(.{
        .root_source_file = b.path("zig/tests/radio_tests.zig"),
        .target = target,
        .optimize = test_optimize,
        .imports = &.{
            .{ .name = "radio", .module = radio_test_impl_mod },
        },
    });
    const radio_tests = b.addTest(.{
        .name = "radio_zig_tests",
        .root_module = radio_test_mod,
        .use_llvm = true,
    });
    const run_radio_tests = b.addRunArtifact(radio_tests);

    const apps_mod = b.addModule("apps", .{
        .root_source_file = b.path("zig/apps/root.zig"),
        .target = target,
        .optimize = optimize,
        .pic = true,
        .link_libc = true,
    });

    const apps_lib = b.addLibrary(.{
        .name = "srsran_apps_zig",
        .linkage = .static,
        .root_module = apps_mod,
        .use_llvm = true,
    });
    b.installArtifact(apps_lib);

    const apps_test_impl_mod = b.createModule(.{
        .root_source_file = b.path("zig/apps/root.zig"),
        .target = target,
        .optimize = test_optimize,
        .pic = true,
        .link_libc = true,
    });
    const apps_test_mod = b.createModule(.{
        .root_source_file = b.path("zig/tests/apps_tests.zig"),
        .target = target,
        .optimize = test_optimize,
        .imports = &.{
            .{ .name = "apps", .module = apps_test_impl_mod },
        },
    });
    const apps_tests = b.addTest(.{
        .name = "apps_zig_tests",
        .root_module = apps_test_mod,
        .use_llvm = true,
    });
    const run_apps_tests = b.addRunArtifact(apps_tests);

    const fmt_cmd = b.addSystemCommand(&.{ "zig", "fmt", "--check", "build.zig", "zig" });
    fmt_cmd.setCwd(b.path("."));

    const mkdir_out = b.addSystemCommand(&.{ "mkdir", "-p", "zig-out/bin" });
    mkdir_out.setCwd(b.path("."));

    const cpp_smoke_compile = b.addSystemCommand(&.{
        "g++",
        "-std=c++17",
        "-Wall",
        "-Wextra",
        "-Werror",
        "-Wl,-z,noexecstack",
        "-I",
    });
    cpp_smoke_compile.addDirectoryArg(b.path("include"));
    cpp_smoke_compile.addFileArg(b.path("zig/tests/cpp_srsvec_zig_smoke.cpp"));
    cpp_smoke_compile.addArtifactArg(srsvec_lib);
    cpp_smoke_compile.addArgs(&.{ "-o", "zig-out/bin/srsvec_zig_smoke" });
    cpp_smoke_compile.setCwd(b.path("."));
    cpp_smoke_compile.step.dependOn(&mkdir_out.step);

    const cpp_smoke_run = b.addSystemCommand(&.{"zig-out/bin/srsvec_zig_smoke"});
    cpp_smoke_run.setCwd(b.path("."));
    cpp_smoke_run.step.dependOn(&cpp_smoke_compile.step);

    const test_step = b.step("test", "Run Zig, C++ ABI smoke, and CMake srsvec tests");
    test_step.dependOn(&fmt_cmd.step);
    test_step.dependOn(&run_srsvec_tests.step);
    test_step.dependOn(&run_support_tests.step);
    test_step.dependOn(&run_srslog_tests.step);
    test_step.dependOn(&run_pcap_tests.step);
    test_step.dependOn(&run_config_tests.step);
    test_step.dependOn(&run_ran_tests.step);
    test_step.dependOn(&run_fapi_tests.step);
    test_step.dependOn(&run_proto_tests.step);
    test_step.dependOn(&run_up_tests.step);
    test_step.dependOn(&run_mac_tests.step);
    test_step.dependOn(&run_phy_tests.step);
    test_step.dependOn(&run_ofh_tests.step);
    test_step.dependOn(&run_radio_tests.step);
    test_step.dependOn(&run_apps_tests.step);
    test_step.dependOn(&cpp_smoke_run.step);

    const test_fast_step = b.step("test-fast", "Run Zig tests and C++ ABI smoke without CMake reconfiguration");
    test_fast_step.dependOn(&fmt_cmd.step);
    test_fast_step.dependOn(&run_srsvec_tests.step);
    test_fast_step.dependOn(&run_support_tests.step);
    test_fast_step.dependOn(&run_srslog_tests.step);
    test_fast_step.dependOn(&run_pcap_tests.step);
    test_fast_step.dependOn(&run_config_tests.step);
    test_fast_step.dependOn(&run_ran_tests.step);
    test_fast_step.dependOn(&run_fapi_tests.step);
    test_fast_step.dependOn(&run_proto_tests.step);
    test_fast_step.dependOn(&run_up_tests.step);
    test_fast_step.dependOn(&run_mac_tests.step);
    test_fast_step.dependOn(&run_phy_tests.step);
    test_fast_step.dependOn(&run_ofh_tests.step);
    test_fast_step.dependOn(&run_radio_tests.step);
    test_fast_step.dependOn(&run_apps_tests.step);
    test_fast_step.dependOn(&cpp_smoke_run.step);

    const test_cpp_step = b.step("test-cpp", "Run the existing C++ srsvec test against the Zig implementation");

    if (enable_cmake) {
        const cmake_configure = b.addSystemCommand(&.{
            "cmake",
            "-S",
            ".",
            "-B",
            "build-zig/cmake",
            "-DCMAKE_BUILD_TYPE=Release",
            "-DBUILD_TESTING=OFF",
            "-DENABLE_ZIG_SRSVEC=ON",
        });
        cmake_configure.addArtifactArg2(srsvec_lib, .{
            .prefix = "-DSRSRAN_ZIG_SRSVEC_LIB=",
            .make_absolute = true,
        });
        cmake_configure.addArtifactArg2(support_lib, .{
            .prefix = "-DSRSRAN_ZIG_SUPPORT_LIB=",
            .make_absolute = true,
        });
        cmake_configure.addArtifactArg2(srslog_lib, .{
            .prefix = "-DSRSRAN_ZIG_SRSLOG_LIB=",
            .make_absolute = true,
        });
        cmake_configure.addArtifactArg2(pcap_lib, .{
            .prefix = "-DSRSRAN_ZIG_PCAP_LIB=",
            .make_absolute = true,
        });
        cmake_configure.addArtifactArg2(config_lib, .{
            .prefix = "-DSRSRAN_ZIG_CONFIG_LIB=",
            .make_absolute = true,
        });
        cmake_configure.addArtifactArg2(ran_lib, .{
            .prefix = "-DSRSRAN_ZIG_RAN_LIB=",
            .make_absolute = true,
        });
        cmake_configure.addArtifactArg2(fapi_lib, .{
            .prefix = "-DSRSRAN_ZIG_FAPI_LIB=",
            .make_absolute = true,
        });
        cmake_configure.addArtifactArg2(proto_lib, .{
            .prefix = "-DSRSRAN_ZIG_PROTO_LIB=",
            .make_absolute = true,
        });
        cmake_configure.addArtifactArg2(up_lib, .{
            .prefix = "-DSRSRAN_ZIG_UP_LIB=",
            .make_absolute = true,
        });
        cmake_configure.addArtifactArg2(mac_lib, .{
            .prefix = "-DSRSRAN_ZIG_MAC_LIB=",
            .make_absolute = true,
        });
        cmake_configure.addArtifactArg2(phy_lib, .{
            .prefix = "-DSRSRAN_ZIG_PHY_LIB=",
            .make_absolute = true,
        });
        cmake_configure.addArtifactArg2(ofh_lib, .{
            .prefix = "-DSRSRAN_ZIG_OFH_LIB=",
            .make_absolute = true,
        });
        cmake_configure.addArtifactArg2(radio_lib, .{
            .prefix = "-DSRSRAN_ZIG_RADIO_LIB=",
            .make_absolute = true,
        });
        cmake_configure.addArtifactArg2(apps_lib, .{
            .prefix = "-DSRSRAN_ZIG_APPS_LIB=",
            .make_absolute = true,
        });
        cmake_configure.addArgs(&.{ "-DENABLE_ZIG_SUPPORT=ON", "-DENABLE_ZIG_SRSLOG=ON", "-DENABLE_ZIG_PCAP=ON", "-DENABLE_ZIG_CONFIG=ON", "-DENABLE_ZIG_RAN=ON", "-DENABLE_ZIG_FAPI=ON", "-DENABLE_ZIG_PROTO=ON", "-DENABLE_ZIG_UP=ON", "-DENABLE_ZIG_MAC=ON", "-DENABLE_ZIG_PHY=ON", "-DENABLE_ZIG_OFH=ON", "-DENABLE_ZIG_RADIO=ON", "-DENABLE_ZIG_APPS=ON" });
        cmake_configure.setCwd(b.path("."));

        const cmake_build = b.addSystemCommand(&.{
            "cmake",
            "--build",
            "build-zig/cmake",
            "--target",
            "gnb",
            "--parallel",
            "8",
        });
        cmake_build.setCwd(b.path("."));
        cmake_build.step.dependOn(&cmake_configure.step);

        const gnb_step = b.step("gnb", "Build the existing C++ gNB via CMake");
        gnb_step.dependOn(&cmake_build.step);
        b.getInstallStep().dependOn(&cmake_build.step);

        const cmake_test_configure = b.addSystemCommand(&.{
            "cmake",
            "-S",
            ".",
            "-B",
            "build-zig/cmake-test",
            "-DCMAKE_BUILD_TYPE=Release",
            "-DBUILD_TESTING=ON",
            "-DENABLE_ZIG_SRSVEC=ON",
        });
        cmake_test_configure.addArtifactArg2(srsvec_lib, .{
            .prefix = "-DSRSRAN_ZIG_SRSVEC_LIB=",
            .make_absolute = true,
        });
        cmake_test_configure.addArtifactArg2(support_lib, .{
            .prefix = "-DSRSRAN_ZIG_SUPPORT_LIB=",
            .make_absolute = true,
        });
        cmake_test_configure.addArtifactArg2(srslog_lib, .{
            .prefix = "-DSRSRAN_ZIG_SRSLOG_LIB=",
            .make_absolute = true,
        });
        cmake_test_configure.addArtifactArg2(pcap_lib, .{
            .prefix = "-DSRSRAN_ZIG_PCAP_LIB=",
            .make_absolute = true,
        });
        cmake_test_configure.addArtifactArg2(config_lib, .{
            .prefix = "-DSRSRAN_ZIG_CONFIG_LIB=",
            .make_absolute = true,
        });
        cmake_test_configure.addArtifactArg2(ran_lib, .{
            .prefix = "-DSRSRAN_ZIG_RAN_LIB=",
            .make_absolute = true,
        });
        cmake_test_configure.addArtifactArg2(fapi_lib, .{
            .prefix = "-DSRSRAN_ZIG_FAPI_LIB=",
            .make_absolute = true,
        });
        cmake_test_configure.addArtifactArg2(proto_lib, .{
            .prefix = "-DSRSRAN_ZIG_PROTO_LIB=",
            .make_absolute = true,
        });
        cmake_test_configure.addArtifactArg2(up_lib, .{
            .prefix = "-DSRSRAN_ZIG_UP_LIB=",
            .make_absolute = true,
        });
        cmake_test_configure.addArtifactArg2(mac_lib, .{
            .prefix = "-DSRSRAN_ZIG_MAC_LIB=",
            .make_absolute = true,
        });
        cmake_test_configure.addArtifactArg2(phy_lib, .{
            .prefix = "-DSRSRAN_ZIG_PHY_LIB=",
            .make_absolute = true,
        });
        cmake_test_configure.addArtifactArg2(ofh_lib, .{
            .prefix = "-DSRSRAN_ZIG_OFH_LIB=",
            .make_absolute = true,
        });
        cmake_test_configure.addArtifactArg2(radio_lib, .{
            .prefix = "-DSRSRAN_ZIG_RADIO_LIB=",
            .make_absolute = true,
        });
        cmake_test_configure.addArtifactArg2(apps_lib, .{
            .prefix = "-DSRSRAN_ZIG_APPS_LIB=",
            .make_absolute = true,
        });
        cmake_test_configure.addArgs(&.{ "-DENABLE_ZIG_SUPPORT=ON", "-DENABLE_ZIG_SRSLOG=ON", "-DENABLE_ZIG_PCAP=ON", "-DENABLE_ZIG_CONFIG=ON", "-DENABLE_ZIG_RAN=ON", "-DENABLE_ZIG_FAPI=ON", "-DENABLE_ZIG_PROTO=ON", "-DENABLE_ZIG_UP=ON", "-DENABLE_ZIG_MAC=ON", "-DENABLE_ZIG_PHY=ON", "-DENABLE_ZIG_OFH=ON", "-DENABLE_ZIG_RADIO=ON", "-DENABLE_ZIG_APPS=ON" });
        cmake_test_configure.setCwd(b.path("."));

        const cmake_test_build = b.addSystemCommand(&.{
            "cmake",
            "--build",
            "build-zig/cmake-test",
            "--target",
            "srsvec_add_test",
            "srsvec_subtract_test",
            "srsvec_accumulate_test",
            "srsvec_clipping_test",
            "srsvec_compare_test",
            "srsvec_division_test",
            "srsvec_modulus_square_test",
            "srsvec_unwrap_test",
            "srsvec_prod_test",
            "srsvec_sc_prod_test",
            "srsvec_dot_prod_test",
            "srsvec_convolution_test",
            "srsvec_convert_test",
            "srsvec_bit_test",
            "srsvec_binary_test",
            "srsvec_fill_mean_test",
            "srsvec_circ_equal_test",
            "timer_test",
            "function_signature_test",
            "async_event_test",
            "async_task_test",
            "async_exec_test",
            "async_queue_test",
            "fifo_async_task_scheduler_test",
            "unique_thread_test",
            "stats_test",
            "bit_encoding_test",
            "async_event_observer_test",
            "memory_block_list_test",
            "ring_buffer_pool_test",
            "object_pool_test",
            "fixed_size_memory_pool_test",
            "units_test",
            "backtrace_test",
            "validator_helpers_test",
            "event_tracer_test",
            "complex_normal_random_test",
            "transform_optional_test",
            "resource_usage_test",
            "math_test",
            "task_worker_test",
            "format_optional_test",
            "network_test",
            "rate_limiting_test",
            "synchronization_test",
            "srslog_test",
            "log_channel_test",
            "log_backend_test",
            "logger_test",
            "any_test",
            "file_sink_test",
            "syslog_sink_test",
            "file_utils_test",
            "tracer_test",
            "text_formatter_test",
            "json_formatter_test",
            "context_test",
            "pcap_mac_test",
            "pcap_rlc_test",
            "pcap_ngap_test",
            "tbs_calculator_test",
            "pdsch_mcs_table_test",
            "ulsch_info_test",
            "dci_packing_test",
            "band_helper_test",
            "ssb_gscn_test",
            "ssb_mapping_test",
            "test_ssb_coreset0_freq_pos_generator",
            "resource_allocation_frequency_test",
            "prach_frequency_mapping_test",
            "prach_cyclic_shifts_test",
            "pusch_mcs_table_test",
            "pucch_info_test",
            "pdcch_candidates_common",
            "pdcch_candidates_ue",
            "dl_ssb_pdu_validator_test",
            "dl_prs_pdu_validator_test",
            "fapi_to_phy_fastpath_translator_test",
            "mac_to_fapi_fastpath_translator_test",
            "slot_indication_validator_test",
            "--parallel",
            "8",
        });
        cmake_test_build.setCwd(b.path("."));
        cmake_test_build.step.dependOn(&cmake_test_configure.step);

        const cpp_srsvec_test_run = b.addSystemCommand(&.{
            "ctest",
            "--test-dir",
            "build-zig/cmake-test",
            "-R",
            "^(srsvec_(add|subtract|accumulate|clipping|compare|division|modulus_square|unwrap|prod|sc_prod|dot_prod|convolution|convert|bit|binary|fill_mean|circ_equal)_test|timer_test|function_signature_test|async_event_test|async_task_test|async_exec_test|async_queue_test|fifo_async_task_scheduler_test|unique_thread_test|stats_test|bit_encoding_test|async_event_observer_test|memory_block_list_test|ring_buffer_pool_test|object_pool_test|fixed_size_memory_pool_test|units_test|backtrace_test|validator_helpers_test|event_tracer_test|complex_normal_random_test|transform_optional_test|resource_usage_test|math_test|task_worker_test|format_optional_test|network_test|rate_limiting_test|synchronization_test|srslog_test|log_channel_test|log_backend_test|logger_test|any_test|file_sink_test|file_utils_test|tracer_test|text_formatter_test|json_formatter_test|context_test|pcap_(mac|rlc|ngap)_test\\..*|tbs_calculator_test|pdsch_mcs_table_test|ulsch_info_test|dci_packing_test|band_helper_test|ssb_gscn_test|ssb_mapping_test|test_ssb_coreset0_freq_pos_generator|resource_allocation_frequency_test|prach_frequency_mapping_test|prach_cyclic_shifts_test|pusch_mcs_table_test|pucch_info_test|pdcch_candidates_common|pdcch_candidates_ue|.*validate_ssb_pdu_field.*|.*validate_ssb_pdu\\..*|.*validate_slot_indication.*|.*validate_prs_pdu.*|fapi_to_phy_fastpath_translator_test|mac_to_fapi_fastpath_translator_test)$",
            "--output-on-failure",
        });
        cpp_srsvec_test_run.setCwd(b.path("."));
        cpp_srsvec_test_run.step.dependOn(&cmake_test_build.step);

        test_cpp_step.dependOn(&cpp_srsvec_test_run.step);
        test_step.dependOn(&cpp_srsvec_test_run.step);
    }
}

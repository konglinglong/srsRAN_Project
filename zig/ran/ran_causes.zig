// Copyright 2021-2026 Software Radio Systems Limited
// SPDX-License-Identifier: AGPL-3.0-or-later
// M11 P0 domain module; declarations are re-exported by root.zig.

const std = @import("std");
const tbs_impl = @import("tbs");
const root = @import("root.zig");

pub const e1ap_to_ngap_cause_radio_network = [_]u8{ 0, 0, 0, 0, 25, 0, 0, 34, 30, 30, 37, 38, 28, 26, 29, 0, 0, 0, 23, 0, 0, 0, 0, 42, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 };
pub const e1ap_to_ngap_cause_transport = [_]u8{ 0, 1, 1 };
pub const e1ap_to_ngap_cause_misc = [_]u8{ 0, 1, 2, 3, 5 };

/// Converts E1AP cause kind/value to NGAP cause kind/value.
/// Input kind: 0 radio network, 1 transport, 2 protocol, 3 misc.
/// Output kind: 0 NGAP radio network, 1 NGAP transport, 3 NGAP protocol, 4 NGAP misc.
/// Returns 0 on success, 1 invalid kind/value.
pub export fn srsran_ran_zig_e1ap_to_ngap_cause(
    e1ap_kind: u8,
    value: u8,
    out_kind_opt: ?*u8,
    out_value_opt: ?*u8,
) callconv(.c) c_int {
    const out_kind = out_kind_opt orelse return 1;
    const out_value = out_value_opt orelse return 1;
    switch (e1ap_kind) {
        0 => {
            if (value >= e1ap_to_ngap_cause_radio_network.len) return 1;
            out_kind.* = 0;
            out_value.* = e1ap_to_ngap_cause_radio_network[value];
        },
        1 => {
            if (value >= e1ap_to_ngap_cause_transport.len) return 1;
            out_kind.* = 1;
            out_value.* = e1ap_to_ngap_cause_transport[value];
        },
        2 => {
            out_kind.* = 3;
            out_value.* = value;
        },
        3 => {
            if (value >= e1ap_to_ngap_cause_misc.len) return 1;
            out_kind.* = 4;
            out_value.* = e1ap_to_ngap_cause_misc[value];
        },
        else => return 1,
    }
    return 0;
}

pub const f1ap_to_ngap_cause_radio_network = [_]u8{ 0, 21, 0, 0, 0, 25, 0, 0, 13, 0, 0, 11, 21, 0, 42, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 };
pub const f1ap_to_ngap_cause_transport = [_]u8{ 0, 1, 1, 1 };
pub const f1ap_to_ngap_cause_misc = [_]u8{ 0, 1, 2, 3, 5 };
pub const f1ap_to_nrppa_cause_protocol = [_]u8{ 0, 1, 2, 3, 4, 6, 5 };

/// Converts F1AP cause kind/value to NGAP cause kind/value.
/// Input kind: 0 radio network, 1 transport, 2 protocol, 3 misc.
/// Output kind: 0 NGAP radio network, 1 NGAP transport, 3 NGAP protocol, 4 NGAP misc.
/// Returns 0 on success, 1 invalid kind/value.
pub export fn srsran_ran_zig_f1ap_to_ngap_cause(
    f1ap_kind: u8,
    value: u8,
    out_kind_opt: ?*u8,
    out_value_opt: ?*u8,
) callconv(.c) c_int {
    const out_kind = out_kind_opt orelse return 1;
    const out_value = out_value_opt orelse return 1;
    switch (f1ap_kind) {
        0 => {
            if (value >= f1ap_to_ngap_cause_radio_network.len) return 1;
            out_kind.* = 0;
            out_value.* = f1ap_to_ngap_cause_radio_network[value];
        },
        1 => {
            if (value >= f1ap_to_ngap_cause_transport.len) return 1;
            out_kind.* = 1;
            out_value.* = f1ap_to_ngap_cause_transport[value];
        },
        2 => {
            out_kind.* = 3;
            out_value.* = value;
        },
        3 => {
            if (value >= f1ap_to_ngap_cause_misc.len) return 1;
            out_kind.* = 4;
            out_value.* = f1ap_to_ngap_cause_misc[value];
        },
        else => return 1,
    }
    return 0;
}

/// Converts F1AP cause kind/value to NRPPa cause kind/value.
/// Input kind: 0 radio network, 1 transport, 2 protocol, 3 misc.
/// Output kind: 0 NRPPa radio network, 1 NRPPa protocol, 2 NRPPa misc.
/// Returns 0 on success, 1 invalid kind/value.
pub export fn srsran_ran_zig_f1ap_to_nrppa_cause(
    f1ap_kind: u8,
    value: u8,
    out_kind_opt: ?*u8,
    out_value_opt: ?*u8,
) callconv(.c) c_int {
    const out_kind = out_kind_opt orelse return 1;
    const out_value = out_value_opt orelse return 1;
    switch (f1ap_kind) {
        0 => {
            out_kind.* = 0;
            out_value.* = 0;
        },
        1 => {
            out_kind.* = 2;
            out_value.* = 0;
        },
        2 => {
            if (value >= f1ap_to_nrppa_cause_protocol.len) return 1;
            out_kind.* = 1;
            out_value.* = f1ap_to_nrppa_cause_protocol[value];
        },
        3 => {
            out_kind.* = 2;
            out_value.* = 0;
        },
        else => return 1,
    }
    return 0;
}

pub const ngap_to_f1ap_cause_radio_network = [_]u8{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 };
pub const ngap_to_f1ap_cause_transport = [_]u8{ 1, 0 };
pub const ngap_to_f1ap_cause_misc = [_]u8{ 4, 4, 4, 4, 4, 4 };
pub const ngap_to_e1ap_cause_radio_network = [_]u8{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 };
pub const ngap_to_e1ap_cause_transport = [_]u8{ 1, 0 };
pub const ngap_to_e1ap_cause_misc = [_]u8{ 4, 4, 4, 4, 4, 4 };

pub fn ngapToXapCause(
    ngap_kind: u8,
    value: u8,
    normal_release_value: u8,
    radio_network_table: []const u8,
    transport_table: []const u8,
    misc_table: []const u8,
    out_kind: *u8,
    out_value: *u8,
) c_int {
    switch (ngap_kind) {
        0 => {
            if (value >= radio_network_table.len) return 1;
            out_kind.* = 0;
            out_value.* = radio_network_table[value];
        },
        1 => {
            if (value >= transport_table.len) return 1;
            out_kind.* = 1;
            out_value.* = transport_table[value];
        },
        2 => {
            switch (value) {
                0 => {
                    out_kind.* = 0;
                    out_value.* = normal_release_value;
                },
                1 => {
                    out_kind.* = 0;
                    out_value.* = 0;
                },
                2 => {
                    out_kind.* = 0;
                    out_value.* = normal_release_value;
                },
                3 => {
                    out_kind.* = 0;
                    out_value.* = 0;
                },
                else => return 1,
            }
        },
        3 => {
            out_kind.* = 2;
            out_value.* = value;
        },
        4 => {
            if (value >= misc_table.len) return 1;
            out_kind.* = 3;
            out_value.* = misc_table[value];
        },
        else => return 1,
    }
    return 0;
}

/// Converts NGAP cause kind/value to F1AP cause kind/value.
/// Input kind: 0 radio network, 1 transport, 2 NAS, 3 protocol, 4 misc.
/// Output kind: 0 F1AP radio network, 1 F1AP transport, 2 F1AP protocol, 3 F1AP misc.
pub export fn srsran_ran_zig_ngap_to_f1ap_cause(
    ngap_kind: u8,
    value: u8,
    out_kind_opt: ?*u8,
    out_value_opt: ?*u8,
) callconv(.c) c_int {
    const out_kind = out_kind_opt orelse return 1;
    const out_value = out_value_opt orelse return 1;
    return ngapToXapCause(
        ngap_kind,
        value,
        10,
        &ngap_to_f1ap_cause_radio_network,
        &ngap_to_f1ap_cause_transport,
        &ngap_to_f1ap_cause_misc,
        out_kind,
        out_value,
    );
}

/// Converts NGAP cause kind/value to E1AP cause kind/value.
pub export fn srsran_ran_zig_ngap_to_e1ap_cause(
    ngap_kind: u8,
    value: u8,
    out_kind_opt: ?*u8,
    out_value_opt: ?*u8,
) callconv(.c) c_int {
    const out_kind = out_kind_opt orelse return 1;
    const out_value = out_value_opt orelse return 1;
    return ngapToXapCause(
        ngap_kind,
        value,
        20,
        &ngap_to_e1ap_cause_radio_network,
        &ngap_to_e1ap_cause_transport,
        &ngap_to_e1ap_cause_misc,
        out_kind,
        out_value,
    );
}

const std = @import("std");
const proto = @import("proto");

fn hexTo32(hex: *const [64]u8) [32]u8 {
    var out: [32]u8 = undefined;
    _ = std.fmt.hexToBytes(&out, hex) catch unreachable;
    return out;
}

test "M6 security algorithm selection and NIA0 rejection" {
    const supp_int = [_]u8{ 1, 1, 1 };
    const supp_enc = [_]u8{ 1, 1, 1 };
    const pref_int = [_]u8{ 2, 1, 3, 0 };
    const pref_enc = [_]u8{ 2, 0, 1, 3 };
    var integ: u32 = 0;
    var ciph: u32 = 0;
    try std.testing.expectEqual(@as(c_int, 0), proto.srsran_proto_zig_security_select_algorithms(&supp_int, &supp_enc, &pref_int, &pref_enc, &integ, &ciph));
    try std.testing.expectEqual(@as(u32, 2), integ);
    try std.testing.expectEqual(@as(u32, 2), ciph);

    const pref_int_nia0 = [_]u8{ 0, 1, 3, 2 };
    try std.testing.expectEqual(@as(c_int, 1), proto.srsran_proto_zig_security_select_algorithms(&supp_int, &supp_enc, &pref_int_nia0, &pref_enc, &integ, &ciph));
}

test "M6 security KDF, key generation and truncation" {
    const k_gnb = hexTo32("45cbc3f8a81193fd5c5229300d59edf812e998a115ec4e0ce903ba89367e2628");
    const expect_rrc_enc = hexTo32("52a995dff89bc294bd89ffb137a29f2466a09e992386c8d1df7892964c6fb522");
    const expect_rrc_int = hexTo32("534208f43b924efb677d95f93dbcbcb05c2cc2fda0f318a1e0ce35b9db5e80a5");
    const expect_up_enc = hexTo32("7ce20670bbbcc5904087c0d42653c540152052d3dfbc3f05869b7f920095be68");
    const expect_up_int = hexTo32("1ac74475a60bea4b4002a0439b722361d0deb4584095599e5806eae4f67656d8");
    var rrc_enc: [32]u8 = undefined;
    var rrc_int: [32]u8 = undefined;
    var up_enc: [32]u8 = undefined;
    var up_int: [32]u8 = undefined;
    try std.testing.expectEqual(@as(c_int, 0), proto.srsran_proto_zig_security_generate_k_rrc(&rrc_enc, &rrc_int, &k_gnb, 2, 0));
    try std.testing.expectEqualSlices(u8, &expect_rrc_enc, &rrc_enc);
    try std.testing.expectEqualSlices(u8, &expect_rrc_int, &rrc_int);
    try std.testing.expectEqual(@as(c_int, 0), proto.srsran_proto_zig_security_generate_k_up(&up_enc, &up_int, &k_gnb, 2, 0));
    try std.testing.expectEqualSlices(u8, &expect_up_enc, &up_enc);
    try std.testing.expectEqualSlices(u8, &expect_up_int, &up_int);

    const k_in = hexTo32("c4c7bc798ab94e3d354cd6608e79aa92f5569df46519507850051e36f018ca5f");
    const expect_star = hexTo32("82fe5b109099321225a953633c4fec579051652b77f472b33840127bdfa7a655");
    var star: [32]u8 = undefined;
    try std.testing.expectEqual(@as(c_int, 0), proto.srsran_proto_zig_security_generate_k_ng_ran_star(&star, &k_in, 32, 561));
    try std.testing.expectEqualSlices(u8, &expect_star, &star);

    const k_256 = hexTo32("d46259077dd393da0b503ac713c38f57c05623c8a37b346aa4e041a08ea62a07");
    const expect_128 = [_]u8{ 0xc0, 0x56, 0x23, 0xc8, 0xa3, 0x7b, 0x34, 0x6a, 0xa4, 0xe0, 0x41, 0xa0, 0x8e, 0xa6, 0x2a, 0x07 };
    var out_128: [16]u8 = undefined;
    proto.srsran_proto_zig_security_truncate_key(&out_128, &k_256);
    try std.testing.expectEqualSlices(u8, &expect_128, &out_128);
}

test "M6 security nonce, preamble and tail byte helpers" {
    var nonce: [16]u8 = undefined;
    proto.srsran_proto_zig_security_nea2_nonce(&nonce, 0x398a59b4, 0x15, 1);
    try std.testing.expectEqual(@as(u8, 0x39), nonce[0]);
    try std.testing.expectEqual(@as(u8, 0xb4), nonce[3]);
    try std.testing.expectEqual(@as(u8, (0x15 << 3) | 4), nonce[4]);
    try std.testing.expectEqual(@as(u8, 0), nonce[5]);
    var preamble: [8]u8 = undefined;
    proto.srsran_proto_zig_security_nia2_preamble(&preamble, 0x398a59b4, 0x15, 1);
    try std.testing.expectEqual(@as(u8, 0x39), preamble[0]);
    try std.testing.expectEqual(@as(u8, (0x15 << 3) | 4), preamble[4]);
    var tail: u8 = 0xff;
    proto.srsran_proto_zig_security_zero_tail_byte(&tail, 5);
    try std.testing.expectEqual(@as(u8, 0xf8), tail);
}

test "M6 NGAP PDU session validation rules" {
    const asn1_psis = [_]u32{ 1, 1, 2 };
    const items = [_]proto.NgapSetupItem{
        .{ .pdu_session_id = 1, .is_ipv4v6 = 0, .has_non_gbr_qos_flow = 0 },
        .{ .pdu_session_id = 2, .is_ipv4v6 = 1, .has_non_gbr_qos_flow = 0 },
        .{ .pdu_session_id = 3, .is_ipv4v6 = 0, .has_non_gbr_qos_flow = 1 },
    };
    var failures: [8]proto.NgapFailure = undefined;
    const n = proto.srsran_proto_zig_ngap_validate_setup_items(&asn1_psis, asn1_psis.len, &items, items.len, 0, &failures, failures.len);
    try std.testing.expectEqual(@as(usize, 3), n);
    try std.testing.expectEqual(@as(u32, 1), failures[0].pdu_session_id);
    try std.testing.expectEqual(@as(u32, 1), failures[0].cause_code);
    try std.testing.expectEqual(@as(u32, 2), failures[1].pdu_session_id);
    try std.testing.expectEqual(@as(u32, 2), failures[1].cause_code);
    try std.testing.expectEqual(@as(u32, 3), failures[2].pdu_session_id);
    try std.testing.expectEqual(@as(u32, 3), failures[2].cause_code);

    const dup_psis = [_]u32{ 5, 6, 5, 5, 6 };
    var dups: [4]u32 = undefined;
    try std.testing.expectEqual(@as(usize, 2), proto.srsran_proto_zig_ngap_find_duplicate_psis(&dup_psis, dup_psis.len, &dups, dups.len));
    try std.testing.expectEqual(@as(u32, 5), dups[0]);
    try std.testing.expectEqual(@as(u32, 6), dups[1]);
}

test "M6 protocol/control-plane core helpers" {
    var ids: proto.ErrorIndicationIds = undefined;
    proto.srsran_proto_zig_normalize_error_indication_ids(7, 1, 42, 0, 99, &ids);
    try std.testing.expectEqual(@as(u32, 7), ids.transaction_id);
    try std.testing.expectEqual(@as(u32, 1), ids.has_peer_id);
    try std.testing.expectEqual(@as(u32, 42), ids.peer_id);
    try std.testing.expectEqual(@as(u32, 0), ids.has_local_id);
    try std.testing.expectEqual(@as(u32, 0), ids.local_id);

    try std.testing.expectEqualStrings("SUM_LABEL", std.mem.span(proto.srsran_proto_zig_e2sm_kpm_label_str(0x1000)));
    try std.testing.expectEqualStrings("UE_LEVEL", std.mem.span(proto.srsran_proto_zig_e2sm_kpm_scope_str(0x02)));
    try std.testing.expectEqual(@as(u32, 0x10000000), proto.srsran_proto_zig_e2sm_kpm_label_from_presence(0));
    try std.testing.expectEqual(@as(u32, 0x00001000), proto.srsran_proto_zig_e2sm_kpm_label_from_presence(0b10));

    try std.testing.expectEqual(@as(c_int, 1), proto.srsran_proto_zig_rrc_validate_meas_quant_offset(0, 1, 0));
    try std.testing.expectEqual(@as(c_int, 0), proto.srsran_proto_zig_rrc_validate_meas_quant_offset(0, 0, 0));
    var region: u32 = 0;
    var set_id: u32 = 0;
    var ptr: u32 = 0;
    proto.srsran_proto_zig_rrc_amf_identifier_from_uint24(0xab1234, &region, &set_id, &ptr);
    try std.testing.expectEqual(@as(u32, 0xab), region);
    try std.testing.expectEqual(@as(u32, 0x48), set_id);
    try std.testing.expectEqual(@as(u32, 0x34), ptr);
    try std.testing.expectEqual(@as(u64, (0x155 << 39) | 0x123456789), proto.srsran_proto_zig_rrc_combine_tmsi_parts(0x123456789, 0x155));

    const ctx_drbs = [_]u32{ 1, 2 };
    const cfg_drbs = [_]u32{3};
    const new_drbs = [_]u32{4};
    try std.testing.expectEqual(@as(u32, 5), proto.srsran_proto_zig_allocate_drb_id(29, &ctx_drbs, ctx_drbs.len, &cfg_drbs, cfg_drbs.len, &new_drbs, new_drbs.len, 0));
    try std.testing.expectEqual(@as(u32, 6), proto.srsran_proto_zig_allocate_drb_id(29, &ctx_drbs, ctx_drbs.len, &cfg_drbs, cfg_drbs.len, &new_drbs, new_drbs.len, 1 << 4));
    try std.testing.expectEqual(@as(u32, 5), proto.srsran_proto_zig_allocate_drb_id(4, &ctx_drbs, ctx_drbs.len, &cfg_drbs, cfg_drbs.len, &new_drbs, new_drbs.len, 0));
    var dirty_idx: u32 = 0;
    try std.testing.expectEqual(@as(c_int, 0), proto.srsran_proto_zig_get_dirty_drb_index(5, &dirty_idx));
    try std.testing.expectEqual(@as(u32, 4), dirty_idx);
    try std.testing.expectEqual(@as(c_int, -1), proto.srsran_proto_zig_get_dirty_drb_index(0, &dirty_idx));

    try std.testing.expectEqual(@as(c_int, 1), proto.srsran_proto_zig_serving_cell_meas_complete(1, 1, 1, 1, 1, 0));
    try std.testing.expectEqual(@as(c_int, 0), proto.srsran_proto_zig_serving_cell_meas_complete(1, 0, 1, 1, 1, 0));
    try std.testing.expectEqual(@as(c_int, 0), proto.srsran_proto_zig_serving_cell_meas_complete(1, 1, 1, 1, 1, 5));
    var rr: u32 = 0;
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_next_round_robin_index(&rr, 2));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_next_round_robin_index(&rr, 2));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_next_round_robin_index(&rr, 2));
    try std.testing.expectEqual(@as(c_int, 1), proto.srsran_proto_zig_security_result_required(0, 1));
    try std.testing.expectEqual(@as(c_int, 0), proto.srsran_proto_zig_security_result_required(2, 2));
}

test "M6 protocol procedure retry and outcome decisions" {
    var d: proto.RetryDecision = undefined;
    proto.srsran_proto_zig_ng_setup_retry_decision(0, 0, 1, 4, 4, 1, 10, 0, 3, &d);
    try std.testing.expectEqual(@as(u32, 0), d.retry_required);
    try std.testing.expectEqual(@as(u32, 3), d.reason);

    proto.srsran_proto_zig_ng_setup_retry_decision(0, 0, 1, 0, 1, 1, 7, 0, 3, &d);
    try std.testing.expectEqual(@as(u32, 1), d.retry_required);
    try std.testing.expectEqual(@as(u32, 1), d.retry_no);
    try std.testing.expectEqual(@as(u32, 7), d.time_to_wait_sec);

    try std.testing.expectEqual(@as(c_int, 1), proto.srsran_proto_zig_protocol_outcome_valid(1, 5, 5, 6));
    try std.testing.expectEqual(@as(c_int, 0), proto.srsran_proto_zig_protocol_outcome_valid(0, 5, 5, 6));

    proto.srsran_proto_zig_setup_retry_decision(0, 0, 9, 5, 9, 1, 4, 1, 3, &d);
    try std.testing.expectEqual(@as(u32, 1), d.retry_required);
    try std.testing.expectEqual(@as(u32, 2), d.retry_no);
    try std.testing.expectEqual(@as(u32, 4), d.time_to_wait_sec);

    proto.srsran_proto_zig_e2_setup_retry_decision(0, 0, 1, 2, 0, 2, &d);
    try std.testing.expectEqual(@as(u32, 1), d.retry_required);
    try std.testing.expectEqual(@as(u32, 1), d.retry_no);
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_rrc_setup_complete_validate(1, 1, 2, 2));
    try std.testing.expectEqual(@as(u32, 2), proto.srsran_proto_zig_rrc_setup_complete_validate(1, 0, 2, 2));
    try std.testing.expectEqual(@as(u32, 3), proto.srsran_proto_zig_rrc_setup_complete_validate(1, 1, 3, 2));
    try std.testing.expectEqual(@as(c_int, 1), proto.srsran_proto_zig_rrc_can_reconfigure(1));
    try std.testing.expectEqual(@as(c_int, 0), proto.srsran_proto_zig_rrc_can_reconfigure(0));
}

test "M6 F1AP/RRC/CU-CP/CU-UP control-plane decisions" {
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_f1ap_requires_ue_ran_config_update(0, 1, 0));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_f1ap_requires_ue_ran_config_update(0, 0, 0));
    try std.testing.expectEqual(@as(c_int, 0), proto.srsran_proto_zig_f1ap_validate_drb_to_be_setup_item(1));
    try std.testing.expectEqual(@as(c_int, -1), proto.srsran_proto_zig_f1ap_validate_drb_to_be_setup_item(0));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_rrc_reest_accept_reason(1, 0, 1, 0, 1));
    try std.testing.expectEqual(@as(u32, 2), proto.srsran_proto_zig_rrc_reest_accept_reason(0, 1, 1, 0, 1));
    try std.testing.expectEqual(@as(u32, 3), proto.srsran_proto_zig_rrc_reest_accept_reason(0, 0, 0, 0, 1));
    try std.testing.expectEqual(@as(u32, 4), proto.srsran_proto_zig_rrc_reest_accept_reason(0, 0, 1, 1, 1));
    try std.testing.expectEqual(@as(u32, 5), proto.srsran_proto_zig_rrc_reest_accept_reason(0, 0, 1, 0, 0));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_rrc_reest_accept_reason(0, 0, 1, 0, 1));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_cu_cp_pdu_session_setup_decision(0, 1, 0));
    try std.testing.expectEqual(@as(u32, 2), proto.srsran_proto_zig_cu_cp_pdu_session_setup_decision(1, 0, 0));
    try std.testing.expectEqual(@as(u32, 3), proto.srsran_proto_zig_cu_cp_pdu_session_setup_decision(1, 1, 1));
    try std.testing.expectEqual(@as(u32, 4), proto.srsran_proto_zig_cu_cp_pdu_session_setup_decision(1, 1, 0));
    try std.testing.expectEqual(@as(u32, 2), proto.srsran_proto_zig_cu_up_qos_flow_setup_decision(1, 0));
    try std.testing.expectEqual(@as(u32, 3), proto.srsran_proto_zig_cu_up_qos_flow_setup_decision(0, 0));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_cu_up_qos_flow_setup_decision(0, 1));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_cu_up_drb_setup_precheck(0, 1));
    try std.testing.expectEqual(@as(u32, 2), proto.srsran_proto_zig_cu_up_drb_setup_precheck(1, 0));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_cu_up_drb_setup_precheck(1, 1));
}

test "M6 RRC ASN.1 enum conversion helpers" {
    try std.testing.expectEqual(@as(u32, 2), proto.srsran_proto_zig_rrc_map_security_algorithm(2, 0));
    try std.testing.expectEqual(@as(u32, 3), proto.srsran_proto_zig_rrc_map_security_algorithm(3, 1));
    try std.testing.expectEqual(@as(u32, 0xffffffff), proto.srsran_proto_zig_rrc_map_security_algorithm(5, 0));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_rrc_map_sdap_hdr(1));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_rrc_map_sdap_hdr(0));
    try std.testing.expectEqual(@as(u32, 4), proto.srsran_proto_zig_rrc_map_establishment_cause(4));
    try std.testing.expectEqual(@as(u32, 10), proto.srsran_proto_zig_rrc_map_establishment_cause(12));
}

test "M6 CU-CP handover context setup response sanity" {
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_cu_cp_handover_setup_response_reason(1, 1, 1, 1));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_cu_cp_handover_setup_response_reason(0, 1, 1, 1));
    try std.testing.expectEqual(@as(u32, 2), proto.srsran_proto_zig_cu_cp_handover_setup_response_reason(1, 0, 1, 1));
    try std.testing.expectEqual(@as(u32, 3), proto.srsran_proto_zig_cu_cp_handover_setup_response_reason(1, 1, 0, 1));
    try std.testing.expectEqual(@as(u32, 4), proto.srsran_proto_zig_cu_cp_handover_setup_response_reason(1, 1, 1, 0));
}

test "M6 CU-CP PDU session request validation descriptors" {
    const setup_bad = [_]proto.CuCpSessionValidationItem{
        .{ .session_exists = 1, .add_flow_5qi_all_valid = 1, .release_flow_missing = 0, .release_flow_count = 0 },
    };
    try std.testing.expectEqual(@as(u32, 2), proto.srsran_proto_zig_cu_cp_validate_setup_items(&setup_bad, setup_bad.len));
    const setup_bad_qi = [_]proto.CuCpSessionValidationItem{
        .{ .session_exists = 0, .add_flow_5qi_all_valid = 0, .release_flow_missing = 0, .release_flow_count = 0 },
    };
    try std.testing.expectEqual(@as(u32, 3), proto.srsran_proto_zig_cu_cp_validate_setup_items(&setup_bad_qi, setup_bad_qi.len));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_cu_cp_validate_setup_items(null, 0));

    const mod_ok = [_]proto.CuCpSessionValidationItem{
        .{ .session_exists = 1, .add_flow_5qi_all_valid = 1, .release_flow_missing = 0, .release_flow_count = 1 },
    };
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_cu_cp_validate_modify_items(&mod_ok, mod_ok.len, 2));
    try std.testing.expectEqual(@as(u32, 5), proto.srsran_proto_zig_cu_cp_validate_modify_items(&mod_ok, mod_ok.len, 1));
    const mod_missing = [_]proto.CuCpSessionValidationItem{
        .{ .session_exists = 0, .add_flow_5qi_all_valid = 1, .release_flow_missing = 0, .release_flow_count = 0 },
    };
    try std.testing.expectEqual(@as(u32, 2), proto.srsran_proto_zig_cu_cp_validate_modify_items(&mod_missing, mod_missing.len, 2));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_cu_cp_validate_release_items(&mod_ok, mod_ok.len));
    try std.testing.expectEqual(@as(u32, 2), proto.srsran_proto_zig_cu_cp_validate_release_items(&mod_missing, mod_missing.len));
}

test "M6 RRC subcarrier spacing ASN.1 conversions" {
    try std.testing.expectEqual(@as(u32, 3), proto.srsran_proto_zig_rrc_subcarrier_spacing_from_asn1(3));
    try std.testing.expectEqual(@as(u32, 5), proto.srsran_proto_zig_rrc_subcarrier_spacing_from_asn1(6));
    try std.testing.expectEqual(@as(u32, 4), proto.srsran_proto_zig_rrc_subcarrier_spacing_to_asn1(4));
    try std.testing.expectEqual(@as(u32, 8), proto.srsran_proto_zig_rrc_subcarrier_spacing_to_asn1(5));
}

test "M6 F1AP ASN.1 enum and cause conversions" {
    try std.testing.expectEqual(@as(u32, 4), proto.srsran_proto_zig_f1ap_rlc_mode_from_asn1(0));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_f1ap_rlc_mode_from_asn1(1));
    try std.testing.expectEqual(@as(u32, 0xffffffff), proto.srsran_proto_zig_f1ap_rlc_mode_from_asn1(4));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_f1ap_rlc_mode_to_asn1(4));
    try std.testing.expectEqual(@as(u32, 4), proto.srsran_proto_zig_f1ap_rlc_mode_to_asn1(0));
    try std.testing.expectEqual(@as(u32, 12), proto.srsran_proto_zig_f1ap_pdcp_sn_from_asn1(0));
    try std.testing.expectEqual(@as(u32, 18), proto.srsran_proto_zig_f1ap_pdcp_sn_from_asn1(1));
    try std.testing.expectEqual(@as(u32, 19), proto.srsran_proto_zig_f1ap_pdcp_sn_from_asn1(2));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_f1ap_pdcp_sn_to_asn1(12));
    try std.testing.expectEqual(@as(u32, 2), proto.srsran_proto_zig_f1ap_pdcp_sn_to_asn1(19));
    var cause_value: u32 = 0;
    try std.testing.expectEqual(@as(u32, 3), proto.srsran_proto_zig_f1ap_cause_normalize(3, 42, &cause_value));
    try std.testing.expectEqual(@as(u32, 42), cause_value);
    try std.testing.expectEqual(@as(u32, 0xffffffff), proto.srsran_proto_zig_f1ap_cause_normalize(5, 1, &cause_value));
}

test "M6 E1AP/E2/CU-UP request and response decisions" {
    try std.testing.expectEqual(@as(c_int, 1), proto.srsran_proto_zig_e1ap_validate_cu_up_modification_request(0, 0));
    try std.testing.expectEqual(@as(c_int, 1), proto.srsran_proto_zig_e1ap_validate_cu_up_modification_request(1, 1));
    try std.testing.expectEqual(@as(c_int, 0), proto.srsran_proto_zig_e1ap_validate_cu_up_modification_request(1, 0));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_e2_ric_control_response_action(0, 0, 0));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_e2_ric_control_response_action(1, 1, 1));
    try std.testing.expectEqual(@as(u32, 2), proto.srsran_proto_zig_e2_ric_control_response_action(1, 1, 0));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_cu_up_pdu_session_setup_precheck(1, 0, 8));
    try std.testing.expectEqual(@as(u32, 2), proto.srsran_proto_zig_cu_up_pdu_session_setup_precheck(0, 8, 8));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_cu_up_pdu_session_setup_precheck(0, 7, 8));
}

test "M6 wrapped control-plane ID allocation" {
    const used = [_]u32{ 0, 1, 3 };
    var id: u32 = 0;
    var next: u32 = 0;
    try std.testing.expectEqual(@as(c_int, 1), proto.srsran_proto_zig_allocate_wrapped_id(0, 0, 5, &used, used.len, &id, &next));
    try std.testing.expectEqual(@as(u32, 2), id);
    try std.testing.expectEqual(@as(u32, 3), next);
    const used2 = [_]u32{ 4, 5, 0 };
    try std.testing.expectEqual(@as(c_int, 1), proto.srsran_proto_zig_allocate_wrapped_id(5, 0, 5, &used2, used2.len, &id, &next));
    try std.testing.expectEqual(@as(u32, 1), id);
    try std.testing.expectEqual(@as(u32, 2), next);
    const all = [_]u32{ 0, 1, 2 };
    try std.testing.expectEqual(@as(c_int, 0), proto.srsran_proto_zig_allocate_wrapped_id(0, 0, 2, &all, all.len, &id, &next));
}

test "M6 CU-CP batch DRB allocation plan" {
    const context = [_]u32{1};
    const config = [_]u32{2};
    const new_s = [_]u32{};
    var ids: [4]u32 = undefined;
    try std.testing.expectEqual(@as(usize, 3), proto.srsran_proto_zig_cu_cp_plan_drb_ids(1, 8, &context, context.len, &config, config.len, &new_s, 0, 0, 3, &ids));
    try std.testing.expectEqualSlices(u32, &[_]u32{ 3, 4, 5 }, ids[0..3]);
    try std.testing.expectEqual(@as(usize, 2), proto.srsran_proto_zig_cu_cp_plan_drb_ids(1, 8, &context, context.len, &config, config.len, &new_s, 0, 1 << 2, 2, &ids));
    try std.testing.expectEqualSlices(u32, &[_]u32{ 4, 5 }, ids[0..2]);
    try std.testing.expectEqual(@as(usize, 1), proto.srsran_proto_zig_cu_cp_plan_drb_ids(8, 8, &context, context.len, &config, config.len, &new_s, 0, 0, 1, &ids));
    try std.testing.expectEqual(@as(u32, 0), ids[0]);
}

test "M6 transaction outcome classification and RRC TMSI decision" {
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_classify_outcome(0, 1, 5, 5, 6));
    try std.testing.expectEqual(@as(u32, 2), proto.srsran_proto_zig_classify_outcome(0, 0, 6, 5, 6));
    try std.testing.expectEqual(@as(u32, 3), proto.srsran_proto_zig_classify_outcome(0, 1, 7, 5, 6));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_classify_outcome(1, 0, 6, 5, 6));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_rrc_tmsi_value_decision(0, 0, 0));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_rrc_tmsi_value_decision(1, 1, 0));
    try std.testing.expectEqual(@as(u32, 2), proto.srsran_proto_zig_rrc_tmsi_value_decision(1, 0, 1));
    try std.testing.expectEqual(@as(u32, 3), proto.srsran_proto_zig_rrc_tmsi_value_decision(1, 0, 0));
}

test "M6 RRC measurement interval and SSB-MTC periodicity codecs" {
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_rrc_report_interv_to_asn1(120));
    try std.testing.expectEqual(@as(u32, 4), proto.srsran_proto_zig_rrc_report_interv_to_asn1(1024));
    try std.testing.expectEqual(@as(u32, 9), proto.srsran_proto_zig_rrc_report_interv_to_asn1(40960));
    try std.testing.expectEqual(@as(u32, 10), proto.srsran_proto_zig_rrc_report_interv_to_asn1(60000));
    try std.testing.expectEqual(@as(u32, 13), proto.srsran_proto_zig_rrc_report_interv_to_asn1(1800000));
    try std.testing.expectEqual(@as(u32, 0xffffffff), proto.srsran_proto_zig_rrc_report_interv_to_asn1(12345));

    const periodicities = [_]u32{ 5, 10, 20, 40, 80, 160 };
    for (periodicities, 0..) |sf, tag| {
        try std.testing.expectEqual(@as(u32, @intCast(tag)), proto.srsran_proto_zig_rrc_ssb_mtc_periodicity_to_asn1(sf));
        try std.testing.expectEqual(sf, proto.srsran_proto_zig_rrc_ssb_mtc_periodicity_from_asn1(@intCast(tag)));
    }
    try std.testing.expectEqual(@as(u32, 0xffffffff), proto.srsran_proto_zig_rrc_ssb_mtc_periodicity_to_asn1(15));
    try std.testing.expectEqual(@as(u32, 0xffffffff), proto.srsran_proto_zig_rrc_ssb_mtc_periodicity_from_asn1(6));
}

test "M6 E1AP CU-UP setup validation and F1AP UE context RRC creation decisions" {
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_e1ap_validate_cu_up_setup_request(1, 1000, 2, 1));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_e1ap_validate_cu_up_setup_request(0, 1000, 2, 1));
    try std.testing.expectEqual(@as(u32, 2), proto.srsran_proto_zig_e1ap_validate_cu_up_setup_request(1, 0, 2, 1));
    try std.testing.expectEqual(@as(u32, 3), proto.srsran_proto_zig_e1ap_validate_cu_up_setup_request(1, 1000, 1, 1));
    try std.testing.expectEqual(@as(u32, 4), proto.srsran_proto_zig_e1ap_validate_cu_up_setup_request(1, 1000, 2, 0));

    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_f1ap_cu_ue_context_rrc_creation_decision(0, 1, 1));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_f1ap_cu_ue_context_rrc_creation_decision(1, 0, 1));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_f1ap_cu_ue_context_rrc_creation_decision(1, 1, 0));
    try std.testing.expectEqual(@as(u32, 2), proto.srsran_proto_zig_f1ap_cu_ue_context_rrc_creation_decision(1, 1, 1));
}

test "M6 E1AP common codec conversions" {
    try std.testing.expectEqual(@as(u32, 2), proto.srsran_proto_zig_e1ap_map_security_algorithm(2, 0));
    try std.testing.expectEqual(@as(u32, 3), proto.srsran_proto_zig_e1ap_map_security_algorithm(3, 1));
    try std.testing.expectEqual(@as(u32, 0xffffffff), proto.srsran_proto_zig_e1ap_map_security_algorithm(4, 0));

    try std.testing.expectEqual(@as(u32, 2), proto.srsran_proto_zig_e1ap_rlc_mode_to_asn1(0));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_e1ap_rlc_mode_to_asn1(1));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_e1ap_rlc_mode_from_asn1(2));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_e1ap_rlc_mode_from_asn1(3));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_e1ap_rlc_mode_from_asn1(4));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_e1ap_rlc_mode_from_asn1(1));
    try std.testing.expectEqual(@as(u32, 0xffffffff), proto.srsran_proto_zig_e1ap_rlc_mode_from_asn1(0));

    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_e1ap_pdcp_sn_to_asn1(12));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_e1ap_pdcp_sn_to_asn1(18));
    try std.testing.expectEqual(@as(u32, 12), proto.srsran_proto_zig_e1ap_pdcp_sn_from_asn1(0));
    try std.testing.expectEqual(@as(u32, 18), proto.srsran_proto_zig_e1ap_pdcp_sn_from_asn1(1));

    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_e1ap_discard_timer_to_asn1(10));
    try std.testing.expectEqual(@as(u32, 14), proto.srsran_proto_zig_e1ap_discard_timer_to_asn1(1500));
    try std.testing.expectEqual(@as(u32, 15), proto.srsran_proto_zig_e1ap_discard_timer_to_asn1(-1));
    var timer: i32 = 0;
    try std.testing.expectEqual(@as(c_int, 1), proto.srsran_proto_zig_e1ap_discard_timer_from_asn1(15, &timer));
    try std.testing.expectEqual(@as(i32, -1), timer);
    try std.testing.expectEqual(@as(c_int, 1), proto.srsran_proto_zig_e1ap_discard_timer_from_asn1(7, &timer));
    try std.testing.expectEqual(@as(i32, 100), timer);
    try std.testing.expectEqual(@as(c_int, 0), proto.srsran_proto_zig_e1ap_discard_timer_from_asn1(16, &timer));

    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_e1ap_t_reordering_to_asn1(0));
    try std.testing.expectEqual(@as(u32, 35), proto.srsran_proto_zig_e1ap_t_reordering_to_asn1(3000));
    try std.testing.expectEqual(@as(u32, 0xfffffffe), proto.srsran_proto_zig_e1ap_t_reordering_to_asn1(-1));
    try std.testing.expectEqual(@as(c_int, 1), proto.srsran_proto_zig_e1ap_t_reordering_from_asn1(9, &timer));
    try std.testing.expectEqual(@as(i32, 30), timer);
    try std.testing.expectEqual(@as(c_int, 0), proto.srsran_proto_zig_e1ap_t_reordering_from_asn1(36, &timer));

    try std.testing.expectEqual(@as(u32, 2), proto.srsran_proto_zig_e1ap_activity_level_from_asn1(0));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_e1ap_activity_level_from_asn1(1));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_e1ap_activity_level_from_asn1(2));
    try std.testing.expectEqual(@as(u32, 3), proto.srsran_proto_zig_e1ap_activity_level_from_asn1(9));

    try std.testing.expectEqual(@as(u32, 2), proto.srsran_proto_zig_e1ap_pdu_session_type_from_asn1(2));
    try std.testing.expectEqual(@as(u32, 0xffffffff), proto.srsran_proto_zig_e1ap_pdu_session_type_from_asn1(4));

    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_e1ap_sdap_hdr_to_asn1(1));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_e1ap_sdap_hdr_from_asn1(0));
    try std.testing.expectEqual(@as(u32, 0xffffffff), proto.srsran_proto_zig_e1ap_sdap_hdr_from_asn1(2));
}

test "M6 CU-CP handover request and E1AP DRB modification validation" {
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_cu_cp_validate_intra_cu_ho_request(1, 1, 1, 1));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_cu_cp_validate_intra_cu_ho_request(0, 1, 1, 1));
    try std.testing.expectEqual(@as(u32, 2), proto.srsran_proto_zig_cu_cp_validate_intra_cu_ho_request(1, 0, 1, 1));
    try std.testing.expectEqual(@as(u32, 3), proto.srsran_proto_zig_cu_cp_validate_intra_cu_ho_request(1, 1, 0, 1));
    try std.testing.expectEqual(@as(u32, 4), proto.srsran_proto_zig_cu_cp_validate_intra_cu_ho_request(1, 1, 1, 0));

    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_cu_cp_validate_e1ap_drb_modification(0, 1));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_cu_cp_validate_e1ap_drb_modification(2, 1));
    try std.testing.expectEqual(@as(u32, 2), proto.srsran_proto_zig_cu_cp_validate_e1ap_drb_modification(0, 0));
    try std.testing.expectEqual(@as(u32, 2), proto.srsran_proto_zig_cu_cp_validate_e1ap_drb_modification(0, 2));
}

test "M6 F1AP setup validation and DU UE context modification response presence" {
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_f1ap_validate_setup_request(1, 1, 1));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_f1ap_validate_setup_request(0, 1, 1));
    try std.testing.expectEqual(@as(u32, 2), proto.srsran_proto_zig_f1ap_validate_setup_request(1, 0, 1));
    try std.testing.expectEqual(@as(u32, 2), proto.srsran_proto_zig_f1ap_validate_setup_request(1, 1, 0));

    const mask = proto.srsran_proto_zig_f1ap_du_ue_context_mod_response_presence(1, 0, 2, 0, 0, 1, 1, 1);
    try std.testing.expectEqual(@as(u32, 0b1110101), mask);
    try std.testing.expectEqual(
        @as(u32, 0),
        proto.srsran_proto_zig_f1ap_du_ue_context_mod_response_presence(0, 0, 0, 0, 0, 0, 0, 0),
    );
}

test "M6 E1AP pdu session/cause, RRC RS type and F1AP release validation" {
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_e1ap_pdu_session_type_to_asn1(0));
    try std.testing.expectEqual(@as(u32, 2), proto.srsran_proto_zig_e1ap_pdu_session_type_to_asn1(2));
    try std.testing.expectEqual(@as(u32, 3), proto.srsran_proto_zig_e1ap_pdu_session_type_to_asn1(9));

    var value: u32 = 0;
    try std.testing.expectEqual(@as(u32, 2), proto.srsran_proto_zig_e1ap_cause_normalize(2, 77, &value));
    try std.testing.expectEqual(@as(u32, 77), value);
    try std.testing.expectEqual(@as(u32, 0xffffffff), proto.srsran_proto_zig_e1ap_cause_normalize(4, 0, &value));

    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_rrc_nr_rs_type_to_asn1(1));
    try std.testing.expectEqual(@as(u32, 0xffffffff), proto.srsran_proto_zig_rrc_nr_rs_type_to_asn1(2));

    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_f1ap_validate_ue_context_release_complete(1, 1, 5, 5));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_f1ap_validate_ue_context_release_complete(1, 1, 5, 6));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_f1ap_validate_ue_context_release_complete(1, 0, 5, 5));
    try std.testing.expectEqual(@as(u32, 2), proto.srsran_proto_zig_f1ap_validate_ue_context_release_complete(0, 1, 5, 5));
}

test "M6 E2SM-KPM no measurement data action" {
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_e2sm_kpm_no_meas_record_action(0, 0));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_e2sm_kpm_no_meas_record_action(1, 0));
    try std.testing.expectEqual(@as(u32, 2), proto.srsran_proto_zig_e2sm_kpm_no_meas_record_action(1, 1));
    try std.testing.expectEqual(@as(u32, 3), proto.srsran_proto_zig_e2sm_kpm_no_meas_record_action(1, 3));
    try std.testing.expectEqual(@as(u32, 4), proto.srsran_proto_zig_e2sm_kpm_no_meas_record_action(1, 2));
}

test "M6 CU-CP PDU session setup security decision" {
    var decision: proto.srsran_proto_zig_cu_cp_security_setup_decision = undefined;
    // NGAP preferred -> use CU-UP result and include it in NGAP response.
    proto.srsran_proto_zig_cu_cp_compute_security_setup_decision(1, 1, 2, 2, 2, 1, 0, 1, &decision);
    try std.testing.expectEqual(@as(u32, 1), decision.integrity_enabled);
    try std.testing.expectEqual(@as(u32, 0), decision.ciphering_enabled);
    try std.testing.expectEqual(@as(u32, 1), decision.use_ngap_result);
    try std.testing.expectEqual(@as(u32, 0), decision.missing_security_result);

    // Default preferred -> use CU-UP result but do not include in NGAP response.
    proto.srsran_proto_zig_cu_cp_compute_security_setup_decision(0, 0, 0, 2, 1, 1, 0, 0, &decision);
    try std.testing.expectEqual(@as(u32, 1), decision.integrity_enabled);
    try std.testing.expectEqual(@as(u32, 1), decision.ciphering_enabled);
    try std.testing.expectEqual(@as(u32, 0), decision.use_ngap_result);

    // Missing E1AP result when required.
    proto.srsran_proto_zig_cu_cp_compute_security_setup_decision(1, 1, 1, 2, 2, 0, 0, 0, &decision);
    try std.testing.expectEqual(@as(u32, 1), decision.missing_security_result);

    // Required indications -> enable directly.
    proto.srsran_proto_zig_cu_cp_compute_security_setup_decision(1, 0, 2, 2, 2, 0, 0, 0, &decision);
    try std.testing.expectEqual(@as(u32, 1), decision.integrity_enabled);
    try std.testing.expectEqual(@as(u32, 0), decision.ciphering_enabled);
    try std.testing.expectEqual(@as(u32, 0), decision.missing_security_result);
}

test "M6 CU-CP measurement neighbor validation and strongest neighbor selection" {
    try std.testing.expectEqual(@as(c_int, 0), proto.srsran_proto_zig_cu_cp_validate_meas_neighbor(1, 1));
    try std.testing.expectEqual(@as(c_int, 1), proto.srsran_proto_zig_cu_cp_validate_meas_neighbor(0, 1));
    try std.testing.expectEqual(@as(c_int, 2), proto.srsran_proto_zig_cu_cp_validate_meas_neighbor(1, 0));

    const has = [_]u32{ 1, 1, 0, 1 };
    const rsrp = [_]u32{ 40, 55, 90, 60 };
    const has_pci = [_]u32{ 1, 1, 1, 1 };
    const pci = [_]u32{ 10, 11, 12, 13 };
    var out_pci: u32 = 0;
    var out_max: u32 = 0;
    try std.testing.expectEqual(@as(c_int, 1), proto.srsran_proto_zig_cu_cp_find_strongest_neighbor(1, 50, &has, &rsrp, &has_pci, &pci, has.len, 3, &out_pci, &out_max));
    try std.testing.expectEqual(@as(u32, 13), out_pci);
    try std.testing.expectEqual(@as(u32, 60), out_max);
    try std.testing.expectEqual(@as(c_int, 0), proto.srsran_proto_zig_cu_cp_find_strongest_neighbor(0, 50, &has, &rsrp, &has_pci, &pci, has.len, 0, &out_pci, &out_max));
    try std.testing.expectEqual(@as(c_int, 0), proto.srsran_proto_zig_cu_cp_find_strongest_neighbor(1, 100, &has, &rsrp, &has_pci, &pci, has.len, 0, &out_pci, &out_max));
}

test "M6 CU-CP DU/UE validation, release scope and E1AP reset item" {
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_cu_cp_validate_du_cell_config(1, 1));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_cu_cp_validate_du_cell_config(0, 1));
    try std.testing.expectEqual(@as(u32, 2), proto.srsran_proto_zig_cu_cp_validate_du_cell_config(1, 0));

    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_cu_cp_validate_add_ue(1, 0, 1, 0, 1, 0, 1, 0, 1, 0, 16));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_cu_cp_validate_add_ue(0, 0, 1, 0, 1, 0, 1, 0, 1, 0, 16));
    try std.testing.expectEqual(@as(u32, 2), proto.srsran_proto_zig_cu_cp_validate_add_ue(1, 1, 0, 0, 1, 0, 1, 0, 1, 0, 16));
    try std.testing.expectEqual(@as(u32, 3), proto.srsran_proto_zig_cu_cp_validate_add_ue(1, 0, 1, 1, 0, 0, 1, 0, 1, 0, 16));
    try std.testing.expectEqual(@as(u32, 4), proto.srsran_proto_zig_cu_cp_validate_add_ue(1, 0, 1, 0, 1, 1, 0, 0, 1, 0, 16));
    try std.testing.expectEqual(@as(u32, 5), proto.srsran_proto_zig_cu_cp_validate_add_ue(1, 0, 1, 0, 1, 0, 1, 1, 0, 0, 16));
    try std.testing.expectEqual(@as(u32, 6), proto.srsran_proto_zig_cu_cp_validate_add_ue(1, 0, 1, 0, 1, 0, 1, 0, 1, 16, 16));

    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_cu_cp_release_bearer_scope(2, 2));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_cu_cp_release_bearer_scope(2, 1));

    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_e1ap_validate_reset_item(1, 1, 0));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_e1ap_validate_reset_item(0, 1, 0));
    try std.testing.expectEqual(@as(u32, 2), proto.srsran_proto_zig_e1ap_validate_reset_item(1, 0, 0));
    try std.testing.expectEqual(@as(u32, 3), proto.srsran_proto_zig_e1ap_validate_reset_item(1, 1, 1));
}

test "M6 NGAP release and F1AP DU/CU setup result decisions" {
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_ngap_ue_context_release_decision(0, 1, 1));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_ngap_ue_context_release_decision(1, 1, 0));
    try std.testing.expectEqual(@as(u32, 2), proto.srsran_proto_zig_ngap_ue_context_release_decision(1, 1, 1));
    try std.testing.expectEqual(@as(u32, 3), proto.srsran_proto_zig_ngap_ue_context_release_decision(1, 0, 1));

    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_f1ap_du_setup_result_action(0, 0, 0, 0));
    try std.testing.expectEqual(@as(u32, 2), proto.srsran_proto_zig_f1ap_du_setup_result_action(1, 1, 0, 0));
    try std.testing.expectEqual(@as(u32, 3), proto.srsran_proto_zig_f1ap_du_setup_result_action(1, 0, 0, 0));
    try std.testing.expectEqual(@as(u32, 4), proto.srsran_proto_zig_f1ap_du_setup_result_action(1, 0, 1, 0));
    try std.testing.expectEqual(@as(u32, 5), proto.srsran_proto_zig_f1ap_du_setup_result_action(1, 0, 1, 1));

    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_f1ap_cu_cfg_update_result_action(0, 0, 0, 0));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_f1ap_cu_cfg_update_result_action(1, 1, 0, 0));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_f1ap_cu_cfg_update_result_action(1, 0, 1, 1));
    try std.testing.expectEqual(@as(u32, 2), proto.srsran_proto_zig_f1ap_cu_cfg_update_result_action(1, 0, 1, 0));
}

test "M6 E2SM-KPM metric definition validation and level filter" {
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_e2sm_kpm_validate_metric_definition(1, 1, 3, 3, 0, 0));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_e2sm_kpm_validate_metric_definition(4, 1, 3, 3, 0, 0));
    try std.testing.expectEqual(@as(u32, 2), proto.srsran_proto_zig_e2sm_kpm_validate_metric_definition(1, 1, 4, 3, 0, 0));
    try std.testing.expectEqual(@as(u32, 4), proto.srsran_proto_zig_e2sm_kpm_validate_metric_definition(1, 1, 3, 3, 1, 0));

    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_e2sm_kpm_metric_in_level(1, 1));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_e2sm_kpm_metric_in_level(2, 2));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_e2sm_kpm_metric_in_level(1, 2));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_e2sm_kpm_metric_in_level(4, 4));
}

test "M6 E2 subscription and indication decisions" {
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_e2_subscription_setup_precheck(1, 1));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_e2_subscription_setup_precheck(0, 1));
    try std.testing.expectEqual(@as(u32, 2), proto.srsran_proto_zig_e2_subscription_setup_precheck(1, 0));

    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_e2_subscription_delete_found(1));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_e2_subscription_delete_found(0));

    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_e2_indication_action_decision(0, 1));
    try std.testing.expectEqual(@as(u32, 3), proto.srsran_proto_zig_e2_indication_action_decision(0, 0));
    try std.testing.expectEqual(@as(u32, 2), proto.srsran_proto_zig_e2_indication_action_decision(1, 0));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_e2_indication_action_decision(2, 1));
}

test "M6 F1AP/E1AP procedure result classification" {
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_transaction_result_action(1, 0));
    try std.testing.expectEqual(@as(u32, 2), proto.srsran_proto_zig_transaction_result_action(0, 1));
    try std.testing.expectEqual(@as(u32, 3), proto.srsran_proto_zig_transaction_result_action(0, 0));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_f1ap_cu_ue_context_setup_result(0, 1, 0));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_f1ap_cu_ue_context_setup_result(1, 1, 0));
    try std.testing.expectEqual(@as(u32, 2), proto.srsran_proto_zig_f1ap_cu_ue_context_setup_result(1, 0, 1));
    try std.testing.expectEqual(@as(u32, 3), proto.srsran_proto_zig_f1ap_cu_ue_context_setup_result(1, 0, 0));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_f1ap_cu_ue_context_mod_result(1, 0));
    try std.testing.expectEqual(@as(u32, 3), proto.srsran_proto_zig_f1ap_cu_ue_context_mod_result(0, 0));
}

test "M6 CU-CP DU PLMN/cell-count and measurement config decisions" {
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_cu_cp_validate_du_cell_count(4, 4));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_cu_cp_validate_du_cell_count(5, 4));

    const cu_plmns = [_]u32{ 0xf110, 0xf120 };
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_cu_cp_plmn_supported(0xf120, &cu_plmns, cu_plmns.len));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_cu_cp_plmn_supported(0xf130, &cu_plmns, cu_plmns.len));
    const cell_plmns = [_]u32{ 0xf999, 0xf110 };
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_cu_cp_any_plmn_supported(&cell_plmns, cell_plmns.len, &cu_plmns, cu_plmns.len));
    const cell_plmns_none = [_]u32{0xf999};
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_cu_cp_any_plmn_supported(&cell_plmns_none, cell_plmns_none.len, &cu_plmns, cu_plmns.len));

    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_cu_cp_meas_config_reason(1, 1, 0, 1));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_cu_cp_meas_config_reason(0, 1, 1, 1));
    try std.testing.expectEqual(@as(u32, 2), proto.srsran_proto_zig_cu_cp_meas_config_reason(1, 0, 1, 1));
    try std.testing.expectEqual(@as(u32, 3), proto.srsran_proto_zig_cu_cp_meas_config_reason(1, 1, 0, 0));
}

test "M6 F1AP DU setup response presence and release RRC SRB decision" {
    const mask = proto.srsran_proto_zig_f1ap_du_ue_context_setup_response_presence(1, 2, 1, 1, 1, 1);
    try std.testing.expectEqual(@as(u32, 0b111111), mask);
    try std.testing.expectEqual(
        @as(u32, 0),
        proto.srsran_proto_zig_f1ap_du_ue_context_setup_response_presence(0, 0, 0, 0, 0, 0),
    );
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_f1ap_du_release_rrc_srb_decision(0, 1));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_f1ap_du_release_rrc_srb_decision(1, 0));
    try std.testing.expectEqual(@as(u32, 2), proto.srsran_proto_zig_f1ap_du_release_rrc_srb_decision(1, 1));
}

test "M6 CU-CP E1AP response validation and CU-UP reset scope" {
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_cu_cp_validate_e1ap_response_item(1, 1, 1));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_cu_cp_validate_e1ap_response_item(0, 1, 1));
    try std.testing.expectEqual(@as(u32, 2), proto.srsran_proto_zig_cu_cp_validate_e1ap_response_item(1, 0, 1));
    try std.testing.expectEqual(@as(u32, 3), proto.srsran_proto_zig_cu_cp_validate_e1ap_response_item(1, 1, 0));

    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_cu_up_e1_reset_scope(1, 0));
    try std.testing.expectEqual(@as(u32, 2), proto.srsran_proto_zig_cu_up_e1_reset_scope(0, 2));
    try std.testing.expectEqual(@as(u32, 3), proto.srsran_proto_zig_cu_up_e1_reset_scope(0, 0));
}

test "M6 F1AP DU reset/tx-action and NGAP setup result actions" {
    try std.testing.expectEqual(@as(u32, 2), proto.srsran_proto_zig_f1ap_du_initiated_reset_result(0, 0, 0, 0));
    try std.testing.expectEqual(@as(u32, 3), proto.srsran_proto_zig_f1ap_du_initiated_reset_result(1, 1, 0, 0));
    try std.testing.expectEqual(@as(u32, 4), proto.srsran_proto_zig_f1ap_du_initiated_reset_result(1, 0, 0, 0));
    try std.testing.expectEqual(@as(u32, 4), proto.srsran_proto_zig_f1ap_du_initiated_reset_result(1, 0, 1, 0));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_f1ap_du_initiated_reset_result(1, 0, 1, 1));

    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_f1ap_du_tx_action_decision(0, 1));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_f1ap_du_tx_action_decision(1, 1));
    try std.testing.expectEqual(@as(u32, 2), proto.srsran_proto_zig_f1ap_du_tx_action_decision(1, 0));

    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_ngap_ng_setup_result_action(1, 0));
    try std.testing.expectEqual(@as(u32, 2), proto.srsran_proto_zig_ngap_ng_setup_result_action(0, 1));
    try std.testing.expectEqual(@as(u32, 3), proto.srsran_proto_zig_ngap_ng_setup_result_action(0, 0));
}

test "M6 E1AP UE add precheck, F1AP full config and CU-UP DRB finalize" {
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_e1ap_ue_context_add_precheck(0, 0));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_e1ap_ue_context_add_precheck(1, 0));
    try std.testing.expectEqual(@as(u32, 2), proto.srsran_proto_zig_e1ap_ue_context_add_precheck(0, 1));

    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_f1ap_du_full_config_required(1, 1));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_f1ap_du_full_config_required(0, 1));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_f1ap_du_full_config_required(1, 0));

    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_cu_up_drb_setup_finalize(2, 1));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_cu_up_drb_setup_finalize(0, 1));
    try std.testing.expectEqual(@as(u32, 2), proto.srsran_proto_zig_cu_up_drb_setup_finalize(2, 0));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_cu_up_drb_setup_finalize(0, 0));
}

test "M6 CU-CP bearer release, local release and F1AP DRB failure decisions" {
    try std.testing.expectEqual(@as(c_int, 1), proto.srsran_proto_zig_cu_cp_should_release_bearer_context(1, 1));
    try std.testing.expectEqual(@as(c_int, 0), proto.srsran_proto_zig_cu_cp_should_release_bearer_context(0, 1));
    try std.testing.expectEqual(@as(c_int, 0), proto.srsran_proto_zig_cu_cp_should_release_bearer_context(1, 0));

    try std.testing.expectEqual(@as(c_int, 1), proto.srsran_proto_zig_cu_cp_should_release_locally(0, 1));
    try std.testing.expectEqual(@as(c_int, 1), proto.srsran_proto_zig_cu_cp_should_release_locally(1, 0));
    try std.testing.expectEqual(@as(c_int, 0), proto.srsran_proto_zig_cu_cp_should_release_locally(1, 1));

    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_cu_cp_f1ap_drb_failure_reason(0, 0));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_cu_cp_f1ap_drb_failure_reason(2, 3));
    try std.testing.expectEqual(@as(u32, 2), proto.srsran_proto_zig_cu_cp_f1ap_drb_failure_reason(0, 3));
}

test "M6 NGAP reset connection flags and RRC Q-OffsetRange codec" {
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_ngap_ng_reset_conn_flags(0, 1, 1));
    try std.testing.expectEqual(@as(u32, 0b110), proto.srsran_proto_zig_ngap_ng_reset_conn_flags(1, 1, 1));
    try std.testing.expectEqual(@as(u32, 0b100), proto.srsran_proto_zig_ngap_ng_reset_conn_flags(1, 0, 1));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_ngap_ng_reset_conn_flags(1, 0, 0));

    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_rrc_q_offset_to_asn1(-24));
    try std.testing.expectEqual(@as(u32, 15), proto.srsran_proto_zig_rrc_q_offset_to_asn1(0));
    try std.testing.expectEqual(@as(u32, 30), proto.srsran_proto_zig_rrc_q_offset_to_asn1(24));
    try std.testing.expectEqual(@as(u32, 0xffffffff), proto.srsran_proto_zig_rrc_q_offset_to_asn1(7));
}

test "M6 E1AP release precheck and RRC s-Measure/ROHC selections" {
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_e1ap_cu_cp_release_cmd_precheck(1, 0));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_e1ap_cu_cp_release_cmd_precheck(0, 0));
    try std.testing.expectEqual(@as(u32, 2), proto.srsran_proto_zig_e1ap_cu_cp_release_cmd_precheck(1, 1));

    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_rrc_s_measure_cfg_type(0));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_rrc_s_measure_cfg_type(1));
    try std.testing.expectEqual(@as(u32, 0xffffffff), proto.srsran_proto_zig_rrc_s_measure_cfg_type(2));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_rrc_rohc_type(0));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_rrc_rohc_type(1));
    try std.testing.expectEqual(@as(u32, 0xffffffff), proto.srsran_proto_zig_rrc_rohc_type(2));
}

test "M6 NGAP PDU session precheck and F1AP DU CU ID update action" {
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_ngap_pdu_session_request_precheck(1, 0));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_ngap_pdu_session_request_precheck(0, 0));
    try std.testing.expectEqual(@as(u32, 2), proto.srsran_proto_zig_ngap_pdu_session_request_precheck(1, 1));

    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_f1ap_du_cu_id_update_action(1, 0, 0));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_f1ap_du_cu_id_update_action(0, 1, 0));
    try std.testing.expectEqual(@as(u32, 2), proto.srsran_proto_zig_f1ap_du_cu_id_update_action(0, 0, 0));
    try std.testing.expectEqual(@as(u32, 3), proto.srsran_proto_zig_f1ap_du_cu_id_update_action(0, 0, 1));
}

test "M6 F1AP DU DL RRC state and release request decisions" {
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_f1ap_du_dl_rrc_state_pending(1, 0));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_f1ap_du_dl_rrc_state_pending(1, 1));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_f1ap_du_dl_rrc_state_pending(0, 0));

    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_f1ap_du_release_request_precheck(1, 1, 0));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_f1ap_du_release_request_precheck(0, 1, 0));
    try std.testing.expectEqual(@as(u32, 2), proto.srsran_proto_zig_f1ap_du_release_request_precheck(1, 0, 0));
    try std.testing.expectEqual(@as(u32, 3), proto.srsran_proto_zig_f1ap_du_release_request_precheck(1, 1, 1));

    try std.testing.expectEqual(@as(u32, 2), proto.srsran_proto_zig_f1ap_du_release_request_cause(0, 1));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_f1ap_du_release_request_cause(1, 0));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_f1ap_du_release_request_cause(0, 0));
}

test "M6 RRC SRB creation, NGAP AMF ID update and F1AP DU setup dispatch" {
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_rrc_srb_create_action(0));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_rrc_srb_create_action(1));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_rrc_srb_create_action(2));
    try std.testing.expectEqual(@as(u32, 2), proto.srsran_proto_zig_rrc_srb_create_action(3));

    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_ngap_should_update_amf_id(0, 0));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_ngap_should_update_amf_id(1, 0));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_ngap_should_update_amf_id(1, 1));

    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_f1ap_du_ue_context_setup_dispatch(1, 1));
    try std.testing.expectEqual(@as(u32, 2), proto.srsran_proto_zig_f1ap_du_ue_context_setup_dispatch(1, 0));
    try std.testing.expectEqual(@as(u32, 2), proto.srsran_proto_zig_f1ap_du_ue_context_setup_dispatch(0, 1));
}

test "M6 NGAP/F1AP/E1AP CU prechecks and inactivity action" {
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_ngap_ue_release_request_precheck(0, 1, 0));
    try std.testing.expectEqual(@as(u32, 2), proto.srsran_proto_zig_ngap_ue_release_request_precheck(1, 0, 0));
    try std.testing.expectEqual(@as(u32, 3), proto.srsran_proto_zig_ngap_ue_release_request_precheck(1, 1, 1));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_ngap_ue_release_request_precheck(1, 1, 0));

    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_ngap_rrc_inactive_report_precheck(0, 0));
    try std.testing.expectEqual(@as(u32, 2), proto.srsran_proto_zig_ngap_rrc_inactive_report_precheck(1, 1));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_ngap_rrc_inactive_report_precheck(1, 0));

    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_f1ap_cu_ul_rrc_precheck(0, 0));
    try std.testing.expectEqual(@as(u32, 2), proto.srsran_proto_zig_f1ap_cu_ul_rrc_precheck(1, 0));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_f1ap_cu_ul_rrc_precheck(1, 1));

    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_f1ap_cu_release_request_precheck(0, 0));
    try std.testing.expectEqual(@as(u32, 2), proto.srsran_proto_zig_f1ap_cu_release_request_precheck(1, 1));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_f1ap_cu_release_request_precheck(1, 0));

    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_e1ap_cu_up_inactivity_action(0));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_e1ap_cu_up_inactivity_action(1));
    try std.testing.expectEqual(@as(u32, 2), proto.srsran_proto_zig_e1ap_cu_up_inactivity_action(2));
    try std.testing.expectEqual(@as(u32, 3), proto.srsran_proto_zig_e1ap_cu_up_inactivity_action(3));
    try std.testing.expectEqual(@as(u32, 3), proto.srsran_proto_zig_e1ap_cu_up_inactivity_action(99));
}

test "M6 E2 action, RRC reest fallback, CU-UP security and CU-CP context creation decisions" {
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_e2_subscription_action_precheck(0, 1, 1));
    try std.testing.expectEqual(@as(u32, 2), proto.srsran_proto_zig_e2_subscription_action_precheck(1, 0, 1));
    try std.testing.expectEqual(@as(u32, 3), proto.srsran_proto_zig_e2_subscription_action_precheck(1, 1, 0));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_e2_subscription_action_precheck(1, 1, 1));

    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_rrc_reest_fallback_release_required(1, 0));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_rrc_reest_fallback_release_required(1, 1));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_rrc_reest_fallback_release_required(0, 0));

    try std.testing.expectEqual(@as(u32, 3), proto.srsran_proto_zig_cu_up_security_enabled_flags(0, 0));
    try std.testing.expectEqual(@as(u32, 2), proto.srsran_proto_zig_cu_up_security_enabled_flags(1, 0));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_cu_up_security_enabled_flags(0, 1));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_cu_up_security_enabled_flags(1, 1));

    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_cu_up_pdu_session_lookup_precheck(1));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_cu_up_pdu_session_lookup_precheck(0));

    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_cu_cp_rrc_context_creation_action(0, 1));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_cu_cp_rrc_context_creation_action(1, 1));
    try std.testing.expectEqual(@as(u32, 2), proto.srsran_proto_zig_cu_cp_rrc_context_creation_action(1, 0));
}

test "M6 RRC transaction, E1AP activity, E2 setup, CU-CP deactivation and CU-UP DRB lookup" {
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_rrc_transaction_outcome(1, 0));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_rrc_transaction_outcome(0, 1));
    try std.testing.expectEqual(@as(u32, 2), proto.srsran_proto_zig_rrc_transaction_outcome(0, 0));

    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_e1ap_activity_list_action(3, 0));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_e1ap_activity_list_action(3, 1));
    try std.testing.expectEqual(@as(u32, 2), proto.srsran_proto_zig_e1ap_activity_list_action(3, 3));

    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_e2_setup_result_action(1, 0));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_e2_setup_result_action(0, 1));
    try std.testing.expectEqual(@as(u32, 2), proto.srsran_proto_zig_e2_setup_result_action(0, 0));

    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_cu_cp_cell_deactivation_action(0, 0));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_cu_cp_cell_deactivation_action(0, 2));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_cu_cp_cell_deactivation_action(1, 2));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_cu_cp_cell_deactivation_action(2, 2));

    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_cu_up_drb_lookup_precheck(1));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_cu_up_drb_lookup_precheck(0));
}

test "M6 F1AP paging cell, E1AP context lookup, CU-CP initial setup failure and RRC reest mod action" {
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_f1ap_du_paging_cell_action(0, 1));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_f1ap_du_paging_cell_action(1, 0));
    try std.testing.expectEqual(@as(u32, 2), proto.srsran_proto_zig_f1ap_du_paging_cell_action(1, 1));

    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_e1ap_ue_context_lookup_precheck(1));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_e1ap_ue_context_lookup_precheck(0));

    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_cu_cp_initial_context_setup_failure_action(1, 0));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_cu_cp_initial_context_setup_failure_action(0, 1));
    try std.testing.expectEqual(@as(u32, 2), proto.srsran_proto_zig_cu_cp_initial_context_setup_failure_action(0, 0));

    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_rrc_reest_context_mod_action(1));
    try std.testing.expectEqual(@as(u32, 2), proto.srsran_proto_zig_rrc_reest_context_mod_action(0));
}

test "M6 E1AP CU-UP mod result, CU-CP activation and NGAP release decisions" {
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_e1ap_cu_up_mod_result_action(0, 1));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_e1ap_cu_up_mod_result_action(1, 1));
    try std.testing.expectEqual(@as(u32, 2), proto.srsran_proto_zig_e1ap_cu_up_mod_result_action(1, 0));

    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_cu_cp_cell_activation_action(0));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_cu_cp_cell_activation_action(2));

    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_ngap_release_cmd_precheck(0));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_ngap_release_cmd_precheck(1));

    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_ngap_pdu_timer_release_action(0));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_ngap_pdu_timer_release_action(1));
}

test "M6 F1AP cfg update, E2 RIC control, CU-UP UE lookup and capacity decisions" {
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_f1ap_du_cfg_update_ack_decision(0, 0));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_f1ap_du_cfg_update_ack_decision(1, 2));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_f1ap_du_cfg_update_ack_decision(2, 2));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_f1ap_du_cfg_update_ack_decision(1, 1));

    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_e2_ric_control_precheck(0, 1, 1));
    try std.testing.expectEqual(@as(u32, 2), proto.srsran_proto_zig_e2_ric_control_precheck(1, 0, 1));
    try std.testing.expectEqual(@as(u32, 3), proto.srsran_proto_zig_e2_ric_control_precheck(1, 1, 0));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_e2_ric_control_precheck(1, 1, 1));

    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_cu_up_ue_lookup_precheck(1));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_cu_up_ue_lookup_precheck(0));

    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_ue_capacity_available(0, 1));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_ue_capacity_available(1, 1));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_ue_capacity_available(2, 1));
}

test "M6 NGAP DL NAS/init context, CU-CP DU context and RRC reest security decisions" {
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_ngap_dl_nas_or_init_context_precheck(0, 0));
    try std.testing.expectEqual(@as(u32, 2), proto.srsran_proto_zig_ngap_dl_nas_or_init_context_precheck(1, 1));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_ngap_dl_nas_or_init_context_precheck(1, 0));

    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_cu_cp_set_du_context_precheck(0, 0));
    try std.testing.expectEqual(@as(u32, 2), proto.srsran_proto_zig_cu_cp_set_du_context_precheck(1, 1));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_cu_cp_set_du_context_precheck(1, 0));

    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_cu_cp_du_ue_lookup_precheck(1));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_cu_cp_du_ue_lookup_precheck(0));

    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_rrc_reest_security_action(1));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_rrc_reest_security_action(0));
}

test "M6 F1AP initial UL RRC, NGAP misconfig, F1AP cfg update result and E2SM clear metrics decisions" {
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_f1ap_cu_initial_ul_rrc_action(0, 1, 1));
    try std.testing.expectEqual(@as(u32, 2), proto.srsran_proto_zig_f1ap_cu_initial_ul_rrc_action(1, 0, 1));
    try std.testing.expectEqual(@as(u32, 3), proto.srsran_proto_zig_f1ap_cu_initial_ul_rrc_action(1, 1, 0));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_f1ap_cu_initial_ul_rrc_action(1, 1, 1));

    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_ngap_ng_setup_misconfig_action(0, 1));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_ngap_ng_setup_misconfig_action(1, 0));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_ngap_ng_setup_misconfig_action(1, 1));

    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_f1ap_du_cfg_update_result_action(1, 1, 1));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_f1ap_du_cfg_update_result_action(0, 0, 1));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_f1ap_du_cfg_update_result_action(0, 1, 0));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_f1ap_du_cfg_update_result_action(0, 1, 1));

    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_e2sm_kpm_clear_rlc_metrics_action(1000));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_e2sm_kpm_clear_rlc_metrics_action(1001));
}

test "M6 RRC capability, E1AP setup and CU-CP SRB2 decisions" {
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_rrc_capability_transfer_response_action(0, 0));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_rrc_capability_transfer_response_action(1, 0));
    try std.testing.expectEqual(@as(u32, 2), proto.srsran_proto_zig_rrc_capability_transfer_response_action(1, 1));

    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_e1ap_cu_cp_setup_response_action(0));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_e1ap_cu_cp_setup_response_action(1));

    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_e1ap_cu_cp_bearer_setup_precheck(0, 0));
    try std.testing.expectEqual(@as(u32, 2), proto.srsran_proto_zig_e1ap_cu_cp_bearer_setup_precheck(1, 0));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_e1ap_cu_cp_bearer_setup_precheck(1, 1));

    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_cu_cp_should_setup_srb2_before_drb(0));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_cu_cp_should_setup_srb2_before_drb(1));
}

test "M6 F1AP UE context alloc, RRC capability skip, E2SM metric support and NGAP items presence" {
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_f1ap_cu_ue_context_setup_alloc_action(1, 0));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_f1ap_cu_ue_context_setup_alloc_action(0, 1));
    try std.testing.expectEqual(@as(u32, 2), proto.srsran_proto_zig_f1ap_cu_ue_context_setup_alloc_action(0, 0));

    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_rrc_capability_present_action(1));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_rrc_capability_present_action(0));

    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_e2sm_kpm_metric_supported_action(0, 1));
    try std.testing.expectEqual(@as(u32, 2), proto.srsran_proto_zig_e2sm_kpm_metric_supported_action(1, 0));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_e2sm_kpm_metric_supported_action(1, 1));

    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_ngap_pdu_session_items_present(0));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_ngap_pdu_session_items_present(2));
}

test "M6 F1AP removal response, NGAP error indication and CU-CP RRC release decisions" {
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_f1ap_du_removal_success_action(0, 1));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_f1ap_du_removal_success_action(1, 0));
    try std.testing.expectEqual(@as(u32, 2), proto.srsran_proto_zig_f1ap_du_removal_success_action(1, 1));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_f1ap_du_removal_failure_action(0));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_f1ap_du_removal_failure_action(1));

    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_ngap_error_ind_local_release_action(0));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_ngap_error_ind_local_release_action(1));

    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_cu_cp_rrc_release_required_action(0));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_cu_cp_rrc_release_required_action(1));
}

test "M6 F1AP reset scope/cause, E1AP partial reset and RRC PDCP flags" {
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_f1ap_du_reset_scope_action(0));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_f1ap_du_reset_scope_action(2));

    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_f1ap_du_reset_cause_action(1));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_f1ap_du_reset_cause_action(0));

    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_e1ap_partial_reset_items_action(0));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_e1ap_partial_reset_items_action(1));

    try std.testing.expectEqual(@as(u32, 7), proto.srsran_proto_zig_rrc_pdcp_config_flags(0, 0, 0));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_rrc_pdcp_config_flags(1, 1, 1));
    try std.testing.expectEqual(@as(u32, 5), proto.srsran_proto_zig_rrc_pdcp_config_flags(0, 1, 0));
}

test "M6 F1AP DU setup cell/UE lookup, NGAP init context outcome and E1AP CU-UP setup precheck" {
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_f1ap_du_ue_context_setup_cell_action(1));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_f1ap_du_ue_context_setup_cell_action(0));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_f1ap_du_ue_context_setup_ue_lookup_action(1));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_f1ap_du_ue_context_setup_ue_lookup_action(0));

    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_ngap_init_context_setup_outcome_action(0));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_ngap_init_context_setup_outcome_action(1));

    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_e1ap_cu_up_setup_request_precheck(0, 1, 1, 1));
    try std.testing.expectEqual(@as(u32, 2), proto.srsran_proto_zig_e1ap_cu_up_setup_request_precheck(1, 0, 1, 1));
    try std.testing.expectEqual(@as(u32, 3), proto.srsran_proto_zig_e1ap_cu_up_setup_request_precheck(1, 1, 0, 1));
    try std.testing.expectEqual(@as(u32, 4), proto.srsran_proto_zig_e1ap_cu_up_setup_request_precheck(1, 1, 1, 0));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_e1ap_cu_up_setup_request_precheck(1, 1, 1, 1));
}

test "M6 RRC SRB/inter-CU security, E2 report service and E1AP CU-UP setup result decisions" {
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_rrc_srb_enable_security_action(2, 0));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_rrc_srb_enable_security_action(1, 1));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_rrc_srb_enable_security_action(1, 0));

    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_rrc_inter_cu_handover_security_action(0));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_rrc_inter_cu_handover_security_action(1));

    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_e2_report_service_precheck(0));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_e2_report_service_precheck(1));

    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_e1ap_cu_up_setup_result_action(0));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_e1ap_cu_up_setup_result_action(1));
}

test "M6 NGAP RAN status transfer, F1AP CU UE lookup and E2SM metric lookup decisions" {
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_ngap_ran_status_transfer_precheck(0, 0));
    try std.testing.expectEqual(@as(u32, 2), proto.srsran_proto_zig_ngap_ran_status_transfer_precheck(1, 1));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_ngap_ran_status_transfer_precheck(1, 0));

    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_f1ap_cu_ue_lookup_precheck(1));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_f1ap_cu_ue_lookup_precheck(0));

    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_e2sm_kpm_metric_lookup_action(1));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_e2sm_kpm_metric_lookup_action(0));
}

test "M6 NGAP handover request, CU-CP DU config update and RRC context create decisions" {
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_ngap_handover_request_precheck(0, 1, 1, 1));
    try std.testing.expectEqual(@as(u32, 2), proto.srsran_proto_zig_ngap_handover_request_precheck(1, 0, 1, 1));
    try std.testing.expectEqual(@as(u32, 3), proto.srsran_proto_zig_ngap_handover_request_precheck(1, 1, 0, 1));
    try std.testing.expectEqual(@as(u32, 4), proto.srsran_proto_zig_ngap_handover_request_precheck(1, 1, 1, 0));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_ngap_handover_request_precheck(1, 1, 1, 1));

    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_cu_cp_du_config_update_precheck(0, 1, 1));
    try std.testing.expectEqual(@as(u32, 2), proto.srsran_proto_zig_cu_cp_du_config_update_precheck(1, 0, 1));
    try std.testing.expectEqual(@as(u32, 3), proto.srsran_proto_zig_cu_cp_du_config_update_precheck(1, 1, 0));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_cu_cp_du_config_update_precheck(1, 1, 1));

    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_cu_cp_rrc_context_create_action(1));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_cu_cp_rrc_context_create_action(0));
}

test "M6 CU-UP UL tunnel, bind address and PDCP status request decisions" {
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_cu_up_ul_tunnel_action(0, 1));
    try std.testing.expectEqual(@as(u32, 2), proto.srsran_proto_zig_cu_up_ul_tunnel_action(1, 0));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_cu_up_ul_tunnel_action(1, 1));

    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_cu_up_bind_address_action(0));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_cu_up_bind_address_action(1));

    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_cu_up_pdcp_status_request_action(1, 1));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_cu_up_pdcp_status_request_action(1, 0));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_cu_up_pdcp_status_request_action(0, 1));
}

test "M6 F1AP DU UE context setup failure and modification response decisions" {
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_f1ap_du_ue_context_setup_failure_action(0, 1, 1));
    try std.testing.expectEqual(@as(u32, 2), proto.srsran_proto_zig_f1ap_du_ue_context_setup_failure_action(1, 0, 1));
    try std.testing.expectEqual(@as(u32, 3), proto.srsran_proto_zig_f1ap_du_ue_context_setup_failure_action(1, 1, 0));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_f1ap_du_ue_context_setup_failure_action(1, 1, 1));

    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_f1ap_du_ue_context_mod_rrc_action(1, 1));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_f1ap_du_ue_context_mod_rrc_action(1, 0));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_f1ap_du_ue_context_mod_rrc_action(0, 1));

    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_f1ap_du_ue_context_mod_response_action(1));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_f1ap_du_ue_context_mod_response_action(0));
}

test "M6 CU-UP DL UP/PDCP reest and F1AP DU RRC delivery status decisions" {
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_cu_up_dl_up_params_present(0));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_cu_up_dl_up_params_present(1));

    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_cu_up_pdcp_reest_action(1, 1));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_cu_up_pdcp_reest_action(1, 0));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_cu_up_pdcp_reest_action(0, 1));

    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_f1ap_du_rrc_delivery_status_action(0, 1));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_f1ap_du_rrc_delivery_status_action(1, 1));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_f1ap_du_rrc_delivery_status_action(0, 0));
}

test "M6 F1AP release delivery, CU-CP RRC reconfig flags and RRC cancel decisions" {
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_f1ap_du_release_rrc_delivery_action(1));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_f1ap_du_release_rrc_delivery_action(0));

    try std.testing.expectEqual(@as(u32, 31), proto.srsran_proto_zig_cu_cp_rrc_reconfig_flags(1, 1, 1, 1, 1));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_cu_cp_rrc_reconfig_flags(0, 0, 0, 0, 0));
    try std.testing.expectEqual(@as(u32, 21), proto.srsran_proto_zig_cu_cp_rrc_reconfig_flags(1, 0, 1, 0, 1));

    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_rrc_transaction_cancel_action(1));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_rrc_transaction_cancel_action(0));
}

test "M6 E1AP outcome transaction, F1AP setup result and CU-CP NG setup success decisions" {
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_e1ap_outcome_transaction_action(0, 1));
    try std.testing.expectEqual(@as(u32, 2), proto.srsran_proto_zig_e1ap_outcome_transaction_action(1, 0));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_e1ap_outcome_transaction_action(1, 1));

    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_f1ap_cu_f1_setup_result_action(0));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_f1ap_cu_f1_setup_result_action(1));

    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_cu_cp_ng_setup_result_success_action(0));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_cu_cp_ng_setup_result_success_action(1));
}

test "M6 F1AP outcome transaction, CU-CP release response and NGAP paging identity decisions" {
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_f1ap_outcome_transaction_action(0, 1));
    try std.testing.expectEqual(@as(u32, 2), proto.srsran_proto_zig_f1ap_outcome_transaction_action(1, 0));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_f1ap_outcome_transaction_action(1, 1));

    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_cu_cp_pdu_session_release_response_action(0));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_cu_cp_pdu_session_release_response_action(1));

    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_ngap_paging_id_supported_action(1));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_ngap_paging_id_supported_action(0));
}

test "M13 P21 E2SM-KPM NTP and metric arithmetic helpers" {
    try std.testing.expectEqual(@as(u64, (2208988800 << 32)), proto.srsran_proto_zig_e2sm_kpm_ntp_timestamp(0, 0));
    try std.testing.expectEqual(@as(u64, ((2208988800 + 1) << 32) | (500000 * 4294)), proto.srsran_proto_zig_e2sm_kpm_ntp_timestamp(1, 500000));
    try std.testing.expectEqual(@as(u32, 10), proto.srsran_proto_zig_e2sm_kpm_prb_mean(100, 10));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_e2sm_kpm_prb_mean(100, 0));
    try std.testing.expectEqual(@as(u32, 40), proto.srsran_proto_zig_e2sm_kpm_prb_percent(10, 25));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_e2sm_kpm_prb_percent(10, 0));
    try std.testing.expectEqual(@as(u32, 20), proto.srsran_proto_zig_e2sm_kpm_rlc_drop_rate_percent(1, 5));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_e2sm_kpm_rlc_drop_rate_percent(1, 0));
    try std.testing.expectEqual(@as(u32, 80), proto.srsran_proto_zig_e2sm_kpm_bytes_to_kbits(10000));
}

test "M13 P22 CU-CP paging and F1AP-DU reset decision helpers" {
    const tacs = [_]u32{ 1, 5, 7 };
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_cu_cp_paging_tac_matches(5, &tacs, tacs.len));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_cu_cp_paging_tac_matches(3, &tacs, tacs.len));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_cu_cp_paging_tac_matches(5, null, 3));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_cu_cp_paging_cell_add(1, 0));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_cu_cp_paging_cell_add(0, 0));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_cu_cp_paging_cell_add(1, 1));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_f1ap_du_reset_scope(0));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_f1ap_du_reset_scope(1));
    try std.testing.expectEqual(@as(u32, 2), proto.srsran_proto_zig_f1ap_du_reset_scope(2));
    try std.testing.expectEqual(@as(u32, 3), proto.srsran_proto_zig_f1ap_du_reset_scope(9));
    try std.testing.expectEqual(@as(i32, 4), proto.srsran_proto_zig_f1ap_du_reset_select_ue(1, 1, 4, 1, 1, 7));
    try std.testing.expectEqual(@as(i32, 7), proto.srsran_proto_zig_f1ap_du_reset_select_ue(1, 0, 4, 1, 1, 7));
    try std.testing.expectEqual(@as(i32, -1), proto.srsran_proto_zig_f1ap_du_reset_select_ue(1, 0, 4, 1, 0, 7));
}

test "M13 P24 security NIA2 subkey/padding and engine kind helpers" {
    var l: [16]u8 = @splat(0);
    var k1: [16]u8 = @splat(0);
    var k2: [16]u8 = @splat(0);
    l[0] = 0x80;
    try std.testing.expectEqual(@as(i32, 0), proto.srsran_proto_zig_security_nia2_derive_subkeys(&l, &k1, &k2));
    try std.testing.expectEqual(@as(u8, 0x87), k1[15]);
    for (k1[0..15]) |v| try std.testing.expectEqual(@as(u8, 0), v);
    try std.testing.expectEqual(@as(u8, 0x01), k2[14]);
    try std.testing.expectEqual(@as(u8, 0x0e), k2[15]);
    try std.testing.expectEqual(@as(i32, -1), proto.srsran_proto_zig_security_nia2_derive_subkeys(null, &k1, &k2));

    var aligned: u32 = 0;
    var byte_off: u32 = 0;
    var mask: u32 = 0;
    try std.testing.expectEqual(@as(i32, 0), proto.srsran_proto_zig_security_nia2_pad_info(8, &aligned, &byte_off, &mask));
    try std.testing.expectEqual(@as(u32, 1), aligned);
    try std.testing.expectEqual(@as(i32, 0), proto.srsran_proto_zig_security_nia2_pad_info(1, &aligned, &byte_off, &mask));
    try std.testing.expectEqual(@as(u32, 0), aligned);
    try std.testing.expectEqual(@as(u32, 9), byte_off);
    try std.testing.expectEqual(@as(u32, 0x80), mask);
    try std.testing.expectEqual(@as(i32, 0), proto.srsran_proto_zig_security_nia2_pad_info(0, &aligned, &byte_off, &mask));
    try std.testing.expectEqual(@as(u32, 0), aligned);
    try std.testing.expectEqual(@as(u32, 8), byte_off);
    try std.testing.expectEqual(@as(u32, 0x80), mask);

    try std.testing.expectEqual(@as(u32, 2), proto.srsran_proto_zig_security_integrity_engine_kind(1, 2, 1));
    try std.testing.expectEqual(@as(u32, 3), proto.srsran_proto_zig_security_integrity_engine_kind(1, 2, 0));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_security_integrity_engine_kind(1, 1, 1));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_security_integrity_engine_kind(0, 2, 1));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_security_ciphering_engine_kind(1, 1));
    try std.testing.expectEqual(@as(u32, 2), proto.srsran_proto_zig_security_ciphering_engine_kind(1, 2));
    try std.testing.expectEqual(@as(u32, 3), proto.srsran_proto_zig_security_ciphering_engine_kind(1, 3));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_security_ciphering_engine_kind(1, 0));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_security_ciphering_engine_kind(0, 1));
}

test "M14 P30 E2SM KPM/RC/CCC validation helpers" {
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_e2sm_kpm_granul_period_valid(1));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_e2sm_kpm_granul_period_valid(1000));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_e2sm_kpm_granul_period_valid(0));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_e2sm_kpm_action_style_supported(1));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_e2sm_kpm_action_style_supported(5));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_e2sm_kpm_action_style_supported(0));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_e2sm_kpm_action_style_supported(6));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_e2sm_rc_prb_quota_param_action(1));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_e2sm_rc_prb_quota_param_action(8));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_e2sm_rc_prb_quota_param_action(2));
    try std.testing.expectEqual(@as(u32, 2), proto.srsran_proto_zig_e2sm_rc_prb_quota_param_action(6));
    try std.testing.expectEqual(@as(u32, 3), proto.srsran_proto_zig_e2sm_rc_prb_quota_param_action(7));
    try std.testing.expectEqual(@as(u32, 4), proto.srsran_proto_zig_e2sm_rc_prb_quota_param_action(9));
    try std.testing.expectEqual(@as(u32, 5), proto.srsran_proto_zig_e2sm_rc_prb_quota_param_action(10));
    try std.testing.expectEqual(@as(u32, 6), proto.srsran_proto_zig_e2sm_rc_prb_quota_param_action(11));
    try std.testing.expectEqual(@as(u32, 7), proto.srsran_proto_zig_e2sm_rc_prb_quota_param_action(12));
    try std.testing.expectEqual(@as(u32, 8), proto.srsran_proto_zig_e2sm_rc_prb_quota_param_action(13));
    try std.testing.expectEqual(@as(u32, 9), proto.srsran_proto_zig_e2sm_rc_prb_quota_param_action(4));
    try std.testing.expectEqual(@as(u32, 9), proto.srsran_proto_zig_e2sm_rc_prb_quota_param_action(14));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_e2sm_rc_prb_quota_validate(0, 0, 0, 0, 0));
    try std.testing.expectEqual(@as(u32, 2), proto.srsran_proto_zig_e2sm_rc_prb_quota_validate(2, 1, 0, 0, 0));
    try std.testing.expectEqual(@as(u32, 3), proto.srsran_proto_zig_e2sm_rc_prb_quota_validate(2, 0, 1, 0, 0));
    try std.testing.expectEqual(@as(u32, 4), proto.srsran_proto_zig_e2sm_rc_prb_quota_validate(2, 0, 0, 1, 0));
    try std.testing.expectEqual(@as(u32, 5), proto.srsran_proto_zig_e2sm_rc_prb_quota_validate(2, 0, 0, 0, 1));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_e2sm_rc_prb_quota_validate(2, 0, 0, 0, 0));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_e2sm_rc_prb_quota_result_success(1, 1, 1));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_e2sm_rc_prb_quota_result_success(1, 0, 1));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_e2sm_rc_style_255_style_supported(10));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_e2sm_rc_style_255_style_supported(11));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_e2sm_rc_aggregate_success(1, 1));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_e2sm_rc_aggregate_success(1, 0));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_e2sm_ccc_control_style_valid(1));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_e2sm_ccc_control_style_valid(2));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_e2sm_ccc_control_style_valid(0));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_e2sm_ccc_control_style_valid(3));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_e2sm_ccc_cell_supported(1, 123));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_e2sm_ccc_cell_supported(0, 123));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_e2sm_ccc_cell_supported(1, 0));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_e2sm_ccc_rrm_res_type_supported(0));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_e2sm_ccc_rrm_res_type_supported(1));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_e2sm_ccc_rrm_res_type_supported(2));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_e2sm_ccc_rrm_res_type_supported(3));
}

test "M14 P31 F1AP F1-C notification and transaction-loss helpers" {
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_f1ap_pdcp_sn_already_notified(1, 10, 10));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_f1ap_pdcp_sn_already_notified(1, 12, 10));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_f1ap_pdcp_sn_already_notified(1, 9, 10));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_f1ap_pdcp_sn_already_notified(0, 12, 10));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_f1ap_notification_event_ready(5, 5));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_f1ap_notification_event_ready(4, 5));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_f1ap_notification_event_ready(6, 5));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_f1ap_rrc_delivery_report_due(7, 7));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_f1ap_rrc_delivery_report_due(7, 9));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_f1ap_rrc_delivery_report_due(8, 7));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_f1ap_tx_epoch_match(3, 3));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_f1ap_tx_epoch_match(3, 4));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_f1ap_transaction_loss_needed(1));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_f1ap_transaction_loss_needed(0));
}

test "M14 P32 ZUC keystream and integrity helper" {
    var key = [_]u8{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 };
    var iv = [_]u8{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 };
    var state = [_]u32{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 };
    proto.srsran_proto_zig_zuc_initialize(@ptrCast(&state), &key, &iv);
    var ks = [_]u32{ 0, 0 };
    proto.srsran_proto_zig_zuc_generate_keystream(@ptrCast(&state), 2, &ks);
    try std.testing.expectEqual(@as(u32, 0x27bede74), ks[0]);
    try std.testing.expectEqual(@as(u32, 0x018082da), ks[1]);

    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_security_integrity_action(0));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_security_integrity_action(1));
    try std.testing.expectEqual(@as(u32, 2), proto.srsran_proto_zig_security_integrity_action(2));
    try std.testing.expectEqual(@as(u32, 3), proto.srsran_proto_zig_security_integrity_action(3));
    try std.testing.expectEqual(@as(u32, 4), proto.srsran_proto_zig_security_integrity_action(4));
    const a = [_]u8{ 1, 2, 3, 4 };
    const b = [_]u8{ 1, 2, 3, 4 };
    const c = [_]u8{ 1, 2, 0, 4 };
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_security_mac_equal(&a, &b, 4));
    try std.testing.expectEqual(@as(u32, 0), proto.srsran_proto_zig_security_mac_equal(&a, &c, 4));
    try std.testing.expectEqual(@as(u32, 1), proto.srsran_proto_zig_security_mac_equal(null, null, 0));
}

test "M15 P35 SNOW 3G f9 standard vector" {
    const key = [_]u8{
        0x2b, 0xd6, 0x45, 0x9f, 0x82, 0xc5, 0xb3, 0x00,
        0x95, 0x2c, 0x49, 0x10, 0x48, 0x81, 0xff, 0x48,
    };
    const msg = [_]u8{
        0x33, 0x32, 0x34, 0x62, 0x63, 0x39, 0x38, 0x61, 0x37, 0x34, 0x79,
    };
    var mac = [_]u8{ 0, 0, 0, 0 };
    proto.srsran_proto_zig_s3g_f9(&mac, &key, 0x38a6f056, 0x1f << 27, 0, &msg, 88);
    try std.testing.expectEqual(@as(u8, 0x73), mac[0]);
    try std.testing.expectEqual(@as(u8, 0x1f), mac[1]);
    try std.testing.expectEqual(@as(u8, 0x11), mac[2]);
    try std.testing.expectEqual(@as(u8, 0x65), mac[3]);
}

test "M16 P47 ASN.1 PER bit codec conformance primitives" {
    var wstate: [32]u8 align(8) = undefined;
    var out = [_]u8{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 };
    proto.srsran_proto_zig_asn1_bit_writer_init(@ptrCast(&wstate), &out, out.len);
    try std.testing.expectEqual(@as(c_int, 0), proto.srsran_proto_zig_asn1_bit_writer_pack(@ptrCast(&wstate), 0xAB, 8));
    try std.testing.expectEqual(@as(c_int, 0), proto.srsran_proto_zig_asn1_bit_writer_pack(@ptrCast(&wstate), 0x5, 3));
    try std.testing.expectEqual(@as(c_int, 0), proto.srsran_proto_zig_asn1_bit_writer_pack(@ptrCast(&wstate), 0x3, 5));
    try std.testing.expectEqual(@as(u32, 2), proto.srsran_proto_zig_asn1_bit_writer_distance_bytes(@ptrCast(&wstate)));
    try std.testing.expectEqual(@as(u8, 0xAB), out[0]);
    try std.testing.expectEqual(@as(u8, 0xA3), out[1]);

    var rstate: [32]u8 align(8) = undefined;
    proto.srsran_proto_zig_asn1_bit_reader_init(@ptrCast(&rstate), &out, 2);
    var v: u64 = 0;
    try std.testing.expectEqual(@as(c_int, 0), proto.srsran_proto_zig_asn1_bit_reader_unpack(@ptrCast(&rstate), &v, 8));
    try std.testing.expectEqual(@as(u64, 0xAB), v);
    try std.testing.expectEqual(@as(c_int, 0), proto.srsran_proto_zig_asn1_bit_reader_unpack(@ptrCast(&rstate), &v, 3));
    try std.testing.expectEqual(@as(u64, 0x5), v);
    try std.testing.expectEqual(@as(c_int, 0), proto.srsran_proto_zig_asn1_bit_reader_unpack(@ptrCast(&rstate), &v, 5));
    try std.testing.expectEqual(@as(u64, 0x3), v);

    // Constrained whole number: aligned 0..255 and unaligned 0..7.
    var out2 = [_]u8{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 };
    proto.srsran_proto_zig_asn1_bit_writer_init(@ptrCast(&wstate), &out2, out2.len);
    try std.testing.expectEqual(@as(c_int, 0), proto.srsran_proto_zig_asn1_pack_constrained_whole_number(@ptrCast(&wstate), 0x5A, 0, 255, 1));
    try std.testing.expectEqual(@as(c_int, 0), proto.srsran_proto_zig_asn1_pack_constrained_whole_number(@ptrCast(&wstate), 5, 0, 7, 0));
    // 0x5A then 3-bit 101 => second byte 0b10100000 = 0xA0.
    try std.testing.expectEqual(@as(u8, 0x5A), out2[0]);
    try std.testing.expectEqual(@as(u8, 0xA0), out2[1]);
    proto.srsran_proto_zig_asn1_bit_reader_init(@ptrCast(&rstate), &out2, 2);
    try std.testing.expectEqual(@as(c_int, 0), proto.srsran_proto_zig_asn1_unpack_constrained_whole_number(@ptrCast(&rstate), 0, 255, 1, &v));
    try std.testing.expectEqual(@as(u64, 0x5A), v);
    try std.testing.expectEqual(@as(c_int, 0), proto.srsran_proto_zig_asn1_unpack_constrained_whole_number(@ptrCast(&rstate), 0, 7, 0, &v));
    try std.testing.expectEqual(@as(u64, 5), v);

    // Length determinant unaligned 128 -> 0x80 0x80.
    var out3 = [_]u8{ 0, 0, 0, 0, 0, 0, 0, 0 };
    proto.srsran_proto_zig_asn1_bit_writer_init(@ptrCast(&wstate), &out3, out3.len);
    try std.testing.expectEqual(@as(c_int, 0), proto.srsran_proto_zig_asn1_pack_length_determinant(@ptrCast(&wstate), 128, 0));
    try std.testing.expectEqual(@as(u8, 0x80), out3[0]);
    try std.testing.expectEqual(@as(u8, 0x80), out3[1]);
    var lv: u32 = 0;
    proto.srsran_proto_zig_asn1_bit_reader_init(@ptrCast(&rstate), &out3, 2);
    try std.testing.expectEqual(@as(c_int, 0), proto.srsran_proto_zig_asn1_unpack_length_determinant(@ptrCast(&rstate), 0, &lv));
    try std.testing.expectEqual(@as(u32, 128), lv);
}

test "M17 P65 NGAP Cause schema codec pilot" {
    const cases = [_]struct { choice: u32, value: u32 }{
        .{ .choice = 0, .value = 0 },
        .{ .choice = 0, .value = 44 },
        .{ .choice = 0, .value = 56 },
        .{ .choice = 1, .value = 0 },
        .{ .choice = 1, .value = 1 },
        .{ .choice = 2, .value = 4 },
        .{ .choice = 3, .value = 6 },
        .{ .choice = 4, .value = 5 },
    };
    for (cases) |c| {
        var buf: [16]u8 = @splat(0);
        var len: u32 = 0;
        try std.testing.expectEqual(@as(c_int, 0), proto.srsran_proto_zig_asn1_schema_ngap_cause_pack(&buf, buf.len, c.choice, c.value, &len));
        try std.testing.expect(len > 0 and len < buf.len);
        var choice: u32 = 0;
        var value: u32 = 0;
        try std.testing.expectEqual(@as(c_int, 0), proto.srsran_proto_zig_asn1_schema_ngap_cause_unpack(&buf, len, &choice, &value));
        try std.testing.expectEqual(c.choice, choice);
        try std.testing.expectEqual(c.value, value);
    }
    var buf: [16]u8 = @splat(0);
    var len: u32 = 0;
    try std.testing.expectEqual(@as(c_int, -1), proto.srsran_proto_zig_asn1_schema_ngap_cause_pack(&buf, buf.len, 5, 0, &len));
    try std.testing.expectEqual(@as(c_int, -1), proto.srsran_proto_zig_asn1_schema_ngap_cause_pack(&buf, buf.len, 0, 57, &len));
}

test "M17 P69 generated E1AP Cause schema codec" {
    const cases = [_]struct { choice: u32, value: u32 }{
        .{ .choice = 0, .value = 0 },
        .{ .choice = 0, .value = 24 },
        .{ .choice = 0, .value = 25 },
        .{ .choice = 0, .value = 39 },
        .{ .choice = 1, .value = 0 },
        .{ .choice = 1, .value = 2 },
        .{ .choice = 2, .value = 6 },
        .{ .choice = 3, .value = 4 },
    };
    for (cases) |c| {
        var buf: [16]u8 = @splat(0);
        var len: u32 = 0;
        try std.testing.expectEqual(@as(c_int, 0), proto.srsran_proto_zig_asn1_schema_e1ap_cause_pack(&buf, buf.len, c.choice, c.value, &len));
        try std.testing.expect(len > 0 and len < buf.len);
        var choice: u32 = 0;
        var value: u32 = 0;
        try std.testing.expectEqual(@as(c_int, 0), proto.srsran_proto_zig_asn1_schema_e1ap_cause_unpack(&buf, len, &choice, &value));
        try std.testing.expectEqual(c.choice, choice);
        try std.testing.expectEqual(c.value, value);
    }
    var buf: [16]u8 = @splat(0);
    var len: u32 = 0;
    try std.testing.expectEqual(@as(c_int, -1), proto.srsran_proto_zig_asn1_schema_e1ap_cause_pack(&buf, buf.len, 4, 0, &len));
    try std.testing.expectEqual(@as(c_int, -1), proto.srsran_proto_zig_asn1_schema_e1ap_cause_pack(&buf, buf.len, 0, 40, &len));
}

test "M17 P70 generated F1AP Cause schema codec" {
    const cases = [_]struct { choice: u32, value: u32 }{
        .{ .choice = 0, .value = 0 },
        .{ .choice = 0, .value = 10 },
        .{ .choice = 0, .value = 11 },
        .{ .choice = 0, .value = 40 },
        .{ .choice = 1, .value = 0 },
        .{ .choice = 1, .value = 3 },
        .{ .choice = 2, .value = 6 },
        .{ .choice = 3, .value = 4 },
    };
    for (cases) |c| {
        var buf: [16]u8 = @splat(0);
        var len: u32 = 0;
        try std.testing.expectEqual(@as(c_int, 0), proto.srsran_proto_zig_asn1_schema_f1ap_cause_pack(&buf, buf.len, c.choice, c.value, &len));
        try std.testing.expect(len > 0 and len < buf.len);
        var choice: u32 = 0;
        var value: u32 = 0;
        try std.testing.expectEqual(@as(c_int, 0), proto.srsran_proto_zig_asn1_schema_f1ap_cause_unpack(&buf, len, &choice, &value));
        try std.testing.expectEqual(c.choice, choice);
        try std.testing.expectEqual(c.value, value);
    }
    var buf: [16]u8 = @splat(0);
    var len: u32 = 0;
    try std.testing.expectEqual(@as(c_int, -1), proto.srsran_proto_zig_asn1_schema_f1ap_cause_pack(&buf, buf.len, 4, 0, &len));
    try std.testing.expectEqual(@as(c_int, -1), proto.srsran_proto_zig_asn1_schema_f1ap_cause_pack(&buf, buf.len, 0, 41, &len));
}

test "M17 P73 generated F1AP PosSRSInfo sequence codec" {
    const cases = [_]struct { ext: u32, value: i64 }{
        .{ .ext = 0, .value = 0 },
        .{ .ext = 0, .value = 1 },
        .{ .ext = 0, .value = 63 },
        .{ .ext = 1, .value = 31 },
    };
    for (cases) |c| {
        var buf: [16]u8 = @splat(0);
        var len: u32 = 0;
        try std.testing.expectEqual(@as(c_int, 0), proto.srsran_proto_zig_asn1_schema_f1ap_pos_srs_info_pack(&buf, buf.len, c.ext, c.value, &len));
        var ext: u32 = 0;
        var value: i64 = 0;
        try std.testing.expectEqual(@as(c_int, 0), proto.srsran_proto_zig_asn1_schema_f1ap_pos_srs_info_unpack(&buf, len, &ext, &value));
        try std.testing.expectEqual(c.ext, ext);
        try std.testing.expectEqual(c.value, value);
    }
    var buf: [16]u8 = @splat(0);
    var len: u32 = 0;
    try std.testing.expectEqual(@as(c_int, -1), proto.srsran_proto_zig_asn1_schema_f1ap_pos_srs_info_pack(&buf, buf.len, 0, 64, &len));
    try std.testing.expectEqual(@as(c_int, -1), proto.srsran_proto_zig_asn1_schema_f1ap_pos_srs_info_pack(&buf, buf.len, 0, -1, &len));
}

test "M17 P74 generated F1AP NR-CGI fixed octet and bitstring sequence codec" {
    const plmn = [_]u8{ 0x00, 0xF1, 0x10 };
    const cell = [_]u8{ 0x00, 0x00, 0x0B, 0xC6, 0x04 };
    var buf: [16]u8 = @splat(0);
    var len: u32 = 0;
    try std.testing.expectEqual(@as(c_int, 0), proto.srsran_proto_zig_asn1_schema_f1ap_nr_cgi_pack(&buf, buf.len, 0, 0, &plmn, &cell, &len));
    var ext: u32 = 0;
    var present: u32 = 0;
    var plmn_out: [3]u8 = @splat(0);
    var cell_out: [5]u8 = @splat(0);
    try std.testing.expectEqual(@as(c_int, 0), proto.srsran_proto_zig_asn1_schema_f1ap_nr_cgi_unpack(&buf, len, &ext, &present, &plmn_out, &cell_out));
    try std.testing.expectEqual(@as(u32, 0), ext);
    try std.testing.expectEqual(@as(u32, 0), present);
    try std.testing.expectEqualSlices(u8, &plmn, &plmn_out);
    try std.testing.expectEqualSlices(u8, &cell, &cell_out);
    try std.testing.expectEqual(@as(c_int, -1), proto.srsran_proto_zig_asn1_schema_f1ap_nr_cgi_pack(&buf, buf.len, 0, 1, &plmn, &cell, &len));
}

test "M17 P75 nested E1AP DRB-Failed-Item schema composition codec" {
    const cases = [_]struct { ext: u32, drb_id: i64, choice: u32, value: u32 }{
        .{ .ext = 0, .drb_id = 1, .choice = 0, .value = 0 },
        .{ .ext = 0, .drb_id = 32, .choice = 0, .value = 24 },
        .{ .ext = 1, .drb_id = 15, .choice = 0, .value = 39 },
        .{ .ext = 0, .drb_id = 7, .choice = 1, .value = 2 },
        .{ .ext = 0, .drb_id = 8, .choice = 2, .value = 6 },
        .{ .ext = 1, .drb_id = 9, .choice = 3, .value = 4 },
    };
    for (cases) |c| {
        var buf: [16]u8 = @splat(0);
        var len: u32 = 0;
        try std.testing.expectEqual(@as(c_int, 0), proto.srsran_proto_zig_asn1_schema_e1ap_drb_failed_item_ng_ran_pack(&buf, buf.len, c.ext, 0, c.drb_id, c.choice, c.value, &len));
        var ext: u32 = 0;
        var present: u32 = 0;
        var drb_id: i64 = 0;
        var choice: u32 = 0;
        var value: u32 = 0;
        try std.testing.expectEqual(@as(c_int, 0), proto.srsran_proto_zig_asn1_schema_e1ap_drb_failed_item_ng_ran_unpack(&buf, len, &ext, &present, &drb_id, &choice, &value));
        try std.testing.expectEqual(c.ext, ext);
        try std.testing.expectEqual(@as(u32, 0), present);
        try std.testing.expectEqual(c.drb_id, drb_id);
        try std.testing.expectEqual(c.choice, choice);
        try std.testing.expectEqual(c.value, value);
    }
    var buf: [16]u8 = @splat(0);
    var len: u32 = 0;
    try std.testing.expectEqual(@as(c_int, -1), proto.srsran_proto_zig_asn1_schema_e1ap_drb_failed_item_ng_ran_pack(&buf, buf.len, 0, 1, 1, 0, 0, &len));
}

test "M17 P80 generated variable octet string schema codec" {
    const payload = [_]u8{ 0xab, 0xcd, 0x01 };
    const raw_buf = [_]u8{0x5a};
    var buf: [64]u8 = @splat(0);
    var len: u32 = 0;
    try std.testing.expectEqual(@as(c_int, 0), proto.srsran_proto_zig_asn1_schema_selftest_var_octs_pack(&buf, buf.len, 1, &payload, payload.len, &raw_buf, 1, &len));
    var ext: u32 = 9;
    var p_out: [16]u8 = @splat(0);
    var p_len: u32 = 0;
    var r_out: [16]u8 = @splat(0);
    var r_len: u32 = 0;
    try std.testing.expectEqual(@as(c_int, 0), proto.srsran_proto_zig_asn1_schema_selftest_var_octs_unpack(&buf, len, &ext, &p_out, p_out.len, &p_len, &r_out, r_out.len, &r_len));
    try std.testing.expectEqual(@as(u32, 1), ext);
    try std.testing.expectEqual(@as(u32, 3), p_len);
    try std.testing.expectEqualSlices(u8, &payload, p_out[0..3]);
    try std.testing.expectEqual(@as(u32, 1), r_len);
    try std.testing.expectEqual(@as(u8, 0x5a), r_out[0]);
    try std.testing.expectEqual(@as(c_int, -1), proto.srsran_proto_zig_asn1_schema_selftest_var_octs_pack(&buf, buf.len, 0, &payload, 0, &raw_buf, 0, &len));
    try std.testing.expectEqual(@as(c_int, -1), proto.srsran_proto_zig_asn1_schema_selftest_var_octs_unpack(&buf, len, &ext, &p_out, 2, &p_len, &r_out, r_out.len, &r_len));

    var empty_len: u32 = 0;
    try std.testing.expectEqual(@as(c_int, 0), proto.srsran_proto_zig_asn1_schema_selftest_var_octs_pack(&buf, buf.len, 0, &payload, 2, &raw_buf, 0, &empty_len));
    try std.testing.expectEqual(@as(c_int, 0), proto.srsran_proto_zig_asn1_schema_selftest_var_octs_unpack(&buf, empty_len, &ext, &p_out, p_out.len, &p_len, &r_out, r_out.len, &r_len));
    try std.testing.expectEqual(@as(u32, 0), ext);
    try std.testing.expectEqual(@as(u32, 2), p_len);
    try std.testing.expectEqual(@as(u32, 0), r_len);
}

test "M17 P80 generated variable bitstring schema codec" {
    const bits = [_]u8{ 0x35, 0x02 };
    const bits_aligned = [_]u8{ 0xab, 0x03 };
    var buf: [64]u8 = @splat(0);
    var len: u32 = 0;
    try std.testing.expectEqual(@as(c_int, 0), proto.srsran_proto_zig_asn1_schema_selftest_var_bits_pack(&buf, buf.len, 0, &bits, 10, &bits_aligned, 10, &len));
    var ext: u32 = 9;
    var b_out: [8]u8 = @splat(0);
    var b_len: u32 = 0;
    var ba_out: [32]u8 = @splat(0);
    var ba_len: u32 = 0;
    try std.testing.expectEqual(@as(c_int, 0), proto.srsran_proto_zig_asn1_schema_selftest_var_bits_unpack(&buf, len, &ext, &b_out, 64, &b_len, &ba_out, 160, &ba_len));
    try std.testing.expectEqual(@as(u32, 0), ext);
    try std.testing.expectEqual(@as(u32, 10), b_len);
    try std.testing.expectEqual(@as(u8, 0x35), b_out[0]);
    try std.testing.expectEqual(@as(u8, 0x02), b_out[1]);
    try std.testing.expectEqual(@as(u32, 10), ba_len);
    try std.testing.expectEqual(@as(u8, 0xab), ba_out[0]);
    try std.testing.expectEqual(@as(u8, 0x03), ba_out[1]);
    try std.testing.expectEqual(@as(c_int, -1), proto.srsran_proto_zig_asn1_schema_selftest_var_bits_pack(&buf, buf.len, 0, &bits, 0, &bits_aligned, 10, &len));
    try std.testing.expectEqual(@as(c_int, -1), proto.srsran_proto_zig_asn1_schema_selftest_var_bits_pack(&buf, buf.len, 0, &bits, 25, &bits_aligned, 10, &len));
    try std.testing.expectEqual(@as(c_int, -1), proto.srsran_proto_zig_asn1_schema_selftest_var_bits_unpack(&buf, len, &ext, &b_out, 8, &b_len, &ba_out, 160, &ba_len));
}

test "M17 P80 generated sequence-of schema codec" {
    const ids = [_]i64{ 0, 5, 63 };
    const choices = [_]u32{ 0, 2 };
    const values = [_]u32{ 24, 6 };
    var buf: [64]u8 = @splat(0);
    var len: u32 = 0;
    try std.testing.expectEqual(@as(c_int, 0), proto.srsran_proto_zig_asn1_schema_selftest_seqof_pack(&buf, buf.len, 1, &ids, ids.len, &choices, &values, choices.len, &len));
    const good_buf = buf;
    const good_len = len;
    var ext: u32 = 9;
    var ids_out: [8]i64 = @splat(0);
    var ids_count: u32 = 0;
    var choices_out: [4]u32 = @splat(0);
    var values_out: [4]u32 = @splat(0);
    var causes_count: u32 = 0;
    try std.testing.expectEqual(@as(c_int, 0), proto.srsran_proto_zig_asn1_schema_selftest_seqof_unpack(&buf, len, &ext, &ids_out, ids_out.len, &ids_count, &choices_out, &values_out, values_out.len, &causes_count));
    try std.testing.expectEqual(@as(u32, 1), ext);
    try std.testing.expectEqual(@as(u32, 3), ids_count);
    try std.testing.expectEqualSlices(i64, &ids, ids_out[0..3]);
    try std.testing.expectEqual(@as(u32, 2), causes_count);
    try std.testing.expectEqualSlices(u32, &choices, choices_out[0..2]);
    try std.testing.expectEqualSlices(u32, &values, values_out[0..2]);
    try std.testing.expectEqual(@as(c_int, -1), proto.srsran_proto_zig_asn1_schema_selftest_seqof_pack(&buf, buf.len, 0, &ids, 5, &choices, &values, choices.len, &len));
    const bad_ids = [_]i64{64};
    try std.testing.expectEqual(@as(c_int, -1), proto.srsran_proto_zig_asn1_schema_selftest_seqof_pack(&buf, buf.len, 0, &bad_ids, 1, &choices, &values, 0, &len));
    try std.testing.expectEqual(@as(c_int, -1), proto.srsran_proto_zig_asn1_schema_selftest_seqof_unpack(&good_buf, good_len, &ext, &ids_out, 2, &ids_count, &choices_out, &values_out, values_out.len, &causes_count));
}

test "M17 P81 generated F1AP SuccessfulHOReportInformation-Item schema codec" {
    const container = [_]u8{ 0x00, 0x11, 0x22, 0x33 };
    var buf: [64]u8 = @splat(0);
    var len: u32 = 0;
    try std.testing.expectEqual(@as(c_int, 0), proto.srsran_proto_zig_asn1_schema_f1ap_successful_ho_report_info_item_pack(&buf, buf.len, 0, &container, 0, &len));
    try std.testing.expectEqual(@as(c_int, 0), proto.srsran_proto_zig_asn1_schema_f1ap_successful_ho_report_info_item_pack(&buf, buf.len, 0, &container, container.len, &len));
    var present: u32 = 9;
    var out: [16]u8 = @splat(0);
    var out_len: u32 = 0;
    try std.testing.expectEqual(@as(c_int, 0), proto.srsran_proto_zig_asn1_schema_f1ap_successful_ho_report_info_item_unpack(&buf, len, &present, &out, out.len, &out_len));
    try std.testing.expectEqual(@as(u32, 0), present);
    try std.testing.expectEqual(@as(u32, 4), out_len);
    try std.testing.expectEqualSlices(u8, &container, out[0..4]);
    try std.testing.expectEqual(@as(c_int, -1), proto.srsran_proto_zig_asn1_schema_f1ap_successful_ho_report_info_item_pack(&buf, buf.len, 1, &container, 4, &len));
    try std.testing.expectEqual(@as(c_int, -1), proto.srsran_proto_zig_asn1_schema_f1ap_successful_ho_report_info_item_unpack(&buf, len, &present, &out, 3, &out_len));
}

test "M17 P82 generated multi-level nested sequence schema codec" {
    var buf: [16]u8 = @splat(0);
    var len: u32 = 0;
    try std.testing.expectEqual(@as(c_int, 0), proto.srsran_proto_zig_asn1_schema_selftest_nested_root_pack(&buf, buf.len, 1, 0, 9, 5, 2, &len));
    var mid_ext: u32 = 9;
    var leaf_ext: u32 = 9;
    var leaf_id: i64 = -1;
    var tag: i64 = -1;
    var trailer: i64 = -1;
    try std.testing.expectEqual(@as(c_int, 0), proto.srsran_proto_zig_asn1_schema_selftest_nested_root_unpack(&buf, len, &mid_ext, &leaf_ext, &leaf_id, &tag, &trailer));
    try std.testing.expectEqual(@as(u32, 1), mid_ext);
    try std.testing.expectEqual(@as(u32, 0), leaf_ext);
    try std.testing.expectEqual(@as(i64, 9), leaf_id);
    try std.testing.expectEqual(@as(i64, 5), tag);
    try std.testing.expectEqual(@as(i64, 2), trailer);
    try std.testing.expectEqual(@as(c_int, -1), proto.srsran_proto_zig_asn1_schema_selftest_nested_root_pack(&buf, buf.len, 1, 0, 9, 5, 4, &len));
    try std.testing.expectEqual(@as(c_int, -1), proto.srsran_proto_zig_asn1_schema_selftest_nested_root_pack(&buf, buf.len, 1, 0, 16, 5, 2, &len));
    try std.testing.expectEqual(@as(c_int, 0), proto.srsran_proto_zig_asn1_schema_selftest_nested_mid_pack(&buf, buf.len, 1, 1, 7, 3, &len));
    var ext: u32 = 9;
    var nested_ext: u32 = 9;
    var nested_id: i64 = -1;
    var mid_tag: i64 = -1;
    try std.testing.expectEqual(@as(c_int, 0), proto.srsran_proto_zig_asn1_schema_selftest_nested_mid_unpack(&buf, len, &ext, &nested_ext, &nested_id, &mid_tag));
    try std.testing.expectEqual(@as(u32, 1), ext);
    try std.testing.expectEqual(@as(u32, 1), nested_ext);
    try std.testing.expectEqual(@as(i64, 7), nested_id);
    try std.testing.expectEqual(@as(i64, 3), mid_tag);
}

test "M17 P82 generated top-level IE container composition schema codec" {
    const choices = [_]u32{ 0, 2 };
    const values = [_]u32{ 24, 6 };
    var buf: [32]u8 = @splat(0);
    var len: u32 = 0;
    try std.testing.expectEqual(@as(c_int, 0), proto.srsran_proto_zig_asn1_schema_selftest_top_container_pack(&buf, buf.len, 1, 0, 3, 4, &choices, &values, 2, &len));
    var mid_ext: u32 = 9;
    var leaf_ext: u32 = 9;
    var leaf_id: i64 = -1;
    var tag: i64 = -1;
    var c_out: [4]u32 = @splat(0);
    var v_out: [4]u32 = @splat(0);
    var count: u32 = 0;
    try std.testing.expectEqual(@as(c_int, 0), proto.srsran_proto_zig_asn1_schema_selftest_top_container_unpack(&buf, len, &mid_ext, &leaf_ext, &leaf_id, &tag, &c_out, &v_out, v_out.len, &count));
    try std.testing.expectEqual(@as(u32, 1), mid_ext);
    try std.testing.expectEqual(@as(u32, 0), leaf_ext);
    try std.testing.expectEqual(@as(i64, 3), leaf_id);
    try std.testing.expectEqual(@as(i64, 4), tag);
    try std.testing.expectEqual(@as(u32, 2), count);
    try std.testing.expectEqualSlices(u32, &choices, c_out[0..2]);
    try std.testing.expectEqualSlices(u32, &values, v_out[0..2]);
    try std.testing.expectEqual(@as(c_int, -1), proto.srsran_proto_zig_asn1_schema_selftest_top_container_pack(&buf, buf.len, 1, 0, 3, 4, &choices, &values, 3, &len));
}

test "M17 P83 generated F1AP deactiv trace protocol IE container schema codec" {
    const trace = [_]u8{ 0x01, 0x02, 0x03, 0x04, 0x05, 0x06, 0x07, 0x08 };
    var buf: [64]u8 = @splat(0);
    var len: u32 = 0;
    try std.testing.expectEqual(@as(c_int, 0), proto.srsran_proto_zig_asn1_schema_f1ap_deactiv_trace_ies_container_pack(&buf, buf.len, 0x12345678, 0x9abcdef0, &trace, &len));
    var cu: i64 = -1;
    var du: i64 = -1;
    var tr: [8]u8 = @splat(0);
    try std.testing.expectEqual(@as(c_int, 0), proto.srsran_proto_zig_asn1_schema_f1ap_deactiv_trace_ies_container_unpack(&buf, len, &cu, &du, &tr));
    try std.testing.expectEqual(@as(i64, 0x12345678), cu);
    try std.testing.expectEqual(@as(i64, 0x9abcdef0), du);
    try std.testing.expectEqualSlices(u8, &trace, &tr);
    try std.testing.expectEqual(@as(c_int, -1), proto.srsran_proto_zig_asn1_schema_f1ap_deactiv_trace_ies_container_pack(&buf, buf.len, 0x100000000, 1, &trace, &len));
    try std.testing.expectEqual(@as(c_int, -1), proto.srsran_proto_zig_asn1_schema_f1ap_deactiv_trace_ies_container_pack(&buf, buf.len, 1, 1, null, &len));
}

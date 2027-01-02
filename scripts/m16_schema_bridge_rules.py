#!/usr/bin/env python3
"""Shared audit rules for schema-codec linker bridges and generated C++ flat adapters."""
from __future__ import annotations

ADAPTER_HEADER = "srsran/asn1/generated_schema_adapters.h"
ADAPTER_NAMESPACE = "srsran::asn1_schema_adapters"


def bridge_uses_generated_cpp_adapter(bridge: str, schema: str, adapter: str | None = None) -> bool:
    adapter_name = adapter or schema
    return (
        f'#include "{ADAPTER_HEADER}"' in bridge
        and f"{ADAPTER_NAMESPACE}::pack_{adapter_name}(" in bridge
        and f"{ADAPTER_NAMESPACE}::unpack_{adapter_name}(" in bridge
        and f"srsran_proto_zig_asn1_schema_{schema}_pack(" not in bridge
        and f"srsran_proto_zig_asn1_schema_{schema}_unpack(" not in bridge
        and '#include "srsran/zig/proto.h"' not in bridge
        and '#include "srsran/asn1/schema_codec_bit_io.h"' in bridge
        and "schema_codec_io::pack_bits(" in bridge
        and "bref->pack(bit, 1)" not in bridge
    )


def generated_cpp_adapter_contract(spec: dict, header: str) -> bool:
    names = [s["name"] for s in spec.get("schemas", [])]
    names += [e["name"] if isinstance(e, dict) else e for e in spec.get("external_schema_adapters", [])]
    for name in names:
        if f"inline int pack_{name}(uint8_t* out, uint32_t cap," not in header:
            return False
        if f"inline int unpack_{name}(const uint8_t* in, uint32_t len," not in header:
            return False
        if f"return srsran_proto_zig_asn1_schema_{name}_pack(" not in header:
            return False
        if f"return srsran_proto_zig_asn1_schema_{name}_unpack(" not in header:
            return False
    return True


BUILTIN_BRIDGES = [
    ("ngap_cause", "ngap_cause"),
    ("e1ap_cause", "e1ap_cause"),
    ("f1ap_cause", "f1ap_cause"),
    ("f1ap_pos_srs_info", "f1ap_pos_srs_info"),
    ("f1ap_nr_cgi", "f1ap_nr_cgi"),
    ("e1ap_drb_failed_item_ng_ran", "e1ap_drb_failed_item_ng_ran"),
]

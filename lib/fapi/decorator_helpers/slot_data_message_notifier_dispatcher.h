#pragma once

#include "srsran/fapi/slot_data_message_notifier.h"
#include "slot_data_message_notifier_dummy.h"
#ifdef SRSRAN_USE_ZIG_FAPI
#include "srsran/zig/fapi.h"
#endif

namespace srsran {
namespace fapi {

class slot_data_message_notifier_dispatcher : public slot_data_message_notifier
{
  slot_data_message_notifier* notifier = nullptr;

  static slot_data_message_notifier& dummy_notifier()
  {
    static slot_data_message_notifier_dummy dummy;
    return dummy;
  }

public:
  slot_data_message_notifier_dispatcher() : notifier(&dummy_notifier()) {}

  void on_rx_data_indication(const rx_data_indication_message& msg) override
  {
#ifdef SRSRAN_USE_ZIG_FAPI
    if (srsran_fapi_zig_p4_ptr_valid(notifier) != 0) {
      notifier->on_rx_data_indication(msg);
    }
#else
    notifier->on_rx_data_indication(msg);
#endif
  }
  void on_crc_indication(const crc_indication_message& msg) override { notifier->on_crc_indication(msg); }
  void on_uci_indication(const uci_indication_message& msg) override { notifier->on_uci_indication(msg); }
  void on_srs_indication(const srs_indication_message& msg) override { notifier->on_srs_indication(msg); }
  void on_rach_indication(const rach_indication_message& msg) override { notifier->on_rach_indication(msg); }
  void set_slot_data_message_notifier(slot_data_message_notifier& data_notifier) { notifier = &data_notifier; }
};

} // namespace fapi
} // namespace srsran

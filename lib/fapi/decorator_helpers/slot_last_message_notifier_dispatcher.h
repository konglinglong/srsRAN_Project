#pragma once

#include "srsran/fapi/slot_last_message_notifier.h"
#include "slot_last_message_notifier_dummy.h"
#ifdef SRSRAN_USE_ZIG_FAPI
#include "srsran/zig/fapi.h"
#endif

namespace srsran {
namespace fapi {

class slot_last_message_notifier_dispatcher : public slot_last_message_notifier
{
  slot_last_message_notifier* notifier = nullptr;

  static slot_last_message_notifier& dummy_notifier()
  {
    static slot_last_message_notifier_dummy dummy;
    return dummy;
  }

public:
  slot_last_message_notifier_dispatcher() : notifier(&dummy_notifier()) {}

  void on_last_message(slot_point slot) override
  {
#ifdef SRSRAN_USE_ZIG_FAPI
    if (srsran_fapi_zig_p4_ptr_valid(notifier) != 0) {
      notifier->on_last_message(slot);
    }
#else
    notifier->on_last_message(slot);
#endif
  }

  void set_slot_last_message_notifier(slot_last_message_notifier& last_msg_notifier) { notifier = &last_msg_notifier; }
};

} // namespace fapi
} // namespace srsran

#pragma once

#include "srsran/fapi/error_message_notifier.h"
#include "error_notifier_dummy.h"
#ifdef SRSRAN_USE_ZIG_FAPI
#include "srsran/zig/fapi.h"
#endif

namespace srsran {
namespace fapi {

class error_message_notifier_dispatcher : public error_message_notifier
{
  error_message_notifier* notifier = nullptr;

  static error_message_notifier& dummy_notifier()
  {
    static error_message_notifier_dummy dummy;
    return dummy;
  }

public:
  error_message_notifier_dispatcher() : notifier(&dummy_notifier()) {}

  void on_error_indication(const error_indication_message& msg) override
  {
#ifdef SRSRAN_USE_ZIG_FAPI
    if (srsran_fapi_zig_p4_ptr_valid(notifier) != 0) {
      notifier->on_error_indication(msg);
    }
#else
    notifier->on_error_indication(msg);
#endif
  }

  void set_error_message_notifier(error_message_notifier& error_notifier) { notifier = &error_notifier; }
};

} // namespace fapi
} // namespace srsran

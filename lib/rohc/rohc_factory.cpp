#include "srsran/rohc/rohc_factory.h"
#ifdef SRSRAN_USE_ZIG_RAN
#include "srsran/zig/ran.h"
#endif
#ifdef ENABLE_ROHC_LIB
#include "rohc_lib/rohc_lib_engine.h"
#endif
#ifdef SRSRAN_USE_ZIG_RAN
namespace {
[[maybe_unused]] const uint32_t srsran_ran_p7_anchor_value = srsran_ran_zig_p7_anchor();
} // namespace
#endif

using namespace srsran;
using namespace srsran::rohc;

std::unique_ptr<rohc_engine> srsran::rohc::create_rohc_engine()
{
#ifdef ENABLE_ROHC_LIB
  return std::make_unique<rohc_lib_engine>();
#else
  return nullptr;
#endif
}

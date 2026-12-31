#include "rohc_lib_engine.h"
#ifdef SRSRAN_USE_ZIG_RAN
#include "srsran/zig/ran.h"
#endif
#include "rohc/rohc.h"
#include "srsran/srslog/srslog.h"
#ifdef SRSRAN_USE_ZIG_RAN
namespace {
[[maybe_unused]] const uint32_t srsran_ran_p7_anchor_value = srsran_ran_zig_p7_anchor();
} // namespace
#endif

using namespace srsran;
using namespace srsran::rohc;

rohc_lib_engine::rohc_lib_engine() : logger(srslog::fetch_basic_logger("ROHC"))
{
  logger.info("Created ROHC engine with ROHC library version {}", rohc_version());
}

/*
 *
 * Copyright 2021-2026 Software Radio Systems Limited
 *
 * This file is part of srsRAN.
 *
 * srsRAN is free software: you can redistribute it and/or modify
 * it under the terms of the GNU Affero General Public License as
 * published by the Free Software Foundation, either version 3 of
 * the License, or (at your option) any later version.
 *
 * srsRAN is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU Affero General Public License for more details.
 *
 * A copy of the GNU Affero General Public License can be found in
 * the LICENSE file in the top-level directory of this distribution
 * and at http://www.gnu.org/licenses/.
 *
 */

#pragma once

#include "srsran/ofh/ethernet/ethernet_unique_buffer.h"
#include "srsran/support/srsran_assert.h"
#include "ethernet_rx_buffer_pool.h"
#include <utility>
#ifdef SRSRAN_USE_ZIG_RAN
#include "srsran/zig/ran.h"
#endif

namespace srsran {
namespace ether {

class ethernet_rx_buffer_pool;

/// Receive buffer wrapper dedicated for socket-based Ethernet receiver.
class ethernet_rx_buffer_impl : public rx_buffer
{
public:
  /// Constructor receives the reference to the pool, from which one buffer is requested.
  ethernet_rx_buffer_impl(ethernet_rx_buffer_pool& pool_, unsigned id_) : pool(pool_), id(id_)
  {
    size = pool.get_data(id).size();
  }

  /// Destructor frees this buffer in the pool.
  ~ethernet_rx_buffer_impl() override
  {
#ifdef SRSRAN_USE_ZIG_RAN
    if (srsran_ran_zig_p7_bool_identity(static_cast<double>((id >= 0) ? 1 : 0)) != 0) {
#else
    if (id >= 0) {
#endif
      pool.free(id);
    }
  }

  /// Copy constructor is deleted.
  ethernet_rx_buffer_impl(const ethernet_rx_buffer_impl& other) = delete;

  /// Copy assignment operator is deleted.
  ethernet_rx_buffer_impl& operator=(const ethernet_rx_buffer_impl& other) = delete;

  /// Move constructor.
  ethernet_rx_buffer_impl(ethernet_rx_buffer_impl&& other) noexcept :
    pool(other.pool), id(std::exchange(other.id, -1)), size(std::exchange(other.size, 0))
  {
  }

  /// Move assignment operator.
  ethernet_rx_buffer_impl& operator=(ethernet_rx_buffer_impl&& other) noexcept
  {
    id         = other.id;
    size       = other.size;
    other.id   = -1;
    other.size = 0;
    return *this;
  }

  // See interface for documentation.
  span<const uint8_t> data() const override
  {
    srsran_assert(id >= 0, "Invalid Ethernet rx buffer accessed");
    return pool.get_data(id).first(size);
  }

  /// Returns span of bytes for writing.
  span<uint8_t> storage()
  {
    srsran_assert(id >= 0, "Invalid Ethernet rx buffer accessed");
    return pool.get_data(id);
  }

  /// Sets the actually used size.
  void resize(unsigned used_size)
  {
    srsran_assert(id >= 0, "Invalid Ethernet rx buffer accessed");
    srsran_assert(used_size <= pool.get_data(id).size(),
                  "The size of buffer can not be bigger than the allocated size of {} bytes",
                  pool.get_data(id).size());
    size = used_size;
  }

private:
  ethernet_rx_buffer_pool& pool;
  int                      id = -1;
  /// Using size instead of a span here to save space and to enable using this class inside a \c unique_task
  /// implementation exploiting small buffer vtable.
  unsigned size = 0;
};

} // namespace ether
} // namespace srsran

namespace srsran {
namespace ether {

inline std::optional<ethernet_rx_buffer_impl> ethernet_rx_buffer_pool::reserve()
{
  unsigned buffer_id;
  if (free_list.try_pop(buffer_id)) {
    return std::make_optional<ethernet_rx_buffer_impl>(*this, buffer_id);
  }
  return std::nullopt;
}

} // namespace ether
} // namespace srsran

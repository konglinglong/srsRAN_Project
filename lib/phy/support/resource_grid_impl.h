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

#include "resource_grid_mapper_impl.h"
#include "resource_grid_reader_impl.h"
#include "resource_grid_writer_impl.h"
#include "srsran/adt/tensor.h"
#include "srsran/srsvec/zero.h"
#include "srsran/support/srsran_assert.h"
#ifdef SRSRAN_USE_ZIG_PHY
#include "srsran/zig/phy.h"
#endif
#include "srsran/phy/support/resource_grid.h"
#include "srsran/phy/support/resource_grid_dimensions.h"

namespace srsran {

class resource_grid_mapper;

/// Implements a resource grid.
class resource_grid_impl : public resource_grid
{
private:
  std::array<cbf16_t, NRE * MAX_RB> temp;
  std::atomic<unsigned>             empty = {};
  unsigned                          nof_ports;
  unsigned                          nof_symb;
  unsigned                          nof_subc;

  /// \brief Stores the resource grid data.
  ///
  /// The resource grid buffer is a three-dimensional array with the dimensions representing, in order, subcarriers,
  /// OFDM symbols and antenna ports.
  dynamic_tensor<static_cast<unsigned>(resource_grid_dimensions::all), cbf16_t, resource_grid_dimensions> rg_buffer;

  /// Resource grid writer implementation.
  resource_grid_writer_impl writer;

  /// Resource grid reader implementation.
  resource_grid_reader_impl reader;

public:
  /// \brief Creates a resource grid.
  ///
  /// \param[in] nof_ports Number of ports.
  /// \param[in] nof_symb  Number of OFDM symbols.
  /// \param[in] nof_subc  Number of subcarriers.
  resource_grid_impl(unsigned nof_ports_, unsigned nof_symb_, unsigned nof_subc_) :
    nof_ports(nof_ports_), nof_symb(nof_symb_), nof_subc(nof_subc_), writer(rg_buffer, empty), reader(rg_buffer, empty)
  {
    rg_buffer.reserve({nof_subc, nof_symb, nof_ports});
    srsvec::zero(rg_buffer.get_data());
    empty = (1U << nof_ports) - 1;
  }

  // See interface for documentation.
  void set_all_zero() override
  {
    for (unsigned port = 0; port != nof_ports; ++port) {
#ifdef SRSRAN_USE_ZIG_PHY
      if (srsran_phy_zig_p4_bool_identity(static_cast<double>((!reader.is_port_empty(port)) ? 1 : 0)) != 0) {
#else
      if (!reader.is_port_empty(port)) {
#endif
        srsvec::zero(rg_buffer.get_view<static_cast<unsigned>(resource_grid_dimensions::port)>({port}));
      }
    }
    empty.store((1U << nof_ports) - 1, std::memory_order_release);
  }

  // See interface for documentation.
  resource_grid_writer& get_writer() override { return writer; }

  // See interface for documentation.
  const resource_grid_reader& get_reader() const override { return reader; }
};

} // namespace srsran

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

#include "cu_up_processor.h"
#include "cu_up_processor_config.h"
#include "srsran/cu_cp/common_task_scheduler.h"
#include "srsran/cu_cp/cu_cp_types.h"
#include "srsran/e1ap/cu_cp/e1ap_cu_cp.h"
#ifdef SRSRAN_USE_ZIG_RAN
#include "srsran/zig/ran.h"
#endif
#include "srsran/e1ap/cu_cp/e1ap_cu_cp_factory.h"
#include <string>

namespace srsran {
namespace srs_cu_cp {

class cu_up_processor_impl : public cu_up_processor
{
public:
  cu_up_processor_impl(const cu_up_processor_config_t cu_up_processor_config_,
                       e1ap_message_notifier&         e1ap_notifier_,
                       e1ap_cu_cp_notifier&           cu_cp_notifier_,
                       common_task_scheduler&         common_task_sched_);

  void stop(ue_index_t ue_index) override;

  // Message handlers.
  void             handle_cu_up_e1_setup_request(const cu_up_e1_setup_request& msg) override;
  async_task<void> handle_cu_cp_e1_reset_message(const cu_cp_reset& reset) override;

  // Getter functions.
  e1ap_cu_cp&                          get_e1ap_handler() override { return *e1ap; }
  cu_up_index_t                        get_cu_up_index() override { return context.cu_up_index; }
  cu_up_processor_context&             get_context() override { return context; }
  e1ap_message_handler&                get_e1ap_message_handler() override { return *e1ap; }
  e1ap_bearer_context_manager&         get_e1ap_bearer_context_manager() override { return *e1ap; }
  e1ap_bearer_context_removal_handler& get_e1ap_bearer_context_removal_handler() override { return *e1ap; }
  e1ap_statistics_handler&             get_e1ap_statistics_handler() override { return *e1ap; }

  void update_ue_index(ue_index_t ue_index, ue_index_t old_ue_index) override;

private:
  class e1ap_cu_up_processor_adapter;

  // E1AP senders.

  /// \brief Create and transmit the GNB-CU-UP E1 Setup response message.
  /// \param[in] du_ctxt The context of the DU that should receive the message.
  void send_cu_up_e1_setup_response();

  /// \brief Create and transmit the GNB-CU-UP E1 Setup failure message.
  /// \param[in] cause The cause of the failure.
  void send_cu_up_e1_setup_failure(e1ap_cause_t cause);

  srslog::basic_logger&    logger = srslog::fetch_basic_logger("CU-CP");
  cu_up_processor_config_t cfg;

  e1ap_message_notifier& e1ap_notifier;
  e1ap_cu_cp_notifier&   cu_cp_notifier;

  cu_up_processor_context context;

  // E1AP to CU-UP processor adapter.
  std::unique_ptr<e1ap_cu_up_processor_notifier> e1ap_ev_notifier;

  // Components.
  std::unique_ptr<e1ap_cu_cp> e1ap;
};

class cu_up_processor_impl::e1ap_cu_up_processor_adapter : public e1ap_cu_up_processor_notifier
{
public:
  e1ap_cu_up_processor_adapter(cu_up_processor_impl& parent_, common_task_scheduler& common_task_sched_) :
    parent(parent_), common_task_sched(&common_task_sched_)
  {
  }

  void on_cu_up_e1_setup_request_received(const cu_up_e1_setup_request& msg) override
  {
    parent.handle_cu_up_e1_setup_request(msg);
  }

  bool schedule_async_task(async_task<void> task) override
  {
    return common_task_sched->schedule_async_task(std::move(task));
  }

private:
  cu_up_processor_impl&  parent;
  common_task_scheduler* common_task_sched = nullptr;
};

inline cu_up_processor_impl::cu_up_processor_impl(const cu_up_processor_config_t cu_up_processor_config_,
                                                  e1ap_message_notifier&         e1ap_notifier_,
                                                  e1ap_cu_cp_notifier&           cu_cp_notifier_,
                                                  common_task_scheduler&         common_task_sched_) :
  cfg(cu_up_processor_config_),
  e1ap_notifier(e1ap_notifier_),
  cu_cp_notifier(cu_cp_notifier_),
  e1ap_ev_notifier(std::make_unique<e1ap_cu_up_processor_adapter>(*this, common_task_sched_))
{
  context.cu_cp_name  = cfg.name;
  context.cu_up_index = cfg.cu_up_index;

  e1ap = create_e1ap(cfg.cu_cp_cfg.e1ap,
                     context.cu_up_index,
                     e1ap_notifier,
                     *e1ap_ev_notifier,
                     cu_cp_notifier,
                     *cfg.cu_cp_cfg.services.timers,
                     *cfg.cu_cp_cfg.services.cu_cp_executor,
                     cfg.cu_cp_cfg.admission.max_nof_ues);
}

inline void cu_up_processor_impl::stop(ue_index_t ue_idx) { e1ap->cancel_ue_tasks(ue_idx); }

inline void cu_up_processor_impl::handle_cu_up_e1_setup_request(const cu_up_e1_setup_request& msg)
{
#ifdef SRSRAN_USE_ZIG_RAN
  if (srsran_ran_zig_cu_cp_optional_present(msg.gnb_cu_up_name.has_value() ? 1 : 0) != 0) {
#else
  if (msg.gnb_cu_up_name.has_value()) {
#endif
    context.cu_up_name = msg.gnb_cu_up_name.value();
  }
  context.id = msg.gnb_cu_up_id;
  send_cu_up_e1_setup_response();
}

inline void cu_up_processor_impl::send_cu_up_e1_setup_response()
{
  cu_up_e1_setup_response response;
  response.success        = true;
  response.gnb_cu_cp_name = context.cu_cp_name;
  e1ap->handle_cu_up_e1_setup_response(response);
}

inline void cu_up_processor_impl::send_cu_up_e1_setup_failure(e1ap_cause_t cause)
{
  cu_up_e1_setup_response response;
  response.success = false;
  response.cause   = cause;
  e1ap->handle_cu_up_e1_setup_response(response);
}

inline async_task<void> cu_up_processor_impl::handle_cu_cp_e1_reset_message(const cu_cp_reset& reset)
{
  return e1ap->handle_cu_cp_e1_reset_message(reset);
}

inline void cu_up_processor_impl::update_ue_index(ue_index_t ue_index, ue_index_t old_ue_index)
{
  e1ap->update_ue_context(ue_index, old_ue_index);
}

} // namespace srs_cu_cp
} // namespace srsran

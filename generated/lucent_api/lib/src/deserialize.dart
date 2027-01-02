import 'package:lucent_api/src/model/account_email_response.dart';
import 'package:lucent_api/src/model/account_response.dart';
import 'package:lucent_api/src/model/account_response_linked_identities.dart';
import 'package:lucent_api/src/model/admin_admin_list_response.dart';
import 'package:lucent_api/src/model/admin_admin_list_response_items.dart';
import 'package:lucent_api/src/model/admin_admin_summary.dart';
import 'package:lucent_api/src/model/admin_analysis_refresh_data.dart';
import 'package:lucent_api/src/model/admin_analysis_refresh_data_bullets.dart';
import 'package:lucent_api/src/model/admin_analysis_refresh_data_metrics.dart';
import 'package:lucent_api/src/model/admin_analysis_refresh_data_metrics_observed_metric.dart';
import 'package:lucent_api/src/model/admin_analysis_refresh_pending_data.dart';
import 'package:lucent_api/src/model/admin_analysis_refresh_read_data.dart';
import 'package:lucent_api/src/model/admin_analysis_refresh_read_data_analysis.dart';
import 'package:lucent_api/src/model/admin_analysis_refresh_read_data_analysis_bullets.dart';
import 'package:lucent_api/src/model/admin_analysis_refresh_read_data_analysis_metrics.dart';
import 'package:lucent_api/src/model/admin_analysis_refresh_read_data_analysis_metrics_observed_metric.dart';
import 'package:lucent_api/src/model/admin_analysis_refresh_ready_data.dart';
import 'package:lucent_api/src/model/admin_analysis_refresh_ready_data_analysis.dart';
import 'package:lucent_api/src/model/admin_analysis_refresh_ready_data_analysis_bullets.dart';
import 'package:lucent_api/src/model/admin_analysis_refresh_ready_data_analysis_metrics.dart';
import 'package:lucent_api/src/model/admin_analysis_refresh_ready_data_analysis_metrics_observed_metric.dart';
import 'package:lucent_api/src/model/admin_audit_log_list_response.dart';
import 'package:lucent_api/src/model/admin_audit_log_list_response_items.dart';
import 'package:lucent_api/src/model/admin_connector_list_response.dart';
import 'package:lucent_api/src/model/admin_connector_list_response_items.dart';
import 'package:lucent_api/src/model/admin_connector_probe_response.dart';
import 'package:lucent_api/src/model/admin_connector_probe_response_connector.dart';
import 'package:lucent_api/src/model/admin_connector_summary.dart';
import 'package:lucent_api/src/model/admin_dependencies.dart';
import 'package:lucent_api/src/model/admin_dependencies_capabilities.dart';
import 'package:lucent_api/src/model/admin_dependencies_capabilities_sidecar_backends.dart';
import 'package:lucent_api/src/model/admin_dependencies_health.dart';
import 'package:lucent_api/src/model/admin_dependencies_health_details_value.dart';
import 'package:lucent_api/src/model/admin_dependencies_lightrag.dart';
import 'package:lucent_api/src/model/admin_dependencies_mem0.dart';
import 'package:lucent_api/src/model/admin_dependencies_postgres_extensions.dart';
import 'package:lucent_api/src/model/admin_dependencies_postgres_extensions_extensions.dart';
import 'package:lucent_api/src/model/admin_dependencies_semantica.dart';
import 'package:lucent_api/src/model/admin_export_retry_response.dart';
import 'package:lucent_api/src/model/admin_knowledge_imports_summary.dart';
import 'package:lucent_api/src/model/admin_knowledge_imports_summary_recent.dart';
import 'package:lucent_api/src/model/admin_legal_document.dart';
import 'package:lucent_api/src/model/admin_legal_document_item.dart';
import 'package:lucent_api/src/model/admin_lightrag_reindex_response.dart';
import 'package:lucent_api/src/model/admin_metrics_overview.dart';
import 'package:lucent_api/src/model/admin_metrics_overview_users.dart';
import 'package:lucent_api/src/model/admin_notification_send_response.dart';
import 'package:lucent_api/src/model/admin_notification_send_response_results.dart';
import 'package:lucent_api/src/model/admin_push_delivery_list_response.dart';
import 'package:lucent_api/src/model/admin_push_delivery_list_response_items.dart';
import 'package:lucent_api/src/model/admin_push_retry_response.dart';
import 'package:lucent_api/src/model/admin_qa_chunk.dart';
import 'package:lucent_api/src/model/admin_qa_chunk_list_response.dart';
import 'package:lucent_api/src/model/admin_qa_chunk_list_response_items.dart';
import 'package:lucent_api/src/model/admin_resource_list_response.dart';
import 'package:lucent_api/src/model/admin_retention_run_response.dart';
import 'package:lucent_api/src/model/admin_runtime_config_snapshot.dart';
import 'package:lucent_api/src/model/admin_safety_tip.dart';
import 'package:lucent_api/src/model/admin_safety_tip_item.dart';
import 'package:lucent_api/src/model/admin_share_list_response.dart';
import 'package:lucent_api/src/model/admin_share_list_response_items.dart';
import 'package:lucent_api/src/model/admin_skill_list_response.dart';
import 'package:lucent_api/src/model/admin_skill_list_response_items.dart';
import 'package:lucent_api/src/model/admin_skill_summary.dart';
import 'package:lucent_api/src/model/admin_user_list_response.dart';
import 'package:lucent_api/src/model/admin_user_list_response_items.dart';
import 'package:lucent_api/src/model/admin_user_related.dart';
import 'package:lucent_api/src/model/admin_user_related_groups.dart';
import 'package:lucent_api/src/model/admin_user_related_groups_sections.dart';
import 'package:lucent_api/src/model/admin_user_summary.dart';
import 'package:lucent_api/src/model/analysis_async_job_data.dart';
import 'package:lucent_api/src/model/analysis_async_result_data.dart';
import 'package:lucent_api/src/model/analysis_async_result_data_analysis.dart';
import 'package:lucent_api/src/model/analysis_async_result_data_analysis_bullets.dart';
import 'package:lucent_api/src/model/analysis_async_result_data_analysis_metrics.dart';
import 'package:lucent_api/src/model/analysis_async_result_data_analysis_metrics_observed_metric.dart';
import 'package:lucent_api/src/model/analysis_async_result_data_bullets.dart';
import 'package:lucent_api/src/model/analysis_async_result_data_metrics.dart';
import 'package:lucent_api/src/model/analysis_async_result_data_metrics_observed_metric.dart';
import 'package:lucent_api/src/model/analysis_async_result_data_result.dart';
import 'package:lucent_api/src/model/analysis_async_result_data_result_any_of.dart';
import 'package:lucent_api/src/model/analysis_async_result_data_result_any_of1.dart';
import 'package:lucent_api/src/model/analysis_async_status_data.dart';
import 'package:lucent_api/src/model/analysis_data.dart';
import 'package:lucent_api/src/model/analysis_data_bullets.dart';
import 'package:lucent_api/src/model/analysis_data_metrics.dart';
import 'package:lucent_api/src/model/analysis_data_metrics_observed_metric.dart';
import 'package:lucent_api/src/model/analysis_read_data.dart';
import 'package:lucent_api/src/model/analysis_read_data_analysis.dart';
import 'package:lucent_api/src/model/analysis_read_data_analysis_bullets.dart';
import 'package:lucent_api/src/model/analysis_read_data_analysis_metrics.dart';
import 'package:lucent_api/src/model/analysis_read_data_analysis_metrics_observed_metric.dart';
import 'package:lucent_api/src/model/analysis_read_response.dart';
import 'package:lucent_api/src/model/analysis_read_response_analysis.dart';
import 'package:lucent_api/src/model/analysis_read_response_analysis_bullets.dart';
import 'package:lucent_api/src/model/analysis_read_response_analysis_metrics.dart';
import 'package:lucent_api/src/model/analysis_read_response_analysis_metrics_observed_metric.dart';
import 'package:lucent_api/src/model/analysis_refresh_pending_data.dart';
import 'package:lucent_api/src/model/analysis_refresh_ready_data.dart';
import 'package:lucent_api/src/model/analysis_refresh_ready_data_analysis.dart';
import 'package:lucent_api/src/model/analysis_refresh_ready_data_analysis_bullets.dart';
import 'package:lucent_api/src/model/analysis_refresh_ready_data_analysis_metrics.dart';
import 'package:lucent_api/src/model/analysis_refresh_ready_data_analysis_metrics_observed_metric.dart';
import 'package:lucent_api/src/model/app_info_response.dart';
import 'package:lucent_api/src/model/assistant_capabilities_response.dart';
import 'package:lucent_api/src/model/assistant_capabilities_response_assistant_context.dart';
import 'package:lucent_api/src/model/assistant_capabilities_response_deployment_notices.dart';
import 'package:lucent_api/src/model/assistant_capabilities_response_external_servers.dart';
import 'package:lucent_api/src/model/assistant_capabilities_response_external_servers_tools.dart';
import 'package:lucent_api/src/model/assistant_capabilities_response_model.dart';
import 'package:lucent_api/src/model/assistant_capabilities_response_model_capabilities.dart';
import 'package:lucent_api/src/model/assistant_capabilities_response_skills.dart';
import 'package:lucent_api/src/model/assistant_capabilities_response_tools.dart';
import 'package:lucent_api/src/model/assistant_clear_memory_response.dart';
import 'package:lucent_api/src/model/assistant_clear_result_response.dart';
import 'package:lucent_api/src/model/assistant_confirm_result_response.dart';
import 'package:lucent_api/src/model/assistant_conversation_data.dart';
import 'package:lucent_api/src/model/assistant_conversation_data_messages.dart';
import 'package:lucent_api/src/model/assistant_conversation_data_messages_attachments.dart';
import 'package:lucent_api/src/model/assistant_conversation_data_messages_generated_by.dart';
import 'package:lucent_api/src/model/assistant_conversation_response.dart';
import 'package:lucent_api/src/model/assistant_conversation_response_messages.dart';
import 'package:lucent_api/src/model/assistant_conversation_response_messages_attachments.dart';
import 'package:lucent_api/src/model/assistant_conversation_response_messages_generated_by.dart';
import 'package:lucent_api/src/model/assistant_conversation_summary_item.dart';
import 'package:lucent_api/src/model/attachment_response.dart';
import 'package:lucent_api/src/model/auth_providers_response.dart';
import 'package:lucent_api/src/model/auth_providers_response_providers.dart';
import 'package:lucent_api/src/model/captcha_response.dart';
import 'package:lucent_api/src/model/change_email_request.dart';
import 'package:lucent_api/src/model/change_password_request.dart';
import 'package:lucent_api/src/model/channel_binding_list_response.dart';
import 'package:lucent_api/src/model/channel_binding_list_response_items.dart';
import 'package:lucent_api/src/model/channel_bot_list_response.dart';
import 'package:lucent_api/src/model/channel_bot_list_response_items.dart';
import 'package:lucent_api/src/model/channel_bot_response.dart';
import 'package:lucent_api/src/model/channel_directory_response.dart';
import 'package:lucent_api/src/model/channel_directory_response_items.dart';
import 'package:lucent_api/src/model/channel_directory_response_items_name.dart';
import 'package:lucent_api/src/model/channel_pairing_response.dart';
import 'package:lucent_api/src/model/channel_turn_response.dart';
import 'package:lucent_api/src/model/clinic_summary_export_job_response.dart';
import 'package:lucent_api/src/model/clinic_summary_response.dart';
import 'package:lucent_api/src/model/clinic_summary_response_allergies.dart';
import 'package:lucent_api/src/model/clinic_summary_response_conditions.dart';
import 'package:lucent_api/src/model/clinic_summary_response_coverage.dart';
import 'package:lucent_api/src/model/clinic_summary_response_coverage_check_ins.dart';
import 'package:lucent_api/src/model/clinic_summary_response_coverage_dose.dart';
import 'package:lucent_api/src/model/clinic_summary_response_coverage_sleep.dart';
import 'package:lucent_api/src/model/clinic_summary_response_coverage_water.dart';
import 'package:lucent_api/src/model/clinic_summary_response_current_medicines.dart';
import 'package:lucent_api/src/model/clinic_summary_response_note_entries.dart';
import 'package:lucent_api/src/model/clinic_summary_response_profile.dart';
import 'package:lucent_api/src/model/clinic_summary_response_sleep_entries.dart';
import 'package:lucent_api/src/model/clinic_summary_response_water_entries.dart';
import 'package:lucent_api/src/model/clinic_summary_share_list_response.dart';
import 'package:lucent_api/src/model/clinic_summary_share_list_response_items.dart';
import 'package:lucent_api/src/model/clinic_summary_share_list_response_items_scope.dart';
import 'package:lucent_api/src/model/clinic_summary_share_response.dart';
import 'package:lucent_api/src/model/clinic_summary_share_response_scope.dart';
import 'package:lucent_api/src/model/complete_connector_o_auth_request.dart';
import 'package:lucent_api/src/model/configured_model_list_response.dart';
import 'package:lucent_api/src/model/configured_model_list_response_items.dart';
import 'package:lucent_api/src/model/configured_model_list_response_items_capabilities.dart';
import 'package:lucent_api/src/model/configured_model_list_response_items_thinking.dart';
import 'package:lucent_api/src/model/configured_model_list_response_items_thinking_levels.dart';
import 'package:lucent_api/src/model/configured_model_response.dart';
import 'package:lucent_api/src/model/configured_model_response_capabilities.dart';
import 'package:lucent_api/src/model/configured_model_response_thinking.dart';
import 'package:lucent_api/src/model/configured_model_response_thinking_levels.dart';
import 'package:lucent_api/src/model/configured_model_test_response.dart';
import 'package:lucent_api/src/model/confirm_proposal_request.dart';
import 'package:lucent_api/src/model/connector_catalog_response.dart';
import 'package:lucent_api/src/model/connector_catalog_response_items.dart';
import 'package:lucent_api/src/model/connector_deleted_response.dart';
import 'package:lucent_api/src/model/connector_export_response.dart';
import 'package:lucent_api/src/model/connector_export_response_mcp_servers_value.dart';
import 'package:lucent_api/src/model/connector_import_response.dart';
import 'package:lucent_api/src/model/connector_import_response_items.dart';
import 'package:lucent_api/src/model/connector_import_response_rejected.dart';
import 'package:lucent_api/src/model/connector_list_response.dart';
import 'package:lucent_api/src/model/connector_list_response_items.dart';
import 'package:lucent_api/src/model/connector_o_auth_complete_response.dart';
import 'package:lucent_api/src/model/connector_o_auth_start_response.dart';
import 'package:lucent_api/src/model/connector_probe_response.dart';
import 'package:lucent_api/src/model/connector_probe_response_connector.dart';
import 'package:lucent_api/src/model/connector_response.dart';
import 'package:lucent_api/src/model/connector_tools_response.dart';
import 'package:lucent_api/src/model/connector_tools_response_tools.dart';
import 'package:lucent_api/src/model/context_response.dart';
import 'package:lucent_api/src/model/context_response_allergies.dart';
import 'package:lucent_api/src/model/context_response_archived_medicines.dart';
import 'package:lucent_api/src/model/context_response_conditions.dart';
import 'package:lucent_api/src/model/context_response_current_medicines.dart';
import 'package:lucent_api/src/model/context_response_profile.dart';
import 'package:lucent_api/src/model/context_response_summary.dart';
import 'package:lucent_api/src/model/create_admin_safety_tip_request.dart';
import 'package:lucent_api/src/model/create_allergy_request.dart';
import 'package:lucent_api/src/model/create_attachment_upload_request.dart';
import 'package:lucent_api/src/model/create_attachment_upload_response.dart';
import 'package:lucent_api/src/model/create_channel_pairing_code_request.dart';
import 'package:lucent_api/src/model/create_condition_request.dart';
import 'package:lucent_api/src/model/create_configured_model_request.dart';
import 'package:lucent_api/src/model/create_configured_model_request_capabilities.dart';
import 'package:lucent_api/src/model/create_configured_model_request_thinking.dart';
import 'package:lucent_api/src/model/create_configured_model_request_thinking_levels.dart';
import 'package:lucent_api/src/model/create_connector_request.dart';
import 'package:lucent_api/src/model/create_current_medicine_request.dart';
import 'package:lucent_api/src/model/create_cycle_request.dart';
import 'package:lucent_api/src/model/create_daily_record_request.dart';
import 'package:lucent_api/src/model/create_daily_record_request_attachments.dart';
import 'package:lucent_api/src/model/create_dose_log_request.dart';
import 'package:lucent_api/src/model/create_event_request.dart';
import 'package:lucent_api/src/model/create_file_upload_response.dart';
import 'package:lucent_api/src/model/create_habit_request.dart';
import 'package:lucent_api/src/model/create_image_upload_request.dart';
import 'package:lucent_api/src/model/create_lab_request.dart';
import 'package:lucent_api/src/model/create_lab_request_results.dart';
import 'package:lucent_api/src/model/create_medicine_reminder_request.dart';
import 'package:lucent_api/src/model/create_model_connection_request.dart';
import 'package:lucent_api/src/model/create_model_connection_request_cloud_config.dart';
import 'package:lucent_api/src/model/create_model_connection_request_credential.dart';
import 'package:lucent_api/src/model/create_model_provider_request.dart';
import 'package:lucent_api/src/model/create_model_provider_request_config.dart';
import 'package:lucent_api/src/model/create_model_provider_request_connection.dart';
import 'package:lucent_api/src/model/create_model_provider_request_connection_cloud_config.dart';
import 'package:lucent_api/src/model/create_model_provider_request_connection_credential.dart';
import 'package:lucent_api/src/model/create_model_provider_request_models.dart';
import 'package:lucent_api/src/model/create_model_provider_request_models_capabilities.dart';
import 'package:lucent_api/src/model/create_model_provider_request_models_thinking.dart';
import 'package:lucent_api/src/model/create_model_provider_request_models_thinking_levels.dart';
import 'package:lucent_api/src/model/create_notification_request.dart';
import 'package:lucent_api/src/model/create_o_auth_authorize_url_request.dart';
import 'package:lucent_api/src/model/create_plan_request.dart';
import 'package:lucent_api/src/model/create_request_request.dart';
import 'package:lucent_api/src/model/create_runner_pairing_code_request.dart';
import 'package:lucent_api/src/model/create_skill_request.dart';
import 'package:lucent_api/src/model/create_upload_request.dart';
import 'package:lucent_api/src/model/cycle_list_response.dart';
import 'package:lucent_api/src/model/cycle_list_response_items.dart';
import 'package:lucent_api/src/model/cycle_response.dart';
import 'package:lucent_api/src/model/daily_record_candidate_response.dart';
import 'package:lucent_api/src/model/daily_record_candidate_response_items.dart';
import 'package:lucent_api/src/model/daily_record_image_upload_response.dart';
import 'package:lucent_api/src/model/daily_record_list_response.dart';
import 'package:lucent_api/src/model/daily_record_list_response_items.dart';
import 'package:lucent_api/src/model/daily_record_list_response_items_attachments.dart';
import 'package:lucent_api/src/model/daily_record_response.dart';
import 'package:lucent_api/src/model/daily_record_response_attachments.dart';
import 'package:lucent_api/src/model/daily_record_summary_response.dart';
import 'package:lucent_api/src/model/daily_record_summary_response_summaries.dart';
import 'package:lucent_api/src/model/daily_record_summary_response_summaries_latest.dart';
import 'package:lucent_api/src/model/daily_record_summary_response_summaries_latest_attachments.dart';
import 'package:lucent_api/src/model/daily_record_trends_response.dart';
import 'package:lucent_api/src/model/daily_record_trends_response_aggregates.dart';
import 'package:lucent_api/src/model/daily_record_trends_response_aggregates_points.dart';
import 'package:lucent_api/src/model/decide_runner_approval_request.dart';
import 'package:lucent_api/src/model/decide_runner_approval_response.dart';
import 'package:lucent_api/src/model/delete_account_request.dart';
import 'package:lucent_api/src/model/discover_models_request.dart';
import 'package:lucent_api/src/model/dose_history_response.dart';
import 'package:lucent_api/src/model/dose_history_response_days.dart';
import 'package:lucent_api/src/model/dose_history_response_totals.dart';
import 'package:lucent_api/src/model/dose_log_list_response.dart';
import 'package:lucent_api/src/model/dose_log_list_response_items.dart';
import 'package:lucent_api/src/model/dose_log_response.dart';
import 'package:lucent_api/src/model/dose_slot_stats_response.dart';
import 'package:lucent_api/src/model/download_clinic_summary_pdf_request.dart';
import 'package:lucent_api/src/model/end_request.dart';
import 'package:lucent_api/src/model/enqueue_analysis_generation_request.dart';
import 'package:lucent_api/src/model/enqueue_clinic_summary_pdf_export_request.dart';
import 'package:lucent_api/src/model/enqueue_medicine_recognition_request.dart';
import 'package:lucent_api/src/model/enqueue_summary_generation_request.dart';
import 'package:lucent_api/src/model/environment_snapshot_response.dart';
import 'package:lucent_api/src/model/environment_snapshot_response_air_quality.dart';
import 'package:lucent_api/src/model/environment_snapshot_response_humidity.dart';
import 'package:lucent_api/src/model/environment_snapshot_response_pollen.dart';
import 'package:lucent_api/src/model/environment_snapshot_response_temperature.dart';
import 'package:lucent_api/src/model/environment_snapshot_response_uv.dart';
import 'package:lucent_api/src/model/event_list_response.dart';
import 'package:lucent_api/src/model/event_list_response_items.dart';
import 'package:lucent_api/src/model/event_list_response_items_check_in.dart';
import 'package:lucent_api/src/model/event_list_response_items_coverage.dart';
import 'package:lucent_api/src/model/event_nullable_response.dart';
import 'package:lucent_api/src/model/event_nullable_response_check_in.dart';
import 'package:lucent_api/src/model/event_nullable_response_coverage.dart';
import 'package:lucent_api/src/model/event_response.dart';
import 'package:lucent_api/src/model/event_response_check_in.dart';
import 'package:lucent_api/src/model/event_response_coverage.dart';
import 'package:lucent_api/src/model/event_review_data.dart';
import 'package:lucent_api/src/model/event_review_data_coverage.dart';
import 'package:lucent_api/src/model/event_review_data_coverage_check_ins.dart';
import 'package:lucent_api/src/model/event_review_data_coverage_check_ins_today_check_in.dart';
import 'package:lucent_api/src/model/event_review_data_coverage_dose_logs.dart';
import 'package:lucent_api/src/model/event_review_data_coverage_records.dart';
import 'package:lucent_api/src/model/event_review_data_event.dart';
import 'package:lucent_api/src/model/event_review_data_sections.dart';
import 'package:lucent_api/src/model/event_review_data_sections_completed_actions.dart';
import 'package:lucent_api/src/model/event_review_data_sections_completed_actions_facts.dart';
import 'package:lucent_api/src/model/event_review_data_sections_key_changes.dart';
import 'package:lucent_api/src/model/event_review_data_sections_key_changes_facts.dart';
import 'package:lucent_api/src/model/event_review_data_sections_next_step.dart';
import 'package:lucent_api/src/model/event_review_data_sections_next_step_facts.dart';
import 'package:lucent_api/src/model/event_review_data_sections_what_happened.dart';
import 'package:lucent_api/src/model/event_review_data_sections_what_happened_facts.dart';
import 'package:lucent_api/src/model/event_review_data_source_timestamps.dart';
import 'package:lucent_api/src/model/event_review_list_response.dart';
import 'package:lucent_api/src/model/event_review_list_response_items.dart';
import 'package:lucent_api/src/model/event_review_response.dart';
import 'package:lucent_api/src/model/event_review_response_coverage.dart';
import 'package:lucent_api/src/model/event_review_response_coverage_check_ins.dart';
import 'package:lucent_api/src/model/event_review_response_coverage_check_ins_today_check_in.dart';
import 'package:lucent_api/src/model/event_review_response_coverage_dose_logs.dart';
import 'package:lucent_api/src/model/event_review_response_coverage_records.dart';
import 'package:lucent_api/src/model/event_review_response_event.dart';
import 'package:lucent_api/src/model/event_review_response_sections.dart';
import 'package:lucent_api/src/model/event_review_response_sections_completed_actions.dart';
import 'package:lucent_api/src/model/event_review_response_sections_completed_actions_facts.dart';
import 'package:lucent_api/src/model/event_review_response_sections_key_changes.dart';
import 'package:lucent_api/src/model/event_review_response_sections_key_changes_facts.dart';
import 'package:lucent_api/src/model/event_review_response_sections_next_step.dart';
import 'package:lucent_api/src/model/event_review_response_sections_next_step_facts.dart';
import 'package:lucent_api/src/model/event_review_response_sections_what_happened.dart';
import 'package:lucent_api/src/model/event_review_response_sections_what_happened_facts.dart';
import 'package:lucent_api/src/model/event_review_response_source_timestamps.dart';
import 'package:lucent_api/src/model/export_request_data.dart';
import 'package:lucent_api/src/model/export_request_response.dart';
import 'package:lucent_api/src/model/forgot_password_request.dart';
import 'package:lucent_api/src/model/forgot_password_response.dart';
import 'package:lucent_api/src/model/funnel_response.dart';
import 'package:lucent_api/src/model/funnel_response_daily.dart';
import 'package:lucent_api/src/model/funnel_response_optional.dart';
import 'package:lucent_api/src/model/funnel_response_totals.dart';
import 'package:lucent_api/src/model/funnel_response_window.dart';
import 'package:lucent_api/src/model/generate200_response.dart';
import 'package:lucent_api/src/model/generate_candidates_request.dart';
import 'package:lucent_api/src/model/generate_layout_surface_request.dart';
import 'package:lucent_api/src/model/generate_request.dart';
import 'package:lucent_api/src/model/generate_stream_request.dart';
import 'package:lucent_api/src/model/generate_summary_request.dart';
import 'package:lucent_api/src/model/generate_summary_stream_request.dart';
import 'package:lucent_api/src/model/habit_checkin_list_response.dart';
import 'package:lucent_api/src/model/habit_checkin_list_response_items.dart';
import 'package:lucent_api/src/model/habit_checkin_response.dart';
import 'package:lucent_api/src/model/habit_list_response.dart';
import 'package:lucent_api/src/model/habit_list_response_items.dart';
import 'package:lucent_api/src/model/habit_response.dart';
import 'package:lucent_api/src/model/health_response.dart';
import 'package:lucent_api/src/model/health_response_info_value.dart';
import 'package:lucent_api/src/model/import_connectors_request.dart';
import 'package:lucent_api/src/model/import_connectors_request_mcp_servers_value.dart';
import 'package:lucent_api/src/model/ingredient_reactions_response.dart';
import 'package:lucent_api/src/model/ingredient_reactions_response_reactions.dart';
import 'package:lucent_api/src/model/invoke_runner_request.dart';
import 'package:lucent_api/src/model/invoke_runner_response.dart';
import 'package:lucent_api/src/model/invoke_runner_response_error.dart';
import 'package:lucent_api/src/model/lab_list_response.dart';
import 'package:lucent_api/src/model/lab_list_response_items.dart';
import 'package:lucent_api/src/model/lab_report_response.dart';
import 'package:lucent_api/src/model/lab_report_response_results.dart';
import 'package:lucent_api/src/model/lab_trend_response.dart';
import 'package:lucent_api/src/model/lab_trend_response_series.dart';
import 'package:lucent_api/src/model/lab_trend_response_series_points.dart';
import 'package:lucent_api/src/model/layout_list_response.dart';
import 'package:lucent_api/src/model/layout_list_response_surfaces_value.dart';
import 'package:lucent_api/src/model/layout_response.dart';
import 'package:lucent_api/src/model/legal_doc_detail_response.dart';
import 'package:lucent_api/src/model/legal_doc_list_response.dart';
import 'package:lucent_api/src/model/legal_doc_list_response_items.dart';
import 'package:lucent_api/src/model/local_capability_response.dart';
import 'package:lucent_api/src/model/login_in_browser_request.dart';
import 'package:lucent_api/src/model/login_request.dart';
import 'package:lucent_api/src/model/login_response.dart';
import 'package:lucent_api/src/model/login_response_tokens.dart';
import 'package:lucent_api/src/model/login_response_user.dart';
import 'package:lucent_api/src/model/login_with_o_auth_request.dart';
import 'package:lucent_api/src/model/logout_request.dart';
import 'package:lucent_api/src/model/mark_request.dart';
import 'package:lucent_api/src/model/meal_analysis_response.dart';
import 'package:lucent_api/src/model/meal_analysis_response_analysis.dart';
import 'package:lucent_api/src/model/meal_analysis_response_analysis_calorie_range.dart';
import 'package:lucent_api/src/model/meal_analysis_response_analysis_dishes.dart';
import 'package:lucent_api/src/model/meal_analysis_response_analysis_facets.dart';
import 'package:lucent_api/src/model/meal_analysis_response_analysis_items.dart';
import 'package:lucent_api/src/model/meal_analysis_response_analysis_macros.dart';
import 'package:lucent_api/src/model/medication_overview_response.dart';
import 'package:lucent_api/src/model/medication_overview_response_duplicates.dart';
import 'package:lucent_api/src/model/medication_overview_response_source_overlaps.dart';
import 'package:lucent_api/src/model/medicine_cascade_paths_response.dart';
import 'package:lucent_api/src/model/medicine_cascade_paths_response_cascades.dart';
import 'package:lucent_api/src/model/medicine_detail_response.dart';
import 'package:lucent_api/src/model/medicine_detail_response_detail.dart';
import 'package:lucent_api/src/model/medicine_detail_response_detail_one_of.dart';
import 'package:lucent_api/src/model/medicine_detail_response_detail_one_of1.dart';
import 'package:lucent_api/src/model/medicine_detail_response_drug_interactions.dart';
import 'package:lucent_api/src/model/medicine_detail_response_external_identifiers.dart';
import 'package:lucent_api/src/model/medicine_detail_response_external_links.dart';
import 'package:lucent_api/src/model/medicine_detail_response_sequence_summary.dart';
import 'package:lucent_api/src/model/medicine_detail_response_structure.dart';
import 'package:lucent_api/src/model/medicine_detail_response_targets.dart';
import 'package:lucent_api/src/model/medicine_drug_actions_response.dart';
import 'package:lucent_api/src/model/medicine_drug_actions_response_actions.dart';
import 'package:lucent_api/src/model/medicine_enzyme_duels_response.dart';
import 'package:lucent_api/src/model/medicine_enzyme_duels_response_duels.dart';
import 'package:lucent_api/src/model/medicine_mechanism_paths_response.dart';
import 'package:lucent_api/src/model/medicine_mechanism_paths_response_paths.dart';
import 'package:lucent_api/src/model/medicine_network_response.dart';
import 'package:lucent_api/src/model/medicine_network_response_center.dart';
import 'package:lucent_api/src/model/medicine_network_response_degree.dart';
import 'package:lucent_api/src/model/medicine_network_response_edges.dart';
import 'package:lucent_api/src/model/medicine_network_response_neighbours.dart';
import 'package:lucent_api/src/model/medicine_recognition_job.dart';
import 'package:lucent_api/src/model/medicine_recognition_job_result.dart';
import 'package:lucent_api/src/model/medicine_recognition_response.dart';
import 'package:lucent_api/src/model/medicine_risk_check_record_response.dart';
import 'package:lucent_api/src/model/medicine_risk_check_record_response_result.dart';
import 'package:lucent_api/src/model/medicine_risk_check_record_response_result_coverage_issues.dart';
import 'package:lucent_api/src/model/medicine_risk_check_record_response_result_findings.dart';
import 'package:lucent_api/src/model/medicine_risk_check_record_response_result_findings_mechanism.dart';
import 'package:lucent_api/src/model/medicine_risk_check_record_response_result_findings_mechanism_mechanisms.dart';
import 'package:lucent_api/src/model/medicine_risk_check_record_response_result_red_flags.dart';
import 'package:lucent_api/src/model/medicine_risk_check_records_response.dart';
import 'package:lucent_api/src/model/medicine_risk_check_records_response_llm.dart';
import 'package:lucent_api/src/model/medicine_risk_check_records_response_llm_result.dart';
import 'package:lucent_api/src/model/medicine_risk_check_records_response_llm_result_coverage_issues.dart';
import 'package:lucent_api/src/model/medicine_risk_check_records_response_llm_result_findings.dart';
import 'package:lucent_api/src/model/medicine_risk_check_records_response_llm_result_findings_mechanism.dart';
import 'package:lucent_api/src/model/medicine_risk_check_records_response_llm_result_findings_mechanism_mechanisms.dart';
import 'package:lucent_api/src/model/medicine_risk_check_records_response_llm_result_red_flags.dart';
import 'package:lucent_api/src/model/medicine_risk_check_records_response_static.dart';
import 'package:lucent_api/src/model/medicine_risk_check_records_response_static_result.dart';
import 'package:lucent_api/src/model/medicine_risk_check_records_response_static_result_coverage_issues.dart';
import 'package:lucent_api/src/model/medicine_risk_check_records_response_static_result_findings.dart';
import 'package:lucent_api/src/model/medicine_risk_check_records_response_static_result_findings_mechanism.dart';
import 'package:lucent_api/src/model/medicine_risk_check_records_response_static_result_findings_mechanism_mechanisms.dart';
import 'package:lucent_api/src/model/medicine_risk_check_records_response_static_result_red_flags.dart';
import 'package:lucent_api/src/model/medicine_safety_tip_item.dart';
import 'package:lucent_api/src/model/medicine_search_response.dart';
import 'package:lucent_api/src/model/medicine_search_response_items.dart';
import 'package:lucent_api/src/model/medicine_search_response_pagination.dart';
import 'package:lucent_api/src/model/medicine_sequence_response.dart';
import 'package:lucent_api/src/model/medicine_sequence_response_drug.dart';
import 'package:lucent_api/src/model/medicine_sequence_response_targets.dart';
import 'package:lucent_api/src/model/medicine_shared_targets_response.dart';
import 'package:lucent_api/src/model/medicine_shared_targets_response_targets.dart';
import 'package:lucent_api/src/model/medicine_shortest_routes_response.dart';
import 'package:lucent_api/src/model/medicine_shortest_routes_response_routes.dart';
import 'package:lucent_api/src/model/medicine_substitute_candidates_response.dart';
import 'package:lucent_api/src/model/medicine_substitute_candidates_response_candidates.dart';
import 'package:lucent_api/src/model/medicine_target_drugs_response.dart';
import 'package:lucent_api/src/model/medicine_target_drugs_response_drugs.dart';
import 'package:lucent_api/src/model/medicine_transport_routes_response.dart';
import 'package:lucent_api/src/model/medicine_transport_routes_response_routes.dart';
import 'package:lucent_api/src/model/model_catalog_list_response.dart';
import 'package:lucent_api/src/model/model_catalog_list_response_items.dart';
import 'package:lucent_api/src/model/model_catalog_list_response_items_oauth.dart';
import 'package:lucent_api/src/model/model_catalog_template_response.dart';
import 'package:lucent_api/src/model/model_catalog_template_response_auth_options.dart';
import 'package:lucent_api/src/model/model_catalog_template_response_models.dart';
import 'package:lucent_api/src/model/model_catalog_template_response_models_capabilities.dart';
import 'package:lucent_api/src/model/model_catalog_template_response_models_thinking.dart';
import 'package:lucent_api/src/model/model_catalog_template_response_models_thinking_levels.dart';
import 'package:lucent_api/src/model/model_catalog_template_response_oauth.dart';
import 'package:lucent_api/src/model/model_connection_response.dart';
import 'package:lucent_api/src/model/model_discovery_response.dart';
import 'package:lucent_api/src/model/model_discovery_response_items.dart';
import 'package:lucent_api/src/model/model_o_auth_attempt_reserved_response.dart';
import 'package:lucent_api/src/model/model_o_auth_unavailable_response.dart';
import 'package:lucent_api/src/model/model_provider_list_response.dart';
import 'package:lucent_api/src/model/model_provider_list_response_items.dart';
import 'package:lucent_api/src/model/model_provider_list_response_items_connections.dart';
import 'package:lucent_api/src/model/model_provider_response.dart';
import 'package:lucent_api/src/model/model_provider_response_connections.dart';
import 'package:lucent_api/src/model/model_provider_test_response.dart';
import 'package:lucent_api/src/model/model_resource_deleted_response.dart';
import 'package:lucent_api/src/model/model_selection_response.dart';
import 'package:lucent_api/src/model/notification_detail_response.dart';
import 'package:lucent_api/src/model/notification_list_response.dart';
import 'package:lucent_api/src/model/notification_list_response_items.dart';
import 'package:lucent_api/src/model/notification_settings_response.dart';
import 'package:lucent_api/src/model/o_auth_authorize_response.dart';
import 'package:lucent_api/src/model/pair_runner_request.dart';
import 'package:lucent_api/src/model/pair_runner_response.dart';
import 'package:lucent_api/src/model/patch_request.dart';
import 'package:lucent_api/src/model/patch_runner_request.dart';
import 'package:lucent_api/src/model/plan_list_response.dart';
import 'package:lucent_api/src/model/plan_list_response_items.dart';
import 'package:lucent_api/src/model/plan_response.dart';
import 'package:lucent_api/src/model/plugin_directory_response.dart';
import 'package:lucent_api/src/model/plugin_directory_response_blocked.dart';
import 'package:lucent_api/src/model/plugin_directory_response_items.dart';
import 'package:lucent_api/src/model/plugin_directory_response_items_contributions.dart';
import 'package:lucent_api/src/model/plugin_directory_response_items_contributions_actions.dart';
import 'package:lucent_api/src/model/plugin_directory_response_items_contributions_assets.dart';
import 'package:lucent_api/src/model/plugin_directory_response_items_contributions_components.dart';
import 'package:lucent_api/src/model/plugin_directory_response_items_contributions_connectors.dart';
import 'package:lucent_api/src/model/plugin_directory_response_items_contributions_layout_templates.dart';
import 'package:lucent_api/src/model/plugin_directory_response_items_contributions_routes.dart';
import 'package:lucent_api/src/model/plugin_directory_response_items_contributions_rules.dart';
import 'package:lucent_api/src/model/plugin_directory_response_items_contributions_services.dart';
import 'package:lucent_api/src/model/plugin_directory_response_items_contributions_settings.dart';
import 'package:lucent_api/src/model/plugin_directory_response_items_contributions_settings_options.dart';
import 'package:lucent_api/src/model/plugin_directory_response_items_contributions_skills.dart';
import 'package:lucent_api/src/model/plugin_directory_response_items_contributions_tabs.dart';
import 'package:lucent_api/src/model/plugin_directory_response_items_contributions_tools.dart';
import 'package:lucent_api/src/model/plugin_directory_response_items_dependencies.dart';
import 'package:lucent_api/src/model/plugin_directory_response_items_network.dart';
import 'package:lucent_api/src/model/plugin_directory_response_items_permissions.dart';
import 'package:lucent_api/src/model/plugin_install_list_response.dart';
import 'package:lucent_api/src/model/plugin_install_list_response_items.dart';
import 'package:lucent_api/src/model/plugin_install_response.dart';
import 'package:lucent_api/src/model/preview_clinic_summary_request.dart';
import 'package:lucent_api/src/model/problem_details_dto.dart';
import 'package:lucent_api/src/model/put_model_selection_request.dart';
import 'package:lucent_api/src/model/reaction_drugs_response.dart';
import 'package:lucent_api/src/model/reaction_drugs_response_drugs.dart';
import 'package:lucent_api/src/model/recognize_request.dart';
import 'package:lucent_api/src/model/record_batch_request.dart';
import 'package:lucent_api/src/model/record_batch_request_events.dart';
import 'package:lucent_api/src/model/record_receipt_request.dart';
import 'package:lucent_api/src/model/refresh_admin_user_analysis_request.dart';
import 'package:lucent_api/src/model/refresh_response.dart';
import 'package:lucent_api/src/model/refresh_session_request.dart';
import 'package:lucent_api/src/model/refresh_today_analysis_request.dart';
import 'package:lucent_api/src/model/register_in_browser_request.dart';
import 'package:lucent_api/src/model/register_request.dart';
import 'package:lucent_api/src/model/register_response.dart';
import 'package:lucent_api/src/model/register_response_tokens.dart';
import 'package:lucent_api/src/model/register_response_user.dart';
import 'package:lucent_api/src/model/reindex_admin_lightrag_request.dart';
import 'package:lucent_api/src/model/reminder_delivery_list_response.dart';
import 'package:lucent_api/src/model/reminder_delivery_list_response_items.dart';
import 'package:lucent_api/src/model/reminder_delivery_receipt_response.dart';
import 'package:lucent_api/src/model/reminder_delivery_receipt_response_item.dart';
import 'package:lucent_api/src/model/reminder_entry_list_response.dart';
import 'package:lucent_api/src/model/reminder_entry_list_response_items.dart';
import 'package:lucent_api/src/model/reminder_entry_response.dart';
import 'package:lucent_api/src/model/rename_conversation_request.dart';
import 'package:lucent_api/src/model/report_dashboard_response.dart';
import 'package:lucent_api/src/model/report_dashboard_response_findings.dart';
import 'package:lucent_api/src/model/report_dashboard_response_findings_evidence.dart';
import 'package:lucent_api/src/model/report_dashboard_response_metrics.dart';
import 'package:lucent_api/src/model/report_dashboard_response_metrics_observed_metric.dart';
import 'package:lucent_api/src/model/report_dashboard_response_patterns.dart';
import 'package:lucent_api/src/model/report_dashboard_response_patterns_evidence.dart';
import 'package:lucent_api/src/model/report_dashboard_response_trends.dart';
import 'package:lucent_api/src/model/report_dashboard_response_trends_observed_metric.dart';
import 'package:lucent_api/src/model/report_dashboard_response_trends_presence.dart';
import 'package:lucent_api/src/model/report_insight_feedback_response.dart';
import 'package:lucent_api/src/model/report_local_capability_request.dart';
import 'package:lucent_api/src/model/report_summary_async_response_data.dart';
import 'package:lucent_api/src/model/report_summary_async_response_data_result.dart';
import 'package:lucent_api/src/model/report_summary_async_response_data_result_coverage.dart';
import 'package:lucent_api/src/model/report_summary_async_response_data_result_coverage_medication.dart';
import 'package:lucent_api/src/model/report_summary_async_response_data_result_coverage_sleep.dart';
import 'package:lucent_api/src/model/report_summary_async_response_data_result_coverage_water.dart';
import 'package:lucent_api/src/model/report_summary_async_response_data_result_low_risk_action.dart';
import 'package:lucent_api/src/model/report_summary_async_response_data_result_observed_pattern.dart';
import 'package:lucent_api/src/model/report_summary_response.dart';
import 'package:lucent_api/src/model/report_summary_response_coverage.dart';
import 'package:lucent_api/src/model/report_summary_response_coverage_medication.dart';
import 'package:lucent_api/src/model/report_summary_response_coverage_sleep.dart';
import 'package:lucent_api/src/model/report_summary_response_coverage_water.dart';
import 'package:lucent_api/src/model/report_summary_response_low_risk_action.dart';
import 'package:lucent_api/src/model/report_summary_response_observed_pattern.dart';
import 'package:lucent_api/src/model/report_summary_stream_response.dart';
import 'package:lucent_api/src/model/report_summary_stream_response_coverage.dart';
import 'package:lucent_api/src/model/report_summary_stream_response_coverage_medication.dart';
import 'package:lucent_api/src/model/report_summary_stream_response_coverage_sleep.dart';
import 'package:lucent_api/src/model/report_summary_stream_response_coverage_water.dart';
import 'package:lucent_api/src/model/report_summary_stream_response_low_risk_action.dart';
import 'package:lucent_api/src/model/report_summary_stream_response_observed_pattern.dart';
import 'package:lucent_api/src/model/reset_password_request.dart';
import 'package:lucent_api/src/model/reset_password_response.dart';
import 'package:lucent_api/src/model/resolve_channel_binding_request.dart';
import 'package:lucent_api/src/model/resolve_channel_response.dart';
import 'package:lucent_api/src/model/run_admin_retention_request.dart';
import 'package:lucent_api/src/model/run_channel_turn_request.dart';
import 'package:lucent_api/src/model/run_layout_surface_turn_request.dart';
import 'package:lucent_api/src/model/run_layout_surface_turn_request_document.dart';
import 'package:lucent_api/src/model/run_risk_check_request.dart';
import 'package:lucent_api/src/model/run_risk_check_request_candidate.dart';
import 'package:lucent_api/src/model/runner_deleted_response.dart';
import 'package:lucent_api/src/model/runner_device_list_response.dart';
import 'package:lucent_api/src/model/runner_device_list_response_items.dart';
import 'package:lucent_api/src/model/runner_device_response.dart';
import 'package:lucent_api/src/model/runner_pairing_code_response.dart';
import 'package:lucent_api/src/model/save_channel_bot_request.dart';
import 'package:lucent_api/src/model/save_habit_checkin_request.dart';
import 'package:lucent_api/src/model/save_layout_request.dart';
import 'package:lucent_api/src/model/save_plugin_install_request.dart';
import 'package:lucent_api/src/model/save_stock_request.dart';
import 'package:lucent_api/src/model/save_taper_request.dart';
import 'package:lucent_api/src/model/save_taper_request_phases.dart';
import 'package:lucent_api/src/model/save_trail_request.dart';
import 'package:lucent_api/src/model/save_trail_request_points.dart';
import 'package:lucent_api/src/model/send_admin_notifications_request.dart';
import 'package:lucent_api/src/model/send_channel_message_request.dart';
import 'package:lucent_api/src/model/send_channel_message_response.dart';
import 'package:lucent_api/src/model/send_verification_code_request.dart';
import 'package:lucent_api/src/model/send_verification_code_response.dart';
import 'package:lucent_api/src/model/session_list_item_entry.dart';
import 'package:lucent_api/src/model/session_response.dart';
import 'package:lucent_api/src/model/session_response_user.dart';
import 'package:lucent_api/src/model/set_admin_role_request.dart';
import 'package:lucent_api/src/model/set_password_request.dart';
import 'package:lucent_api/src/model/share_clinic_summary_request.dart';
import 'package:lucent_api/src/model/sidecar_channel_config_response.dart';
import 'package:lucent_api/src/model/sidecar_channel_config_response_items.dart';
import 'package:lucent_api/src/model/skill_deleted_response.dart';
import 'package:lucent_api/src/model/skill_list_response.dart';
import 'package:lucent_api/src/model/skill_list_response_items.dart';
import 'package:lucent_api/src/model/skill_response.dart';
import 'package:lucent_api/src/model/sse_problem_details_dto.dart';
import 'package:lucent_api/src/model/start_connector_o_auth_request.dart';
import 'package:lucent_api/src/model/stock_item.dart';
import 'package:lucent_api/src/model/stock_list_response.dart';
import 'package:lucent_api/src/model/stock_list_response_items.dart';
import 'package:lucent_api/src/model/stream_messages_request.dart';
import 'package:lucent_api/src/model/stream_messages_request_messages.dart';
import 'package:lucent_api/src/model/submit_feedback_request.dart';
import 'package:lucent_api/src/model/submit_report_insight_feedback_request.dart';
import 'package:lucent_api/src/model/suggestion_explanation_job_response.dart';
import 'package:lucent_api/src/model/suggestion_explanation_job_response_result.dart';
import 'package:lucent_api/src/model/suggestion_explanation_response.dart';
import 'package:lucent_api/src/model/suggestion_feedback_response.dart';
import 'package:lucent_api/src/model/suggestion_history_response.dart';
import 'package:lucent_api/src/model/suggestion_history_response_items.dart';
import 'package:lucent_api/src/model/symptom_catalog_response.dart';
import 'package:lucent_api/src/model/symptom_catalog_response_items.dart';
import 'package:lucent_api/src/model/taper_response.dart';
import 'package:lucent_api/src/model/taper_response_phases.dart';
import 'package:lucent_api/src/model/today_recommendation_item.dart';
import 'package:lucent_api/src/model/today_suggestions_response.dart';
import 'package:lucent_api/src/model/today_suggestions_response_observations.dart';
import 'package:lucent_api/src/model/today_suggestions_response_observations_evidence.dart';
import 'package:lucent_api/src/model/today_suggestions_response_observations_observed_metric.dart';
import 'package:lucent_api/src/model/today_suggestions_response_observations_primary_action.dart';
import 'package:lucent_api/src/model/today_suggestions_response_observations_secondary_actions.dart';
import 'package:lucent_api/src/model/today_suggestions_response_primary.dart';
import 'package:lucent_api/src/model/today_suggestions_response_primary_evidence.dart';
import 'package:lucent_api/src/model/today_suggestions_response_primary_observed_metric.dart';
import 'package:lucent_api/src/model/today_suggestions_response_primary_primary_action.dart';
import 'package:lucent_api/src/model/today_suggestions_response_primary_secondary_actions.dart';
import 'package:lucent_api/src/model/today_suggestions_response_secondary.dart';
import 'package:lucent_api/src/model/today_suggestions_response_secondary_evidence.dart';
import 'package:lucent_api/src/model/today_suggestions_response_secondary_observed_metric.dart';
import 'package:lucent_api/src/model/today_suggestions_response_secondary_primary_action.dart';
import 'package:lucent_api/src/model/today_suggestions_response_secondary_secondary_actions.dart';
import 'package:lucent_api/src/model/trail_list_response.dart';
import 'package:lucent_api/src/model/trail_list_response_items.dart';
import 'package:lucent_api/src/model/trail_response.dart';
import 'package:lucent_api/src/model/trail_response_points.dart';
import 'package:lucent_api/src/model/unlink_identity_request.dart';
import 'package:lucent_api/src/model/unread_count_response.dart';
import 'package:lucent_api/src/model/update_account_request.dart';
import 'package:lucent_api/src/model/update_admin_connector_request.dart';
import 'package:lucent_api/src/model/update_admin_legal_document_request.dart';
import 'package:lucent_api/src/model/update_admin_qa_chunk_request.dart';
import 'package:lucent_api/src/model/update_admin_safety_tip_request.dart';
import 'package:lucent_api/src/model/update_admin_skill_request.dart';
import 'package:lucent_api/src/model/update_admin_user_status_request.dart';
import 'package:lucent_api/src/model/update_allergy_request.dart';
import 'package:lucent_api/src/model/update_condition_request.dart';
import 'package:lucent_api/src/model/update_configured_model_request.dart';
import 'package:lucent_api/src/model/update_configured_model_request_capabilities.dart';
import 'package:lucent_api/src/model/update_configured_model_request_thinking.dart';
import 'package:lucent_api/src/model/update_configured_model_request_thinking_levels.dart';
import 'package:lucent_api/src/model/update_connector_request.dart';
import 'package:lucent_api/src/model/update_current_medicine_request.dart';
import 'package:lucent_api/src/model/update_cycle_request.dart';
import 'package:lucent_api/src/model/update_daily_record_request.dart';
import 'package:lucent_api/src/model/update_daily_record_request_attachments.dart';
import 'package:lucent_api/src/model/update_dose_log_request.dart';
import 'package:lucent_api/src/model/update_habit_request.dart';
import 'package:lucent_api/src/model/update_lab_request.dart';
import 'package:lucent_api/src/model/update_lab_request_results.dart';
import 'package:lucent_api/src/model/update_medicine_reminder_request.dart';
import 'package:lucent_api/src/model/update_model_connection_request.dart';
import 'package:lucent_api/src/model/update_model_connection_request_cloud_config.dart';
import 'package:lucent_api/src/model/update_model_connection_request_credential.dart';
import 'package:lucent_api/src/model/update_model_provider_request.dart';
import 'package:lucent_api/src/model/update_model_provider_request_config.dart';
import 'package:lucent_api/src/model/update_plan_request.dart';
import 'package:lucent_api/src/model/update_settings_request.dart';
import 'package:lucent_api/src/model/update_settings_request_assistant_context.dart';
import 'package:lucent_api/src/model/update_skill_request.dart';
import 'package:lucent_api/src/model/update_user_context_profile_request.dart';
import 'package:lucent_api/src/model/upsert_check_in_request.dart';
import 'package:lucent_api/src/model/upsert_group_request.dart';
import 'package:lucent_api/src/model/upsert_group_request_slots.dart';
import 'package:lucent_api/src/model/user_data_export_response.dart';
import 'package:lucent_api/src/model/user_data_export_response_account.dart';
import 'package:lucent_api/src/model/user_data_export_response_daily_records.dart';
import 'package:lucent_api/src/model/user_data_export_response_daily_records_attachments.dart';
import 'package:lucent_api/src/model/user_data_export_response_dose_logs.dart';
import 'package:lucent_api/src/model/user_data_export_response_events.dart';
import 'package:lucent_api/src/model/user_data_export_response_events_check_ins.dart';
import 'package:lucent_api/src/model/user_data_export_response_health_context.dart';
import 'package:lucent_api/src/model/user_data_export_response_health_context_allergies.dart';
import 'package:lucent_api/src/model/user_data_export_response_health_context_archived_medicines.dart';
import 'package:lucent_api/src/model/user_data_export_response_health_context_conditions.dart';
import 'package:lucent_api/src/model/user_data_export_response_health_context_current_medicines.dart';
import 'package:lucent_api/src/model/user_data_export_response_health_context_profile.dart';
import 'package:lucent_api/src/model/user_data_export_response_health_context_summary.dart';
import 'package:lucent_api/src/model/user_data_export_response_reminders.dart';
import 'package:lucent_api/src/model/user_data_export_response_settings.dart';
import 'package:lucent_api/src/model/user_data_export_response_settings_assistant_context.dart';
import 'package:lucent_api/src/model/user_settings_response.dart';
import 'package:lucent_api/src/model/user_settings_response_assistant_context.dart';

final _regList = RegExp(r'^List<(.*)>$');
final _regSet = RegExp(r'^Set<(.*)>$');
final _regMap = RegExp(r'^Map<String,(.*)>$');

ReturnType deserialize<ReturnType, BaseType>(
  dynamic value,
  String targetType, {
  bool growable = true,
}) {
  switch (targetType) {
    case 'String':
      return '$value' as ReturnType;
    case 'int':
      return (value is int ? value : int.parse('$value')) as ReturnType;
    case 'bool':
      if (value is bool) {
        return value as ReturnType;
      }
      final valueString = '$value'.toLowerCase();
      return (valueString == 'true' || valueString == '1') as ReturnType;
    case 'double':
      return (value is double ? value : double.parse('$value')) as ReturnType;
    case 'AccountEmailResponse':
      return AccountEmailResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AccountResponse':
      return AccountResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AccountResponseLinkedIdentities':
      return AccountResponseLinkedIdentities.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AdminAdminListResponse':
      return AdminAdminListResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminAdminListResponseItems':
      return AdminAdminListResponseItems.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminAdminSummary':
      return AdminAdminSummary.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminAnalysisRefreshData':
      return AdminAnalysisRefreshData.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminAnalysisRefreshDataBullets':
      return AdminAnalysisRefreshDataBullets.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AdminAnalysisRefreshDataMetrics':
      return AdminAnalysisRefreshDataMetrics.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AdminAnalysisRefreshDataMetricsObservedMetric':
      return AdminAnalysisRefreshDataMetricsObservedMetric.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AdminAnalysisRefreshPendingData':
      return AdminAnalysisRefreshPendingData.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AdminAnalysisRefreshReadData':
      return AdminAnalysisRefreshReadData.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AdminAnalysisRefreshReadDataAnalysis':
      return AdminAnalysisRefreshReadDataAnalysis.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AdminAnalysisRefreshReadDataAnalysisBullets':
      return AdminAnalysisRefreshReadDataAnalysisBullets.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AdminAnalysisRefreshReadDataAnalysisMetrics':
      return AdminAnalysisRefreshReadDataAnalysisMetrics.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AdminAnalysisRefreshReadDataAnalysisMetricsObservedMetric':
      return AdminAnalysisRefreshReadDataAnalysisMetricsObservedMetric.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AdminAnalysisRefreshReadyData':
      return AdminAnalysisRefreshReadyData.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AdminAnalysisRefreshReadyDataAnalysis':
      return AdminAnalysisRefreshReadyDataAnalysis.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AdminAnalysisRefreshReadyDataAnalysisBullets':
      return AdminAnalysisRefreshReadyDataAnalysisBullets.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AdminAnalysisRefreshReadyDataAnalysisMetrics':
      return AdminAnalysisRefreshReadyDataAnalysisMetrics.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AdminAnalysisRefreshReadyDataAnalysisMetricsObservedMetric':
      return AdminAnalysisRefreshReadyDataAnalysisMetricsObservedMetric.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AdminAuditLogListResponse':
      return AdminAuditLogListResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminAuditLogListResponseItems':
      return AdminAuditLogListResponseItems.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AdminConnectorListResponse':
      return AdminConnectorListResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminConnectorListResponseItems':
      return AdminConnectorListResponseItems.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AdminConnectorProbeResponse':
      return AdminConnectorProbeResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminConnectorProbeResponseConnector':
      return AdminConnectorProbeResponseConnector.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AdminConnectorSummary':
      return AdminConnectorSummary.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminDependencies':
      return AdminDependencies.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminDependenciesCapabilities':
      return AdminDependenciesCapabilities.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AdminDependenciesCapabilitiesSidecarBackends':
      return AdminDependenciesCapabilitiesSidecarBackends.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AdminDependenciesHealth':
      return AdminDependenciesHealth.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminDependenciesHealthDetailsValue':
      return AdminDependenciesHealthDetailsValue.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AdminDependenciesLightrag':
      return AdminDependenciesLightrag.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminDependenciesMem0':
      return AdminDependenciesMem0.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminDependenciesPostgresExtensions':
      return AdminDependenciesPostgresExtensions.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AdminDependenciesPostgresExtensionsExtensions':
      return AdminDependenciesPostgresExtensionsExtensions.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AdminDependenciesSemantica':
      return AdminDependenciesSemantica.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminExportRetryResponse':
      return AdminExportRetryResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminKnowledgeImportsSummary':
      return AdminKnowledgeImportsSummary.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AdminKnowledgeImportsSummaryRecent':
      return AdminKnowledgeImportsSummaryRecent.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AdminLegalDocument':
      return AdminLegalDocument.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminLegalDocumentItem':
      return AdminLegalDocumentItem.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminLightragReindexResponse':
      return AdminLightragReindexResponse.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AdminMetricsOverview':
      return AdminMetricsOverview.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminMetricsOverviewUsers':
      return AdminMetricsOverviewUsers.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminNotificationSendResponse':
      return AdminNotificationSendResponse.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AdminNotificationSendResponseResults':
      return AdminNotificationSendResponseResults.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AdminPushDeliveryListResponse':
      return AdminPushDeliveryListResponse.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AdminPushDeliveryListResponseItems':
      return AdminPushDeliveryListResponseItems.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AdminPushRetryResponse':
      return AdminPushRetryResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminQaChunk':
      return AdminQaChunk.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'AdminQaChunkListResponse':
      return AdminQaChunkListResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminQaChunkListResponseItems':
      return AdminQaChunkListResponseItems.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AdminResourceListResponse':
      return AdminResourceListResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminRetentionRunResponse':
      return AdminRetentionRunResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminRuntimeConfigSnapshot':
      return AdminRuntimeConfigSnapshot.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminSafetyTip':
      return AdminSafetyTip.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminSafetyTipItem':
      return AdminSafetyTipItem.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminShareListResponse':
      return AdminShareListResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminShareListResponseItems':
      return AdminShareListResponseItems.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminSkillListResponse':
      return AdminSkillListResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminSkillListResponseItems':
      return AdminSkillListResponseItems.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminSkillSummary':
      return AdminSkillSummary.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminUserListResponse':
      return AdminUserListResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminUserListResponseItems':
      return AdminUserListResponseItems.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminUserRelated':
      return AdminUserRelated.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminUserRelatedGroups':
      return AdminUserRelatedGroups.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminUserRelatedGroupsSections':
      return AdminUserRelatedGroupsSections.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AdminUserSummary':
      return AdminUserSummary.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AnalysisAsyncJobData':
      return AnalysisAsyncJobData.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AnalysisAsyncResultData':
      return AnalysisAsyncResultData.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AnalysisAsyncResultDataAnalysis':
      return AnalysisAsyncResultDataAnalysis.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AnalysisAsyncResultDataAnalysisBullets':
      return AnalysisAsyncResultDataAnalysisBullets.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AnalysisAsyncResultDataAnalysisMetrics':
      return AnalysisAsyncResultDataAnalysisMetrics.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AnalysisAsyncResultDataAnalysisMetricsObservedMetric':
      return AnalysisAsyncResultDataAnalysisMetricsObservedMetric.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AnalysisAsyncResultDataBullets':
      return AnalysisAsyncResultDataBullets.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AnalysisAsyncResultDataMetrics':
      return AnalysisAsyncResultDataMetrics.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AnalysisAsyncResultDataMetricsObservedMetric':
      return AnalysisAsyncResultDataMetricsObservedMetric.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AnalysisAsyncResultDataResult':
      return AnalysisAsyncResultDataResult.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AnalysisAsyncResultDataResultAnyOf':
      return AnalysisAsyncResultDataResultAnyOf.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AnalysisAsyncResultDataResultAnyOf1':
      return AnalysisAsyncResultDataResultAnyOf1.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AnalysisAsyncStatusData':
      return AnalysisAsyncStatusData.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AnalysisData':
      return AnalysisData.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'AnalysisDataBullets':
      return AnalysisDataBullets.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AnalysisDataMetrics':
      return AnalysisDataMetrics.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AnalysisDataMetricsObservedMetric':
      return AnalysisDataMetricsObservedMetric.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AnalysisReadData':
      return AnalysisReadData.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AnalysisReadDataAnalysis':
      return AnalysisReadDataAnalysis.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AnalysisReadDataAnalysisBullets':
      return AnalysisReadDataAnalysisBullets.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AnalysisReadDataAnalysisMetrics':
      return AnalysisReadDataAnalysisMetrics.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AnalysisReadDataAnalysisMetricsObservedMetric':
      return AnalysisReadDataAnalysisMetricsObservedMetric.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AnalysisReadResponse':
      return AnalysisReadResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AnalysisReadResponseAnalysis':
      return AnalysisReadResponseAnalysis.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AnalysisReadResponseAnalysisBullets':
      return AnalysisReadResponseAnalysisBullets.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AnalysisReadResponseAnalysisMetrics':
      return AnalysisReadResponseAnalysisMetrics.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AnalysisReadResponseAnalysisMetricsObservedMetric':
      return AnalysisReadResponseAnalysisMetricsObservedMetric.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AnalysisRefreshPendingData':
      return AnalysisRefreshPendingData.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AnalysisRefreshReadyData':
      return AnalysisRefreshReadyData.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AnalysisRefreshReadyDataAnalysis':
      return AnalysisRefreshReadyDataAnalysis.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AnalysisRefreshReadyDataAnalysisBullets':
      return AnalysisRefreshReadyDataAnalysisBullets.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AnalysisRefreshReadyDataAnalysisMetrics':
      return AnalysisRefreshReadyDataAnalysisMetrics.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AnalysisRefreshReadyDataAnalysisMetricsObservedMetric':
      return AnalysisRefreshReadyDataAnalysisMetricsObservedMetric.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AppInfoResponse':
      return AppInfoResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AssistantCapabilitiesResponse':
      return AssistantCapabilitiesResponse.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AssistantCapabilitiesResponseAssistantContext':
      return AssistantCapabilitiesResponseAssistantContext.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AssistantCapabilitiesResponseDeploymentNotices':
      return AssistantCapabilitiesResponseDeploymentNotices.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AssistantCapabilitiesResponseExternalServers':
      return AssistantCapabilitiesResponseExternalServers.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AssistantCapabilitiesResponseExternalServersTools':
      return AssistantCapabilitiesResponseExternalServersTools.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AssistantCapabilitiesResponseModel':
      return AssistantCapabilitiesResponseModel.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AssistantCapabilitiesResponseModelCapabilities':
      return AssistantCapabilitiesResponseModelCapabilities.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AssistantCapabilitiesResponseSkills':
      return AssistantCapabilitiesResponseSkills.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AssistantCapabilitiesResponseTools':
      return AssistantCapabilitiesResponseTools.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AssistantClearMemoryResponse':
      return AssistantClearMemoryResponse.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AssistantClearResultResponse':
      return AssistantClearResultResponse.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AssistantConfirmResultResponse':
      return AssistantConfirmResultResponse.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AssistantConversationData':
      return AssistantConversationData.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AssistantConversationDataMessages':
      return AssistantConversationDataMessages.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AssistantConversationDataMessagesAttachments':
      return AssistantConversationDataMessagesAttachments.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AssistantConversationDataMessagesGeneratedBy':
      return AssistantConversationDataMessagesGeneratedBy.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AssistantConversationResponse':
      return AssistantConversationResponse.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AssistantConversationResponseMessages':
      return AssistantConversationResponseMessages.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AssistantConversationResponseMessagesAttachments':
      return AssistantConversationResponseMessagesAttachments.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AssistantConversationResponseMessagesGeneratedBy':
      return AssistantConversationResponseMessagesGeneratedBy.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AssistantConversationSummaryItem':
      return AssistantConversationSummaryItem.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AttachmentResponse':
      return AttachmentResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AuthProvidersResponse':
      return AuthProvidersResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AuthProvidersResponseProviders':
      return AuthProvidersResponseProviders.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'CaptchaResponse':
      return CaptchaResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ChangeEmailRequest':
      return ChangeEmailRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ChangePasswordRequest':
      return ChangePasswordRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ChannelBindingListResponse':
      return ChannelBindingListResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ChannelBindingListResponseItems':
      return ChannelBindingListResponseItems.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'ChannelBotListResponse':
      return ChannelBotListResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ChannelBotListResponseItems':
      return ChannelBotListResponseItems.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ChannelBotResponse':
      return ChannelBotResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ChannelDirectoryResponse':
      return ChannelDirectoryResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ChannelDirectoryResponseItems':
      return ChannelDirectoryResponseItems.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'ChannelDirectoryResponseItemsName':
      return ChannelDirectoryResponseItemsName.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'ChannelPairingResponse':
      return ChannelPairingResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ChannelTurnResponse':
      return ChannelTurnResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ClinicSummaryExportJobResponse':
      return ClinicSummaryExportJobResponse.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'ClinicSummaryResponse':
      return ClinicSummaryResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ClinicSummaryResponseAllergies':
      return ClinicSummaryResponseAllergies.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'ClinicSummaryResponseConditions':
      return ClinicSummaryResponseConditions.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'ClinicSummaryResponseCoverage':
      return ClinicSummaryResponseCoverage.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'ClinicSummaryResponseCoverageCheckIns':
      return ClinicSummaryResponseCoverageCheckIns.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'ClinicSummaryResponseCoverageDose':
      return ClinicSummaryResponseCoverageDose.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'ClinicSummaryResponseCoverageSleep':
      return ClinicSummaryResponseCoverageSleep.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'ClinicSummaryResponseCoverageWater':
      return ClinicSummaryResponseCoverageWater.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'ClinicSummaryResponseCurrentMedicines':
      return ClinicSummaryResponseCurrentMedicines.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'ClinicSummaryResponseNoteEntries':
      return ClinicSummaryResponseNoteEntries.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'ClinicSummaryResponseProfile':
      return ClinicSummaryResponseProfile.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'ClinicSummaryResponseSleepEntries':
      return ClinicSummaryResponseSleepEntries.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'ClinicSummaryResponseWaterEntries':
      return ClinicSummaryResponseWaterEntries.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'ClinicSummaryShareListResponse':
      return ClinicSummaryShareListResponse.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'ClinicSummaryShareListResponseItems':
      return ClinicSummaryShareListResponseItems.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'ClinicSummaryShareListResponseItemsScope':
      return ClinicSummaryShareListResponseItemsScope.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'ClinicSummaryShareResponse':
      return ClinicSummaryShareResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ClinicSummaryShareResponseScope':
      return ClinicSummaryShareResponseScope.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'CompleteConnectorOAuthRequest':
      return CompleteConnectorOAuthRequest.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'ConfiguredModelListResponse':
      return ConfiguredModelListResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ConfiguredModelListResponseItems':
      return ConfiguredModelListResponseItems.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'ConfiguredModelListResponseItemsCapabilities':
      return ConfiguredModelListResponseItemsCapabilities.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'ConfiguredModelListResponseItemsThinking':
      return ConfiguredModelListResponseItemsThinking.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'ConfiguredModelListResponseItemsThinkingLevels':
      return ConfiguredModelListResponseItemsThinkingLevels.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'ConfiguredModelResponse':
      return ConfiguredModelResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ConfiguredModelResponseCapabilities':
      return ConfiguredModelResponseCapabilities.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'ConfiguredModelResponseThinking':
      return ConfiguredModelResponseThinking.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'ConfiguredModelResponseThinkingLevels':
      return ConfiguredModelResponseThinkingLevels.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'ConfiguredModelTestResponse':
      return ConfiguredModelTestResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ConfirmProposalRequest':
      return ConfirmProposalRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ConnectorCatalogResponse':
      return ConnectorCatalogResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ConnectorCatalogResponseItems':
      return ConnectorCatalogResponseItems.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'ConnectorDeletedResponse':
      return ConnectorDeletedResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ConnectorExportResponse':
      return ConnectorExportResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ConnectorExportResponseMcpServersValue':
      return ConnectorExportResponseMcpServersValue.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'ConnectorImportResponse':
      return ConnectorImportResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ConnectorImportResponseItems':
      return ConnectorImportResponseItems.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'ConnectorImportResponseRejected':
      return ConnectorImportResponseRejected.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'ConnectorListResponse':
      return ConnectorListResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ConnectorListResponseItems':
      return ConnectorListResponseItems.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ConnectorOAuthCompleteResponse':
      return ConnectorOAuthCompleteResponse.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'ConnectorOAuthStartResponse':
      return ConnectorOAuthStartResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ConnectorProbeResponse':
      return ConnectorProbeResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ConnectorProbeResponseConnector':
      return ConnectorProbeResponseConnector.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'ConnectorResponse':
      return ConnectorResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ConnectorToolsResponse':
      return ConnectorToolsResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ConnectorToolsResponseTools':
      return ConnectorToolsResponseTools.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ContextResponse':
      return ContextResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ContextResponseAllergies':
      return ContextResponseAllergies.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ContextResponseArchivedMedicines':
      return ContextResponseArchivedMedicines.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'ContextResponseConditions':
      return ContextResponseConditions.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ContextResponseCurrentMedicines':
      return ContextResponseCurrentMedicines.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'ContextResponseProfile':
      return ContextResponseProfile.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ContextResponseSummary':
      return ContextResponseSummary.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'CreateAdminSafetyTipRequest':
      return CreateAdminSafetyTipRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'CreateAllergyRequest':
      return CreateAllergyRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'CreateAttachmentUploadRequest':
      return CreateAttachmentUploadRequest.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'CreateAttachmentUploadResponse':
      return CreateAttachmentUploadResponse.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'CreateChannelPairingCodeRequest':
      return CreateChannelPairingCodeRequest.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'CreateConditionRequest':
      return CreateConditionRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'CreateConfiguredModelRequest':
      return CreateConfiguredModelRequest.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'CreateConfiguredModelRequestCapabilities':
      return CreateConfiguredModelRequestCapabilities.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'CreateConfiguredModelRequestThinking':
      return CreateConfiguredModelRequestThinking.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'CreateConfiguredModelRequestThinkingLevels':
      return CreateConfiguredModelRequestThinkingLevels.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'CreateConnectorRequest':
      return CreateConnectorRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'CreateCurrentMedicineRequest':
      return CreateCurrentMedicineRequest.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'CreateCycleRequest':
      return CreateCycleRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'CreateDailyRecordRequest':
      return CreateDailyRecordRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'CreateDailyRecordRequestAttachments':
      return CreateDailyRecordRequestAttachments.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'CreateDoseLogRequest':
      return CreateDoseLogRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'CreateEventRequest':
      return CreateEventRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'CreateFileUploadResponse':
      return CreateFileUploadResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'CreateHabitRequest':
      return CreateHabitRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'CreateImageUploadRequest':
      return CreateImageUploadRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'CreateLabRequest':
      return CreateLabRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'CreateLabRequestResults':
      return CreateLabRequestResults.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'CreateMedicineReminderRequest':
      return CreateMedicineReminderRequest.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'CreateModelConnectionRequest':
      return CreateModelConnectionRequest.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'CreateModelConnectionRequestCloudConfig':
      return CreateModelConnectionRequestCloudConfig.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'CreateModelConnectionRequestCredential':
      return CreateModelConnectionRequestCredential.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'CreateModelProviderRequest':
      return CreateModelProviderRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'CreateModelProviderRequestConfig':
      return CreateModelProviderRequestConfig.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'CreateModelProviderRequestConnection':
      return CreateModelProviderRequestConnection.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'CreateModelProviderRequestConnectionCloudConfig':
      return CreateModelProviderRequestConnectionCloudConfig.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'CreateModelProviderRequestConnectionCredential':
      return CreateModelProviderRequestConnectionCredential.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'CreateModelProviderRequestModels':
      return CreateModelProviderRequestModels.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'CreateModelProviderRequestModelsCapabilities':
      return CreateModelProviderRequestModelsCapabilities.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'CreateModelProviderRequestModelsThinking':
      return CreateModelProviderRequestModelsThinking.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'CreateModelProviderRequestModelsThinkingLevels':
      return CreateModelProviderRequestModelsThinkingLevels.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'CreateNotificationRequest':
      return CreateNotificationRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'CreateOAuthAuthorizeUrlRequest':
      return CreateOAuthAuthorizeUrlRequest.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'CreatePlanRequest':
      return CreatePlanRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'CreateRequestRequest':
      return CreateRequestRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'CreateRunnerPairingCodeRequest':
      return CreateRunnerPairingCodeRequest.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'CreateSkillRequest':
      return CreateSkillRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'CreateUploadRequest':
      return CreateUploadRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'CycleListResponse':
      return CycleListResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'CycleListResponseItems':
      return CycleListResponseItems.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'CycleResponse':
      return CycleResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'DailyRecordCandidateResponse':
      return DailyRecordCandidateResponse.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'DailyRecordCandidateResponseItems':
      return DailyRecordCandidateResponseItems.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'DailyRecordImageUploadResponse':
      return DailyRecordImageUploadResponse.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'DailyRecordListResponse':
      return DailyRecordListResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'DailyRecordListResponseItems':
      return DailyRecordListResponseItems.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'DailyRecordListResponseItemsAttachments':
      return DailyRecordListResponseItemsAttachments.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'DailyRecordResponse':
      return DailyRecordResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'DailyRecordResponseAttachments':
      return DailyRecordResponseAttachments.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'DailyRecordSummaryResponse':
      return DailyRecordSummaryResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'DailyRecordSummaryResponseSummaries':
      return DailyRecordSummaryResponseSummaries.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'DailyRecordSummaryResponseSummariesLatest':
      return DailyRecordSummaryResponseSummariesLatest.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'DailyRecordSummaryResponseSummariesLatestAttachments':
      return DailyRecordSummaryResponseSummariesLatestAttachments.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'DailyRecordTrendsResponse':
      return DailyRecordTrendsResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'DailyRecordTrendsResponseAggregates':
      return DailyRecordTrendsResponseAggregates.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'DailyRecordTrendsResponseAggregatesPoints':
      return DailyRecordTrendsResponseAggregatesPoints.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'DecideRunnerApprovalRequest':
      return DecideRunnerApprovalRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'DecideRunnerApprovalResponse':
      return DecideRunnerApprovalResponse.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'DeleteAccountRequest':
      return DeleteAccountRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'DiscoverModelsRequest':
      return DiscoverModelsRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'DoseHistoryResponse':
      return DoseHistoryResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'DoseHistoryResponseDays':
      return DoseHistoryResponseDays.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'DoseHistoryResponseTotals':
      return DoseHistoryResponseTotals.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'DoseLogListResponse':
      return DoseLogListResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'DoseLogListResponseItems':
      return DoseLogListResponseItems.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'DoseLogResponse':
      return DoseLogResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'DoseSlotStatsResponse':
      return DoseSlotStatsResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'DownloadClinicSummaryPdfRequest':
      return DownloadClinicSummaryPdfRequest.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'EndRequest':
      return EndRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'EnqueueAnalysisGenerationRequest':
      return EnqueueAnalysisGenerationRequest.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'EnqueueClinicSummaryPdfExportRequest':
      return EnqueueClinicSummaryPdfExportRequest.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'EnqueueMedicineRecognitionRequest':
      return EnqueueMedicineRecognitionRequest.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'EnqueueSummaryGenerationRequest':
      return EnqueueSummaryGenerationRequest.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'EnvironmentSnapshotResponse':
      return EnvironmentSnapshotResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'EnvironmentSnapshotResponseAirQuality':
      return EnvironmentSnapshotResponseAirQuality.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'EnvironmentSnapshotResponseHumidity':
      return EnvironmentSnapshotResponseHumidity.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'EnvironmentSnapshotResponsePollen':
      return EnvironmentSnapshotResponsePollen.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'EnvironmentSnapshotResponseTemperature':
      return EnvironmentSnapshotResponseTemperature.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'EnvironmentSnapshotResponseUv':
      return EnvironmentSnapshotResponseUv.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'EventListResponse':
      return EventListResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'EventListResponseItems':
      return EventListResponseItems.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'EventListResponseItemsCheckIn':
      return EventListResponseItemsCheckIn.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'EventListResponseItemsCoverage':
      return EventListResponseItemsCoverage.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'EventNullableResponse':
      return EventNullableResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'EventNullableResponseCheckIn':
      return EventNullableResponseCheckIn.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'EventNullableResponseCoverage':
      return EventNullableResponseCoverage.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'EventResponse':
      return EventResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'EventResponseCheckIn':
      return EventResponseCheckIn.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'EventResponseCoverage':
      return EventResponseCoverage.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'EventReviewData':
      return EventReviewData.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'EventReviewDataCoverage':
      return EventReviewDataCoverage.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'EventReviewDataCoverageCheckIns':
      return EventReviewDataCoverageCheckIns.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'EventReviewDataCoverageCheckInsTodayCheckIn':
      return EventReviewDataCoverageCheckInsTodayCheckIn.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'EventReviewDataCoverageDoseLogs':
      return EventReviewDataCoverageDoseLogs.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'EventReviewDataCoverageRecords':
      return EventReviewDataCoverageRecords.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'EventReviewDataEvent':
      return EventReviewDataEvent.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'EventReviewDataSections':
      return EventReviewDataSections.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'EventReviewDataSectionsCompletedActions':
      return EventReviewDataSectionsCompletedActions.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'EventReviewDataSectionsCompletedActionsFacts':
      return EventReviewDataSectionsCompletedActionsFacts.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'EventReviewDataSectionsKeyChanges':
      return EventReviewDataSectionsKeyChanges.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'EventReviewDataSectionsKeyChangesFacts':
      return EventReviewDataSectionsKeyChangesFacts.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'EventReviewDataSectionsNextStep':
      return EventReviewDataSectionsNextStep.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'EventReviewDataSectionsNextStepFacts':
      return EventReviewDataSectionsNextStepFacts.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'EventReviewDataSectionsWhatHappened':
      return EventReviewDataSectionsWhatHappened.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'EventReviewDataSectionsWhatHappenedFacts':
      return EventReviewDataSectionsWhatHappenedFacts.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'EventReviewDataSourceTimestamps':
      return EventReviewDataSourceTimestamps.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'EventReviewListResponse':
      return EventReviewListResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'EventReviewListResponseItems':
      return EventReviewListResponseItems.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'EventReviewResponse':
      return EventReviewResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'EventReviewResponseCoverage':
      return EventReviewResponseCoverage.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'EventReviewResponseCoverageCheckIns':
      return EventReviewResponseCoverageCheckIns.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'EventReviewResponseCoverageCheckInsTodayCheckIn':
      return EventReviewResponseCoverageCheckInsTodayCheckIn.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'EventReviewResponseCoverageDoseLogs':
      return EventReviewResponseCoverageDoseLogs.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'EventReviewResponseCoverageRecords':
      return EventReviewResponseCoverageRecords.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'EventReviewResponseEvent':
      return EventReviewResponseEvent.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'EventReviewResponseSections':
      return EventReviewResponseSections.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'EventReviewResponseSectionsCompletedActions':
      return EventReviewResponseSectionsCompletedActions.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'EventReviewResponseSectionsCompletedActionsFacts':
      return EventReviewResponseSectionsCompletedActionsFacts.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'EventReviewResponseSectionsKeyChanges':
      return EventReviewResponseSectionsKeyChanges.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'EventReviewResponseSectionsKeyChangesFacts':
      return EventReviewResponseSectionsKeyChangesFacts.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'EventReviewResponseSectionsNextStep':
      return EventReviewResponseSectionsNextStep.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'EventReviewResponseSectionsNextStepFacts':
      return EventReviewResponseSectionsNextStepFacts.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'EventReviewResponseSectionsWhatHappened':
      return EventReviewResponseSectionsWhatHappened.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'EventReviewResponseSectionsWhatHappenedFacts':
      return EventReviewResponseSectionsWhatHappenedFacts.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'EventReviewResponseSourceTimestamps':
      return EventReviewResponseSourceTimestamps.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'ExportRequestData':
      return ExportRequestData.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ExportRequestResponse':
      return ExportRequestResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ForgotPasswordRequest':
      return ForgotPasswordRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ForgotPasswordResponse':
      return ForgotPasswordResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'FunnelResponse':
      return FunnelResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'FunnelResponseDaily':
      return FunnelResponseDaily.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'FunnelResponseOptional':
      return FunnelResponseOptional.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'FunnelResponseTotals':
      return FunnelResponseTotals.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'FunnelResponseWindow':
      return FunnelResponseWindow.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'Generate200Response':
      return Generate200Response.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'GenerateCandidatesRequest':
      return GenerateCandidatesRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'GenerateLayoutSurfaceRequest':
      return GenerateLayoutSurfaceRequest.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'GenerateRequest':
      return GenerateRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'GenerateStreamRequest':
      return GenerateStreamRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'GenerateSummaryRequest':
      return GenerateSummaryRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'GenerateSummaryStreamRequest':
      return GenerateSummaryStreamRequest.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'HabitCheckinListResponse':
      return HabitCheckinListResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'HabitCheckinListResponseItems':
      return HabitCheckinListResponseItems.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'HabitCheckinResponse':
      return HabitCheckinResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'HabitListResponse':
      return HabitListResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'HabitListResponseItems':
      return HabitListResponseItems.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'HabitResponse':
      return HabitResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'HealthResponse':
      return HealthResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'HealthResponseInfoValue':
      return HealthResponseInfoValue.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ImportConnectorsRequest':
      return ImportConnectorsRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ImportConnectorsRequestMcpServersValue':
      return ImportConnectorsRequestMcpServersValue.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'IngredientReactionsResponse':
      return IngredientReactionsResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'IngredientReactionsResponseReactions':
      return IngredientReactionsResponseReactions.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'InvokeRunnerRequest':
      return InvokeRunnerRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'InvokeRunnerResponse':
      return InvokeRunnerResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'InvokeRunnerResponseError':
      return InvokeRunnerResponseError.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'LabListResponse':
      return LabListResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'LabListResponseItems':
      return LabListResponseItems.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'LabReportResponse':
      return LabReportResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'LabReportResponseResults':
      return LabReportResponseResults.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'LabTrendResponse':
      return LabTrendResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'LabTrendResponseSeries':
      return LabTrendResponseSeries.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'LabTrendResponseSeriesPoints':
      return LabTrendResponseSeriesPoints.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'LayoutListResponse':
      return LayoutListResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'LayoutListResponseSurfacesValue':
      return LayoutListResponseSurfacesValue.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'LayoutResponse':
      return LayoutResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'LegalDocDetailResponse':
      return LegalDocDetailResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'LegalDocListResponse':
      return LegalDocListResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'LegalDocListResponseItems':
      return LegalDocListResponseItems.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'LocalCapabilityResponse':
      return LocalCapabilityResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'LoginInBrowserRequest':
      return LoginInBrowserRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'LoginRequest':
      return LoginRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'LoginResponse':
      return LoginResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'LoginResponseTokens':
      return LoginResponseTokens.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'LoginResponseUser':
      return LoginResponseUser.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'LoginWithOAuthRequest':
      return LoginWithOAuthRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'LogoutRequest':
      return LogoutRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'MarkRequest':
      return MarkRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'MealAnalysisResponse':
      return MealAnalysisResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'MealAnalysisResponseAnalysis':
      return MealAnalysisResponseAnalysis.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'MealAnalysisResponseAnalysisCalorieRange':
      return MealAnalysisResponseAnalysisCalorieRange.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'MealAnalysisResponseAnalysisDishes':
      return MealAnalysisResponseAnalysisDishes.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'MealAnalysisResponseAnalysisFacets':
      return MealAnalysisResponseAnalysisFacets.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'MealAnalysisResponseAnalysisItems':
      return MealAnalysisResponseAnalysisItems.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'MealAnalysisResponseAnalysisMacros':
      return MealAnalysisResponseAnalysisMacros.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'MedicationOverviewResponse':
      return MedicationOverviewResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'MedicationOverviewResponseDuplicates':
      return MedicationOverviewResponseDuplicates.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'MedicationOverviewResponseSourceOverlaps':
      return MedicationOverviewResponseSourceOverlaps.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'MedicineCascadePathsResponse':
      return MedicineCascadePathsResponse.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'MedicineCascadePathsResponseCascades':
      return MedicineCascadePathsResponseCascades.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'MedicineDetailResponse':
      return MedicineDetailResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'MedicineDetailResponseDetail':
      return MedicineDetailResponseDetail.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'MedicineDetailResponseDetailOneOf':
      return MedicineDetailResponseDetailOneOf.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'MedicineDetailResponseDetailOneOf1':
      return MedicineDetailResponseDetailOneOf1.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'MedicineDetailResponseDrugInteractions':
      return MedicineDetailResponseDrugInteractions.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'MedicineDetailResponseExternalIdentifiers':
      return MedicineDetailResponseExternalIdentifiers.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'MedicineDetailResponseExternalLinks':
      return MedicineDetailResponseExternalLinks.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'MedicineDetailResponseSequenceSummary':
      return MedicineDetailResponseSequenceSummary.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'MedicineDetailResponseStructure':
      return MedicineDetailResponseStructure.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'MedicineDetailResponseTargets':
      return MedicineDetailResponseTargets.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'MedicineDrugActionsResponse':
      return MedicineDrugActionsResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'MedicineDrugActionsResponseActions':
      return MedicineDrugActionsResponseActions.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'MedicineEnzymeDuelsResponse':
      return MedicineEnzymeDuelsResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'MedicineEnzymeDuelsResponseDuels':
      return MedicineEnzymeDuelsResponseDuels.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'MedicineMechanismPathsResponse':
      return MedicineMechanismPathsResponse.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'MedicineMechanismPathsResponsePaths':
      return MedicineMechanismPathsResponsePaths.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'MedicineNetworkResponse':
      return MedicineNetworkResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'MedicineNetworkResponseCenter':
      return MedicineNetworkResponseCenter.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'MedicineNetworkResponseDegree':
      return MedicineNetworkResponseDegree.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'MedicineNetworkResponseEdges':
      return MedicineNetworkResponseEdges.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'MedicineNetworkResponseNeighbours':
      return MedicineNetworkResponseNeighbours.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'MedicineRecognitionJob':
      return MedicineRecognitionJob.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'MedicineRecognitionJobResult':
      return MedicineRecognitionJobResult.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'MedicineRecognitionResponse':
      return MedicineRecognitionResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'MedicineRiskCheckRecordResponse':
      return MedicineRiskCheckRecordResponse.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'MedicineRiskCheckRecordResponseResult':
      return MedicineRiskCheckRecordResponseResult.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'MedicineRiskCheckRecordResponseResultCoverageIssues':
      return MedicineRiskCheckRecordResponseResultCoverageIssues.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'MedicineRiskCheckRecordResponseResultFindings':
      return MedicineRiskCheckRecordResponseResultFindings.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'MedicineRiskCheckRecordResponseResultFindingsMechanism':
      return MedicineRiskCheckRecordResponseResultFindingsMechanism.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'MedicineRiskCheckRecordResponseResultFindingsMechanismMechanisms':
      return MedicineRiskCheckRecordResponseResultFindingsMechanismMechanisms.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'MedicineRiskCheckRecordResponseResultRedFlags':
      return MedicineRiskCheckRecordResponseResultRedFlags.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'MedicineRiskCheckRecordsResponse':
      return MedicineRiskCheckRecordsResponse.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'MedicineRiskCheckRecordsResponseLlm':
      return MedicineRiskCheckRecordsResponseLlm.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'MedicineRiskCheckRecordsResponseLlmResult':
      return MedicineRiskCheckRecordsResponseLlmResult.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'MedicineRiskCheckRecordsResponseLlmResultCoverageIssues':
      return MedicineRiskCheckRecordsResponseLlmResultCoverageIssues.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'MedicineRiskCheckRecordsResponseLlmResultFindings':
      return MedicineRiskCheckRecordsResponseLlmResultFindings.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'MedicineRiskCheckRecordsResponseLlmResultFindingsMechanism':
      return MedicineRiskCheckRecordsResponseLlmResultFindingsMechanism.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'MedicineRiskCheckRecordsResponseLlmResultFindingsMechanismMechanisms':
      return MedicineRiskCheckRecordsResponseLlmResultFindingsMechanismMechanisms.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'MedicineRiskCheckRecordsResponseLlmResultRedFlags':
      return MedicineRiskCheckRecordsResponseLlmResultRedFlags.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'MedicineRiskCheckRecordsResponseStatic':
      return MedicineRiskCheckRecordsResponseStatic.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'MedicineRiskCheckRecordsResponseStaticResult':
      return MedicineRiskCheckRecordsResponseStaticResult.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'MedicineRiskCheckRecordsResponseStaticResultCoverageIssues':
      return MedicineRiskCheckRecordsResponseStaticResultCoverageIssues.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'MedicineRiskCheckRecordsResponseStaticResultFindings':
      return MedicineRiskCheckRecordsResponseStaticResultFindings.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'MedicineRiskCheckRecordsResponseStaticResultFindingsMechanism':
      return MedicineRiskCheckRecordsResponseStaticResultFindingsMechanism.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'MedicineRiskCheckRecordsResponseStaticResultFindingsMechanismMechanisms':
      return MedicineRiskCheckRecordsResponseStaticResultFindingsMechanismMechanisms.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'MedicineRiskCheckRecordsResponseStaticResultRedFlags':
      return MedicineRiskCheckRecordsResponseStaticResultRedFlags.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'MedicineSafetyTipItem':
      return MedicineSafetyTipItem.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'MedicineSearchResponse':
      return MedicineSearchResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'MedicineSearchResponseItems':
      return MedicineSearchResponseItems.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'MedicineSearchResponsePagination':
      return MedicineSearchResponsePagination.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'MedicineSequenceResponse':
      return MedicineSequenceResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'MedicineSequenceResponseDrug':
      return MedicineSequenceResponseDrug.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'MedicineSequenceResponseTargets':
      return MedicineSequenceResponseTargets.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'MedicineSharedTargetsResponse':
      return MedicineSharedTargetsResponse.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'MedicineSharedTargetsResponseTargets':
      return MedicineSharedTargetsResponseTargets.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'MedicineShortestRoutesResponse':
      return MedicineShortestRoutesResponse.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'MedicineShortestRoutesResponseRoutes':
      return MedicineShortestRoutesResponseRoutes.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'MedicineSubstituteCandidatesResponse':
      return MedicineSubstituteCandidatesResponse.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'MedicineSubstituteCandidatesResponseCandidates':
      return MedicineSubstituteCandidatesResponseCandidates.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'MedicineTargetDrugsResponse':
      return MedicineTargetDrugsResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'MedicineTargetDrugsResponseDrugs':
      return MedicineTargetDrugsResponseDrugs.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'MedicineTransportRoutesResponse':
      return MedicineTransportRoutesResponse.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'MedicineTransportRoutesResponseRoutes':
      return MedicineTransportRoutesResponseRoutes.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'ModelCatalogListResponse':
      return ModelCatalogListResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ModelCatalogListResponseItems':
      return ModelCatalogListResponseItems.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'ModelCatalogListResponseItemsOauth':
      return ModelCatalogListResponseItemsOauth.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'ModelCatalogTemplateResponse':
      return ModelCatalogTemplateResponse.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'ModelCatalogTemplateResponseAuthOptions':
      return ModelCatalogTemplateResponseAuthOptions.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'ModelCatalogTemplateResponseModels':
      return ModelCatalogTemplateResponseModels.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'ModelCatalogTemplateResponseModelsCapabilities':
      return ModelCatalogTemplateResponseModelsCapabilities.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'ModelCatalogTemplateResponseModelsThinking':
      return ModelCatalogTemplateResponseModelsThinking.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'ModelCatalogTemplateResponseModelsThinkingLevels':
      return ModelCatalogTemplateResponseModelsThinkingLevels.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'ModelCatalogTemplateResponseOauth':
      return ModelCatalogTemplateResponseOauth.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'ModelConnectionResponse':
      return ModelConnectionResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ModelDiscoveryResponse':
      return ModelDiscoveryResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ModelDiscoveryResponseItems':
      return ModelDiscoveryResponseItems.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ModelOAuthAttemptReservedResponse':
      return ModelOAuthAttemptReservedResponse.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'ModelOAuthUnavailableResponse':
      return ModelOAuthUnavailableResponse.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'ModelProviderListResponse':
      return ModelProviderListResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ModelProviderListResponseItems':
      return ModelProviderListResponseItems.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'ModelProviderListResponseItemsConnections':
      return ModelProviderListResponseItemsConnections.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'ModelProviderResponse':
      return ModelProviderResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ModelProviderResponseConnections':
      return ModelProviderResponseConnections.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'ModelProviderTestResponse':
      return ModelProviderTestResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ModelResourceDeletedResponse':
      return ModelResourceDeletedResponse.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'ModelSelectionResponse':
      return ModelSelectionResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'NotificationDetailResponse':
      return NotificationDetailResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'NotificationListResponse':
      return NotificationListResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'NotificationListResponseItems':
      return NotificationListResponseItems.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'NotificationSettingsResponse':
      return NotificationSettingsResponse.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'OAuthAuthorizeResponse':
      return OAuthAuthorizeResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'PairRunnerRequest':
      return PairRunnerRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'PairRunnerResponse':
      return PairRunnerResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'PatchRequest':
      return PatchRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'PatchRunnerRequest':
      return PatchRunnerRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'PlanListResponse':
      return PlanListResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'PlanListResponseItems':
      return PlanListResponseItems.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'PlanResponse':
      return PlanResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'PluginDirectoryResponse':
      return PluginDirectoryResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'PluginDirectoryResponseBlocked':
      return PluginDirectoryResponseBlocked.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'PluginDirectoryResponseItems':
      return PluginDirectoryResponseItems.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'PluginDirectoryResponseItemsContributions':
      return PluginDirectoryResponseItemsContributions.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'PluginDirectoryResponseItemsContributionsActions':
      return PluginDirectoryResponseItemsContributionsActions.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'PluginDirectoryResponseItemsContributionsAssets':
      return PluginDirectoryResponseItemsContributionsAssets.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'PluginDirectoryResponseItemsContributionsComponents':
      return PluginDirectoryResponseItemsContributionsComponents.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'PluginDirectoryResponseItemsContributionsConnectors':
      return PluginDirectoryResponseItemsContributionsConnectors.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'PluginDirectoryResponseItemsContributionsLayoutTemplates':
      return PluginDirectoryResponseItemsContributionsLayoutTemplates.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'PluginDirectoryResponseItemsContributionsRoutes':
      return PluginDirectoryResponseItemsContributionsRoutes.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'PluginDirectoryResponseItemsContributionsRules':
      return PluginDirectoryResponseItemsContributionsRules.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'PluginDirectoryResponseItemsContributionsServices':
      return PluginDirectoryResponseItemsContributionsServices.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'PluginDirectoryResponseItemsContributionsSettings':
      return PluginDirectoryResponseItemsContributionsSettings.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'PluginDirectoryResponseItemsContributionsSettingsOptions':
      return PluginDirectoryResponseItemsContributionsSettingsOptions.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'PluginDirectoryResponseItemsContributionsSkills':
      return PluginDirectoryResponseItemsContributionsSkills.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'PluginDirectoryResponseItemsContributionsTabs':
      return PluginDirectoryResponseItemsContributionsTabs.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'PluginDirectoryResponseItemsContributionsTools':
      return PluginDirectoryResponseItemsContributionsTools.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'PluginDirectoryResponseItemsDependencies':
      return PluginDirectoryResponseItemsDependencies.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'PluginDirectoryResponseItemsNetwork':
      return PluginDirectoryResponseItemsNetwork.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'PluginDirectoryResponseItemsPermissions':
      return PluginDirectoryResponseItemsPermissions.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'PluginInstallListResponse':
      return PluginInstallListResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'PluginInstallListResponseItems':
      return PluginInstallListResponseItems.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'PluginInstallResponse':
      return PluginInstallResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'PreviewClinicSummaryRequest':
      return PreviewClinicSummaryRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ProblemDetailsDto':
      return ProblemDetailsDto.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'PutModelSelectionRequest':
      return PutModelSelectionRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ReactionDrugsResponse':
      return ReactionDrugsResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ReactionDrugsResponseDrugs':
      return ReactionDrugsResponseDrugs.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'RecognizeRequest':
      return RecognizeRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'RecordBatchRequest':
      return RecordBatchRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'RecordBatchRequestEvents':
      return RecordBatchRequestEvents.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'RecordReceiptRequest':
      return RecordReceiptRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'RefreshAdminUserAnalysisRequest':
      return RefreshAdminUserAnalysisRequest.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'RefreshResponse':
      return RefreshResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'RefreshSessionRequest':
      return RefreshSessionRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'RefreshTodayAnalysisRequest':
      return RefreshTodayAnalysisRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'RegisterInBrowserRequest':
      return RegisterInBrowserRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'RegisterRequest':
      return RegisterRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'RegisterResponse':
      return RegisterResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'RegisterResponseTokens':
      return RegisterResponseTokens.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'RegisterResponseUser':
      return RegisterResponseUser.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ReindexAdminLightragRequest':
      return ReindexAdminLightragRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ReminderDeliveryListResponse':
      return ReminderDeliveryListResponse.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'ReminderDeliveryListResponseItems':
      return ReminderDeliveryListResponseItems.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'ReminderDeliveryReceiptResponse':
      return ReminderDeliveryReceiptResponse.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'ReminderDeliveryReceiptResponseItem':
      return ReminderDeliveryReceiptResponseItem.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'ReminderEntryListResponse':
      return ReminderEntryListResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ReminderEntryListResponseItems':
      return ReminderEntryListResponseItems.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'ReminderEntryResponse':
      return ReminderEntryResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'RenameConversationRequest':
      return RenameConversationRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ReportDashboardResponse':
      return ReportDashboardResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ReportDashboardResponseFindings':
      return ReportDashboardResponseFindings.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'ReportDashboardResponseFindingsEvidence':
      return ReportDashboardResponseFindingsEvidence.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'ReportDashboardResponseMetrics':
      return ReportDashboardResponseMetrics.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'ReportDashboardResponseMetricsObservedMetric':
      return ReportDashboardResponseMetricsObservedMetric.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'ReportDashboardResponsePatterns':
      return ReportDashboardResponsePatterns.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'ReportDashboardResponsePatternsEvidence':
      return ReportDashboardResponsePatternsEvidence.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'ReportDashboardResponseTrends':
      return ReportDashboardResponseTrends.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'ReportDashboardResponseTrendsObservedMetric':
      return ReportDashboardResponseTrendsObservedMetric.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'ReportDashboardResponseTrendsPresence':
      return ReportDashboardResponseTrendsPresence.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'ReportInsightFeedbackResponse':
      return ReportInsightFeedbackResponse.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'ReportLocalCapabilityRequest':
      return ReportLocalCapabilityRequest.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'ReportSummaryAsyncResponseData':
      return ReportSummaryAsyncResponseData.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'ReportSummaryAsyncResponseDataResult':
      return ReportSummaryAsyncResponseDataResult.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'ReportSummaryAsyncResponseDataResultCoverage':
      return ReportSummaryAsyncResponseDataResultCoverage.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'ReportSummaryAsyncResponseDataResultCoverageMedication':
      return ReportSummaryAsyncResponseDataResultCoverageMedication.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'ReportSummaryAsyncResponseDataResultCoverageSleep':
      return ReportSummaryAsyncResponseDataResultCoverageSleep.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'ReportSummaryAsyncResponseDataResultCoverageWater':
      return ReportSummaryAsyncResponseDataResultCoverageWater.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'ReportSummaryAsyncResponseDataResultLowRiskAction':
      return ReportSummaryAsyncResponseDataResultLowRiskAction.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'ReportSummaryAsyncResponseDataResultObservedPattern':
      return ReportSummaryAsyncResponseDataResultObservedPattern.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'ReportSummaryResponse':
      return ReportSummaryResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ReportSummaryResponseCoverage':
      return ReportSummaryResponseCoverage.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'ReportSummaryResponseCoverageMedication':
      return ReportSummaryResponseCoverageMedication.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'ReportSummaryResponseCoverageSleep':
      return ReportSummaryResponseCoverageSleep.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'ReportSummaryResponseCoverageWater':
      return ReportSummaryResponseCoverageWater.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'ReportSummaryResponseLowRiskAction':
      return ReportSummaryResponseLowRiskAction.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'ReportSummaryResponseObservedPattern':
      return ReportSummaryResponseObservedPattern.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'ReportSummaryStreamResponse':
      return ReportSummaryStreamResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ReportSummaryStreamResponseCoverage':
      return ReportSummaryStreamResponseCoverage.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'ReportSummaryStreamResponseCoverageMedication':
      return ReportSummaryStreamResponseCoverageMedication.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'ReportSummaryStreamResponseCoverageSleep':
      return ReportSummaryStreamResponseCoverageSleep.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'ReportSummaryStreamResponseCoverageWater':
      return ReportSummaryStreamResponseCoverageWater.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'ReportSummaryStreamResponseLowRiskAction':
      return ReportSummaryStreamResponseLowRiskAction.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'ReportSummaryStreamResponseObservedPattern':
      return ReportSummaryStreamResponseObservedPattern.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'ResetPasswordRequest':
      return ResetPasswordRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ResetPasswordResponse':
      return ResetPasswordResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ResolveChannelBindingRequest':
      return ResolveChannelBindingRequest.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'ResolveChannelResponse':
      return ResolveChannelResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'RunAdminRetentionRequest':
      return RunAdminRetentionRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'RunChannelTurnRequest':
      return RunChannelTurnRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'RunLayoutSurfaceTurnRequest':
      return RunLayoutSurfaceTurnRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'RunLayoutSurfaceTurnRequestDocument':
      return RunLayoutSurfaceTurnRequestDocument.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'RunRiskCheckRequest':
      return RunRiskCheckRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'RunRiskCheckRequestCandidate':
      return RunRiskCheckRequestCandidate.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'RunnerDeletedResponse':
      return RunnerDeletedResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'RunnerDeviceListResponse':
      return RunnerDeviceListResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'RunnerDeviceListResponseItems':
      return RunnerDeviceListResponseItems.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'RunnerDeviceResponse':
      return RunnerDeviceResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'RunnerPairingCodeResponse':
      return RunnerPairingCodeResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'SaveChannelBotRequest':
      return SaveChannelBotRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'SaveHabitCheckinRequest':
      return SaveHabitCheckinRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'SaveLayoutRequest':
      return SaveLayoutRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'SavePluginInstallRequest':
      return SavePluginInstallRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'SaveStockRequest':
      return SaveStockRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'SaveTaperRequest':
      return SaveTaperRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'SaveTaperRequestPhases':
      return SaveTaperRequestPhases.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'SaveTrailRequest':
      return SaveTrailRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'SaveTrailRequestPoints':
      return SaveTrailRequestPoints.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'SendAdminNotificationsRequest':
      return SendAdminNotificationsRequest.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'SendChannelMessageRequest':
      return SendChannelMessageRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'SendChannelMessageResponse':
      return SendChannelMessageResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'SendVerificationCodeRequest':
      return SendVerificationCodeRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'SendVerificationCodeResponse':
      return SendVerificationCodeResponse.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'SessionListItemEntry':
      return SessionListItemEntry.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'SessionResponse':
      return SessionResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'SessionResponseUser':
      return SessionResponseUser.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'SetAdminRoleRequest':
      return SetAdminRoleRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'SetPasswordRequest':
      return SetPasswordRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ShareClinicSummaryRequest':
      return ShareClinicSummaryRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'SidecarChannelConfigResponse':
      return SidecarChannelConfigResponse.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'SidecarChannelConfigResponseItems':
      return SidecarChannelConfigResponseItems.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'SkillDeletedResponse':
      return SkillDeletedResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'SkillListResponse':
      return SkillListResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'SkillListResponseItems':
      return SkillListResponseItems.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'SkillResponse':
      return SkillResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'SseProblemDetailsDto':
      return SseProblemDetailsDto.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'StartConnectorOAuthRequest':
      return StartConnectorOAuthRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'StockItem':
      return StockItem.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'StockListResponse':
      return StockListResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'StockListResponseItems':
      return StockListResponseItems.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'StreamMessagesRequest':
      return StreamMessagesRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'StreamMessagesRequestMessages':
      return StreamMessagesRequestMessages.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'SubmitFeedbackRequest':
      return SubmitFeedbackRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'SubmitReportInsightFeedbackRequest':
      return SubmitReportInsightFeedbackRequest.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'SuggestionExplanationJobResponse':
      return SuggestionExplanationJobResponse.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'SuggestionExplanationJobResponseResult':
      return SuggestionExplanationJobResponseResult.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'SuggestionExplanationResponse':
      return SuggestionExplanationResponse.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'SuggestionFeedbackResponse':
      return SuggestionFeedbackResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'SuggestionHistoryResponse':
      return SuggestionHistoryResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'SuggestionHistoryResponseItems':
      return SuggestionHistoryResponseItems.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'SymptomCatalogResponse':
      return SymptomCatalogResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'SymptomCatalogResponseItems':
      return SymptomCatalogResponseItems.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'TaperResponse':
      return TaperResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'TaperResponsePhases':
      return TaperResponsePhases.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'TodayRecommendationItem':
      return TodayRecommendationItem.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'TodaySuggestionsResponse':
      return TodaySuggestionsResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'TodaySuggestionsResponseObservations':
      return TodaySuggestionsResponseObservations.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'TodaySuggestionsResponseObservationsEvidence':
      return TodaySuggestionsResponseObservationsEvidence.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'TodaySuggestionsResponseObservationsObservedMetric':
      return TodaySuggestionsResponseObservationsObservedMetric.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'TodaySuggestionsResponseObservationsPrimaryAction':
      return TodaySuggestionsResponseObservationsPrimaryAction.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'TodaySuggestionsResponseObservationsSecondaryActions':
      return TodaySuggestionsResponseObservationsSecondaryActions.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'TodaySuggestionsResponsePrimary':
      return TodaySuggestionsResponsePrimary.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'TodaySuggestionsResponsePrimaryEvidence':
      return TodaySuggestionsResponsePrimaryEvidence.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'TodaySuggestionsResponsePrimaryObservedMetric':
      return TodaySuggestionsResponsePrimaryObservedMetric.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'TodaySuggestionsResponsePrimaryPrimaryAction':
      return TodaySuggestionsResponsePrimaryPrimaryAction.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'TodaySuggestionsResponsePrimarySecondaryActions':
      return TodaySuggestionsResponsePrimarySecondaryActions.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'TodaySuggestionsResponseSecondary':
      return TodaySuggestionsResponseSecondary.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'TodaySuggestionsResponseSecondaryEvidence':
      return TodaySuggestionsResponseSecondaryEvidence.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'TodaySuggestionsResponseSecondaryObservedMetric':
      return TodaySuggestionsResponseSecondaryObservedMetric.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'TodaySuggestionsResponseSecondaryPrimaryAction':
      return TodaySuggestionsResponseSecondaryPrimaryAction.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'TodaySuggestionsResponseSecondarySecondaryActions':
      return TodaySuggestionsResponseSecondarySecondaryActions.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'TrailListResponse':
      return TrailListResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'TrailListResponseItems':
      return TrailListResponseItems.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'TrailResponse':
      return TrailResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'TrailResponsePoints':
      return TrailResponsePoints.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'UnlinkIdentityRequest':
      return UnlinkIdentityRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'UnreadCountResponse':
      return UnreadCountResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'UpdateAccountRequest':
      return UpdateAccountRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'UpdateAdminConnectorRequest':
      return UpdateAdminConnectorRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'UpdateAdminLegalDocumentRequest':
      return UpdateAdminLegalDocumentRequest.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'UpdateAdminQaChunkRequest':
      return UpdateAdminQaChunkRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'UpdateAdminSafetyTipRequest':
      return UpdateAdminSafetyTipRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'UpdateAdminSkillRequest':
      return UpdateAdminSkillRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'UpdateAdminUserStatusRequest':
      return UpdateAdminUserStatusRequest.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'UpdateAllergyRequest':
      return UpdateAllergyRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'UpdateConditionRequest':
      return UpdateConditionRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'UpdateConfiguredModelRequest':
      return UpdateConfiguredModelRequest.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'UpdateConfiguredModelRequestCapabilities':
      return UpdateConfiguredModelRequestCapabilities.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'UpdateConfiguredModelRequestThinking':
      return UpdateConfiguredModelRequestThinking.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'UpdateConfiguredModelRequestThinkingLevels':
      return UpdateConfiguredModelRequestThinkingLevels.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'UpdateConnectorRequest':
      return UpdateConnectorRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'UpdateCurrentMedicineRequest':
      return UpdateCurrentMedicineRequest.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'UpdateCycleRequest':
      return UpdateCycleRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'UpdateDailyRecordRequest':
      return UpdateDailyRecordRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'UpdateDailyRecordRequestAttachments':
      return UpdateDailyRecordRequestAttachments.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'UpdateDoseLogRequest':
      return UpdateDoseLogRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'UpdateHabitRequest':
      return UpdateHabitRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'UpdateLabRequest':
      return UpdateLabRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'UpdateLabRequestResults':
      return UpdateLabRequestResults.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'UpdateMedicineReminderRequest':
      return UpdateMedicineReminderRequest.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'UpdateModelConnectionRequest':
      return UpdateModelConnectionRequest.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'UpdateModelConnectionRequestCloudConfig':
      return UpdateModelConnectionRequestCloudConfig.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'UpdateModelConnectionRequestCredential':
      return UpdateModelConnectionRequestCredential.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'UpdateModelProviderRequest':
      return UpdateModelProviderRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'UpdateModelProviderRequestConfig':
      return UpdateModelProviderRequestConfig.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'UpdatePlanRequest':
      return UpdatePlanRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'UpdateSettingsRequest':
      return UpdateSettingsRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'UpdateSettingsRequestAssistantContext':
      return UpdateSettingsRequestAssistantContext.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'UpdateSkillRequest':
      return UpdateSkillRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'UpdateUserContextProfileRequest':
      return UpdateUserContextProfileRequest.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'UpsertCheckInRequest':
      return UpsertCheckInRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'UpsertGroupRequest':
      return UpsertGroupRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'UpsertGroupRequestSlots':
      return UpsertGroupRequestSlots.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'UserDataExportResponse':
      return UserDataExportResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'UserDataExportResponseAccount':
      return UserDataExportResponseAccount.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'UserDataExportResponseDailyRecords':
      return UserDataExportResponseDailyRecords.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'UserDataExportResponseDailyRecordsAttachments':
      return UserDataExportResponseDailyRecordsAttachments.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'UserDataExportResponseDoseLogs':
      return UserDataExportResponseDoseLogs.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'UserDataExportResponseEvents':
      return UserDataExportResponseEvents.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'UserDataExportResponseEventsCheckIns':
      return UserDataExportResponseEventsCheckIns.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'UserDataExportResponseHealthContext':
      return UserDataExportResponseHealthContext.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'UserDataExportResponseHealthContextAllergies':
      return UserDataExportResponseHealthContextAllergies.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'UserDataExportResponseHealthContextArchivedMedicines':
      return UserDataExportResponseHealthContextArchivedMedicines.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'UserDataExportResponseHealthContextConditions':
      return UserDataExportResponseHealthContextConditions.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'UserDataExportResponseHealthContextCurrentMedicines':
      return UserDataExportResponseHealthContextCurrentMedicines.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'UserDataExportResponseHealthContextProfile':
      return UserDataExportResponseHealthContextProfile.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'UserDataExportResponseHealthContextSummary':
      return UserDataExportResponseHealthContextSummary.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'UserDataExportResponseReminders':
      return UserDataExportResponseReminders.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'UserDataExportResponseSettings':
      return UserDataExportResponseSettings.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'UserDataExportResponseSettingsAssistantContext':
      return UserDataExportResponseSettingsAssistantContext.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'UserSettingsResponse':
      return UserSettingsResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'UserSettingsResponseAssistantContext':
      return UserSettingsResponseAssistantContext.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    default:
      RegExpMatch? match;

      if (value is List && (match = _regList.firstMatch(targetType)) != null) {
        targetType = match![1]!; // ignore: parameter_assignments
        return value
                .map<BaseType>(
                  (dynamic v) => deserialize<BaseType, BaseType>(
                    v,
                    targetType,
                    growable: growable,
                  ),
                )
                .toList(growable: growable)
            as ReturnType;
      }
      if (value is Set && (match = _regSet.firstMatch(targetType)) != null) {
        targetType = match![1]!; // ignore: parameter_assignments
        return value
                .map<BaseType>(
                  (dynamic v) => deserialize<BaseType, BaseType>(
                    v,
                    targetType,
                    growable: growable,
                  ),
                )
                .toSet()
            as ReturnType;
      }
      if (value is Map && (match = _regMap.firstMatch(targetType)) != null) {
        targetType = match![1]!.trim(); // ignore: parameter_assignments
        return Map<String, BaseType>.fromIterables(
              value.keys as Iterable<String>,
              value.values.map(
                (dynamic v) => deserialize<BaseType, BaseType>(
                  v,
                  targetType,
                  growable: growable,
                ),
              ),
            )
            as ReturnType;
      }
      break;
  }
  throw Exception('Cannot deserialize');
}

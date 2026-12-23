//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

library pos_core_api;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:collection/collection.dart';
import 'package:http/http.dart';
import 'package:intl/intl.dart';
import 'package:meta/meta.dart';

part 'api_client.dart';
part 'api_helper.dart';
part 'api_exception.dart';
part 'auth/authentication.dart';
part 'auth/api_key_auth.dart';
part 'auth/oauth.dart';
part 'auth/http_basic_auth.dart';
part 'auth/http_bearer_auth.dart';

part 'api/auth_api.dart';
part 'api/billing_api.dart';
part 'api/dashboard_api.dart';
part 'api/events_api.dart';
part 'api/kds_api.dart';
part 'api/menus_api.dart';
part 'api/modifiers_api.dart';
part 'api/orders_api.dart';
part 'api/printing_api.dart';
part 'api/public_api.dart';
part 'api/reports_api.dart';
part 'api/reservations_api.dart';
part 'api/restaurants_api.dart';
part 'api/setup_api.dart';
part 'api/shifts_api.dart';
part 'api/staff_api.dart';
part 'api/system_api.dart';
part 'api/tables_api.dart';

part 'model/add_bill_discount_request.dart';
part 'model/bill_detail_dto.dart';
part 'model/bill_discount_dto.dart';
part 'model/bill_item_dto.dart';
part 'model/bill_summary_dto.dart';
part 'model/bulk_update_product_prices_request.dart';
part 'model/cash_movement_dto.dart';
part 'model/category_dto.dart';
part 'model/claim_print_job_request.dart';
part 'model/claim_print_job_response.dart';
part 'model/claimed_print_job_dto.dart';
part 'model/clone_product_request.dart';
part 'model/close_shift_request.dart';
part 'model/closure_dto.dart';
part 'model/complete_print_job_request.dart';
part 'model/create_cash_movement_request.dart';
part 'model/create_category_request.dart';
part 'model/create_menu_request.dart';
part 'model/create_printer_request.dart';
part 'model/create_reservation_block_request.dart';
part 'model/create_service_pause_request.dart';
part 'model/create_table_request.dart';
part 'model/create_zone_request.dart';
part 'model/customer_order_action_body.dart';
part 'model/customer_order_dto.dart';
part 'model/dashboard_dto.dart';
part 'model/dashboard_sales_dto.dart';
part 'model/date_override_dto.dart';
part 'model/error_detail.dart';
part 'model/error_model.dart';
part 'model/event_dto.dart';
part 'model/floor_dto.dart';
part 'model/floor_table_dto.dart';
part 'model/floor_zone_dto.dart';
part 'model/get_current_shift_response.dart';
part 'model/health_body.dart';
part 'model/item.dart';
part 'model/item1.dart';
part 'model/item2.dart';
part 'model/item3.dart';
part 'model/kds_snapshot_dto.dart';
part 'model/kds_ticket_dto.dart';
part 'model/list_events_response.dart';
part 'model/login_request.dart';
part 'model/login_response.dart';
part 'model/membership_dto.dart';
part 'model/menu_detail_dto.dart';
part 'model/menu_version_dto.dart';
part 'model/merge_session_request.dart';
part 'model/modifier_group_body.dart';
part 'model/modifier_group_dto.dart';
part 'model/modifier_option_dto.dart';
part 'model/move_table_request.dart';
part 'model/open_shift_request.dart';
part 'model/open_table_session_request.dart';
part 'model/opening_hour_dto.dart';
part 'model/opening_period_dto.dart';
part 'model/opening_period_input.dart';
part 'model/order_body.dart';
part 'model/order_dto.dart';
part 'model/order_item_dto.dart';
part 'model/order_item_input.dart';
part 'model/order_modifier_dto.dart';
part 'model/payment_dto.dart';
part 'model/payment_input.dart';
part 'model/pickup_slot_dto.dart';
part 'model/pickup_slots_dto.dart';
part 'model/print_job_dto.dart';
part 'model/print_receipt_request.dart';
part 'model/print_test_page_request.dart';
part 'model/printer_dto.dart';
part 'model/product_body.dart';
part 'model/product_dto.dart';
part 'model/public_menu_dto.dart';
part 'model/public_modifier_group_dto.dart';
part 'model/public_modifier_option_dto.dart';
part 'model/public_order_dto.dart';
part 'model/public_order_item_dto.dart';
part 'model/public_product_dto.dart';
part 'model/public_qr_bill_dto.dart';
part 'model/public_qr_context_dto.dart';
part 'model/public_qr_order_body.dart';
part 'model/public_qr_session_dto.dart';
part 'model/public_qr_table_dto.dart';
part 'model/public_reservation_body.dart';
part 'model/public_restaurant_dto.dart';
part 'model/public_takeaway_body.dart';
part 'model/receipt_dto.dart';
part 'model/receipt_item_dto.dart';
part 'model/refund_dto.dart';
part 'model/refund_input.dart';
part 'model/reorder_categories_request.dart';
part 'model/reprint_ticket_request.dart';
part 'model/reservation_action_body.dart';
part 'model/reservation_availability_dto.dart';
part 'model/reservation_availability_slot_dto.dart';
part 'model/reservation_block_dto.dart';
part 'model/reservation_dto.dart';
part 'model/reservation_table_dto.dart';
part 'model/resolve_print_job_request.dart';
part 'model/restaurant_body.dart';
part 'model/restaurant_dto.dart';
part 'model/restaurant_detail_dto.dart';
part 'model/restore_menu_version_request.dart';
part 'model/sales_report_dto.dart';
part 'model/sales_report_day_dto.dart';
part 'model/sales_report_payment_method_dto.dart';
part 'model/sales_report_restaurant_dto.dart';
part 'model/sales_report_shift_dto.dart';
part 'model/sales_report_summary_dto.dart';
part 'model/sales_report_vat_dto.dart';
part 'model/save_floor_layout_request.dart';
part 'model/service_pause_dto.dart';
part 'model/session_detail_dto.dart';
part 'model/set_closure_date_request.dart';
part 'model/set_date_override_request.dart';
part 'model/set_menu_schedule_request.dart';
part 'model/set_menu_status_request.dart';
part 'model/set_opening_hours_request.dart';
part 'model/set_opening_periods_request.dart';
part 'model/set_order_item_held_request.dart';
part 'model/set_order_item_status_request.dart';
part 'model/set_printer_enabled_request.dart';
part 'model/set_product_enabled_request.dart';
part 'model/set_product_modifier_groups_request.dart';
part 'model/set_product_stock_request.dart';
part 'model/set_staff_active_request.dart';
part 'model/set_table_disabled_request.dart';
part 'model/setup_body.dart';
part 'model/setup_opening_hour.dart';
part 'model/setup_restaurant_body.dart';
part 'model/setup_status_response.dart';
part 'model/share_product_request.dart';
part 'model/shift_dto.dart';
part 'model/shift_detail_dto.dart';
part 'model/shift_summary_dto.dart';
part 'model/staff_assignment_dto.dart';
part 'model/staff_assignment_input.dart';
part 'model/staff_body.dart';
part 'model/staff_dto.dart';
part 'model/staff_reservation_body.dart';
part 'model/station_setting_dto.dart';
part 'model/table_dto.dart';
part 'model/time_period_input.dart';
part 'model/transfer_session_request.dart';
part 'model/update_category_request.dart';
part 'model/update_printer_request.dart';
part 'model/update_session_guests_request.dart';
part 'model/update_station_setting_request.dart';
part 'model/update_table_request.dart';
part 'model/update_zone_request.dart';
part 'model/user_dto.dart';
part 'model/vat_line_dto.dart';
part 'model/website_preview_dto.dart';
part 'model/zone_dto.dart';


/// An [ApiClient] instance that uses the default values obtained from
/// the OpenAPI specification file.
var defaultApiClient = ApiClient();

const _delimiters = {'csv': ',', 'ssv': ' ', 'tsv': '\t', 'pipes': '|'};
const _dateEpochMarker = 'epoch';
const _deepEquality = DeepCollectionEquality();
final _dateFormatter = DateFormat('yyyy-MM-dd');
final _regList = RegExp(r'^List<(.*)>$');
final _regSet = RegExp(r'^Set<(.*)>$');
final _regMap = RegExp(r'^Map<String,(.*)>$');

bool _isEpochMarker(String? pattern) => pattern == _dateEpochMarker || pattern == '/$_dateEpochMarker/';

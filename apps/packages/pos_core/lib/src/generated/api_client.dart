//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class ApiClient {
  ApiClient({this.basePath = 'http://localhost', this.authentication,});

  final String basePath;
  final Authentication? authentication;

  var _client = Client();
  final _defaultHeaderMap = <String, String>{};

  /// Returns the current HTTP [Client] instance to use in this class.
  ///
  /// The return value is guaranteed to never be null.
  Client get client => _client;

  /// Requests to use a new HTTP [Client] in this class.
  set client(Client newClient) {
    _client = newClient;
  }

  Map<String, String> get defaultHeaderMap => _defaultHeaderMap;

  void addDefaultHeader(String key, String value) {
     _defaultHeaderMap[key] = value;
  }

  // We don't use a Map<String, String> for queryParams.
  // If collectionFormat is 'multi', a key might appear multiple times.
  Future<Response> invokeAPI(
    String path,
    String method,
    List<QueryParam> queryParams,
    Object? body,
    Map<String, String> headerParams,
    Map<String, String> formParams,
    String? contentType, {
    Future<void>? abortTrigger,
  }) async {
    await authentication?.applyToParams(queryParams, headerParams);

    headerParams.addAll(_defaultHeaderMap);
    if (contentType != null) {
      headerParams['Content-Type'] = contentType;
    }

    final urlEncodedQueryParams = queryParams.map((param) => '$param');
    final queryString = urlEncodedQueryParams.isNotEmpty ? '?${urlEncodedQueryParams.join('&')}' : '';
    final uri = Uri.parse('$basePath$path$queryString');

    try {
      // Special case for uploading a single file which isn't a 'multipart/form-data'.
      if (
        body is MultipartFile && (contentType == null ||
        !contentType.toLowerCase().startsWith('multipart/form-data'))
      ) {
        final request = AbortableStreamedRequest(method, uri, abortTrigger: abortTrigger);
        request.headers.addAll(headerParams);
        request.contentLength = body.length;
        body.finalize().listen(
          request.sink.add,
          onDone: request.sink.close,
          // ignore: avoid_types_on_closure_parameters
          onError: (Object error, StackTrace trace) => request.sink.close(),
          cancelOnError: true,
        );
        final response = await _client.send(request);
        return Response.fromStream(response);
      }

      if (body is MultipartRequest) {
        final request = AbortableMultipartRequest(method, uri, abortTrigger: abortTrigger);
        request.fields.addAll(body.fields);
        request.files.addAll(body.files);
        request.headers.addAll(body.headers);
        request.headers.addAll(headerParams);
        final response = await _client.send(request);
        return Response.fromStream(response);
      }

      final msgBody = contentType == 'application/x-www-form-urlencoded'
        ? formParams
        : await serializeAsync(body);
      final nullableHeaderParams = headerParams.isEmpty ? null : headerParams;

      final request = AbortableRequest(method, uri, abortTrigger: abortTrigger);
      if (nullableHeaderParams != null) {
        request.headers.addAll(nullableHeaderParams);
      }
      if (msgBody is String && msgBody.isNotEmpty) {
        request.body = msgBody;
      } else if (msgBody is List<int> && msgBody.isNotEmpty) {
        request.bodyBytes = msgBody;
      } else if (msgBody is Map<String, String>) {
        request.bodyFields = msgBody;
      }
      final response = await _client.send(request);
      return Response.fromStream(response);
    } on SocketException catch (error, trace) {
      throw ApiException.withInner(
        HttpStatus.badRequest,
        'Socket operation failed: $method $path',
        error,
        trace,
      );
    } on TlsException catch (error, trace) {
      throw ApiException.withInner(
        HttpStatus.badRequest,
        'TLS/SSL communication failed: $method $path',
        error,
        trace,
      );
    } on IOException catch (error, trace) {
      throw ApiException.withInner(
        HttpStatus.badRequest,
        'I/O operation failed: $method $path',
        error,
        trace,
      );
    } on ClientException catch (error, trace) {
      throw ApiException.withInner(
        HttpStatus.badRequest,
        'HTTP connection failed: $method $path',
        error,
        trace,
      );
    } on Exception catch (error, trace) {
      throw ApiException.withInner(
        HttpStatus.badRequest,
        'Exception occurred: $method $path',
        error,
        trace,
      );
    }
  }

  Future<dynamic> deserializeAsync(String value, String targetType, {bool growable = false,}) async =>
    // ignore: deprecated_member_use_from_same_package
    deserialize(value, targetType, growable: growable);

  @Deprecated('Scheduled for removal in OpenAPI Generator 6.x. Use deserializeAsync() instead.')
  dynamic deserialize(String value, String targetType, {bool growable = false,}) {
    // Remove all spaces. Necessary for regular expressions as well.
    targetType = targetType.replaceAll(' ', ''); // ignore: parameter_assignments

    // If the expected target type is String, nothing to do...
    return targetType == 'String'
      ? value
      : fromJson(json.decode(value), targetType, growable: growable);
  }

  // ignore: deprecated_member_use_from_same_package
  Future<String> serializeAsync(Object? value) async => serialize(value);

  @Deprecated('Scheduled for removal in OpenAPI Generator 6.x. Use serializeAsync() instead.')
  String serialize(Object? value) => value == null ? '' : json.encode(value);

  /// Returns a native instance of an OpenAPI class matching the [specified type][targetType].
  static dynamic fromJson(dynamic value, String targetType, {bool growable = false,}) {
    try {
      switch (targetType) {
        case 'String':
          return value is String ? value : value.toString();
        case 'int':
          return value is int ? value : int.parse('$value');
        case 'double':
          return value is double ? value : double.parse('$value');
        case 'bool':
          if (value is bool) {
            return value;
          }
          final valueString = '$value'.toLowerCase();
          return valueString == 'true' || valueString == '1';
        case 'DateTime':
          return value is DateTime ? value : DateTime.tryParse(value);
        case 'AddBillDiscountRequest':
          return AddBillDiscountRequest.fromJson(value);
        case 'AdminPinResult':
          return AdminPinResult.fromJson(value);
        case 'AiSyncCursorDTO':
          return AiSyncCursorDTO.fromJson(value);
        case 'AiSyncOperationDTO':
          return AiSyncOperationDTO.fromJson(value);
        case 'AiSyncSnapshotDTO':
          return AiSyncSnapshotDTO.fromJson(value);
        case 'AiSyncStatusDTO':
          return AiSyncStatusDTO.fromJson(value);
        case 'AnalyticsChannelDTO':
          return AnalyticsChannelDTO.fromJson(value);
        case 'AnalyticsDTO':
          return AnalyticsDTO.fromJson(value);
        case 'AnalyticsHourDTO':
          return AnalyticsHourDTO.fromJson(value);
        case 'AnalyticsProductDTO':
          return AnalyticsProductDTO.fromJson(value);
        case 'AnalyticsViewQueryResponse':
          return AnalyticsViewQueryResponse.fromJson(value);
        case 'AnalyticsViewSpec':
          return AnalyticsViewSpec.fromJson(value);
        case 'AnalyticsWeekdayDTO':
          return AnalyticsWeekdayDTO.fromJson(value);
        case 'BillDetailDTO':
          return BillDetailDTO.fromJson(value);
        case 'BillDiscountDTO':
          return BillDiscountDTO.fromJson(value);
        case 'BillItemDTO':
          return BillItemDTO.fromJson(value);
        case 'BillSummaryDTO':
          return BillSummaryDTO.fromJson(value);
        case 'BulkUpdateProductPricesRequest':
          return BulkUpdateProductPricesRequest.fromJson(value);
        case 'CancelOrderItemRequest':
          return CancelOrderItemRequest.fromJson(value);
        case 'CashMovementDTO':
          return CashMovementDTO.fromJson(value);
        case 'CatalogProductDTO':
          return CatalogProductDTO.fromJson(value);
        case 'CategoryDTO':
          return CategoryDTO.fromJson(value);
        case 'ClaimPrintJobRequest':
          return ClaimPrintJobRequest.fromJson(value);
        case 'ClaimPrintJobResponse':
          return ClaimPrintJobResponse.fromJson(value);
        case 'ClaimedPrintJobDTO':
          return ClaimedPrintJobDTO.fromJson(value);
        case 'CloneProductRequest':
          return CloneProductRequest.fromJson(value);
        case 'CloseShiftRequest':
          return CloseShiftRequest.fromJson(value);
        case 'ClosureDTO':
          return ClosureDTO.fromJson(value);
        case 'CompletePrintJobRequest':
          return CompletePrintJobRequest.fromJson(value);
        case 'CreateCashMovementRequest':
          return CreateCashMovementRequest.fromJson(value);
        case 'CreateCatalogProductRequest':
          return CreateCatalogProductRequest.fromJson(value);
        case 'CreateCategoryRequest':
          return CreateCategoryRequest.fromJson(value);
        case 'CreateMenuRequest':
          return CreateMenuRequest.fromJson(value);
        case 'CreatePrinterRequest':
          return CreatePrinterRequest.fromJson(value);
        case 'CreateRecipeRequest':
          return CreateRecipeRequest.fromJson(value);
        case 'CreateRecipeVersionRequest':
          return CreateRecipeVersionRequest.fromJson(value);
        case 'CreateReservationBlockRequest':
          return CreateReservationBlockRequest.fromJson(value);
        case 'CreateServicePauseRequest':
          return CreateServicePauseRequest.fromJson(value);
        case 'CreateStocktakeRequest':
          return CreateStocktakeRequest.fromJson(value);
        case 'CreateSupplierProductRequest':
          return CreateSupplierProductRequest.fromJson(value);
        case 'CreateTableRequest':
          return CreateTableRequest.fromJson(value);
        case 'CreateUnitConversionRequest':
          return CreateUnitConversionRequest.fromJson(value);
        case 'CreateZoneRequest':
          return CreateZoneRequest.fromJson(value);
        case 'CustomerOrderActionBody':
          return CustomerOrderActionBody.fromJson(value);
        case 'CustomerOrderDTO':
          return CustomerOrderDTO.fromJson(value);
        case 'DashboardDTO':
          return DashboardDTO.fromJson(value);
        case 'DashboardSalesDTO':
          return DashboardSalesDTO.fromJson(value);
        case 'DateOverrideDTO':
          return DateOverrideDTO.fromJson(value);
        case 'ErrorDetail':
          return ErrorDetail.fromJson(value);
        case 'ErrorModel':
          return ErrorModel.fromJson(value);
        case 'EventDTO':
          return EventDTO.fromJson(value);
        case 'FloorDTO':
          return FloorDTO.fromJson(value);
        case 'FloorTableDTO':
          return FloorTableDTO.fromJson(value);
        case 'FloorZoneDTO':
          return FloorZoneDTO.fromJson(value);
        case 'GetCurrentShiftResponse':
          return GetCurrentShiftResponse.fromJson(value);
        case 'GetReceiptPayloadRequest':
          return GetReceiptPayloadRequest.fromJson(value);
        case 'HealthBody':
          return HealthBody.fromJson(value);
        case 'IngredientDTO':
          return IngredientDTO.fromJson(value);
        case 'IngredientInputBody':
          return IngredientInputBody.fromJson(value);
        case 'InventoryPositionDTO':
          return InventoryPositionDTO.fromJson(value);
        case 'Item':
          return Item.fromJson(value);
        case 'Item1':
          return Item1.fromJson(value);
        case 'Item2':
          return Item2.fromJson(value);
        case 'Item3':
          return Item3.fromJson(value);
        case 'Item4':
          return Item4.fromJson(value);
        case 'KdsSnapshotDTO':
          return KdsSnapshotDTO.fromJson(value);
        case 'KdsTicketDTO':
          return KdsTicketDTO.fromJson(value);
        case 'ListEventsResponse':
          return ListEventsResponse.fromJson(value);
        case 'LoginRequest':
          return LoginRequest.fromJson(value);
        case 'LoginResponse':
          return LoginResponse.fromJson(value);
        case 'MembershipDTO':
          return MembershipDTO.fromJson(value);
        case 'MenuDetailDTO':
          return MenuDetailDTO.fromJson(value);
        case 'MergeSessionRequest':
          return MergeSessionRequest.fromJson(value);
        case 'MergedSessionDTO':
          return MergedSessionDTO.fromJson(value);
        case 'ModifierGroupBody':
          return ModifierGroupBody.fromJson(value);
        case 'ModifierGroupDTO':
          return ModifierGroupDTO.fromJson(value);
        case 'ModifierOptionDTO':
          return ModifierOptionDTO.fromJson(value);
        case 'MoveTableRequest':
          return MoveTableRequest.fromJson(value);
        case 'OpenShiftRequest':
          return OpenShiftRequest.fromJson(value);
        case 'OpenTableSessionRequest':
          return OpenTableSessionRequest.fromJson(value);
        case 'OpeningHourDTO':
          return OpeningHourDTO.fromJson(value);
        case 'OpeningPeriodDTO':
          return OpeningPeriodDTO.fromJson(value);
        case 'OpeningPeriodInput':
          return OpeningPeriodInput.fromJson(value);
        case 'OrderBody':
          return OrderBody.fromJson(value);
        case 'OrderDTO':
          return OrderDTO.fromJson(value);
        case 'OrderItemDTO':
          return OrderItemDTO.fromJson(value);
        case 'OrderItemInput':
          return OrderItemInput.fromJson(value);
        case 'OrderModifierDTO':
          return OrderModifierDTO.fromJson(value);
        case 'PaymentAllocationDTO':
          return PaymentAllocationDTO.fromJson(value);
        case 'PaymentDTO':
          return PaymentDTO.fromJson(value);
        case 'PaymentInput':
          return PaymentInput.fromJson(value);
        case 'PickupSlotDTO':
          return PickupSlotDTO.fromJson(value);
        case 'PickupSlotsDTO':
          return PickupSlotsDTO.fromJson(value);
        case 'PriceHistoryDTO':
          return PriceHistoryDTO.fromJson(value);
        case 'PriceObservationInput':
          return PriceObservationInput.fromJson(value);
        case 'PrintJobDTO':
          return PrintJobDTO.fromJson(value);
        case 'PrintReceiptRequest':
          return PrintReceiptRequest.fromJson(value);
        case 'PrintTestPageRequest':
          return PrintTestPageRequest.fromJson(value);
        case 'PrinterDTO':
          return PrinterDTO.fromJson(value);
        case 'ProductBody':
          return ProductBody.fromJson(value);
        case 'ProductDTO':
          return ProductDTO.fromJson(value);
        case 'ProductGroupAssignment':
          return ProductGroupAssignment.fromJson(value);
        case 'ProductModifierGroupDTO':
          return ProductModifierGroupDTO.fromJson(value);
        case 'PublicMenuDTO':
          return PublicMenuDTO.fromJson(value);
        case 'PublicModifierGroupDTO':
          return PublicModifierGroupDTO.fromJson(value);
        case 'PublicModifierOptionDTO':
          return PublicModifierOptionDTO.fromJson(value);
        case 'PublicOrderDTO':
          return PublicOrderDTO.fromJson(value);
        case 'PublicOrderItemDTO':
          return PublicOrderItemDTO.fromJson(value);
        case 'PublicProductDTO':
          return PublicProductDTO.fromJson(value);
        case 'PublicQRBillDTO':
          return PublicQRBillDTO.fromJson(value);
        case 'PublicQRContextDTO':
          return PublicQRContextDTO.fromJson(value);
        case 'PublicQROrderBody':
          return PublicQROrderBody.fromJson(value);
        case 'PublicQRSessionDTO':
          return PublicQRSessionDTO.fromJson(value);
        case 'PublicQRTableDTO':
          return PublicQRTableDTO.fromJson(value);
        case 'PublicReservationBody':
          return PublicReservationBody.fromJson(value);
        case 'PublicRestaurantDTO':
          return PublicRestaurantDTO.fromJson(value);
        case 'PublicTakeawayBody':
          return PublicTakeawayBody.fromJson(value);
        case 'PurchaseCreateInput':
          return PurchaseCreateInput.fromJson(value);
        case 'PurchaseItemDTO':
          return PurchaseItemDTO.fromJson(value);
        case 'PurchaseItemInput':
          return PurchaseItemInput.fromJson(value);
        case 'PurchaseRecordDTO':
          return PurchaseRecordDTO.fromJson(value);
        case 'ReceiptDTO':
          return ReceiptDTO.fromJson(value);
        case 'ReceiptItemDTO':
          return ReceiptItemDTO.fromJson(value);
        case 'ReceiptPayloadDTO':
          return ReceiptPayloadDTO.fromJson(value);
        case 'RecipeConsumptionDTO':
          return RecipeConsumptionDTO.fromJson(value);
        case 'RecipeDTO':
          return RecipeDTO.fromJson(value);
        case 'RecipeItemDTO':
          return RecipeItemDTO.fromJson(value);
        case 'RecipeItemInput':
          return RecipeItemInput.fromJson(value);
        case 'RecipeVersionDTO':
          return RecipeVersionDTO.fromJson(value);
        case 'RefundDTO':
          return RefundDTO.fromJson(value);
        case 'RefundInput':
          return RefundInput.fromJson(value);
        case 'ReorderCategoriesRequest':
          return ReorderCategoriesRequest.fromJson(value);
        case 'ReprintTicketRequest':
          return ReprintTicketRequest.fromJson(value);
        case 'ReservationActionBody':
          return ReservationActionBody.fromJson(value);
        case 'ReservationAvailabilityDTO':
          return ReservationAvailabilityDTO.fromJson(value);
        case 'ReservationAvailabilitySlotDTO':
          return ReservationAvailabilitySlotDTO.fromJson(value);
        case 'ReservationBlockDTO':
          return ReservationBlockDTO.fromJson(value);
        case 'ReservationDTO':
          return ReservationDTO.fromJson(value);
        case 'ReservationTableDTO':
          return ReservationTableDTO.fromJson(value);
        case 'ResolvePrintJobRequest':
          return ResolvePrintJobRequest.fromJson(value);
        case 'RestaurantBody':
          return RestaurantBody.fromJson(value);
        case 'RestaurantDTO':
          return RestaurantDTO.fromJson(value);
        case 'RestaurantDetailDTO':
          return RestaurantDetailDTO.fromJson(value);
        case 'SalesReportDTO':
          return SalesReportDTO.fromJson(value);
        case 'SalesReportDayDTO':
          return SalesReportDayDTO.fromJson(value);
        case 'SalesReportPaymentMethodDTO':
          return SalesReportPaymentMethodDTO.fromJson(value);
        case 'SalesReportRestaurantDTO':
          return SalesReportRestaurantDTO.fromJson(value);
        case 'SalesReportShiftDTO':
          return SalesReportShiftDTO.fromJson(value);
        case 'SalesReportSummaryDTO':
          return SalesReportSummaryDTO.fromJson(value);
        case 'SalesReportVatDTO':
          return SalesReportVatDTO.fromJson(value);
        case 'SaveFloorLayoutRequest':
          return SaveFloorLayoutRequest.fromJson(value);
        case 'SeparateSessionRequest':
          return SeparateSessionRequest.fromJson(value);
        case 'ServicePauseDTO':
          return ServicePauseDTO.fromJson(value);
        case 'SessionDetailDTO':
          return SessionDetailDTO.fromJson(value);
        case 'SetClosureDateRequest':
          return SetClosureDateRequest.fromJson(value);
        case 'SetDateOverrideRequest':
          return SetDateOverrideRequest.fromJson(value);
        case 'SetMenuScheduleRequest':
          return SetMenuScheduleRequest.fromJson(value);
        case 'SetOpeningHoursRequest':
          return SetOpeningHoursRequest.fromJson(value);
        case 'SetOpeningPeriodsRequest':
          return SetOpeningPeriodsRequest.fromJson(value);
        case 'SetOrderItemHeldRequest':
          return SetOrderItemHeldRequest.fromJson(value);
        case 'SetOrderItemStatusRequest':
          return SetOrderItemStatusRequest.fromJson(value);
        case 'SetPrinterEnabledRequest':
          return SetPrinterEnabledRequest.fromJson(value);
        case 'SetProductEnabledRequest':
          return SetProductEnabledRequest.fromJson(value);
        case 'SetProductModifierGroupsRequest':
          return SetProductModifierGroupsRequest.fromJson(value);
        case 'SetProductStockRequest':
          return SetProductStockRequest.fromJson(value);
        case 'SetStaffActiveRequest':
          return SetStaffActiveRequest.fromJson(value);
        case 'SetTableDisabledRequest':
          return SetTableDisabledRequest.fromJson(value);
        case 'SetupBody':
          return SetupBody.fromJson(value);
        case 'SetupOpeningHour':
          return SetupOpeningHour.fromJson(value);
        case 'SetupRestaurantBody':
          return SetupRestaurantBody.fromJson(value);
        case 'SetupStatusResponse':
          return SetupStatusResponse.fromJson(value);
        case 'ShareProductRequest':
          return ShareProductRequest.fromJson(value);
        case 'ShiftDTO':
          return ShiftDTO.fromJson(value);
        case 'ShiftDetailDTO':
          return ShiftDetailDTO.fromJson(value);
        case 'ShiftSummaryDTO':
          return ShiftSummaryDTO.fromJson(value);
        case 'StaffAssignmentDTO':
          return StaffAssignmentDTO.fromJson(value);
        case 'StaffAssignmentInput':
          return StaffAssignmentInput.fromJson(value);
        case 'StaffBody':
          return StaffBody.fromJson(value);
        case 'StaffDTO':
          return StaffDTO.fromJson(value);
        case 'StaffReservationBody':
          return StaffReservationBody.fromJson(value);
        case 'StationSettingDTO':
          return StationSettingDTO.fromJson(value);
        case 'StockMovementDTO':
          return StockMovementDTO.fromJson(value);
        case 'StockMovementInput':
          return StockMovementInput.fromJson(value);
        case 'StocktakeDTO':
          return StocktakeDTO.fromJson(value);
        case 'StocktakeItemDTO':
          return StocktakeItemDTO.fromJson(value);
        case 'SubmitAISyncOperationRequest':
          return SubmitAISyncOperationRequest.fromJson(value);
        case 'SupplierDTO':
          return SupplierDTO.fromJson(value);
        case 'SupplierInputBody':
          return SupplierInputBody.fromJson(value);
        case 'SupplierProductDTO':
          return SupplierProductDTO.fromJson(value);
        case 'TableDTO':
          return TableDTO.fromJson(value);
        case 'TimePeriodInput':
          return TimePeriodInput.fromJson(value);
        case 'TransferSessionRequest':
          return TransferSessionRequest.fromJson(value);
        case 'UnitConversionDTO':
          return UnitConversionDTO.fromJson(value);
        case 'UpdateCategoryRequest':
          return UpdateCategoryRequest.fromJson(value);
        case 'UpdatePrinterRequest':
          return UpdatePrinterRequest.fromJson(value);
        case 'UpdateSessionGuestsRequest':
          return UpdateSessionGuestsRequest.fromJson(value);
        case 'UpdateStationSettingRequest':
          return UpdateStationSettingRequest.fromJson(value);
        case 'UpdateTableRequest':
          return UpdateTableRequest.fromJson(value);
        case 'UpdateZoneRequest':
          return UpdateZoneRequest.fromJson(value);
        case 'UserDTO':
          return UserDTO.fromJson(value);
        case 'VatLineDTO':
          return VatLineDTO.fromJson(value);
        case 'VerifyAdminPinRequest':
          return VerifyAdminPinRequest.fromJson(value);
        case 'WebsitePreviewDTO':
          return WebsitePreviewDTO.fromJson(value);
        case 'ZoneDTO':
          return ZoneDTO.fromJson(value);
        default:
          dynamic match;
          if (value is List && (match = _regList.firstMatch(targetType)?.group(1)) != null) {
            return value
              .map<dynamic>((dynamic v) => fromJson(v, match, growable: growable,))
              .toList(growable: growable);
          }
          if (value is Set && (match = _regSet.firstMatch(targetType)?.group(1)) != null) {
            return value
              .map<dynamic>((dynamic v) => fromJson(v, match, growable: growable,))
              .toSet();
          }
          if (value is Map && (match = _regMap.firstMatch(targetType)?.group(1)) != null) {
            return Map<String, dynamic>.fromIterables(
              value.keys.cast<String>(),
              value.values.map<dynamic>((dynamic v) => fromJson(v, match, growable: growable,)),
            );
          }
      }
    } on Exception catch (error, trace) {
      throw ApiException.withInner(HttpStatus.internalServerError, 'Exception during deserialization.', error, trace,);
    }
    throw ApiException(HttpStatus.internalServerError, 'Could not find a suitable class for deserialization',);
  }
}

/// Primarily intended for use in an isolate.
class DeserializationMessage {
  const DeserializationMessage({
    required this.json,
    required this.targetType,
    this.growable = false,
  });

  /// The JSON value to deserialize.
  final String json;

  /// Target type to deserialize to.
  final String targetType;

  /// Whether to make deserialized lists or maps growable.
  final bool growable;
}

/// Primarily intended for use in an isolate.
Future<dynamic> decodeAsync(DeserializationMessage message) async {
  // Remove all spaces. Necessary for regular expressions as well.
  final targetType = message.targetType.replaceAll(' ', '');

  // If the expected target type is String, nothing to do...
  return targetType == 'String'
    ? message.json
    : json.decode(message.json);
}

/// Primarily intended for use in an isolate.
Future<dynamic> deserializeAsync(DeserializationMessage message) async {
  // Remove all spaces. Necessary for regular expressions as well.
  final targetType = message.targetType.replaceAll(' ', '');

  // If the expected target type is String, nothing to do...
  return targetType == 'String'
    ? message.json
    : ApiClient.fromJson(
        json.decode(message.json),
        targetType,
        growable: message.growable,
      );
}

/// Primarily intended for use in an isolate.
Future<String> serializeAsync(Object? value) async => value == null ? '' : json.encode(value);

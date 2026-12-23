//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;


class ShiftsApi {
  ShiftsApi([ApiClient? apiClient]) : apiClient = apiClient ?? defaultApiClient;

  final ApiClient apiClient;

  /// Close an open cash shift and compute the cash difference
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] shiftId (required):
  ///
  /// * [CloseShiftRequest] closeShiftRequest (required):
  Future<Response> closeShiftWithHttpInfo(String shiftId, CloseShiftRequest closeShiftRequest, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/shifts/{shiftId}/close'
      .replaceAll('{shiftId}', shiftId);

    // ignore: prefer_final_locals
    Object? postBody = closeShiftRequest;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>['application/json'];


    return apiClient.invokeAPI(
      path,
      'POST',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
      abortTrigger: abortTrigger,
    );
  }

  /// Close an open cash shift and compute the cash difference
  ///
  /// Parameters:
  ///
  /// * [String] shiftId (required):
  ///
  /// * [CloseShiftRequest] closeShiftRequest (required):
  Future<ShiftDetailDTO?> closeShift(String shiftId, CloseShiftRequest closeShiftRequest, { Future<void>? abortTrigger, }) async {
    final response = await closeShiftWithHttpInfo(shiftId, closeShiftRequest, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'ShiftDetailDTO',) as ShiftDetailDTO;
    
    }
    return null;
  }

  /// Record a pay-in or pay-out movement on an open shift
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] shiftId (required):
  ///
  /// * [CreateCashMovementRequest] createCashMovementRequest (required):
  Future<Response> createCashMovementWithHttpInfo(String shiftId, CreateCashMovementRequest createCashMovementRequest, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/shifts/{shiftId}/movements'
      .replaceAll('{shiftId}', shiftId);

    // ignore: prefer_final_locals
    Object? postBody = createCashMovementRequest;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>['application/json'];


    return apiClient.invokeAPI(
      path,
      'POST',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
      abortTrigger: abortTrigger,
    );
  }

  /// Record a pay-in or pay-out movement on an open shift
  ///
  /// Parameters:
  ///
  /// * [String] shiftId (required):
  ///
  /// * [CreateCashMovementRequest] createCashMovementRequest (required):
  Future<ShiftDetailDTO?> createCashMovement(String shiftId, CreateCashMovementRequest createCashMovementRequest, { Future<void>? abortTrigger, }) async {
    final response = await createCashMovementWithHttpInfo(shiftId, createCashMovementRequest, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'ShiftDetailDTO',) as ShiftDetailDTO;
    
    }
    return null;
  }

  /// Get the currently open cash shift, if any
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId (required):
  Future<Response> getCurrentShiftWithHttpInfo(String restaurantId, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/restaurants/{restaurantId}/shifts/current'
      .replaceAll('{restaurantId}', restaurantId);

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>[];


    return apiClient.invokeAPI(
      path,
      'GET',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
      abortTrigger: abortTrigger,
    );
  }

  /// Get the currently open cash shift, if any
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId (required):
  Future<GetCurrentShiftResponse?> getCurrentShift(String restaurantId, { Future<void>? abortTrigger, }) async {
    final response = await getCurrentShiftWithHttpInfo(restaurantId, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'GetCurrentShiftResponse',) as GetCurrentShiftResponse;
    
    }
    return null;
  }

  /// Get a cash shift with movements, payments and reconciliation totals
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] shiftId (required):
  Future<Response> getShiftWithHttpInfo(String shiftId, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/shifts/{shiftId}'
      .replaceAll('{shiftId}', shiftId);

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>[];


    return apiClient.invokeAPI(
      path,
      'GET',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
      abortTrigger: abortTrigger,
    );
  }

  /// Get a cash shift with movements, payments and reconciliation totals
  ///
  /// Parameters:
  ///
  /// * [String] shiftId (required):
  Future<ShiftDetailDTO?> getShift(String shiftId, { Future<void>? abortTrigger, }) async {
    final response = await getShiftWithHttpInfo(shiftId, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'ShiftDetailDTO',) as ShiftDetailDTO;
    
    }
    return null;
  }

  /// List cash shifts with reconciliation summaries
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId (required):
  Future<Response> listShiftsWithHttpInfo(String restaurantId, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/restaurants/{restaurantId}/shifts'
      .replaceAll('{restaurantId}', restaurantId);

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>[];


    return apiClient.invokeAPI(
      path,
      'GET',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
      abortTrigger: abortTrigger,
    );
  }

  /// List cash shifts with reconciliation summaries
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId (required):
  Future<List<ShiftDTO>?> listShifts(String restaurantId, { Future<void>? abortTrigger, }) async {
    final response = await listShiftsWithHttpInfo(restaurantId, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      final responseBody = await _decodeBodyBytes(response);
      return (await apiClient.deserializeAsync(responseBody, 'List<ShiftDTO>') as List)
        .cast<ShiftDTO>()
        .toList(growable: false);

    }
    return null;
  }

  /// Open a cash shift with an opening float
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId (required):
  ///
  /// * [OpenShiftRequest] openShiftRequest (required):
  Future<Response> openShiftWithHttpInfo(String restaurantId, OpenShiftRequest openShiftRequest, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/restaurants/{restaurantId}/shifts'
      .replaceAll('{restaurantId}', restaurantId);

    // ignore: prefer_final_locals
    Object? postBody = openShiftRequest;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>['application/json'];


    return apiClient.invokeAPI(
      path,
      'POST',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
      abortTrigger: abortTrigger,
    );
  }

  /// Open a cash shift with an opening float
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId (required):
  ///
  /// * [OpenShiftRequest] openShiftRequest (required):
  Future<ShiftDetailDTO?> openShift(String restaurantId, OpenShiftRequest openShiftRequest, { Future<void>? abortTrigger, }) async {
    final response = await openShiftWithHttpInfo(restaurantId, openShiftRequest, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'ShiftDetailDTO',) as ShiftDetailDTO;
    
    }
    return null;
  }
}

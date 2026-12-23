//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;


class KdsApi {
  KdsApi([ApiClient? apiClient]) : apiClient = apiClient ?? defaultApiClient;

  final ApiClient apiClient;

  /// Acknowledge a KDS ticket
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] ticketId (required):
  Future<Response> acknowledgeTicketWithHttpInfo(String ticketId, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/kds/tickets/{ticketId}/acknowledge'
      .replaceAll('{ticketId}', ticketId);

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>[];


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

  /// Acknowledge a KDS ticket
  ///
  /// Parameters:
  ///
  /// * [String] ticketId (required):
  Future<KdsTicketDTO?> acknowledgeTicket(String ticketId, { Future<void>? abortTrigger, }) async {
    final response = await acknowledgeTicketWithHttpInfo(ticketId, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'KdsTicketDTO',) as KdsTicketDTO;
    
    }
    return null;
  }

  /// Complete a ready ticket
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] ticketId (required):
  Future<Response> completeTicketWithHttpInfo(String ticketId, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/kds/tickets/{ticketId}/complete'
      .replaceAll('{ticketId}', ticketId);

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>[];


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

  /// Complete a ready ticket
  ///
  /// Parameters:
  ///
  /// * [String] ticketId (required):
  Future<KdsTicketDTO?> completeTicket(String ticketId, { Future<void>? abortTrigger, }) async {
    final response = await completeTicketWithHttpInfo(ticketId, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'KdsTicketDTO',) as KdsTicketDTO;
    
    }
    return null;
  }

  /// Full KDS state (tickets, items, modifiers) for a station
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId (required):
  ///
  /// * [String] station:
  Future<Response> getKdsSnapshotWithHttpInfo(String restaurantId, { String? station, Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/restaurants/{restaurantId}/kds'
      .replaceAll('{restaurantId}', restaurantId);

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    if (station != null) {
      queryParams.addAll(_queryParams('', 'station', station));
    }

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

  /// Full KDS state (tickets, items, modifiers) for a station
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId (required):
  ///
  /// * [String] station:
  Future<KdsSnapshotDTO?> getKdsSnapshot(String restaurantId, { String? station, Future<void>? abortTrigger, }) async {
    final response = await getKdsSnapshotWithHttpInfo(restaurantId, station: station, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'KdsSnapshotDTO',) as KdsSnapshotDTO;
    
    }
    return null;
  }

  /// Hold a ticket (course hold)
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] ticketId (required):
  Future<Response> holdTicketWithHttpInfo(String ticketId, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/kds/tickets/{ticketId}/hold'
      .replaceAll('{ticketId}', ticketId);

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>[];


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

  /// Hold a ticket (course hold)
  ///
  /// Parameters:
  ///
  /// * [String] ticketId (required):
  Future<KdsTicketDTO?> holdTicket(String ticketId, { Future<void>? abortTrigger, }) async {
    final response = await holdTicketWithHttpInfo(ticketId, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'KdsTicketDTO',) as KdsTicketDTO;
    
    }
    return null;
  }

  /// Mark an entire ticket ready
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] ticketId (required):
  Future<Response> readyTicketWithHttpInfo(String ticketId, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/kds/tickets/{ticketId}/ready'
      .replaceAll('{ticketId}', ticketId);

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>[];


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

  /// Mark an entire ticket ready
  ///
  /// Parameters:
  ///
  /// * [String] ticketId (required):
  Future<KdsTicketDTO?> readyTicket(String ticketId, { Future<void>? abortTrigger, }) async {
    final response = await readyTicketWithHttpInfo(ticketId, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'KdsTicketDTO',) as KdsTicketDTO;
    
    }
    return null;
  }

  /// Recall a recently completed ticket
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] ticketId (required):
  Future<Response> recallTicketWithHttpInfo(String ticketId, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/kds/tickets/{ticketId}/recall'
      .replaceAll('{ticketId}', ticketId);

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>[];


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

  /// Recall a recently completed ticket
  ///
  /// Parameters:
  ///
  /// * [String] ticketId (required):
  Future<KdsTicketDTO?> recallTicket(String ticketId, { Future<void>? abortTrigger, }) async {
    final response = await recallTicketWithHttpInfo(ticketId, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'KdsTicketDTO',) as KdsTicketDTO;
    
    }
    return null;
  }

  /// Release a held ticket
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] ticketId (required):
  Future<Response> releaseTicketWithHttpInfo(String ticketId, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/kds/tickets/{ticketId}/release'
      .replaceAll('{ticketId}', ticketId);

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>[];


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

  /// Release a held ticket
  ///
  /// Parameters:
  ///
  /// * [String] ticketId (required):
  Future<KdsTicketDTO?> releaseTicket(String ticketId, { Future<void>? abortTrigger, }) async {
    final response = await releaseTicketWithHttpInfo(ticketId, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'KdsTicketDTO',) as KdsTicketDTO;
    
    }
    return null;
  }

  /// Hold or release an individual KDS item (course hold)
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] itemId (required):
  ///
  /// * [SetOrderItemHeldRequest] setOrderItemHeldRequest (required):
  Future<Response> setOrderItemHeldWithHttpInfo(String itemId, SetOrderItemHeldRequest setOrderItemHeldRequest, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/order-items/{itemId}/hold'
      .replaceAll('{itemId}', itemId);

    // ignore: prefer_final_locals
    Object? postBody = setOrderItemHeldRequest;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>['application/json'];


    return apiClient.invokeAPI(
      path,
      'PUT',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
      abortTrigger: abortTrigger,
    );
  }

  /// Hold or release an individual KDS item (course hold)
  ///
  /// Parameters:
  ///
  /// * [String] itemId (required):
  ///
  /// * [SetOrderItemHeldRequest] setOrderItemHeldRequest (required):
  Future<OrderItemDTO?> setOrderItemHeld(String itemId, SetOrderItemHeldRequest setOrderItemHeldRequest, { Future<void>? abortTrigger, }) async {
    final response = await setOrderItemHeldWithHttpInfo(itemId, setOrderItemHeldRequest, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'OrderItemDTO',) as OrderItemDTO;
    
    }
    return null;
  }

  /// Mark an individual KDS item preparing or ready
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] itemId (required):
  ///
  /// * [SetOrderItemStatusRequest] setOrderItemStatusRequest (required):
  Future<Response> setOrderItemStatusWithHttpInfo(String itemId, SetOrderItemStatusRequest setOrderItemStatusRequest, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/order-items/{itemId}/status'
      .replaceAll('{itemId}', itemId);

    // ignore: prefer_final_locals
    Object? postBody = setOrderItemStatusRequest;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>['application/json'];


    return apiClient.invokeAPI(
      path,
      'PUT',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
      abortTrigger: abortTrigger,
    );
  }

  /// Mark an individual KDS item preparing or ready
  ///
  /// Parameters:
  ///
  /// * [String] itemId (required):
  ///
  /// * [SetOrderItemStatusRequest] setOrderItemStatusRequest (required):
  Future<OrderItemDTO?> setOrderItemStatus(String itemId, SetOrderItemStatusRequest setOrderItemStatusRequest, { Future<void>? abortTrigger, }) async {
    final response = await setOrderItemStatusWithHttpInfo(itemId, setOrderItemStatusRequest, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'OrderItemDTO',) as OrderItemDTO;
    
    }
    return null;
  }

  /// Start preparing a KDS ticket
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] ticketId (required):
  Future<Response> startTicketWithHttpInfo(String ticketId, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/kds/tickets/{ticketId}/start'
      .replaceAll('{ticketId}', ticketId);

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>[];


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

  /// Start preparing a KDS ticket
  ///
  /// Parameters:
  ///
  /// * [String] ticketId (required):
  Future<KdsTicketDTO?> startTicket(String ticketId, { Future<void>? abortTrigger, }) async {
    final response = await startTicketWithHttpInfo(ticketId, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'KdsTicketDTO',) as KdsTicketDTO;
    
    }
    return null;
  }
}

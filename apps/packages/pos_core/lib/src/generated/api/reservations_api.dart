//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;


class ReservationsApi {
  ReservationsApi([ApiClient? apiClient]) : apiClient = apiClient ?? defaultApiClient;

  final ApiClient apiClient;

  /// Cancel a reservation
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] reservationId (required):
  ///
  /// * [ReservationActionBody] reservationActionBody (required):
  Future<Response> cancelReservationWithHttpInfo(String reservationId, ReservationActionBody reservationActionBody, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/reservations/{reservationId}/cancel'
      .replaceAll('{reservationId}', reservationId);

    // ignore: prefer_final_locals
    Object? postBody = reservationActionBody;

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

  /// Cancel a reservation
  ///
  /// Parameters:
  ///
  /// * [String] reservationId (required):
  ///
  /// * [ReservationActionBody] reservationActionBody (required):
  Future<ReservationDTO?> cancelReservation(String reservationId, ReservationActionBody reservationActionBody, { Future<void>? abortTrigger, }) async {
    final response = await cancelReservationWithHttpInfo(reservationId, reservationActionBody, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'ReservationDTO',) as ReservationDTO;
    
    }
    return null;
  }

  /// Mark a seated reservation as completed
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] reservationId (required):
  Future<Response> completeReservationWithHttpInfo(String reservationId, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/reservations/{reservationId}/complete'
      .replaceAll('{reservationId}', reservationId);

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

  /// Mark a seated reservation as completed
  ///
  /// Parameters:
  ///
  /// * [String] reservationId (required):
  Future<ReservationDTO?> completeReservation(String reservationId, { Future<void>? abortTrigger, }) async {
    final response = await completeReservationWithHttpInfo(reservationId, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'ReservationDTO',) as ReservationDTO;
    
    }
    return null;
  }

  /// Confirm a pending reservation
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] reservationId (required):
  Future<Response> confirmReservationWithHttpInfo(String reservationId, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/reservations/{reservationId}/confirm'
      .replaceAll('{reservationId}', reservationId);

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

  /// Confirm a pending reservation
  ///
  /// Parameters:
  ///
  /// * [String] reservationId (required):
  Future<ReservationDTO?> confirmReservation(String reservationId, { Future<void>? abortTrigger, }) async {
    final response = await confirmReservationWithHttpInfo(reservationId, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'ReservationDTO',) as ReservationDTO;
    
    }
    return null;
  }

  /// Create a manual phone/walk-in reservation
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId (required):
  ///
  /// * [StaffReservationBody] staffReservationBody (required):
  Future<Response> createReservationWithHttpInfo(String restaurantId, StaffReservationBody staffReservationBody, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/restaurants/{restaurantId}/reservations'
      .replaceAll('{restaurantId}', restaurantId);

    // ignore: prefer_final_locals
    Object? postBody = staffReservationBody;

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

  /// Create a manual phone/walk-in reservation
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId (required):
  ///
  /// * [StaffReservationBody] staffReservationBody (required):
  Future<ReservationDTO?> createReservation(String restaurantId, StaffReservationBody staffReservationBody, { Future<void>? abortTrigger, }) async {
    final response = await createReservationWithHttpInfo(restaurantId, staffReservationBody, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'ReservationDTO',) as ReservationDTO;
    
    }
    return null;
  }

  /// Block tables or the whole restaurant for reservations
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId (required):
  ///
  /// * [CreateReservationBlockRequest] createReservationBlockRequest (required):
  Future<Response> createReservationBlockWithHttpInfo(String restaurantId, CreateReservationBlockRequest createReservationBlockRequest, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/restaurants/{restaurantId}/reservation-blocks'
      .replaceAll('{restaurantId}', restaurantId);

    // ignore: prefer_final_locals
    Object? postBody = createReservationBlockRequest;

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

  /// Block tables or the whole restaurant for reservations
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId (required):
  ///
  /// * [CreateReservationBlockRequest] createReservationBlockRequest (required):
  Future<ReservationBlockDTO?> createReservationBlock(String restaurantId, CreateReservationBlockRequest createReservationBlockRequest, { Future<void>? abortTrigger, }) async {
    final response = await createReservationBlockWithHttpInfo(restaurantId, createReservationBlockRequest, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'ReservationBlockDTO',) as ReservationBlockDTO;
    
    }
    return null;
  }

  /// Remove a table/restaurant block period
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] blockId (required):
  Future<Response> deleteReservationBlockWithHttpInfo(String blockId, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/reservation-blocks/{blockId}'
      .replaceAll('{blockId}', blockId);

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>[];


    return apiClient.invokeAPI(
      path,
      'DELETE',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
      abortTrigger: abortTrigger,
    );
  }

  /// Remove a table/restaurant block period
  ///
  /// Parameters:
  ///
  /// * [String] blockId (required):
  Future<void> deleteReservationBlock(String blockId, { Future<void>? abortTrigger, }) async {
    final response = await deleteReservationBlockWithHttpInfo(blockId, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
  }

  /// Get a reservation
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] reservationId (required):
  Future<Response> getReservationWithHttpInfo(String reservationId, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/reservations/{reservationId}'
      .replaceAll('{reservationId}', reservationId);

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

  /// Get a reservation
  ///
  /// Parameters:
  ///
  /// * [String] reservationId (required):
  Future<ReservationDTO?> getReservation(String reservationId, { Future<void>? abortTrigger, }) async {
    final response = await getReservationWithHttpInfo(reservationId, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'ReservationDTO',) as ReservationDTO;
    
    }
    return null;
  }

  /// List table/restaurant block periods
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId (required):
  ///
  /// * [String] from:
  ///
  /// * [String] to:
  Future<Response> listReservationBlocksWithHttpInfo(String restaurantId, { String? from, String? to, Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/restaurants/{restaurantId}/reservation-blocks'
      .replaceAll('{restaurantId}', restaurantId);

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    if (from != null) {
      queryParams.addAll(_queryParams('', 'from', from));
    }
    if (to != null) {
      queryParams.addAll(_queryParams('', 'to', to));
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

  /// List table/restaurant block periods
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId (required):
  ///
  /// * [String] from:
  ///
  /// * [String] to:
  Future<List<ReservationBlockDTO>?> listReservationBlocks(String restaurantId, { String? from, String? to, Future<void>? abortTrigger, }) async {
    final response = await listReservationBlocksWithHttpInfo(restaurantId, from: from, to: to, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      final responseBody = await _decodeBodyBytes(response);
      return (await apiClient.deserializeAsync(responseBody, 'List<ReservationBlockDTO>') as List)
        .cast<ReservationBlockDTO>()
        .toList(growable: false);

    }
    return null;
  }

  /// List, search and filter reservations in a local date range
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId (required):
  ///
  /// * [String] from:
  ///
  /// * [String] to:
  ///
  /// * [String] status:
  ///
  /// * [String] search:
  Future<Response> listReservationsWithHttpInfo(String restaurantId, { String? from, String? to, String? status, String? search, Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/restaurants/{restaurantId}/reservations'
      .replaceAll('{restaurantId}', restaurantId);

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    if (from != null) {
      queryParams.addAll(_queryParams('', 'from', from));
    }
    if (to != null) {
      queryParams.addAll(_queryParams('', 'to', to));
    }
    if (status != null) {
      queryParams.addAll(_queryParams('', 'status', status));
    }
    if (search != null) {
      queryParams.addAll(_queryParams('', 'search', search));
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

  /// List, search and filter reservations in a local date range
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId (required):
  ///
  /// * [String] from:
  ///
  /// * [String] to:
  ///
  /// * [String] status:
  ///
  /// * [String] search:
  Future<List<ReservationDTO>?> listReservations(String restaurantId, { String? from, String? to, String? status, String? search, Future<void>? abortTrigger, }) async {
    final response = await listReservationsWithHttpInfo(restaurantId, from: from, to: to, status: status, search: search, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      final responseBody = await _decodeBodyBytes(response);
      return (await apiClient.deserializeAsync(responseBody, 'List<ReservationDTO>') as List)
        .cast<ReservationDTO>()
        .toList(growable: false);

    }
    return null;
  }

  /// Mark a reservation as no-show
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] reservationId (required):
  Future<Response> noShowReservationWithHttpInfo(String reservationId, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/reservations/{reservationId}/no-show'
      .replaceAll('{reservationId}', reservationId);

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

  /// Mark a reservation as no-show
  ///
  /// Parameters:
  ///
  /// * [String] reservationId (required):
  Future<ReservationDTO?> noShowReservation(String reservationId, { Future<void>? abortTrigger, }) async {
    final response = await noShowReservationWithHttpInfo(reservationId, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'ReservationDTO',) as ReservationDTO;
    
    }
    return null;
  }

  /// Seat a reservation and open its table session
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] reservationId (required):
  ///
  /// * [ReservationActionBody] reservationActionBody (required):
  Future<Response> seatReservationWithHttpInfo(String reservationId, ReservationActionBody reservationActionBody, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/reservations/{reservationId}/seat'
      .replaceAll('{reservationId}', reservationId);

    // ignore: prefer_final_locals
    Object? postBody = reservationActionBody;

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

  /// Seat a reservation and open its table session
  ///
  /// Parameters:
  ///
  /// * [String] reservationId (required):
  ///
  /// * [ReservationActionBody] reservationActionBody (required):
  Future<ReservationDTO?> seatReservation(String reservationId, ReservationActionBody reservationActionBody, { Future<void>? abortTrigger, }) async {
    final response = await seatReservationWithHttpInfo(reservationId, reservationActionBody, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'ReservationDTO',) as ReservationDTO;
    
    }
    return null;
  }

  /// Edit reservation details, party size, time or table assignment
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] reservationId (required):
  ///
  /// * [StaffReservationBody] staffReservationBody (required):
  Future<Response> updateReservationWithHttpInfo(String reservationId, StaffReservationBody staffReservationBody, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/reservations/{reservationId}'
      .replaceAll('{reservationId}', reservationId);

    // ignore: prefer_final_locals
    Object? postBody = staffReservationBody;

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

  /// Edit reservation details, party size, time or table assignment
  ///
  /// Parameters:
  ///
  /// * [String] reservationId (required):
  ///
  /// * [StaffReservationBody] staffReservationBody (required):
  Future<ReservationDTO?> updateReservation(String reservationId, StaffReservationBody staffReservationBody, { Future<void>? abortTrigger, }) async {
    final response = await updateReservationWithHttpInfo(reservationId, staffReservationBody, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'ReservationDTO',) as ReservationDTO;
    
    }
    return null;
  }
}

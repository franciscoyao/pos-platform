//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;


class TablesApi {
  TablesApi([ApiClient? apiClient]) : apiClient = apiClient ?? defaultApiClient;

  final ApiClient apiClient;

  /// Archive an empty dining zone
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] zoneId (required):
  Future<Response> archiveZoneWithHttpInfo(String zoneId, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/zones/{zoneId}'
      .replaceAll('{zoneId}', zoneId);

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

  /// Archive an empty dining zone
  ///
  /// Parameters:
  ///
  /// * [String] zoneId (required):
  Future<void> archiveZone(String zoneId, { Future<void>? abortTrigger, }) async {
    final response = await archiveZoneWithHttpInfo(zoneId, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
  }

  /// Create a dining table with a unique QR token
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] zoneId (required):
  ///
  /// * [CreateTableRequest] createTableRequest (required):
  Future<Response> createTableWithHttpInfo(String zoneId, CreateTableRequest createTableRequest, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/zones/{zoneId}/tables'
      .replaceAll('{zoneId}', zoneId);

    // ignore: prefer_final_locals
    Object? postBody = createTableRequest;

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

  /// Create a dining table with a unique QR token
  ///
  /// Parameters:
  ///
  /// * [String] zoneId (required):
  ///
  /// * [CreateTableRequest] createTableRequest (required):
  Future<TableDTO?> createTable(String zoneId, CreateTableRequest createTableRequest, { Future<void>? abortTrigger, }) async {
    final response = await createTableWithHttpInfo(zoneId, createTableRequest, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'TableDTO',) as TableDTO;
    
    }
    return null;
  }

  /// Create a dining zone
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId (required):
  ///
  /// * [CreateZoneRequest] createZoneRequest (required):
  Future<Response> createZoneWithHttpInfo(String restaurantId, CreateZoneRequest createZoneRequest, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/restaurants/{restaurantId}/zones'
      .replaceAll('{restaurantId}', restaurantId);

    // ignore: prefer_final_locals
    Object? postBody = createZoneRequest;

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

  /// Create a dining zone
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId (required):
  ///
  /// * [CreateZoneRequest] createZoneRequest (required):
  Future<ZoneDTO?> createZone(String restaurantId, CreateZoneRequest createZoneRequest, { Future<void>? abortTrigger, }) async {
    final response = await createZoneWithHttpInfo(restaurantId, createZoneRequest, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'ZoneDTO',) as ZoneDTO;
    
    }
    return null;
  }

  /// Delete a table that has no history
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] tableId (required):
  Future<Response> deleteTableWithHttpInfo(String tableId, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/tables/{tableId}'
      .replaceAll('{tableId}', tableId);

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

  /// Delete a table that has no history
  ///
  /// Parameters:
  ///
  /// * [String] tableId (required):
  Future<void> deleteTable(String tableId, { Future<void>? abortTrigger, }) async {
    final response = await deleteTableWithHttpInfo(tableId, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
  }

  /// Dining zones and tables with live table session status
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId (required):
  Future<Response> getFloorWithHttpInfo(String restaurantId, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/restaurants/{restaurantId}/floor'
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

  /// Dining zones and tables with live table session status
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId (required):
  Future<FloorDTO?> getFloor(String restaurantId, { Future<void>? abortTrigger, }) async {
    final response = await getFloorWithHttpInfo(restaurantId, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'FloorDTO',) as FloorDTO;
    
    }
    return null;
  }

  /// Get a table session with rounds and current bill
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] sessionId (required):
  Future<Response> getSessionWithHttpInfo(String sessionId, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/sessions/{sessionId}'
      .replaceAll('{sessionId}', sessionId);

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

  /// Get a table session with rounds and current bill
  ///
  /// Parameters:
  ///
  /// * [String] sessionId (required):
  Future<SessionDetailDTO?> getSession(String sessionId, { Future<void>? abortTrigger, }) async {
    final response = await getSessionWithHttpInfo(sessionId, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'SessionDetailDTO',) as SessionDetailDTO;
    
    }
    return null;
  }

  /// List dining zones with their tables
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId (required):
  Future<Response> listZonesWithHttpInfo(String restaurantId, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/restaurants/{restaurantId}/zones'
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

  /// List dining zones with their tables
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId (required):
  Future<List<ZoneDTO>?> listZones(String restaurantId, { Future<void>? abortTrigger, }) async {
    final response = await listZonesWithHttpInfo(restaurantId, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      final responseBody = await _decodeBodyBytes(response);
      return (await apiClient.deserializeAsync(responseBody, 'List<ZoneDTO>') as List)
        .cast<ZoneDTO>()
        .toList(growable: false);

    }
    return null;
  }

  /// Merge another open session into this one without modifying existing orders
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] sessionId (required):
  ///
  /// * [MergeSessionRequest] mergeSessionRequest (required):
  Future<Response> mergeSessionWithHttpInfo(String sessionId, MergeSessionRequest mergeSessionRequest, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/sessions/{sessionId}/merge'
      .replaceAll('{sessionId}', sessionId);

    // ignore: prefer_final_locals
    Object? postBody = mergeSessionRequest;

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

  /// Merge another open session into this one without modifying existing orders
  ///
  /// Parameters:
  ///
  /// * [String] sessionId (required):
  ///
  /// * [MergeSessionRequest] mergeSessionRequest (required):
  Future<SessionDetailDTO?> mergeSession(String sessionId, MergeSessionRequest mergeSessionRequest, { Future<void>? abortTrigger, }) async {
    final response = await mergeSessionWithHttpInfo(sessionId, mergeSessionRequest, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'SessionDetailDTO',) as SessionDetailDTO;
    
    }
    return null;
  }

  /// Move a table on the floor plan
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] tableId (required):
  ///
  /// * [MoveTableRequest] moveTableRequest (required):
  Future<Response> moveTableWithHttpInfo(String tableId, MoveTableRequest moveTableRequest, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/tables/{tableId}/position'
      .replaceAll('{tableId}', tableId);

    // ignore: prefer_final_locals
    Object? postBody = moveTableRequest;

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

  /// Move a table on the floor plan
  ///
  /// Parameters:
  ///
  /// * [String] tableId (required):
  ///
  /// * [MoveTableRequest] moveTableRequest (required):
  Future<TableDTO?> moveTable(String tableId, MoveTableRequest moveTableRequest, { Future<void>? abortTrigger, }) async {
    final response = await moveTableWithHttpInfo(tableId, moveTableRequest, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'TableDTO',) as TableDTO;
    
    }
    return null;
  }

  /// Open a table session
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] tableId (required):
  ///
  /// * [OpenTableSessionRequest] openTableSessionRequest (required):
  Future<Response> openTableSessionWithHttpInfo(String tableId, OpenTableSessionRequest openTableSessionRequest, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/tables/{tableId}/session'
      .replaceAll('{tableId}', tableId);

    // ignore: prefer_final_locals
    Object? postBody = openTableSessionRequest;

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

  /// Open a table session
  ///
  /// Parameters:
  ///
  /// * [String] tableId (required):
  ///
  /// * [OpenTableSessionRequest] openTableSessionRequest (required):
  Future<SessionDetailDTO?> openTableSession(String tableId, OpenTableSessionRequest openTableSessionRequest, { Future<void>? abortTrigger, }) async {
    final response = await openTableSessionWithHttpInfo(tableId, openTableSessionRequest, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'SessionDetailDTO',) as SessionDetailDTO;
    
    }
    return null;
  }

  /// Mark a table session as bill requested
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] sessionId (required):
  Future<Response> requestBillWithHttpInfo(String sessionId, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/sessions/{sessionId}/request-bill'
      .replaceAll('{sessionId}', sessionId);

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

  /// Mark a table session as bill requested
  ///
  /// Parameters:
  ///
  /// * [String] sessionId (required):
  Future<SessionDetailDTO?> requestBill(String sessionId, { Future<void>? abortTrigger, }) async {
    final response = await requestBillWithHttpInfo(sessionId, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'SessionDetailDTO',) as SessionDetailDTO;
    
    }
    return null;
  }

  /// Persist table positions on the floor plan
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId (required):
  ///
  /// * [SaveFloorLayoutRequest] saveFloorLayoutRequest (required):
  Future<Response> saveFloorLayoutWithHttpInfo(String restaurantId, SaveFloorLayoutRequest saveFloorLayoutRequest, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/restaurants/{restaurantId}/layout'
      .replaceAll('{restaurantId}', restaurantId);

    // ignore: prefer_final_locals
    Object? postBody = saveFloorLayoutRequest;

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

  /// Persist table positions on the floor plan
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId (required):
  ///
  /// * [SaveFloorLayoutRequest] saveFloorLayoutRequest (required):
  Future<List<ZoneDTO>?> saveFloorLayout(String restaurantId, SaveFloorLayoutRequest saveFloorLayoutRequest, { Future<void>? abortTrigger, }) async {
    final response = await saveFloorLayoutWithHttpInfo(restaurantId, saveFloorLayoutRequest, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      final responseBody = await _decodeBodyBytes(response);
      return (await apiClient.deserializeAsync(responseBody, 'List<ZoneDTO>') as List)
        .cast<ZoneDTO>()
        .toList(growable: false);

    }
    return null;
  }

  /// Separate a merged table back into its own session, moving selected bill items without modifying existing orders
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] sessionId (required):
  ///
  /// * [SeparateSessionRequest] separateSessionRequest (required):
  Future<Response> separateSessionWithHttpInfo(String sessionId, SeparateSessionRequest separateSessionRequest, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/sessions/{sessionId}/separate'
      .replaceAll('{sessionId}', sessionId);

    // ignore: prefer_final_locals
    Object? postBody = separateSessionRequest;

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

  /// Separate a merged table back into its own session, moving selected bill items without modifying existing orders
  ///
  /// Parameters:
  ///
  /// * [String] sessionId (required):
  ///
  /// * [SeparateSessionRequest] separateSessionRequest (required):
  Future<SessionDetailDTO?> separateSession(String sessionId, SeparateSessionRequest separateSessionRequest, { Future<void>? abortTrigger, }) async {
    final response = await separateSessionWithHttpInfo(sessionId, separateSessionRequest, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'SessionDetailDTO',) as SessionDetailDTO;
    
    }
    return null;
  }

  /// Enable or disable a table
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] tableId (required):
  ///
  /// * [SetTableDisabledRequest] setTableDisabledRequest (required):
  Future<Response> setTableDisabledWithHttpInfo(String tableId, SetTableDisabledRequest setTableDisabledRequest, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/tables/{tableId}/disabled'
      .replaceAll('{tableId}', tableId);

    // ignore: prefer_final_locals
    Object? postBody = setTableDisabledRequest;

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

  /// Enable or disable a table
  ///
  /// Parameters:
  ///
  /// * [String] tableId (required):
  ///
  /// * [SetTableDisabledRequest] setTableDisabledRequest (required):
  Future<TableDTO?> setTableDisabled(String tableId, SetTableDisabledRequest setTableDisabledRequest, { Future<void>? abortTrigger, }) async {
    final response = await setTableDisabledWithHttpInfo(tableId, setTableDisabledRequest, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'TableDTO',) as TableDTO;
    
    }
    return null;
  }

  /// Transfer an open session to another table
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] sessionId (required):
  ///
  /// * [TransferSessionRequest] transferSessionRequest (required):
  Future<Response> transferSessionWithHttpInfo(String sessionId, TransferSessionRequest transferSessionRequest, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/sessions/{sessionId}/transfer'
      .replaceAll('{sessionId}', sessionId);

    // ignore: prefer_final_locals
    Object? postBody = transferSessionRequest;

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

  /// Transfer an open session to another table
  ///
  /// Parameters:
  ///
  /// * [String] sessionId (required):
  ///
  /// * [TransferSessionRequest] transferSessionRequest (required):
  Future<SessionDetailDTO?> transferSession(String sessionId, TransferSessionRequest transferSessionRequest, { Future<void>? abortTrigger, }) async {
    final response = await transferSessionWithHttpInfo(sessionId, transferSessionRequest, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'SessionDetailDTO',) as SessionDetailDTO;
    
    }
    return null;
  }

  /// Update the guest count of an open session
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] sessionId (required):
  ///
  /// * [UpdateSessionGuestsRequest] updateSessionGuestsRequest (required):
  Future<Response> updateSessionGuestsWithHttpInfo(String sessionId, UpdateSessionGuestsRequest updateSessionGuestsRequest, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/sessions/{sessionId}/guests'
      .replaceAll('{sessionId}', sessionId);

    // ignore: prefer_final_locals
    Object? postBody = updateSessionGuestsRequest;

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

  /// Update the guest count of an open session
  ///
  /// Parameters:
  ///
  /// * [String] sessionId (required):
  ///
  /// * [UpdateSessionGuestsRequest] updateSessionGuestsRequest (required):
  Future<SessionDetailDTO?> updateSessionGuests(String sessionId, UpdateSessionGuestsRequest updateSessionGuestsRequest, { Future<void>? abortTrigger, }) async {
    final response = await updateSessionGuestsWithHttpInfo(sessionId, updateSessionGuestsRequest, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'SessionDetailDTO',) as SessionDetailDTO;
    
    }
    return null;
  }

  /// Edit a table label, capacity, size or zone
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] tableId (required):
  ///
  /// * [UpdateTableRequest] updateTableRequest (required):
  Future<Response> updateTableWithHttpInfo(String tableId, UpdateTableRequest updateTableRequest, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/tables/{tableId}'
      .replaceAll('{tableId}', tableId);

    // ignore: prefer_final_locals
    Object? postBody = updateTableRequest;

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

  /// Edit a table label, capacity, size or zone
  ///
  /// Parameters:
  ///
  /// * [String] tableId (required):
  ///
  /// * [UpdateTableRequest] updateTableRequest (required):
  Future<TableDTO?> updateTable(String tableId, UpdateTableRequest updateTableRequest, { Future<void>? abortTrigger, }) async {
    final response = await updateTableWithHttpInfo(tableId, updateTableRequest, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'TableDTO',) as TableDTO;
    
    }
    return null;
  }

  /// Rename a dining zone
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] zoneId (required):
  ///
  /// * [UpdateZoneRequest] updateZoneRequest (required):
  Future<Response> updateZoneWithHttpInfo(String zoneId, UpdateZoneRequest updateZoneRequest, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/zones/{zoneId}'
      .replaceAll('{zoneId}', zoneId);

    // ignore: prefer_final_locals
    Object? postBody = updateZoneRequest;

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

  /// Rename a dining zone
  ///
  /// Parameters:
  ///
  /// * [String] zoneId (required):
  ///
  /// * [UpdateZoneRequest] updateZoneRequest (required):
  Future<ZoneDTO?> updateZone(String zoneId, UpdateZoneRequest updateZoneRequest, { Future<void>? abortTrigger, }) async {
    final response = await updateZoneWithHttpInfo(zoneId, updateZoneRequest, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'ZoneDTO',) as ZoneDTO;
    
    }
    return null;
  }
}

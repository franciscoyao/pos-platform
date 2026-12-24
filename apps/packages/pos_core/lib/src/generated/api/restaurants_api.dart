//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;


class RestaurantsApi {
  RestaurantsApi([ApiClient? apiClient]) : apiClient = apiClient ?? defaultApiClient;

  final ApiClient apiClient;

  /// Archive a restaurant
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId (required):
  Future<Response> archiveRestaurantWithHttpInfo(String restaurantId, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/restaurants/{restaurantId}/archive'
      .replaceAll('{restaurantId}', restaurantId);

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

  /// Archive a restaurant
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId (required):
  Future<RestaurantDTO?> archiveRestaurant(String restaurantId, { Future<void>? abortTrigger, }) async {
    final response = await archiveRestaurantWithHttpInfo(restaurantId, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'RestaurantDTO',) as RestaurantDTO;
    
    }
    return null;
  }

  /// Create a restaurant
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [RestaurantBody] restaurantBody (required):
  Future<Response> createRestaurantWithHttpInfo(RestaurantBody restaurantBody, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/restaurants';

    // ignore: prefer_final_locals
    Object? postBody = restaurantBody;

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

  /// Create a restaurant
  ///
  /// Parameters:
  ///
  /// * [RestaurantBody] restaurantBody (required):
  Future<RestaurantDetailDTO?> createRestaurant(RestaurantBody restaurantBody, { Future<void>? abortTrigger, }) async {
    final response = await createRestaurantWithHttpInfo(restaurantBody, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'RestaurantDetailDTO',) as RestaurantDetailDTO;
    
    }
    return null;
  }

  /// Temporarily pause a service until an expiry time
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId (required):
  ///
  /// * [CreateServicePauseRequest] createServicePauseRequest (required):
  Future<Response> createServicePauseWithHttpInfo(String restaurantId, CreateServicePauseRequest createServicePauseRequest, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/restaurants/{restaurantId}/service-pauses'
      .replaceAll('{restaurantId}', restaurantId);

    // ignore: prefer_final_locals
    Object? postBody = createServicePauseRequest;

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

  /// Temporarily pause a service until an expiry time
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId (required):
  ///
  /// * [CreateServicePauseRequest] createServicePauseRequest (required):
  Future<ServicePauseDTO?> createServicePause(String restaurantId, CreateServicePauseRequest createServicePauseRequest, { Future<void>? abortTrigger, }) async {
    final response = await createServicePauseWithHttpInfo(restaurantId, createServicePauseRequest, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'ServicePauseDTO',) as ServicePauseDTO;
    
    }
    return null;
  }

  /// Remove a restaurant closure date
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId (required):
  ///
  /// * [String] closureId (required):
  Future<Response> deleteClosureDateWithHttpInfo(String restaurantId, String closureId, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/restaurants/{restaurantId}/closures/{closureId}'
      .replaceAll('{restaurantId}', restaurantId)
      .replaceAll('{closureId}', closureId);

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

  /// Remove a restaurant closure date
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId (required):
  ///
  /// * [String] closureId (required):
  Future<void> deleteClosureDate(String restaurantId, String closureId, { Future<void>? abortTrigger, }) async {
    final response = await deleteClosureDateWithHttpInfo(restaurantId, closureId, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
  }

  /// Remove special hours or a closure for a date
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId (required):
  ///
  /// * [String] date (required):
  ///
  /// * [String] service:
  Future<Response> deleteDateOverrideWithHttpInfo(String restaurantId, String date, { String? service, Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/restaurants/{restaurantId}/date-overrides/{date}'
      .replaceAll('{restaurantId}', restaurantId)
      .replaceAll('{date}', date);

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    if (service != null) {
      queryParams.addAll(_queryParams('', 'service', service));
    }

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

  /// Remove special hours or a closure for a date
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId (required):
  ///
  /// * [String] date (required):
  ///
  /// * [String] service:
  Future<void> deleteDateOverride(String restaurantId, String date, { String? service, Future<void>? abortTrigger, }) async {
    final response = await deleteDateOverrideWithHttpInfo(restaurantId, date, service: service, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
  }

  /// Permanently delete a temporary service pause
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId (required):
  ///
  /// * [String] pauseId (required):
  Future<Response> deleteServicePauseWithHttpInfo(String restaurantId, String pauseId, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/restaurants/{restaurantId}/service-pauses/{pauseId}'
      .replaceAll('{restaurantId}', restaurantId)
      .replaceAll('{pauseId}', pauseId);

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

  /// Permanently delete a temporary service pause
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId (required):
  ///
  /// * [String] pauseId (required):
  Future<void> deleteServicePause(String restaurantId, String pauseId, { Future<void>? abortTrigger, }) async {
    final response = await deleteServicePauseWithHttpInfo(restaurantId, pauseId, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
  }

  /// End an active or scheduled service pause early
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId (required):
  ///
  /// * [String] pauseId (required):
  Future<Response> endServicePauseWithHttpInfo(String restaurantId, String pauseId, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/restaurants/{restaurantId}/service-pauses/{pauseId}/end'
      .replaceAll('{restaurantId}', restaurantId)
      .replaceAll('{pauseId}', pauseId);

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

  /// End an active or scheduled service pause early
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId (required):
  ///
  /// * [String] pauseId (required):
  Future<ServicePauseDTO?> endServicePause(String restaurantId, String pauseId, { Future<void>? abortTrigger, }) async {
    final response = await endServicePauseWithHttpInfo(restaurantId, pauseId, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'ServicePauseDTO',) as ServicePauseDTO;
    
    }
    return null;
  }

  /// Get a restaurant with opening hours and closure dates
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId (required):
  Future<Response> getRestaurantWithHttpInfo(String restaurantId, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/restaurants/{restaurantId}'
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

  /// Get a restaurant with opening hours and closure dates
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId (required):
  Future<RestaurantDetailDTO?> getRestaurant(String restaurantId, { Future<void>? abortTrigger, }) async {
    final response = await getRestaurantWithHttpInfo(restaurantId, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'RestaurantDetailDTO',) as RestaurantDetailDTO;
    
    }
    return null;
  }

  /// Preview the customer website content for a restaurant before publishing
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId (required):
  Future<Response> getWebsitePreviewWithHttpInfo(String restaurantId, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/restaurants/{restaurantId}/website-preview'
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

  /// Preview the customer website content for a restaurant before publishing
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId (required):
  Future<WebsitePreviewDTO?> getWebsitePreview(String restaurantId, { Future<void>? abortTrigger, }) async {
    final response = await getWebsitePreviewWithHttpInfo(restaurantId, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'WebsitePreviewDTO',) as WebsitePreviewDTO;
    
    }
    return null;
  }

  /// List restaurants the caller can access
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> listRestaurantsWithHttpInfo({ Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/restaurants';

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

  /// List restaurants the caller can access
  Future<List<RestaurantDTO>?> listRestaurants({ Future<void>? abortTrigger, }) async {
    final response = await listRestaurantsWithHttpInfo(abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      final responseBody = await _decodeBodyBytes(response);
      return (await apiClient.deserializeAsync(responseBody, 'List<RestaurantDTO>') as List)
        .cast<RestaurantDTO>()
        .toList(growable: false);

    }
    return null;
  }

  /// List temporary service pauses and their status
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId (required):
  Future<Response> listServicePausesWithHttpInfo(String restaurantId, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/restaurants/{restaurantId}/service-pauses'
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

  /// List temporary service pauses and their status
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId (required):
  Future<List<ServicePauseDTO>?> listServicePauses(String restaurantId, { Future<void>? abortTrigger, }) async {
    final response = await listServicePausesWithHttpInfo(restaurantId, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      final responseBody = await _decodeBodyBytes(response);
      return (await apiClient.deserializeAsync(responseBody, 'List<ServicePauseDTO>') as List)
        .cast<ServicePauseDTO>()
        .toList(growable: false);

    }
    return null;
  }

  /// Restore an archived restaurant
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId (required):
  Future<Response> restoreRestaurantWithHttpInfo(String restaurantId, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/restaurants/{restaurantId}/restore'
      .replaceAll('{restaurantId}', restaurantId);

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

  /// Restore an archived restaurant
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId (required):
  Future<RestaurantDTO?> restoreRestaurant(String restaurantId, { Future<void>? abortTrigger, }) async {
    final response = await restoreRestaurantWithHttpInfo(restaurantId, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'RestaurantDTO',) as RestaurantDTO;
    
    }
    return null;
  }

  /// Add or update a restaurant closure date
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId (required):
  ///
  /// * [SetClosureDateRequest] setClosureDateRequest (required):
  Future<Response> setClosureDateWithHttpInfo(String restaurantId, SetClosureDateRequest setClosureDateRequest, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/restaurants/{restaurantId}/closures'
      .replaceAll('{restaurantId}', restaurantId);

    // ignore: prefer_final_locals
    Object? postBody = setClosureDateRequest;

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

  /// Add or update a restaurant closure date
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId (required):
  ///
  /// * [SetClosureDateRequest] setClosureDateRequest (required):
  Future<ClosureDTO?> setClosureDate(String restaurantId, SetClosureDateRequest setClosureDateRequest, { Future<void>? abortTrigger, }) async {
    final response = await setClosureDateWithHttpInfo(restaurantId, setClosureDateRequest, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'ClosureDTO',) as ClosureDTO;
    
    }
    return null;
  }

  /// Set a holiday closure or special opening periods for a date
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId (required):
  ///
  /// * [SetDateOverrideRequest] setDateOverrideRequest (required):
  Future<Response> setDateOverrideWithHttpInfo(String restaurantId, SetDateOverrideRequest setDateOverrideRequest, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/restaurants/{restaurantId}/date-overrides'
      .replaceAll('{restaurantId}', restaurantId);

    // ignore: prefer_final_locals
    Object? postBody = setDateOverrideRequest;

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

  /// Set a holiday closure or special opening periods for a date
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId (required):
  ///
  /// * [SetDateOverrideRequest] setDateOverrideRequest (required):
  Future<List<DateOverrideDTO>?> setDateOverride(String restaurantId, SetDateOverrideRequest setDateOverrideRequest, { Future<void>? abortTrigger, }) async {
    final response = await setDateOverrideWithHttpInfo(restaurantId, setDateOverrideRequest, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      final responseBody = await _decodeBodyBytes(response);
      return (await apiClient.deserializeAsync(responseBody, 'List<DateOverrideDTO>') as List)
        .cast<DateOverrideDTO>()
        .toList(growable: false);

    }
    return null;
  }

  /// Replace the lunch and dinner opening hours of a restaurant
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId (required):
  ///
  /// * [SetOpeningHoursRequest] setOpeningHoursRequest (required):
  Future<Response> setOpeningHoursWithHttpInfo(String restaurantId, SetOpeningHoursRequest setOpeningHoursRequest, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/restaurants/{restaurantId}/hours'
      .replaceAll('{restaurantId}', restaurantId);

    // ignore: prefer_final_locals
    Object? postBody = setOpeningHoursRequest;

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

  /// Replace the lunch and dinner opening hours of a restaurant
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId (required):
  ///
  /// * [SetOpeningHoursRequest] setOpeningHoursRequest (required):
  Future<List<OpeningHourDTO>?> setOpeningHours(String restaurantId, SetOpeningHoursRequest setOpeningHoursRequest, { Future<void>? abortTrigger, }) async {
    final response = await setOpeningHoursWithHttpInfo(restaurantId, setOpeningHoursRequest, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      final responseBody = await _decodeBodyBytes(response);
      return (await apiClient.deserializeAsync(responseBody, 'List<OpeningHourDTO>') as List)
        .cast<OpeningHourDTO>()
        .toList(growable: false);

    }
    return null;
  }

  /// Replace the weekly opening periods of a restaurant
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId (required):
  ///
  /// * [SetOpeningPeriodsRequest] setOpeningPeriodsRequest (required):
  Future<Response> setOpeningPeriodsWithHttpInfo(String restaurantId, SetOpeningPeriodsRequest setOpeningPeriodsRequest, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/restaurants/{restaurantId}/opening-periods'
      .replaceAll('{restaurantId}', restaurantId);

    // ignore: prefer_final_locals
    Object? postBody = setOpeningPeriodsRequest;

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

  /// Replace the weekly opening periods of a restaurant
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId (required):
  ///
  /// * [SetOpeningPeriodsRequest] setOpeningPeriodsRequest (required):
  Future<List<OpeningPeriodDTO>?> setOpeningPeriods(String restaurantId, SetOpeningPeriodsRequest setOpeningPeriodsRequest, { Future<void>? abortTrigger, }) async {
    final response = await setOpeningPeriodsWithHttpInfo(restaurantId, setOpeningPeriodsRequest, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      final responseBody = await _decodeBodyBytes(response);
      return (await apiClient.deserializeAsync(responseBody, 'List<OpeningPeriodDTO>') as List)
        .cast<OpeningPeriodDTO>()
        .toList(growable: false);

    }
    return null;
  }

  /// Edit restaurant details and feature switches
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId (required):
  ///
  /// * [RestaurantBody] restaurantBody (required):
  Future<Response> updateRestaurantWithHttpInfo(String restaurantId, RestaurantBody restaurantBody, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/restaurants/{restaurantId}'
      .replaceAll('{restaurantId}', restaurantId);

    // ignore: prefer_final_locals
    Object? postBody = restaurantBody;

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

  /// Edit restaurant details and feature switches
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId (required):
  ///
  /// * [RestaurantBody] restaurantBody (required):
  Future<RestaurantDetailDTO?> updateRestaurant(String restaurantId, RestaurantBody restaurantBody, { Future<void>? abortTrigger, }) async {
    final response = await updateRestaurantWithHttpInfo(restaurantId, restaurantBody, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'RestaurantDetailDTO',) as RestaurantDetailDTO;
    
    }
    return null;
  }
}

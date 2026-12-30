//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;


class AiSyncApi {
  AiSyncApi([ApiClient? apiClient]) : apiClient = apiClient ?? defaultApiClient;

  final ApiClient apiClient;

  /// Cursor-tagged operational snapshot for the local AI workstation
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId:
  ///
  /// * [String] from:
  ///
  /// * [String] to:
  Future<Response> getAISyncSnapshotWithHttpInfo({ String? restaurantId, String? from, String? to, Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/ai-sync/snapshot';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    if (restaurantId != null) {
      queryParams.addAll(_queryParams('', 'restaurantId', restaurantId));
    }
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

  /// Cursor-tagged operational snapshot for the local AI workstation
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId:
  ///
  /// * [String] from:
  ///
  /// * [String] to:
  Future<AiSyncSnapshotDTO?> getAISyncSnapshot({ String? restaurantId, String? from, String? to, Future<void>? abortTrigger, }) async {
    final response = await getAISyncSnapshotWithHttpInfo(restaurantId: restaurantId, from: from, to: to, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'AiSyncSnapshotDTO',) as AiSyncSnapshotDTO;
    
    }
    return null;
  }

  /// Get sync cursors and recent AI-submitted operations
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId:
  Future<Response> getAISyncStatusWithHttpInfo({ String? restaurantId, Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/ai-sync/status';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    if (restaurantId != null) {
      queryParams.addAll(_queryParams('', 'restaurantId', restaurantId));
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

  /// Get sync cursors and recent AI-submitted operations
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId:
  Future<AiSyncStatusDTO?> getAISyncStatus({ String? restaurantId, Future<void>? abortTrigger, }) async {
    final response = await getAISyncStatusWithHttpInfo(restaurantId: restaurantId, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'AiSyncStatusDTO',) as AiSyncStatusDTO;
    
    }
    return null;
  }

  /// Apply an approved, idempotent operational write from the local AI workstation
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [SubmitAISyncOperationRequest] submitAISyncOperationRequest (required):
  Future<Response> submitAISyncOperationWithHttpInfo(SubmitAISyncOperationRequest submitAISyncOperationRequest, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/ai-sync/operations';

    // ignore: prefer_final_locals
    Object? postBody = submitAISyncOperationRequest;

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

  /// Apply an approved, idempotent operational write from the local AI workstation
  ///
  /// Parameters:
  ///
  /// * [SubmitAISyncOperationRequest] submitAISyncOperationRequest (required):
  Future<AiSyncOperationDTO?> submitAISyncOperation(SubmitAISyncOperationRequest submitAISyncOperationRequest, { Future<void>? abortTrigger, }) async {
    final response = await submitAISyncOperationWithHttpInfo(submitAISyncOperationRequest, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'AiSyncOperationDTO',) as AiSyncOperationDTO;
    
    }
    return null;
  }
}

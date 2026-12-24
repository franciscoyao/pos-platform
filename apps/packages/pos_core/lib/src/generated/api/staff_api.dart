//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;


class StaffApi {
  StaffApi([ApiClient? apiClient]) : apiClient = apiClient ?? defaultApiClient;

  final ApiClient apiClient;

  /// Create a staff account with restaurant role assignments
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [StaffBody] staffBody (required):
  Future<Response> createStaffWithHttpInfo(StaffBody staffBody, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/staff';

    // ignore: prefer_final_locals
    Object? postBody = staffBody;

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

  /// Create a staff account with restaurant role assignments
  ///
  /// Parameters:
  ///
  /// * [StaffBody] staffBody (required):
  Future<StaffDTO?> createStaff(StaffBody staffBody, { Future<void>? abortTrigger, }) async {
    final response = await createStaffWithHttpInfo(staffBody, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'StaffDTO',) as StaffDTO;
    
    }
    return null;
  }

  /// Delete a staff account
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] staffId (required):
  Future<Response> deleteStaffWithHttpInfo(String staffId, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/staff/{staffId}'
      .replaceAll('{staffId}', staffId);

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

  /// Delete a staff account
  ///
  /// Parameters:
  ///
  /// * [String] staffId (required):
  Future<void> deleteStaff(String staffId, { Future<void>? abortTrigger, }) async {
    final response = await deleteStaffWithHttpInfo(staffId, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
  }

  /// List staff accounts and restaurant assignments
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> listStaffWithHttpInfo({ Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/staff';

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

  /// List staff accounts and restaurant assignments
  Future<List<StaffDTO>?> listStaff({ Future<void>? abortTrigger, }) async {
    final response = await listStaffWithHttpInfo(abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      final responseBody = await _decodeBodyBytes(response);
      return (await apiClient.deserializeAsync(responseBody, 'List<StaffDTO>') as List)
        .cast<StaffDTO>()
        .toList(growable: false);

    }
    return null;
  }

  /// Activate or deactivate a staff account
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] staffId (required):
  ///
  /// * [SetStaffActiveRequest] setStaffActiveRequest (required):
  Future<Response> setStaffActiveWithHttpInfo(String staffId, SetStaffActiveRequest setStaffActiveRequest, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/staff/{staffId}/active'
      .replaceAll('{staffId}', staffId);

    // ignore: prefer_final_locals
    Object? postBody = setStaffActiveRequest;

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

  /// Activate or deactivate a staff account
  ///
  /// Parameters:
  ///
  /// * [String] staffId (required):
  ///
  /// * [SetStaffActiveRequest] setStaffActiveRequest (required):
  Future<StaffDTO?> setStaffActive(String staffId, SetStaffActiveRequest setStaffActiveRequest, { Future<void>? abortTrigger, }) async {
    final response = await setStaffActiveWithHttpInfo(staffId, setStaffActiveRequest, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'StaffDTO',) as StaffDTO;
    
    }
    return null;
  }

  /// Edit a staff account, PIN and restaurant assignments
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] staffId (required):
  ///
  /// * [StaffBody] staffBody (required):
  Future<Response> updateStaffWithHttpInfo(String staffId, StaffBody staffBody, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/staff/{staffId}'
      .replaceAll('{staffId}', staffId);

    // ignore: prefer_final_locals
    Object? postBody = staffBody;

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

  /// Edit a staff account, PIN and restaurant assignments
  ///
  /// Parameters:
  ///
  /// * [String] staffId (required):
  ///
  /// * [StaffBody] staffBody (required):
  Future<StaffDTO?> updateStaff(String staffId, StaffBody staffBody, { Future<void>? abortTrigger, }) async {
    final response = await updateStaffWithHttpInfo(staffId, staffBody, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'StaffDTO',) as StaffDTO;
    
    }
    return null;
  }
}

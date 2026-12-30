//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;


class AnalyticsApi {
  AnalyticsApi([ApiClient? apiClient]) : apiClient = apiClient ?? defaultApiClient;

  final ApiClient apiClient;

  /// List approved read-only analytics.* SQL views
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> listAnalyticsViewsWithHttpInfo({ Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/analytics/views';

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

  /// List approved read-only analytics.* SQL views
  Future<List<AnalyticsViewSpec>?> listAnalyticsViews({ Future<void>? abortTrigger, }) async {
    final response = await listAnalyticsViewsWithHttpInfo(abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      final responseBody = await _decodeBodyBytes(response);
      return (await apiClient.deserializeAsync(responseBody, 'List<AnalyticsViewSpec>') as List)
        .cast<AnalyticsViewSpec>()
        .toList(growable: false);

    }
    return null;
  }

  /// Query an approved read-only analytics.* view scoped to authorized restaurants
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] viewName (required):
  ///
  /// * [String] restaurantId:
  ///
  /// * [String] from:
  ///
  /// * [String] to:
  ///
  /// * [int] limit:
  Future<Response> queryAnalyticsViewWithHttpInfo(String viewName, { String? restaurantId, String? from, String? to, int? limit, Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/analytics/views/{viewName}'
      .replaceAll('{viewName}', viewName);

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
    if (limit != null) {
      queryParams.addAll(_queryParams('', 'limit', limit));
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

  /// Query an approved read-only analytics.* view scoped to authorized restaurants
  ///
  /// Parameters:
  ///
  /// * [String] viewName (required):
  ///
  /// * [String] restaurantId:
  ///
  /// * [String] from:
  ///
  /// * [String] to:
  ///
  /// * [int] limit:
  Future<AnalyticsViewQueryResponse?> queryAnalyticsView(String viewName, { String? restaurantId, String? from, String? to, int? limit, Future<void>? abortTrigger, }) async {
    final response = await queryAnalyticsViewWithHttpInfo(viewName, restaurantId: restaurantId, from: from, to: to, limit: limit, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'AnalyticsViewQueryResponse',) as AnalyticsViewQueryResponse;
    
    }
    return null;
  }
}

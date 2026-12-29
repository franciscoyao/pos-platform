//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;


class ReportsApi {
  ReportsApi([ApiClient? apiClient]) : apiClient = apiClient ?? defaultApiClient;

  final ApiClient apiClient;

  /// Settled-sales analytics: top products, hourly and weekday profiles, and channel mix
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
  ///
  /// * [String] timezone:
  Future<Response> getSalesAnalyticsWithHttpInfo({ String? restaurantId, String? from, String? to, String? timezone, Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/reports/analytics';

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
    if (timezone != null) {
      queryParams.addAll(_queryParams('', 'timezone', timezone));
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

  /// Settled-sales analytics: top products, hourly and weekday profiles, and channel mix
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId:
  ///
  /// * [String] from:
  ///
  /// * [String] to:
  ///
  /// * [String] timezone:
  Future<AnalyticsDTO?> getSalesAnalytics({ String? restaurantId, String? from, String? to, String? timezone, Future<void>? abortTrigger, }) async {
    final response = await getSalesAnalyticsWithHttpInfo(restaurantId: restaurantId, from: from, to: to, timezone: timezone, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'AnalyticsDTO',) as AnalyticsDTO;
    
    }
    return null;
  }

  /// Management sales report with daily, restaurant, payment, VAT and shift breakdowns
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
  ///
  /// * [String] timezone:
  Future<Response> getSalesReportWithHttpInfo({ String? restaurantId, String? from, String? to, String? timezone, Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/reports/sales';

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
    if (timezone != null) {
      queryParams.addAll(_queryParams('', 'timezone', timezone));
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

  /// Management sales report with daily, restaurant, payment, VAT and shift breakdowns
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId:
  ///
  /// * [String] from:
  ///
  /// * [String] to:
  ///
  /// * [String] timezone:
  Future<SalesReportDTO?> getSalesReport({ String? restaurantId, String? from, String? to, String? timezone, Future<void>? abortTrigger, }) async {
    final response = await getSalesReportWithHttpInfo(restaurantId: restaurantId, from: from, to: to, timezone: timezone, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'SalesReportDTO',) as SalesReportDTO;
    
    }
    return null;
  }
}

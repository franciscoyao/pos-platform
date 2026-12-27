//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;


class OrdersApi {
  OrdersApi([ApiClient? apiClient]) : apiClient = apiClient ?? defaultApiClient;

  final ApiClient apiClient;

  /// Accept a customer order, creating its bill, KDS tickets and print jobs
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] orderId (required):
  Future<Response> acceptCustomerOrderWithHttpInfo(String orderId, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/customer-orders/{orderId}/accept'
      .replaceAll('{orderId}', orderId);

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

  /// Accept a customer order, creating its bill, KDS tickets and print jobs
  ///
  /// Parameters:
  ///
  /// * [String] orderId (required):
  Future<CustomerOrderDTO?> acceptCustomerOrder(String orderId, { Future<void>? abortTrigger, }) async {
    final response = await acceptCustomerOrderWithHttpInfo(orderId, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'CustomerOrderDTO',) as CustomerOrderDTO;
    
    }
    return null;
  }

  /// Cancel a sent order item within 3 minutes using an administrator PIN
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] itemId (required):
  ///
  /// * [CancelOrderItemRequest] cancelOrderItemRequest (required):
  Future<Response> cancelOrderItemWithHttpInfo(String itemId, CancelOrderItemRequest cancelOrderItemRequest, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/order-items/{itemId}/cancel'
      .replaceAll('{itemId}', itemId);

    // ignore: prefer_final_locals
    Object? postBody = cancelOrderItemRequest;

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

  /// Cancel a sent order item within 3 minutes using an administrator PIN
  ///
  /// Parameters:
  ///
  /// * [String] itemId (required):
  ///
  /// * [CancelOrderItemRequest] cancelOrderItemRequest (required):
  Future<OrderItemDTO?> cancelOrderItem(String itemId, CancelOrderItemRequest cancelOrderItemRequest, { Future<void>? abortTrigger, }) async {
    final response = await cancelOrderItemWithHttpInfo(itemId, cancelOrderItemRequest, abortTrigger: abortTrigger,);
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

  /// Mark a paid takeaway customer order as collected
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] orderId (required):
  Future<Response> collectCustomerOrderWithHttpInfo(String orderId, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/customer-orders/{orderId}/collected'
      .replaceAll('{orderId}', orderId);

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

  /// Mark a paid takeaway customer order as collected
  ///
  /// Parameters:
  ///
  /// * [String] orderId (required):
  Future<CustomerOrderDTO?> collectCustomerOrder(String orderId, { Future<void>? abortTrigger, }) async {
    final response = await collectCustomerOrderWithHttpInfo(orderId, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'CustomerOrderDTO',) as CustomerOrderDTO;
    
    }
    return null;
  }

  /// Submit a takeaway order with a pickup number
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId (required):
  ///
  /// * [OrderBody] orderBody (required):
  Future<Response> createTakeawayOrderWithHttpInfo(String restaurantId, OrderBody orderBody, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/restaurants/{restaurantId}/takeaway-orders'
      .replaceAll('{restaurantId}', restaurantId);

    // ignore: prefer_final_locals
    Object? postBody = orderBody;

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

  /// Submit a takeaway order with a pickup number
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId (required):
  ///
  /// * [OrderBody] orderBody (required):
  Future<OrderDTO?> createTakeawayOrder(String restaurantId, OrderBody orderBody, { Future<void>? abortTrigger, }) async {
    final response = await createTakeawayOrderWithHttpInfo(restaurantId, orderBody, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'OrderDTO',) as OrderDTO;
    
    }
    return null;
  }

  /// List customer website and QR orders for staff
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId (required):
  ///
  /// * [String] status:
  Future<Response> listCustomerOrdersWithHttpInfo(String restaurantId, { String? status, Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/restaurants/{restaurantId}/customer-orders'
      .replaceAll('{restaurantId}', restaurantId);

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    if (status != null) {
      queryParams.addAll(_queryParams('', 'status', status));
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

  /// List customer website and QR orders for staff
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId (required):
  ///
  /// * [String] status:
  Future<List<CustomerOrderDTO>?> listCustomerOrders(String restaurantId, { String? status, Future<void>? abortTrigger, }) async {
    final response = await listCustomerOrdersWithHttpInfo(restaurantId, status: status, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      final responseBody = await _decodeBodyBytes(response);
      return (await apiClient.deserializeAsync(responseBody, 'List<CustomerOrderDTO>') as List)
        .cast<CustomerOrderDTO>()
        .toList(growable: false);

    }
    return null;
  }

  /// Mark a takeaway customer order as no-show after the pickup window
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] orderId (required):
  Future<Response> noShowCustomerOrderWithHttpInfo(String orderId, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/customer-orders/{orderId}/no-show'
      .replaceAll('{orderId}', orderId);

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

  /// Mark a takeaway customer order as no-show after the pickup window
  ///
  /// Parameters:
  ///
  /// * [String] orderId (required):
  Future<CustomerOrderDTO?> noShowCustomerOrder(String orderId, { Future<void>? abortTrigger, }) async {
    final response = await noShowCustomerOrderWithHttpInfo(orderId, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'CustomerOrderDTO',) as CustomerOrderDTO;
    
    }
    return null;
  }

  /// Reject a customer order before it is accepted
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] orderId (required):
  ///
  /// * [CustomerOrderActionBody] customerOrderActionBody (required):
  Future<Response> rejectCustomerOrderWithHttpInfo(String orderId, CustomerOrderActionBody customerOrderActionBody, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/customer-orders/{orderId}/reject'
      .replaceAll('{orderId}', orderId);

    // ignore: prefer_final_locals
    Object? postBody = customerOrderActionBody;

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

  /// Reject a customer order before it is accepted
  ///
  /// Parameters:
  ///
  /// * [String] orderId (required):
  ///
  /// * [CustomerOrderActionBody] customerOrderActionBody (required):
  Future<CustomerOrderDTO?> rejectCustomerOrder(String orderId, CustomerOrderActionBody customerOrderActionBody, { Future<void>? abortTrigger, }) async {
    final response = await rejectCustomerOrderWithHttpInfo(orderId, customerOrderActionBody, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'CustomerOrderDTO',) as CustomerOrderDTO;
    
    }
    return null;
  }

  /// Submit a dine-in round or takeaway order (idempotent by submission_id)
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId (required):
  ///
  /// * [OrderBody] orderBody (required):
  Future<Response> submitOrderWithHttpInfo(String restaurantId, OrderBody orderBody, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/restaurants/{restaurantId}/orders'
      .replaceAll('{restaurantId}', restaurantId);

    // ignore: prefer_final_locals
    Object? postBody = orderBody;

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

  /// Submit a dine-in round or takeaway order (idempotent by submission_id)
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId (required):
  ///
  /// * [OrderBody] orderBody (required):
  Future<OrderDTO?> submitOrder(String restaurantId, OrderBody orderBody, { Future<void>? abortTrigger, }) async {
    final response = await submitOrderWithHttpInfo(restaurantId, orderBody, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'OrderDTO',) as OrderDTO;
    
    }
    return null;
  }
}

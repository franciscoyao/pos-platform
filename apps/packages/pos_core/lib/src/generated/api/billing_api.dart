//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;


class BillingApi {
  BillingApi([ApiClient? apiClient]) : apiClient = apiClient ?? defaultApiClient;

  final ApiClient apiClient;

  /// Apply a discount with a reason to an open bill
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] billId (required):
  ///
  /// * [AddBillDiscountRequest] addBillDiscountRequest (required):
  Future<Response> addBillDiscountWithHttpInfo(String billId, AddBillDiscountRequest addBillDiscountRequest, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/bills/{billId}/discounts'
      .replaceAll('{billId}', billId);

    // ignore: prefer_final_locals
    Object? postBody = addBillDiscountRequest;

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

  /// Apply a discount with a reason to an open bill
  ///
  /// Parameters:
  ///
  /// * [String] billId (required):
  ///
  /// * [AddBillDiscountRequest] addBillDiscountRequest (required):
  Future<BillDetailDTO?> addBillDiscount(String billId, AddBillDiscountRequest addBillDiscountRequest, { Future<void>? abortTrigger, }) async {
    final response = await addBillDiscountWithHttpInfo(billId, addBillDiscountRequest, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'BillDetailDTO',) as BillDetailDTO;
    
    }
    return null;
  }

  /// Close a fully paid bill and its table session
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] billId (required):
  Future<Response> closeBillWithHttpInfo(String billId, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/bills/{billId}/close'
      .replaceAll('{billId}', billId);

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

  /// Close a fully paid bill and its table session
  ///
  /// Parameters:
  ///
  /// * [String] billId (required):
  Future<BillDetailDTO?> closeBill(String billId, { Future<void>? abortTrigger, }) async {
    final response = await closeBillWithHttpInfo(billId, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'BillDetailDTO',) as BillDetailDTO;
    
    }
    return null;
  }

  /// Remove a discount from an open bill
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] billId (required):
  ///
  /// * [String] discountId (required):
  Future<Response> deleteBillDiscountWithHttpInfo(String billId, String discountId, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/bills/{billId}/discounts/{discountId}'
      .replaceAll('{billId}', billId)
      .replaceAll('{discountId}', discountId);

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

  /// Remove a discount from an open bill
  ///
  /// Parameters:
  ///
  /// * [String] billId (required):
  ///
  /// * [String] discountId (required):
  Future<BillDetailDTO?> deleteBillDiscount(String billId, String discountId, { Future<void>? abortTrigger, }) async {
    final response = await deleteBillDiscountWithHttpInfo(billId, discountId, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'BillDetailDTO',) as BillDetailDTO;
    
    }
    return null;
  }

  /// Get an itemized bill with discounts, payments and refunds
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] billId (required):
  Future<Response> getBillWithHttpInfo(String billId, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/bills/{billId}'
      .replaceAll('{billId}', billId);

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

  /// Get an itemized bill with discounts, payments and refunds
  ///
  /// Parameters:
  ///
  /// * [String] billId (required):
  Future<BillDetailDTO?> getBill(String billId, { Future<void>? abortTrigger, }) async {
    final response = await getBillWithHttpInfo(billId, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'BillDetailDTO',) as BillDetailDTO;
    
    }
    return null;
  }

  /// Non-fiscal receipt preview (fiscal invoicing is pending integration)
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] billId (required):
  Future<Response> getReceiptWithHttpInfo(String billId, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/bills/{billId}/receipt'
      .replaceAll('{billId}', billId);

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

  /// Non-fiscal receipt preview (fiscal invoicing is pending integration)
  ///
  /// Parameters:
  ///
  /// * [String] billId (required):
  Future<ReceiptDTO?> getReceipt(String billId, { Future<void>? abortTrigger, }) async {
    final response = await getReceiptWithHttpInfo(billId, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'ReceiptDTO',) as ReceiptDTO;
    
    }
    return null;
  }

  /// Render a non-fiscal receipt as ESC/POS bytes for a local printer
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] billId (required):
  ///
  /// * [GetReceiptPayloadRequest] getReceiptPayloadRequest (required):
  Future<Response> getReceiptPayloadWithHttpInfo(String billId, GetReceiptPayloadRequest getReceiptPayloadRequest, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/bills/{billId}/receipt-payload'
      .replaceAll('{billId}', billId);

    // ignore: prefer_final_locals
    Object? postBody = getReceiptPayloadRequest;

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

  /// Render a non-fiscal receipt as ESC/POS bytes for a local printer
  ///
  /// Parameters:
  ///
  /// * [String] billId (required):
  ///
  /// * [GetReceiptPayloadRequest] getReceiptPayloadRequest (required):
  Future<ReceiptPayloadDTO?> getReceiptPayload(String billId, GetReceiptPayloadRequest getReceiptPayloadRequest, { Future<void>? abortTrigger, }) async {
    final response = await getReceiptPayloadWithHttpInfo(billId, getReceiptPayloadRequest, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'ReceiptPayloadDTO',) as ReceiptPayloadDTO;
    
    }
    return null;
  }

  /// List open, paid or closed bills for the cashier
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId (required):
  ///
  /// * [String] status:
  ///
  /// * [String] type:
  ///
  /// * [String] search:
  Future<Response> listBillsWithHttpInfo(String restaurantId, { String? status, String? type, String? search, Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/restaurants/{restaurantId}/bills'
      .replaceAll('{restaurantId}', restaurantId);

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    if (status != null) {
      queryParams.addAll(_queryParams('', 'status', status));
    }
    if (type != null) {
      queryParams.addAll(_queryParams('', 'type', type));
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

  /// List open, paid or closed bills for the cashier
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId (required):
  ///
  /// * [String] status:
  ///
  /// * [String] type:
  ///
  /// * [String] search:
  Future<List<BillSummaryDTO>?> listBills(String restaurantId, { String? status, String? type, String? search, Future<void>? abortTrigger, }) async {
    final response = await listBillsWithHttpInfo(restaurantId, status: status, type: type, search: search, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      final responseBody = await _decodeBodyBytes(response);
      return (await apiClient.deserializeAsync(responseBody, 'List<BillSummaryDTO>') as List)
        .cast<BillSummaryDTO>()
        .toList(growable: false);

    }
    return null;
  }

  /// Payment history for a restaurant
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId (required):
  Future<Response> listPaymentHistoryWithHttpInfo(String restaurantId, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/restaurants/{restaurantId}/payments'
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

  /// Payment history for a restaurant
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId (required):
  Future<List<PaymentDTO>?> listPaymentHistory(String restaurantId, { Future<void>? abortTrigger, }) async {
    final response = await listPaymentHistoryWithHttpInfo(restaurantId, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      final responseBody = await _decodeBodyBytes(response);
      return (await apiClient.deserializeAsync(responseBody, 'List<PaymentDTO>') as List)
        .cast<PaymentDTO>()
        .toList(growable: false);

    }
    return null;
  }

  /// Refund history for a restaurant
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId (required):
  Future<Response> listRefundHistoryWithHttpInfo(String restaurantId, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/restaurants/{restaurantId}/refunds'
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

  /// Refund history for a restaurant
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId (required):
  Future<List<RefundDTO>?> listRefundHistory(String restaurantId, { Future<void>? abortTrigger, }) async {
    final response = await listRefundHistoryWithHttpInfo(restaurantId, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      final responseBody = await _decodeBodyBytes(response);
      return (await apiClient.deserializeAsync(responseBody, 'List<RefundDTO>') as List)
        .cast<RefundDTO>()
        .toList(growable: false);

    }
    return null;
  }

  /// Queue a receipt print job for the cashier printer (reprints create a new job)
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] billId (required):
  ///
  /// * [PrintReceiptRequest] printReceiptRequest (required):
  Future<Response> printReceiptWithHttpInfo(String billId, PrintReceiptRequest printReceiptRequest, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/bills/{billId}/print'
      .replaceAll('{billId}', billId);

    // ignore: prefer_final_locals
    Object? postBody = printReceiptRequest;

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

  /// Queue a receipt print job for the cashier printer (reprints create a new job)
  ///
  /// Parameters:
  ///
  /// * [String] billId (required):
  ///
  /// * [PrintReceiptRequest] printReceiptRequest (required):
  Future<PrintJobDTO?> printReceipt(String billId, PrintReceiptRequest printReceiptRequest, { Future<void>? abortTrigger, }) async {
    final response = await printReceiptWithHttpInfo(billId, printReceiptRequest, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'PrintJobDTO',) as PrintJobDTO;
    
    }
    return null;
  }

  /// Record an in-store payment (cash, card terminal or MB Way), idempotent by key
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] billId (required):
  ///
  /// * [PaymentInput] paymentInput (required):
  Future<Response> recordPaymentWithHttpInfo(String billId, PaymentInput paymentInput, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/bills/{billId}/payments'
      .replaceAll('{billId}', billId);

    // ignore: prefer_final_locals
    Object? postBody = paymentInput;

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

  /// Record an in-store payment (cash, card terminal or MB Way), idempotent by key
  ///
  /// Parameters:
  ///
  /// * [String] billId (required):
  ///
  /// * [PaymentInput] paymentInput (required):
  Future<BillDetailDTO?> recordPayment(String billId, PaymentInput paymentInput, { Future<void>? abortTrigger, }) async {
    final response = await recordPaymentWithHttpInfo(billId, paymentInput, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'BillDetailDTO',) as BillDetailDTO;
    
    }
    return null;
  }

  /// Record a full or partial refund against a payment, idempotent by key
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] billId (required):
  ///
  /// * [RefundInput] refundInput (required):
  Future<Response> recordRefundWithHttpInfo(String billId, RefundInput refundInput, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/bills/{billId}/refunds'
      .replaceAll('{billId}', billId);

    // ignore: prefer_final_locals
    Object? postBody = refundInput;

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

  /// Record a full or partial refund against a payment, idempotent by key
  ///
  /// Parameters:
  ///
  /// * [String] billId (required):
  ///
  /// * [RefundInput] refundInput (required):
  Future<BillDetailDTO?> recordRefund(String billId, RefundInput refundInput, { Future<void>? abortTrigger, }) async {
    final response = await recordRefundWithHttpInfo(billId, refundInput, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'BillDetailDTO',) as BillDetailDTO;
    
    }
    return null;
  }
}

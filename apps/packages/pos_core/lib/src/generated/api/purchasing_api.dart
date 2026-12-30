//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;


class PurchasingApi {
  PurchasingApi([ApiClient? apiClient]) : apiClient = apiClient ?? defaultApiClient;

  final ApiClient apiClient;

  /// Create a canonical catalog product
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [CreateCatalogProductRequest] createCatalogProductRequest (required):
  Future<Response> createCatalogProductWithHttpInfo(CreateCatalogProductRequest createCatalogProductRequest, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/catalog-products';

    // ignore: prefer_final_locals
    Object? postBody = createCatalogProductRequest;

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

  /// Create a canonical catalog product
  ///
  /// Parameters:
  ///
  /// * [CreateCatalogProductRequest] createCatalogProductRequest (required):
  Future<CatalogProductDTO?> createCatalogProduct(CreateCatalogProductRequest createCatalogProductRequest, { Future<void>? abortTrigger, }) async {
    final response = await createCatalogProductWithHttpInfo(createCatalogProductRequest, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'CatalogProductDTO',) as CatalogProductDTO;
    
    }
    return null;
  }

  /// Record an idempotent supplier price observation
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId (required):
  ///
  /// * [PriceObservationInput] priceObservationInput (required):
  Future<Response> createPriceObservationWithHttpInfo(String restaurantId, PriceObservationInput priceObservationInput, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/restaurants/{restaurantId}/price-observations'
      .replaceAll('{restaurantId}', restaurantId);

    // ignore: prefer_final_locals
    Object? postBody = priceObservationInput;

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

  /// Record an idempotent supplier price observation
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId (required):
  ///
  /// * [PriceObservationInput] priceObservationInput (required):
  Future<PriceHistoryDTO?> createPriceObservation(String restaurantId, PriceObservationInput priceObservationInput, { Future<void>? abortTrigger, }) async {
    final response = await createPriceObservationWithHttpInfo(restaurantId, priceObservationInput, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'PriceHistoryDTO',) as PriceHistoryDTO;
    
    }
    return null;
  }

  /// Create a purchase record; when received, atomically posts stock movements and price observations
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId (required):
  ///
  /// * [PurchaseCreateInput] purchaseCreateInput (required):
  Future<Response> createPurchaseWithHttpInfo(String restaurantId, PurchaseCreateInput purchaseCreateInput, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/restaurants/{restaurantId}/purchases'
      .replaceAll('{restaurantId}', restaurantId);

    // ignore: prefer_final_locals
    Object? postBody = purchaseCreateInput;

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

  /// Create a purchase record; when received, atomically posts stock movements and price observations
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId (required):
  ///
  /// * [PurchaseCreateInput] purchaseCreateInput (required):
  Future<PurchaseRecordDTO?> createPurchase(String restaurantId, PurchaseCreateInput purchaseCreateInput, { Future<void>? abortTrigger, }) async {
    final response = await createPurchaseWithHttpInfo(restaurantId, purchaseCreateInput, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'PurchaseRecordDTO',) as PurchaseRecordDTO;
    
    }
    return null;
  }

  /// Create a supplier
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId (required):
  ///
  /// * [SupplierInputBody] supplierInputBody (required):
  Future<Response> createSupplierWithHttpInfo(String restaurantId, SupplierInputBody supplierInputBody, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/restaurants/{restaurantId}/suppliers'
      .replaceAll('{restaurantId}', restaurantId);

    // ignore: prefer_final_locals
    Object? postBody = supplierInputBody;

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

  /// Create a supplier
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId (required):
  ///
  /// * [SupplierInputBody] supplierInputBody (required):
  Future<SupplierDTO?> createSupplier(String restaurantId, SupplierInputBody supplierInputBody, { Future<void>? abortTrigger, }) async {
    final response = await createSupplierWithHttpInfo(restaurantId, supplierInputBody, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'SupplierDTO',) as SupplierDTO;
    
    }
    return null;
  }

  /// Create a supplier product SKU mapping
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId (required):
  ///
  /// * [CreateSupplierProductRequest] createSupplierProductRequest (required):
  Future<Response> createSupplierProductWithHttpInfo(String restaurantId, CreateSupplierProductRequest createSupplierProductRequest, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/restaurants/{restaurantId}/supplier-products'
      .replaceAll('{restaurantId}', restaurantId);

    // ignore: prefer_final_locals
    Object? postBody = createSupplierProductRequest;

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

  /// Create a supplier product SKU mapping
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId (required):
  ///
  /// * [CreateSupplierProductRequest] createSupplierProductRequest (required):
  Future<SupplierProductDTO?> createSupplierProduct(String restaurantId, CreateSupplierProductRequest createSupplierProductRequest, { Future<void>? abortTrigger, }) async {
    final response = await createSupplierProductWithHttpInfo(restaurantId, createSupplierProductRequest, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'SupplierProductDTO',) as SupplierProductDTO;
    
    }
    return null;
  }

  /// List canonical organization catalog products
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> listCatalogProductsWithHttpInfo({ Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/catalog-products';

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

  /// List canonical organization catalog products
  Future<List<CatalogProductDTO>?> listCatalogProducts({ Future<void>? abortTrigger, }) async {
    final response = await listCatalogProductsWithHttpInfo(abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      final responseBody = await _decodeBodyBytes(response);
      return (await apiClient.deserializeAsync(responseBody, 'List<CatalogProductDTO>') as List)
        .cast<CatalogProductDTO>()
        .toList(growable: false);

    }
    return null;
  }

  /// List historical supplier price observations
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId (required):
  ///
  /// * [String] ingredientId:
  ///
  /// * [String] supplierId:
  ///
  /// * [int] limit:
  Future<Response> listPriceHistoryWithHttpInfo(String restaurantId, { String? ingredientId, String? supplierId, int? limit, Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/restaurants/{restaurantId}/price-history'
      .replaceAll('{restaurantId}', restaurantId);

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    if (ingredientId != null) {
      queryParams.addAll(_queryParams('', 'ingredientId', ingredientId));
    }
    if (supplierId != null) {
      queryParams.addAll(_queryParams('', 'supplierId', supplierId));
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

  /// List historical supplier price observations
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId (required):
  ///
  /// * [String] ingredientId:
  ///
  /// * [String] supplierId:
  ///
  /// * [int] limit:
  Future<List<PriceHistoryDTO>?> listPriceHistory(String restaurantId, { String? ingredientId, String? supplierId, int? limit, Future<void>? abortTrigger, }) async {
    final response = await listPriceHistoryWithHttpInfo(restaurantId, ingredientId: ingredientId, supplierId: supplierId, limit: limit, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      final responseBody = await _decodeBodyBytes(response);
      return (await apiClient.deserializeAsync(responseBody, 'List<PriceHistoryDTO>') as List)
        .cast<PriceHistoryDTO>()
        .toList(growable: false);

    }
    return null;
  }

  /// List purchase records
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId (required):
  ///
  /// * [int] limit:
  Future<Response> listPurchasesWithHttpInfo(String restaurantId, { int? limit, Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/restaurants/{restaurantId}/purchases'
      .replaceAll('{restaurantId}', restaurantId);

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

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

  /// List purchase records
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId (required):
  ///
  /// * [int] limit:
  Future<List<PurchaseRecordDTO>?> listPurchases(String restaurantId, { int? limit, Future<void>? abortTrigger, }) async {
    final response = await listPurchasesWithHttpInfo(restaurantId, limit: limit, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      final responseBody = await _decodeBodyBytes(response);
      return (await apiClient.deserializeAsync(responseBody, 'List<PurchaseRecordDTO>') as List)
        .cast<PurchaseRecordDTO>()
        .toList(growable: false);

    }
    return null;
  }

  /// List supplier product SKUs and package definitions
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId (required):
  Future<Response> listSupplierProductsWithHttpInfo(String restaurantId, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/restaurants/{restaurantId}/supplier-products'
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

  /// List supplier product SKUs and package definitions
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId (required):
  Future<List<SupplierProductDTO>?> listSupplierProducts(String restaurantId, { Future<void>? abortTrigger, }) async {
    final response = await listSupplierProductsWithHttpInfo(restaurantId, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      final responseBody = await _decodeBodyBytes(response);
      return (await apiClient.deserializeAsync(responseBody, 'List<SupplierProductDTO>') as List)
        .cast<SupplierProductDTO>()
        .toList(growable: false);

    }
    return null;
  }

  /// List suppliers for a restaurant
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId (required):
  Future<Response> listSuppliersWithHttpInfo(String restaurantId, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/restaurants/{restaurantId}/suppliers'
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

  /// List suppliers for a restaurant
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId (required):
  Future<List<SupplierDTO>?> listSuppliers(String restaurantId, { Future<void>? abortTrigger, }) async {
    final response = await listSuppliersWithHttpInfo(restaurantId, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      final responseBody = await _decodeBodyBytes(response);
      return (await apiClient.deserializeAsync(responseBody, 'List<SupplierDTO>') as List)
        .cast<SupplierDTO>()
        .toList(growable: false);

    }
    return null;
  }

  /// Update a supplier
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId (required):
  ///
  /// * [String] supplierId (required):
  ///
  /// * [SupplierInputBody] supplierInputBody (required):
  Future<Response> updateSupplierWithHttpInfo(String restaurantId, String supplierId, SupplierInputBody supplierInputBody, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/restaurants/{restaurantId}/suppliers/{supplierId}'
      .replaceAll('{restaurantId}', restaurantId)
      .replaceAll('{supplierId}', supplierId);

    // ignore: prefer_final_locals
    Object? postBody = supplierInputBody;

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

  /// Update a supplier
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId (required):
  ///
  /// * [String] supplierId (required):
  ///
  /// * [SupplierInputBody] supplierInputBody (required):
  Future<SupplierDTO?> updateSupplier(String restaurantId, String supplierId, SupplierInputBody supplierInputBody, { Future<void>? abortTrigger, }) async {
    final response = await updateSupplierWithHttpInfo(restaurantId, supplierId, supplierInputBody, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'SupplierDTO',) as SupplierDTO;
    
    }
    return null;
  }
}

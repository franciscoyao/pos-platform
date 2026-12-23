//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;


class MenusApi {
  MenusApi([ApiClient? apiClient]) : apiClient = apiClient ?? defaultApiClient;

  final ApiClient apiClient;

  /// Archive a menu category
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] categoryId (required):
  Future<Response> archiveCategoryWithHttpInfo(String categoryId, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/categories/{categoryId}'
      .replaceAll('{categoryId}', categoryId);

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

  /// Archive a menu category
  ///
  /// Parameters:
  ///
  /// * [String] categoryId (required):
  Future<void> archiveCategory(String categoryId, { Future<void>? abortTrigger, }) async {
    final response = await archiveCategoryWithHttpInfo(categoryId, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
  }

  /// Archive a product
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] productId (required):
  Future<Response> archiveProductWithHttpInfo(String productId, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/products/{productId}'
      .replaceAll('{productId}', productId);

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

  /// Archive a product
  ///
  /// Parameters:
  ///
  /// * [String] productId (required):
  Future<void> archiveProduct(String productId, { Future<void>? abortTrigger, }) async {
    final response = await archiveProductWithHttpInfo(productId, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
  }

  /// Update prices for multiple products of a restaurant
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId (required):
  ///
  /// * [BulkUpdateProductPricesRequest] bulkUpdateProductPricesRequest (required):
  Future<Response> bulkUpdateProductPricesWithHttpInfo(String restaurantId, BulkUpdateProductPricesRequest bulkUpdateProductPricesRequest, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/restaurants/{restaurantId}/product-prices'
      .replaceAll('{restaurantId}', restaurantId);

    // ignore: prefer_final_locals
    Object? postBody = bulkUpdateProductPricesRequest;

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

  /// Update prices for multiple products of a restaurant
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId (required):
  ///
  /// * [BulkUpdateProductPricesRequest] bulkUpdateProductPricesRequest (required):
  Future<List<ProductDTO>?> bulkUpdateProductPrices(String restaurantId, BulkUpdateProductPricesRequest bulkUpdateProductPricesRequest, { Future<void>? abortTrigger, }) async {
    final response = await bulkUpdateProductPricesWithHttpInfo(restaurantId, bulkUpdateProductPricesRequest, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      final responseBody = await _decodeBodyBytes(response);
      return (await apiClient.deserializeAsync(responseBody, 'List<ProductDTO>') as List)
        .cast<ProductDTO>()
        .toList(growable: false);

    }
    return null;
  }

  /// Clone a product to another menu of the same restaurant
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] productId (required):
  ///
  /// * [CloneProductRequest] cloneProductRequest (required):
  Future<Response> cloneProductWithHttpInfo(String productId, CloneProductRequest cloneProductRequest, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/products/{productId}/clone'
      .replaceAll('{productId}', productId);

    // ignore: prefer_final_locals
    Object? postBody = cloneProductRequest;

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

  /// Clone a product to another menu of the same restaurant
  ///
  /// Parameters:
  ///
  /// * [String] productId (required):
  ///
  /// * [CloneProductRequest] cloneProductRequest (required):
  Future<ProductDTO?> cloneProduct(String productId, CloneProductRequest cloneProductRequest, { Future<void>? abortTrigger, }) async {
    final response = await cloneProductWithHttpInfo(productId, cloneProductRequest, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'ProductDTO',) as ProductDTO;
    
    }
    return null;
  }

  /// Create a menu category
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] menuId (required):
  ///
  /// * [CreateCategoryRequest] createCategoryRequest (required):
  Future<Response> createCategoryWithHttpInfo(String menuId, CreateCategoryRequest createCategoryRequest, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/menus/{menuId}/categories'
      .replaceAll('{menuId}', menuId);

    // ignore: prefer_final_locals
    Object? postBody = createCategoryRequest;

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

  /// Create a menu category
  ///
  /// Parameters:
  ///
  /// * [String] menuId (required):
  ///
  /// * [CreateCategoryRequest] createCategoryRequest (required):
  Future<CategoryDTO?> createCategory(String menuId, CreateCategoryRequest createCategoryRequest, { Future<void>? abortTrigger, }) async {
    final response = await createCategoryWithHttpInfo(menuId, createCategoryRequest, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'CategoryDTO',) as CategoryDTO;
    
    }
    return null;
  }

  /// Create (or rename) the Dine-In or Takeaway menu of a restaurant
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId (required):
  ///
  /// * [CreateMenuRequest] createMenuRequest (required):
  Future<Response> createMenuWithHttpInfo(String restaurantId, CreateMenuRequest createMenuRequest, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/restaurants/{restaurantId}/menus'
      .replaceAll('{restaurantId}', restaurantId);

    // ignore: prefer_final_locals
    Object? postBody = createMenuRequest;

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

  /// Create (or rename) the Dine-In or Takeaway menu of a restaurant
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId (required):
  ///
  /// * [CreateMenuRequest] createMenuRequest (required):
  Future<MenuDetailDTO?> createMenu(String restaurantId, CreateMenuRequest createMenuRequest, { Future<void>? abortTrigger, }) async {
    final response = await createMenuWithHttpInfo(restaurantId, createMenuRequest, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'MenuDetailDTO',) as MenuDetailDTO;
    
    }
    return null;
  }

  /// Create a product on a menu
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] menuId (required):
  ///
  /// * [ProductBody] productBody (required):
  Future<Response> createProductWithHttpInfo(String menuId, ProductBody productBody, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/menus/{menuId}/products'
      .replaceAll('{menuId}', menuId);

    // ignore: prefer_final_locals
    Object? postBody = productBody;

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

  /// Create a product on a menu
  ///
  /// Parameters:
  ///
  /// * [String] menuId (required):
  ///
  /// * [ProductBody] productBody (required):
  Future<ProductDTO?> createProduct(String menuId, ProductBody productBody, { Future<void>? abortTrigger, }) async {
    final response = await createProductWithHttpInfo(menuId, productBody, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'ProductDTO',) as ProductDTO;
    
    }
    return null;
  }

  /// Get a menu with categories and products
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] menuId (required):
  Future<Response> getMenuWithHttpInfo(String menuId, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/menus/{menuId}'
      .replaceAll('{menuId}', menuId);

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

  /// Get a menu with categories and products
  ///
  /// Parameters:
  ///
  /// * [String] menuId (required):
  Future<MenuDetailDTO?> getMenu(String menuId, { Future<void>? abortTrigger, }) async {
    final response = await getMenuWithHttpInfo(menuId, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'MenuDetailDTO',) as MenuDetailDTO;
    
    }
    return null;
  }

  /// List published versions of a menu
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] menuId (required):
  Future<Response> listMenuVersionsWithHttpInfo(String menuId, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/menus/{menuId}/versions'
      .replaceAll('{menuId}', menuId);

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

  /// List published versions of a menu
  ///
  /// Parameters:
  ///
  /// * [String] menuId (required):
  Future<List<MenuVersionDTO>?> listMenuVersions(String menuId, { Future<void>? abortTrigger, }) async {
    final response = await listMenuVersionsWithHttpInfo(menuId, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      final responseBody = await _decodeBodyBytes(response);
      return (await apiClient.deserializeAsync(responseBody, 'List<MenuVersionDTO>') as List)
        .cast<MenuVersionDTO>()
        .toList(growable: false);

    }
    return null;
  }

  /// List the Dine-In and Takeaway menus of a restaurant
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId (required):
  Future<Response> listMenusWithHttpInfo(String restaurantId, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/restaurants/{restaurantId}/menus'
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

  /// List the Dine-In and Takeaway menus of a restaurant
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId (required):
  Future<List<MenuDetailDTO>?> listMenus(String restaurantId, { Future<void>? abortTrigger, }) async {
    final response = await listMenusWithHttpInfo(restaurantId, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      final responseBody = await _decodeBodyBytes(response);
      return (await apiClient.deserializeAsync(responseBody, 'List<MenuDetailDTO>') as List)
        .cast<MenuDetailDTO>()
        .toList(growable: false);

    }
    return null;
  }

  /// Reorder categories of a menu
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] menuId (required):
  ///
  /// * [ReorderCategoriesRequest] reorderCategoriesRequest (required):
  Future<Response> reorderCategoriesWithHttpInfo(String menuId, ReorderCategoriesRequest reorderCategoriesRequest, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/menus/{menuId}/categories/reorder'
      .replaceAll('{menuId}', menuId);

    // ignore: prefer_final_locals
    Object? postBody = reorderCategoriesRequest;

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

  /// Reorder categories of a menu
  ///
  /// Parameters:
  ///
  /// * [String] menuId (required):
  ///
  /// * [ReorderCategoriesRequest] reorderCategoriesRequest (required):
  Future<List<CategoryDTO>?> reorderCategories(String menuId, ReorderCategoriesRequest reorderCategoriesRequest, { Future<void>? abortTrigger, }) async {
    final response = await reorderCategoriesWithHttpInfo(menuId, reorderCategoriesRequest, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      final responseBody = await _decodeBodyBytes(response);
      return (await apiClient.deserializeAsync(responseBody, 'List<CategoryDTO>') as List)
        .cast<CategoryDTO>()
        .toList(growable: false);

    }
    return null;
  }

  /// Restore a published menu version and publish it as a new version
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] menuId (required):
  ///
  /// * [int] version (required):
  ///
  /// * [RestoreMenuVersionRequest] restoreMenuVersionRequest (required):
  Future<Response> restoreMenuVersionWithHttpInfo(String menuId, int version, RestoreMenuVersionRequest restoreMenuVersionRequest, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/menus/{menuId}/versions/{version}/restore'
      .replaceAll('{menuId}', menuId)
      .replaceAll('{version}', version.toString());

    // ignore: prefer_final_locals
    Object? postBody = restoreMenuVersionRequest;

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

  /// Restore a published menu version and publish it as a new version
  ///
  /// Parameters:
  ///
  /// * [String] menuId (required):
  ///
  /// * [int] version (required):
  ///
  /// * [RestoreMenuVersionRequest] restoreMenuVersionRequest (required):
  Future<MenuDetailDTO?> restoreMenuVersion(String menuId, int version, RestoreMenuVersionRequest restoreMenuVersionRequest, { Future<void>? abortTrigger, }) async {
    final response = await restoreMenuVersionWithHttpInfo(menuId, version, restoreMenuVersionRequest, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'MenuDetailDTO',) as MenuDetailDTO;
    
    }
    return null;
  }

  /// Set menu availability schedule
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] menuId (required):
  ///
  /// * [SetMenuScheduleRequest] setMenuScheduleRequest (required):
  Future<Response> setMenuScheduleWithHttpInfo(String menuId, SetMenuScheduleRequest setMenuScheduleRequest, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/menus/{menuId}/schedule'
      .replaceAll('{menuId}', menuId);

    // ignore: prefer_final_locals
    Object? postBody = setMenuScheduleRequest;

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

  /// Set menu availability schedule
  ///
  /// Parameters:
  ///
  /// * [String] menuId (required):
  ///
  /// * [SetMenuScheduleRequest] setMenuScheduleRequest (required):
  Future<MenuDetailDTO?> setMenuSchedule(String menuId, SetMenuScheduleRequest setMenuScheduleRequest, { Future<void>? abortTrigger, }) async {
    final response = await setMenuScheduleWithHttpInfo(menuId, setMenuScheduleRequest, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'MenuDetailDTO',) as MenuDetailDTO;
    
    }
    return null;
  }

  /// Move a menu between draft, published and archived
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] menuId (required):
  ///
  /// * [SetMenuStatusRequest] setMenuStatusRequest (required):
  Future<Response> setMenuStatusWithHttpInfo(String menuId, SetMenuStatusRequest setMenuStatusRequest, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/menus/{menuId}/status'
      .replaceAll('{menuId}', menuId);

    // ignore: prefer_final_locals
    Object? postBody = setMenuStatusRequest;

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

  /// Move a menu between draft, published and archived
  ///
  /// Parameters:
  ///
  /// * [String] menuId (required):
  ///
  /// * [SetMenuStatusRequest] setMenuStatusRequest (required):
  Future<MenuDetailDTO?> setMenuStatus(String menuId, SetMenuStatusRequest setMenuStatusRequest, { Future<void>? abortTrigger, }) async {
    final response = await setMenuStatusWithHttpInfo(menuId, setMenuStatusRequest, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'MenuDetailDTO',) as MenuDetailDTO;
    
    }
    return null;
  }

  /// Enable or disable a product
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] productId (required):
  ///
  /// * [SetProductEnabledRequest] setProductEnabledRequest (required):
  Future<Response> setProductEnabledWithHttpInfo(String productId, SetProductEnabledRequest setProductEnabledRequest, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/products/{productId}/enabled'
      .replaceAll('{productId}', productId);

    // ignore: prefer_final_locals
    Object? postBody = setProductEnabledRequest;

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

  /// Enable or disable a product
  ///
  /// Parameters:
  ///
  /// * [String] productId (required):
  ///
  /// * [SetProductEnabledRequest] setProductEnabledRequest (required):
  Future<ProductDTO?> setProductEnabled(String productId, SetProductEnabledRequest setProductEnabledRequest, { Future<void>? abortTrigger, }) async {
    final response = await setProductEnabledWithHttpInfo(productId, setProductEnabledRequest, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'ProductDTO',) as ProductDTO;
    
    }
    return null;
  }

  /// Assign modifier groups to a product
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] productId (required):
  ///
  /// * [SetProductModifierGroupsRequest] setProductModifierGroupsRequest (required):
  Future<Response> setProductModifierGroupsWithHttpInfo(String productId, SetProductModifierGroupsRequest setProductModifierGroupsRequest, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/products/{productId}/modifier-groups'
      .replaceAll('{productId}', productId);

    // ignore: prefer_final_locals
    Object? postBody = setProductModifierGroupsRequest;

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

  /// Assign modifier groups to a product
  ///
  /// Parameters:
  ///
  /// * [String] productId (required):
  ///
  /// * [SetProductModifierGroupsRequest] setProductModifierGroupsRequest (required):
  Future<ProductDTO?> setProductModifierGroups(String productId, SetProductModifierGroupsRequest setProductModifierGroupsRequest, { Future<void>? abortTrigger, }) async {
    final response = await setProductModifierGroupsWithHttpInfo(productId, setProductModifierGroupsRequest, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'ProductDTO',) as ProductDTO;
    
    }
    return null;
  }

  /// Mark a product In Stock or Sold Out
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] productId (required):
  ///
  /// * [SetProductStockRequest] setProductStockRequest (required):
  Future<Response> setProductStockWithHttpInfo(String productId, SetProductStockRequest setProductStockRequest, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/products/{productId}/stock'
      .replaceAll('{productId}', productId);

    // ignore: prefer_final_locals
    Object? postBody = setProductStockRequest;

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

  /// Mark a product In Stock or Sold Out
  ///
  /// Parameters:
  ///
  /// * [String] productId (required):
  ///
  /// * [SetProductStockRequest] setProductStockRequest (required):
  Future<ProductDTO?> setProductStock(String productId, SetProductStockRequest setProductStockRequest, { Future<void>? abortTrigger, }) async {
    final response = await setProductStockWithHttpInfo(productId, setProductStockRequest, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'ProductDTO',) as ProductDTO;
    
    }
    return null;
  }

  /// Share a product as a linked copy across menus and locations
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] productId (required):
  ///
  /// * [ShareProductRequest] shareProductRequest (required):
  Future<Response> shareProductWithHttpInfo(String productId, ShareProductRequest shareProductRequest, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/products/{productId}/share'
      .replaceAll('{productId}', productId);

    // ignore: prefer_final_locals
    Object? postBody = shareProductRequest;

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

  /// Share a product as a linked copy across menus and locations
  ///
  /// Parameters:
  ///
  /// * [String] productId (required):
  ///
  /// * [ShareProductRequest] shareProductRequest (required):
  Future<List<ProductDTO>?> shareProduct(String productId, ShareProductRequest shareProductRequest, { Future<void>? abortTrigger, }) async {
    final response = await shareProductWithHttpInfo(productId, shareProductRequest, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      final responseBody = await _decodeBodyBytes(response);
      return (await apiClient.deserializeAsync(responseBody, 'List<ProductDTO>') as List)
        .cast<ProductDTO>()
        .toList(growable: false);

    }
    return null;
  }

  /// Rename a menu category
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] categoryId (required):
  ///
  /// * [UpdateCategoryRequest] updateCategoryRequest (required):
  Future<Response> updateCategoryWithHttpInfo(String categoryId, UpdateCategoryRequest updateCategoryRequest, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/categories/{categoryId}'
      .replaceAll('{categoryId}', categoryId);

    // ignore: prefer_final_locals
    Object? postBody = updateCategoryRequest;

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

  /// Rename a menu category
  ///
  /// Parameters:
  ///
  /// * [String] categoryId (required):
  ///
  /// * [UpdateCategoryRequest] updateCategoryRequest (required):
  Future<CategoryDTO?> updateCategory(String categoryId, UpdateCategoryRequest updateCategoryRequest, { Future<void>? abortTrigger, }) async {
    final response = await updateCategoryWithHttpInfo(categoryId, updateCategoryRequest, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'CategoryDTO',) as CategoryDTO;
    
    }
    return null;
  }

  /// Edit a product
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] productId (required):
  ///
  /// * [ProductBody] productBody (required):
  Future<Response> updateProductWithHttpInfo(String productId, ProductBody productBody, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/products/{productId}'
      .replaceAll('{productId}', productId);

    // ignore: prefer_final_locals
    Object? postBody = productBody;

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

  /// Edit a product
  ///
  /// Parameters:
  ///
  /// * [String] productId (required):
  ///
  /// * [ProductBody] productBody (required):
  Future<ProductDTO?> updateProduct(String productId, ProductBody productBody, { Future<void>? abortTrigger, }) async {
    final response = await updateProductWithHttpInfo(productId, productBody, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'ProductDTO',) as ProductDTO;
    
    }
    return null;
  }
}

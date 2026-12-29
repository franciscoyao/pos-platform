//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;


class PrintingApi {
  PrintingApi([ApiClient? apiClient]) : apiClient = apiClient ?? defaultApiClient;

  final ApiClient apiClient;

  /// Atomically claim the next pending print job for a local print worker
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId (required):
  ///
  /// * [ClaimPrintJobRequest] claimPrintJobRequest (required):
  Future<Response> claimPrintJobWithHttpInfo(String restaurantId, ClaimPrintJobRequest claimPrintJobRequest, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/restaurants/{restaurantId}/print-jobs/claim'
      .replaceAll('{restaurantId}', restaurantId);

    // ignore: prefer_final_locals
    Object? postBody = claimPrintJobRequest;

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

  /// Atomically claim the next pending print job for a local print worker
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId (required):
  ///
  /// * [ClaimPrintJobRequest] claimPrintJobRequest (required):
  Future<ClaimPrintJobResponse?> claimPrintJob(String restaurantId, ClaimPrintJobRequest claimPrintJobRequest, { Future<void>? abortTrigger, }) async {
    final response = await claimPrintJobWithHttpInfo(restaurantId, claimPrintJobRequest, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'ClaimPrintJobResponse',) as ClaimPrintJobResponse;
    
    }
    return null;
  }

  /// Report the outcome of a claimed print job
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] jobId (required):
  ///
  /// * [CompletePrintJobRequest] completePrintJobRequest (required):
  Future<Response> completePrintJobWithHttpInfo(String jobId, CompletePrintJobRequest completePrintJobRequest, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/print-jobs/{jobId}/complete'
      .replaceAll('{jobId}', jobId);

    // ignore: prefer_final_locals
    Object? postBody = completePrintJobRequest;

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

  /// Report the outcome of a claimed print job
  ///
  /// Parameters:
  ///
  /// * [String] jobId (required):
  ///
  /// * [CompletePrintJobRequest] completePrintJobRequest (required):
  Future<PrintJobDTO?> completePrintJob(String jobId, CompletePrintJobRequest completePrintJobRequest, { Future<void>? abortTrigger, }) async {
    final response = await completePrintJobWithHttpInfo(jobId, completePrintJobRequest, abortTrigger: abortTrigger,);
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

  /// Configure an ESC/POS printer (LAN, Wi-Fi, Bluetooth or USB)
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId (required):
  ///
  /// * [CreatePrinterRequest] createPrinterRequest (required):
  Future<Response> createPrinterWithHttpInfo(String restaurantId, CreatePrinterRequest createPrinterRequest, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/restaurants/{restaurantId}/printers'
      .replaceAll('{restaurantId}', restaurantId);

    // ignore: prefer_final_locals
    Object? postBody = createPrinterRequest;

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

  /// Configure an ESC/POS printer (LAN, Wi-Fi, Bluetooth or USB)
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId (required):
  ///
  /// * [CreatePrinterRequest] createPrinterRequest (required):
  Future<PrinterDTO?> createPrinter(String restaurantId, CreatePrinterRequest createPrinterRequest, { Future<void>? abortTrigger, }) async {
    final response = await createPrinterWithHttpInfo(restaurantId, createPrinterRequest, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'PrinterDTO',) as PrinterDTO;
    
    }
    return null;
  }

  /// Remove a printer configuration
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] printerId (required):
  Future<Response> deletePrinterWithHttpInfo(String printerId, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/printers/{printerId}'
      .replaceAll('{printerId}', printerId);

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

  /// Remove a printer configuration
  ///
  /// Parameters:
  ///
  /// * [String] printerId (required):
  Future<void> deletePrinter(String printerId, { Future<void>? abortTrigger, }) async {
    final response = await deletePrinterWithHttpInfo(printerId, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
  }

  /// List recent print jobs and their status
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId (required):
  Future<Response> listPrintJobsWithHttpInfo(String restaurantId, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/restaurants/{restaurantId}/print-jobs'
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

  /// List recent print jobs and their status
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId (required):
  Future<List<PrintJobDTO>?> listPrintJobs(String restaurantId, { Future<void>? abortTrigger, }) async {
    final response = await listPrintJobsWithHttpInfo(restaurantId, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      final responseBody = await _decodeBodyBytes(response);
      return (await apiClient.deserializeAsync(responseBody, 'List<PrintJobDTO>') as List)
        .cast<PrintJobDTO>()
        .toList(growable: false);

    }
    return null;
  }

  /// List configured printers for a restaurant
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId (required):
  Future<Response> listPrintersWithHttpInfo(String restaurantId, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/restaurants/{restaurantId}/printers'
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

  /// List configured printers for a restaurant
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId (required):
  Future<List<PrinterDTO>?> listPrinters(String restaurantId, { Future<void>? abortTrigger, }) async {
    final response = await listPrintersWithHttpInfo(restaurantId, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      final responseBody = await _decodeBodyBytes(response);
      return (await apiClient.deserializeAsync(responseBody, 'List<PrinterDTO>') as List)
        .cast<PrinterDTO>()
        .toList(growable: false);

    }
    return null;
  }

  /// List Kitchen, Bar and Cashier receiving/printing settings
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId (required):
  Future<Response> listStationSettingsWithHttpInfo(String restaurantId, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/restaurants/{restaurantId}/station-settings'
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

  /// List Kitchen, Bar and Cashier receiving/printing settings
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId (required):
  Future<List<StationSettingDTO>?> listStationSettings(String restaurantId, { Future<void>? abortTrigger, }) async {
    final response = await listStationSettingsWithHttpInfo(restaurantId, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      final responseBody = await _decodeBodyBytes(response);
      return (await apiClient.deserializeAsync(responseBody, 'List<StationSettingDTO>') as List)
        .cast<StationSettingDTO>()
        .toList(growable: false);

    }
    return null;
  }

  /// Queue a test page for a printer (printed by the local print worker)
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] printerId (required):
  ///
  /// * [PrintTestPageRequest] printTestPageRequest (required):
  Future<Response> printTestPageWithHttpInfo(String printerId, PrintTestPageRequest printTestPageRequest, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/printers/{printerId}/test'
      .replaceAll('{printerId}', printerId);

    // ignore: prefer_final_locals
    Object? postBody = printTestPageRequest;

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

  /// Queue a test page for a printer (printed by the local print worker)
  ///
  /// Parameters:
  ///
  /// * [String] printerId (required):
  ///
  /// * [PrintTestPageRequest] printTestPageRequest (required):
  Future<PrintJobDTO?> printTestPage(String printerId, PrintTestPageRequest printTestPageRequest, { Future<void>? abortTrigger, }) async {
    final response = await printTestPageWithHttpInfo(printerId, printTestPageRequest, abortTrigger: abortTrigger,);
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

  /// Queue a reprint of a KDS ticket to its station printer
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] ticketId (required):
  ///
  /// * [ReprintTicketRequest] reprintTicketRequest (required):
  Future<Response> reprintTicketWithHttpInfo(String ticketId, ReprintTicketRequest reprintTicketRequest, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/kds/tickets/{ticketId}/reprint'
      .replaceAll('{ticketId}', ticketId);

    // ignore: prefer_final_locals
    Object? postBody = reprintTicketRequest;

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

  /// Queue a reprint of a KDS ticket to its station printer
  ///
  /// Parameters:
  ///
  /// * [String] ticketId (required):
  ///
  /// * [ReprintTicketRequest] reprintTicketRequest (required):
  Future<List<PrintJobDTO>?> reprintTicket(String ticketId, ReprintTicketRequest reprintTicketRequest, { Future<void>? abortTrigger, }) async {
    final response = await reprintTicketWithHttpInfo(ticketId, reprintTicketRequest, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      final responseBody = await _decodeBodyBytes(response);
      return (await apiClient.deserializeAsync(responseBody, 'List<PrintJobDTO>') as List)
        .cast<PrintJobDTO>()
        .toList(growable: false);

    }
    return null;
  }

  /// Record staff review of an uncertain or failed print job
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] jobId (required):
  ///
  /// * [ResolvePrintJobRequest] resolvePrintJobRequest (required):
  Future<Response> resolvePrintJobWithHttpInfo(String jobId, ResolvePrintJobRequest resolvePrintJobRequest, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/print-jobs/{jobId}/resolve'
      .replaceAll('{jobId}', jobId);

    // ignore: prefer_final_locals
    Object? postBody = resolvePrintJobRequest;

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

  /// Record staff review of an uncertain or failed print job
  ///
  /// Parameters:
  ///
  /// * [String] jobId (required):
  ///
  /// * [ResolvePrintJobRequest] resolvePrintJobRequest (required):
  Future<PrintJobDTO?> resolvePrintJob(String jobId, ResolvePrintJobRequest resolvePrintJobRequest, { Future<void>? abortTrigger, }) async {
    final response = await resolvePrintJobWithHttpInfo(jobId, resolvePrintJobRequest, abortTrigger: abortTrigger,);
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

  /// Manually re-queue a failed or needs-review print job
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] jobId (required):
  Future<Response> retryPrintJobWithHttpInfo(String jobId, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/print-jobs/{jobId}/retry'
      .replaceAll('{jobId}', jobId);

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

  /// Manually re-queue a failed or needs-review print job
  ///
  /// Parameters:
  ///
  /// * [String] jobId (required):
  Future<PrintJobDTO?> retryPrintJob(String jobId, { Future<void>? abortTrigger, }) async {
    final response = await retryPrintJobWithHttpInfo(jobId, abortTrigger: abortTrigger,);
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

  /// Enable or disable a printer
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] printerId (required):
  ///
  /// * [SetPrinterEnabledRequest] setPrinterEnabledRequest (required):
  Future<Response> setPrinterEnabledWithHttpInfo(String printerId, SetPrinterEnabledRequest setPrinterEnabledRequest, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/printers/{printerId}/enabled'
      .replaceAll('{printerId}', printerId);

    // ignore: prefer_final_locals
    Object? postBody = setPrinterEnabledRequest;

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

  /// Enable or disable a printer
  ///
  /// Parameters:
  ///
  /// * [String] printerId (required):
  ///
  /// * [SetPrinterEnabledRequest] setPrinterEnabledRequest (required):
  Future<PrinterDTO?> setPrinterEnabled(String printerId, SetPrinterEnabledRequest setPrinterEnabledRequest, { Future<void>? abortTrigger, }) async {
    final response = await setPrinterEnabledWithHttpInfo(printerId, setPrinterEnabledRequest, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'PrinterDTO',) as PrinterDTO;
    
    }
    return null;
  }

  /// Update a printer configuration
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] printerId (required):
  ///
  /// * [UpdatePrinterRequest] updatePrinterRequest (required):
  Future<Response> updatePrinterWithHttpInfo(String printerId, UpdatePrinterRequest updatePrinterRequest, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/printers/{printerId}'
      .replaceAll('{printerId}', printerId);

    // ignore: prefer_final_locals
    Object? postBody = updatePrinterRequest;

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

  /// Update a printer configuration
  ///
  /// Parameters:
  ///
  /// * [String] printerId (required):
  ///
  /// * [UpdatePrinterRequest] updatePrinterRequest (required):
  Future<PrinterDTO?> updatePrinter(String printerId, UpdatePrinterRequest updatePrinterRequest, { Future<void>? abortTrigger, }) async {
    final response = await updatePrinterWithHttpInfo(printerId, updatePrinterRequest, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'PrinterDTO',) as PrinterDTO;
    
    }
    return null;
  }

  /// Update Kitchen, Bar or Cashier receiving/printing settings
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId (required):
  ///
  /// * [String] station (required):
  ///
  /// * [UpdateStationSettingRequest] updateStationSettingRequest (required):
  Future<Response> updateStationSettingWithHttpInfo(String restaurantId, String station, UpdateStationSettingRequest updateStationSettingRequest, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/restaurants/{restaurantId}/station-settings/{station}'
      .replaceAll('{restaurantId}', restaurantId)
      .replaceAll('{station}', station);

    // ignore: prefer_final_locals
    Object? postBody = updateStationSettingRequest;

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

  /// Update Kitchen, Bar or Cashier receiving/printing settings
  ///
  /// Parameters:
  ///
  /// * [String] restaurantId (required):
  ///
  /// * [String] station (required):
  ///
  /// * [UpdateStationSettingRequest] updateStationSettingRequest (required):
  Future<StationSettingDTO?> updateStationSetting(String restaurantId, String station, UpdateStationSettingRequest updateStationSettingRequest, { Future<void>? abortTrigger, }) async {
    final response = await updateStationSettingWithHttpInfo(restaurantId, station, updateStationSettingRequest, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'StationSettingDTO',) as StationSettingDTO;
    
    }
    return null;
  }
}

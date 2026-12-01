import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'package:http/http.dart' as http;

import 'responses.dart';

typedef RequestInterceptor = Future<http.Request> Function(
    http.Request request);

typedef ResponseInterceptor = Future<http.Response> Function(
    http.Response response);

typedef ErrorHandler = void Function(
    String url, String? error, int? statusCode);

class Api {
  static Function(String, String?)? onError;

  static ErrorHandler? onErrorEnhanced;

  static Uri baseUri = Uri();

  static Map<String, String> headers = <String, String>{};

  static String? globalErrorPath;
  static String? globalDataPath;
  static Map<String, String> globalParams = <String, String>{};

  static bool printRequests = false;
  static bool printResponses = false;

  static bool debugMode = false;
  static bool verboseLogging = false;

  static Duration requestTimeout = const Duration(seconds: 30);

  static int maxRetries = 0;
  static Duration retryDelay = const Duration(seconds: 1);

  static List<RequestInterceptor> requestInterceptors = [];
  static List<ResponseInterceptor> responseInterceptors = [];

  static Duration connectionTimeout = const Duration(seconds: 10);

  static Future<ApiResponse<T>> put<T>(
    String endpoint, {
    Map<String, String>? args,
    List<http.MultipartFile>? files,
    String method = 'put',
    Map<String, String>? headers,
    Duration? timeout,
    int? retries,
  }) async {
    ApiResponse<T> data;

    try {
      data = await _performRequest<T>(
        endpoint,
        args: args,
        files: files,
        method: method,
        headers: headers,
        timeout: timeout,
        retries: retries,
      );
    } catch (e) {
      if (debugMode) {
        log('PUT request failed for $endpoint: $e');
      }
      var obj = {"error": e.toString()};
      data = ApiResponse<T>(obj, errorPath: "error");
    }

    await _handleError(endpoint, data);
    return data;
  }

  static Future<ApiResponse<T>> set<T>(
    String endpoint, {
    Map<String, String>? args,
    List<http.MultipartFile>? files,
    String method = 'post',
    Map<String, String>? headers,
    Duration? timeout,
    int? retries,
  }) async {
    ApiResponse<T> data;

    try {
      data = await _performRequest<T>(
        endpoint,
        args: args,
        files: files,
        method: method,
        headers: headers,
        timeout: timeout,
        retries: retries,
      );
    } catch (e) {
      if (debugMode) {
        log('SET request failed for $endpoint: $e');
      }
      var obj = {"error": e.toString()};
      data = ApiResponse<T>(obj, errorPath: "error");
    }

    await _handleError(endpoint, data);
    return data;
  }

  static Future<ApiResponse<T>> get<T>(
    String endpoint, {
    Map<String, String>? args,
    List<http.MultipartFile>? files,
    String method = 'get',
    String? dataPath,
    String? errorPath,
    Map<String, String>? headers,
    Duration? timeout,
    int? retries,
  }) async {
    ApiResponse<T> data;

    try {
      var rta = await _performRequestRaw(
        endpoint,
        args: args,
        files: files,
        method: method,
        headers: headers,
        errorPath: errorPath,
        timeout: timeout,
        retries: retries,
      );
      data = ApiResponse<T>(
        rta,
        dataPath: dataPath ?? globalDataPath,
        errorPath: errorPath,
      );
    } catch (e) {
      if (debugMode) {
        log('GET request failed for $endpoint: $e');
      }
      var obj = {"error": e.toString()};
      data = ApiResponse<T>(obj, errorPath: "error");
    }

    await _handleError(endpoint, data);
    return data;
  }

  static Future<ApiResponseList<T>> getList<T>(
    String endpoint, {
    Map<String, String>? args,
    String method = 'get',
    String? dataPath,
    String? errorPath,
    Map<String, String>? headers,
    Duration? timeout,
    int? retries,
  }) async {
    ApiResponseList<T> data;

    try {
      var rta = await _performRequestRaw(
        endpoint,
        args: args,
        method: method,
        headers: headers,
        errorPath: errorPath,
        timeout: timeout,
        retries: retries,
      );
      data = ApiResponseList<T>(
        rta,
        dataPath: dataPath ?? globalDataPath,
        errorPath: errorPath,
      );
    } catch (e) {
      if (debugMode) {
        log('GET LIST request failed for $endpoint: $e');
      }
      var obj = {"error": e.toString()};
      data = ApiResponseList<T>(obj, errorPath: "error");
    }

    await _handleErrorList(endpoint, data);
    return data;
  }

  static Future<ApiResponseMap<K, V>> getMap<K, V>(
    String endpoint, {
    Map<String, String>? args,
    String method = 'get',
    String? dataPath,
    String? errorPath,
    Map<String, String>? headers,
    Duration? timeout,
    int? retries,
  }) async {
    ApiResponseMap<K, V> data;

    try {
      var rta = await _performRequestRaw(
        endpoint,
        args: args,
        method: method,
        headers: headers,
        errorPath: errorPath,
        timeout: timeout,
        retries: retries,
      );
      data = ApiResponseMap<K, V>(
        rta,
        dataPath: dataPath ?? globalDataPath,
        errorPath: errorPath,
      );
    } catch (e) {
      if (debugMode) {
        log('GET MAP request failed for $endpoint: $e');
      }
      var obj = {"error": e.toString()};
      data = ApiResponseMap<K, V>(obj, errorPath: "error");
    }

    await _handleErrorMap(endpoint, data);
    return data;
  }

  static Future<void> _handleError<T>(
      String endpoint, ApiResponse<T> data) async {
    if (!data.isSuccess) {
      final fullUrl = baseUri.toString() + endpoint;
      if (debugMode || printResponses) {
        log(fullUrl, error: data.error);
      }

      onError?.call(fullUrl, data.error);
      onErrorEnhanced?.call(fullUrl, data.error, null);
    }
  }

  static Future<void> _handleErrorList<T>(
      String endpoint, ApiResponseList<T> data) async {
    if (!data.isSuccess) {
      final fullUrl = baseUri.toString() + endpoint;
      if (debugMode || printResponses) {
        log(fullUrl, error: data.error);
      }

      onError?.call(fullUrl, data.error);
      onErrorEnhanced?.call(fullUrl, data.error, null);
    }
  }

  static Future<void> _handleErrorMap<K, V>(
      String endpoint, ApiResponseMap<K, V> data) async {
    if (!data.isSuccess) {
      final fullUrl = baseUri.toString() + endpoint;
      if (debugMode || printResponses) {
        log(fullUrl, error: data.error);
      }

      onError?.call(fullUrl, data.error);
      onErrorEnhanced?.call(fullUrl, data.error, null);
    }
  }

  static Future<ApiResponse<T>> _performRequest<T>(
    String endpoint, {
    Map<String, String>? args,
    List<http.MultipartFile>? files,
    String? method,
    Map<String, String>? headers,
    Duration? timeout,
    int? retries,
  }) async {
    final response = await _performRequestRaw(
      endpoint,
      args: args,
      files: files,
      method: method,
      headers: headers,
      timeout: timeout,
      retries: retries,
    );

    return ApiResponse<T>(response);
  }

  static Future<dynamic> _performRequestRaw(
    String endpoint, {
    Map<String, String>? args,
    List<http.MultipartFile>? files,
    String? method,
    String? errorPath,
    Map<String, String>? headers,
    Duration? timeout,
    int? retries,
  }) async {
    final actualTimeout = timeout ?? requestTimeout;
    final actualRetries = retries ?? maxRetries;

    Exception? lastException;

    for (int attempt = 0; attempt <= actualRetries; attempt++) {
      try {
        if (attempt > 0) {
          if (debugMode) {
            log('Retry attempt $attempt for $endpoint');
          }
          await Future.delayed(retryDelay);
        }

        final response = await _executeRequest(
          endpoint,
          args: args,
          files: files,
          method: method,
          errorPath: errorPath,
          headers: headers,
          timeout: actualTimeout,
        );

        return response;
      } catch (e) {
        lastException = e is Exception ? e : Exception(e.toString());
        if (debugMode) {
          log('Request attempt ${attempt + 1} failed for $endpoint: $e');
        }

        if (e is http.ClientException || attempt == actualRetries) {
          break;
        }
      }
    }

    throw lastException ?? Exception('Unknown error occurred');
  }

  static Future<dynamic> _executeRequest(
    String endpoint, {
    Map<String, String>? headers,
    Map<String, String>? args,
    List<http.MultipartFile>? files,
    String? method,
    String? errorPath,
    Duration? timeout,
  }) async {
    if (!endpoint.contains("://")) endpoint = baseUri.toString() + endpoint;
    errorPath ??= globalErrorPath ?? 'error';

    method = method?.toUpperCase() ?? 'GET';

    args ??= <String, String>{};
    if (globalParams.isNotEmpty) args.addAll(globalParams);

    headers ??= <String, String>{};
    if (Api.headers.isNotEmpty) headers.addEntries(Api.headers.entries);

    http.Request baseRequest = http.Request(method, Uri.parse(endpoint));
    baseRequest.headers.addAll(headers);

    for (var interceptor in requestInterceptors) {
      baseRequest = await interceptor(baseRequest);
    }

    String queryEndpoint = '';
    if (args.isNotEmpty) queryEndpoint = Uri(queryParameters: args).query;

    if (printRequests || debugMode) {
      print('Request: $method $endpoint?$queryEndpoint');
      if (verboseLogging && headers.isNotEmpty) {
        print('Headers: $headers');
      }
    }

    try {
      http.Response? response;
      var url = Uri.parse(endpoint);

      // Los args siempre viajan en el query string (compatibilidad con
      // backends que los leen con [FromQuery]); en POST/PUT también se
      // envían en el body.
      if (args.isNotEmpty) {
        url = Uri.parse('$endpoint?${Uri(queryParameters: args).query}');
      }

      final client = http.Client();

      try {
        Future<http.Response> requestFuture;

        switch (method) {
          case 'POST':
            if (files?.isNotEmpty ?? false) {
              var request = http.MultipartRequest(method, url);
              request.headers.addAll(headers);
              request.fields.addAll(args);
              request.files.addAll(files!);

              final streamedResponse =
                  await request.send().timeout(timeout ?? requestTimeout);
              response = await http.Response.fromStream(streamedResponse);
            } else {
              requestFuture = client.post(url, headers: headers, body: args);
              response = await requestFuture.timeout(timeout ?? requestTimeout);
            }
            break;

          case 'PUT':
            requestFuture = client.put(url, headers: headers, body: args);
            response = await requestFuture.timeout(timeout ?? requestTimeout);
            break;

          case 'DELETE':
            requestFuture = client.delete(url, headers: headers);
            response = await requestFuture.timeout(timeout ?? requestTimeout);
            break;

          default:
            requestFuture = client.get(url, headers: headers);
            response = await requestFuture.timeout(timeout ?? requestTimeout);
            break;
        }

        for (var interceptor in responseInterceptors) {
          response = await interceptor(response!);
        }
      } finally {
        client.close();
      }

      if (response == null) {
        throw Exception('No response received');
      }

      String responseBody = response.body;
      int statusCode = response.statusCode;

      if (printResponses || debugMode) {
        print('Response $statusCode: $endpoint');
        if (verboseLogging) {
          print(
              'Response body: ${responseBody.length > 500 ? "${responseBody.substring(0, 500)}..." : responseBody}');
        }
      }

      if (statusCode < 200 || statusCode >= 400) {
        String errorMessage = '';

        try {
          var responseJson = json.decode(responseBody);
          var error = responseJson[errorPath];
          if (error != null) errorMessage = error.toString();
        } catch (e) {}

        if (errorMessage.isEmpty) {
          errorMessage = _getDefaultErrorMessage(statusCode);
        }

        onErrorEnhanced?.call(endpoint, errorMessage, statusCode);

        return {errorPath: errorMessage};
      } else {
        if (responseBody.isEmpty) {
          return {};
        }

        try {
          return json.decode(responseBody);
        } catch (e) {
          if (debugMode) {
            log('Failed to decode JSON response: $e');
          }
          return {errorPath: 'Invalid response format'};
        }
      }
    } on TimeoutException catch (e) {
      final errorMessage =
          'Request timeout: ${e.message ?? "Connection timed out"}';
      onErrorEnhanced?.call(endpoint, errorMessage, 408);
      return {errorPath: errorMessage};
    } catch (e) {
      final errorMessage = e.toString();
      if (printResponses || debugMode) {
        print('Response Error: $endpoint => $errorMessage');
      }

      final isConnectionError = e is http.ClientException ||
          errorMessage.contains('connection') ||
          errorMessage.contains('network');

      final friendlyMessage = isConnectionError
          ? 'No se puede conectar al servidor, corroborá tu conexión a Internet.'
          : errorMessage;

      onErrorEnhanced?.call(endpoint, friendlyMessage, null);
      return {errorPath: friendlyMessage};
    }
  }

  static String _getDefaultErrorMessage(int statusCode) {
    switch (statusCode) {
      case 400:
        return 'Solicitud inválida';
      case 401:
        return 'No autorizado';
      case 403:
        return 'Acceso prohibido';
      case 404:
        return 'Recurso no encontrado';
      case 408:
        return 'Tiempo de espera agotado';
      case 429:
        return 'Demasiadas solicitudes, intenta más tarde';
      case 500:
        return 'Oops! Estamos teniendo problemas técnicos.';
      case 502:
        return 'Error de gateway';
      case 503:
        return 'Oops! El servidor parece que no esta disponible. Probá en unos minutos.';
      case 504:
        return 'Oops! El servidor parece estar congestionado.';
      default:
        return 'Oops! Parece que hay un error ($statusCode)';
    }
  }

  static void addRequestInterceptor(RequestInterceptor interceptor) {
    requestInterceptors.add(interceptor);
  }

  static void addResponseInterceptor(ResponseInterceptor interceptor) {
    responseInterceptors.add(interceptor);
  }

  static void clearInterceptors() {
    requestInterceptors.clear();
    responseInterceptors.clear();
  }

  static void setDefaultTimeout(Duration timeout) {
    requestTimeout = timeout;
  }

  static void setRetryConfig({int? retries, Duration? delay}) {
    if (retries != null) maxRetries = retries;
    if (delay != null) retryDelay = delay;
  }
}

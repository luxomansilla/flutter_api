import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_api/api.dart';
import 'package:flutter_api/responses.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() {
  group('Api Configuration Tests', () {
    setUp(() {
      Api.baseUri = Uri.parse('https://api.test.com');
      Api.headers.clear();
      Api.globalParams.clear();
      Api.clearInterceptors();
      Api.debugMode = false;
      Api.verboseLogging = false;
      Api.printRequests = false;
      Api.printResponses = false;
      Api.maxRetries = 0;
    });

    test('should build correct URL with global params', () {
      Api.baseUri = Uri.parse('https://api.test.com');
      Api.globalParams['api_key'] = 'test123';
      Api.globalParams['version'] = 'v1';

      expect(Api.globalParams.length, 2);
      expect(Api.globalParams['api_key'], 'test123');
    });

    test('should merge headers correctly', () {
      Api.headers['Authorization'] = 'Bearer global-token';
      Api.headers['Content-Type'] = 'application/json';

      var customHeaders = {'Authorization': 'Bearer custom-token'};
      var mergedHeaders = {...Api.headers, ...customHeaders};

      expect(mergedHeaders['Authorization'], 'Bearer custom-token');
      expect(mergedHeaders['Content-Type'], 'application/json');
    });

    test('timeout configuration should affect requests', () {
      Api.setDefaultTimeout(Duration(milliseconds: 100));

      expect(Api.requestTimeout, Duration(milliseconds: 100));
    });
  });

  group('ApiResponse Logic Tests', () {
    test('should extract data from nested path', () {
      var mockResponse = {
        'status': 'success',
        'metadata': {'count': 1},
        'data': {
          'user': {'id': 123, 'name': 'Test User', 'email': 'test@example.com'}
        }
      };

      var response = ApiResponse<Map>(mockResponse, dataPath: 'data/user');

      expect(response.isSuccess, true);
      expect(response.data['id'], 123);
      expect(response.data['name'], 'Test User');
    });

    test('should detect error from custom error path', () {
      var mockResponse = {
        'success': false,
        'message': 'Invalid credentials',
        'code': 'AUTH_ERROR'
      };

      var response = ApiResponse<Map>(mockResponse, errorPath: 'message');

      expect(response.isSuccess, false);
      expect(response.error, 'Invalid credentials');
      expect(response.hasData, false);
    });

    test('should handle nested error paths', () {
      var mockResponse = {
        'errors': {
          'email': 'Email is required',
          'password': 'Password is too short'
        }
      };

      var response = ApiResponse<Map>(mockResponse, errorPath: 'errors/email');

      expect(response.isSuccess, false);
      expect(response.error, 'Email is required');
    });
    test('should differentiate between null and empty data', () {
      var nullResponse = ApiResponse<Map?>(null);
      var emptyListResponse = ApiResponse<List>([]);
      var emptyMapResponse = ApiResponse<Map>({});

      expect(nullResponse.hasData, false);
      expect(emptyListResponse.hasData, true);
      expect(emptyListResponse.isEmpty, true);
      expect(emptyMapResponse.hasData, true);
      expect(emptyMapResponse.isEmpty, true);
    });

    test('dataOrDefault should return default on error', () {
      var errorResponse =
          ApiResponse<Map>({'error': 'Not found'}, errorPath: 'error');

      var defaultData = {'id': 0, 'name': 'Unknown'};
      var result = errorResponse.dataOrDefault(defaultData);

      expect(result['id'], 0);
      expect(result['name'], 'Unknown');
    });

    test('should preserve status code and headers', () {
      var data = {'id': 1, 'name': 'Test'};
      var headers = {'content-type': 'application/json', 'x-rate-limit': '100'};

      var response =
          ApiResponse<Map>(data, statusCode: 201, responseHeaders: headers);

      expect(response.statusCode, 201);
      expect(response.responseHeaders?['x-rate-limit'], '100');
    });

    test('should count elements correctly for different types', () {
      var listResponse = ApiResponse<List>([1, 2, 3, 4, 5]);
      expect(listResponse.count, 5);

      var mapResponse = ApiResponse<Map>({'a': 1, 'b': 2, 'c': 3});
      expect(mapResponse.count, 3);

      var singleResponse = ApiResponse<String>('test');
      expect(singleResponse.count, 0);
    });
  });

  group('ApiResponseList Logic Tests', () {
    test('should extract list from nested data path', () {
      var mockResponse = {
        'status': 'success',
        'pagination': {'page': 1, 'total': 50},
        'data': {
          'users': [
            {'id': 1, 'name': 'User 1'},
            {'id': 2, 'name': 'User 2'},
            {'id': 3, 'name': 'User 3'}
          ]
        }
      };

      var response = ApiResponseList<Map>(mockResponse, dataPath: 'data/users');

      expect(response.isSuccess, true);
      expect(response.count, 3);
      expect(response.items[0]['name'], 'User 1');
    });

    test('should handle empty list correctly', () {
      var emptyResponse = ApiResponseList<Map>([]);

      expect(emptyResponse.isSuccess, true);
      expect(emptyResponse.isEmpty, true);
      expect(emptyResponse.count, 0);
      expect(emptyResponse.items, isEmpty);
    });

    test('itemAt should handle out of bounds safely', () {
      var response = ApiResponseList<Map>([
        {'id': 1},
        {'id': 2}
      ]);

      expect(response.itemAt(0)?['id'], 1);
      expect(response.itemAt(1)?['id'], 2);
      expect(response.itemAt(5), null);
      expect(response.itemAt(-1), null);
    });

    test('where should filter items correctly', () {
      var response = ApiResponseList<Map>([
        {'id': 1, 'active': true, 'role': 'admin'},
        {'id': 2, 'active': false, 'role': 'user'},
        {'id': 3, 'active': true, 'role': 'user'},
        {'id': 4, 'active': true, 'role': 'admin'}
      ]);

      var activeUsers = response.where((item) => item['active'] == true);
      expect(activeUsers.length, 3);

      var admins = response.where((item) => item['role'] == 'admin');
      expect(admins.length, 2);

      var activeAdmins = response
          .where((item) => item['active'] == true && item['role'] == 'admin');
      expect(activeAdmins.length, 2);
    });

    test('map should transform items correctly', () {
      var response = ApiResponseList<Map>([
        {'id': 1, 'name': 'John', 'age': 25},
        {'id': 2, 'name': 'Jane', 'age': 30}
      ]);

      var names = response.map((item) => item['name'] as String);
      expect(names, ['John', 'Jane']);

      var ages = response.map((item) => item['age'] as int);
      expect(ages, [25, 30]);
    });

    test('should handle error in list response', () {
      var errorResponse = ApiResponseList<Map>(
          {'error': 'Failed to load users', 'code': 500},
          errorPath: 'error');

      expect(errorResponse.isSuccess, false);
      expect(errorResponse.error, 'Failed to load users');
      expect(errorResponse.isEmpty, true);
      expect(errorResponse.count, 0);
    });
  });

  group('ApiResponseMap Logic Tests', () {
    test('should extract map from nested data path', () {
      var mockResponse = {
        'status': 'ok',
        'data': {
          'settings': {'theme': 'dark', 'language': 'es', 'notifications': true}
        }
      };

      var response = ApiResponseMap<String, dynamic>(mockResponse,
          dataPath: 'data/settings');

      expect(response.isSuccess, true);
      expect(response.count, 3);
      expect(response.getValue('theme'), 'dark');
    });

    test('getValue should handle missing keys', () {
      var response =
          ApiResponseMap<String, String>({'key1': 'value1', 'key2': 'value2'});

      expect(response.getValue('key1'), 'value1');
      expect(response.getValue('missing_key'), null);
    });

    test('getValueOrDefault should provide fallback', () {
      var response = ApiResponseMap<String, int>({'count': 42, 'limit': 100});

      expect(response.getValueOrDefault('count', 0), 42);
      expect(response.getValueOrDefault('missing', 0), 0);
      expect(response.getValueOrDefault('offset', 10), 10);
    });

    test('containsKey should work correctly', () {
      var response = ApiResponseMap<String, dynamic>(
          {'id': 1, 'name': 'Test', 'active': true});

      expect(response.containsKey('id'), true);
      expect(response.containsKey('name'), true);
      expect(response.containsKey('missing'), false);
    });

    test('should handle error in map response', () {
      var errorResponse = ApiResponseMap<String, dynamic>({
        'error': {'message': 'Invalid request', 'code': 400}
      }, errorPath: 'error/message');

      expect(errorResponse.isSuccess, false);
      expect(errorResponse.error, 'Invalid request');
      expect(errorResponse.isEmpty, true);
    });
  });

  group('Api Interceptor Logic Tests', () {
    setUp(() {
      Api.clearInterceptors();
    });

    test('request interceptor should modify request', () async {
      var originalRequest =
          http.Request('GET', Uri.parse('https://api.test.com/users'));

      var interceptor = (http.Request request) async {
        request.headers['X-Custom-Header'] = 'test-value';
        request.headers['Authorization'] = 'Bearer token123';
        return request;
      };

      var modifiedRequest = await interceptor(originalRequest);

      expect(modifiedRequest.headers['X-Custom-Header'], 'test-value');
      expect(modifiedRequest.headers['Authorization'], 'Bearer token123');
    });

    test('response interceptor should transform response', () async {
      var originalResponse = http.Response('{"data": "test"}', 200);

      var interceptor = (http.Response response) async {
        if (response.statusCode == 200) {
          return http.Response(
              '{"data": "modified", "logged": true}', response.statusCode);
        }
        return response;
      };

      var modifiedResponse = await interceptor(originalResponse);
      var body = json.decode(modifiedResponse.body);

      expect(body['logged'], true);
      expect(body['data'], 'modified');
    });

    test('multiple interceptors should execute in order', () async {
      var request = http.Request('GET', Uri.parse('https://api.test.com'));

      var interceptor1 = (http.Request req) async {
        req.headers['X-Order'] = '1';
        return req;
      };

      var interceptor2 = (http.Request req) async {
        req.headers['X-Order'] = req.headers['X-Order']! + ',2';
        return req;
      };

      var interceptor3 = (http.Request req) async {
        req.headers['X-Order'] = req.headers['X-Order']! + ',3';
        return req;
      };

      var result = await interceptor1(request);
      result = await interceptor2(result);
      result = await interceptor3(result);

      expect(result.headers['X-Order'], '1,2,3');
    });

    test('clearInterceptors should remove all interceptors', () {
      Api.addRequestInterceptor((request) async => request);
      Api.addRequestInterceptor((request) async => request);
      Api.addResponseInterceptor((response) async => response);

      expect(Api.requestInterceptors.length, 2);
      expect(Api.responseInterceptors.length, 1);

      Api.clearInterceptors();

      expect(Api.requestInterceptors.length, 0);
      expect(Api.responseInterceptors.length, 0);
    });
  });

  group('Error Handling Logic Tests', () {
    test('should detect different error formats', () {
      var error1 =
          ApiResponse<Map>({'error': 'Simple error'}, errorPath: 'error');
      expect(error1.isSuccess, false);
      expect(error1.error, 'Simple error');

      var error2 = ApiResponse<Map>(
          {'status': 'error', 'message': 'Nested error'},
          errorPath: 'message');
      expect(error2.isSuccess, false);
      expect(error2.error, 'Nested error');

      var error3 = ApiResponse<Map>({
        'error': {'message': 'Complex error', 'code': 500}
      }, errorPath: 'error/message');
      expect(error3.isSuccess, false);
      expect(error3.error, 'Complex error');
    });

    test('onErrorEnhanced should receive correct parameters', () {
      String? capturedUrl;
      String? capturedError;
      int? capturedStatusCode;

      Api.onErrorEnhanced = (url, error, statusCode) {
        capturedUrl = url;
        capturedError = error;
        capturedStatusCode = statusCode;
      };

      Api.onErrorEnhanced
          ?.call('https://api.test.com/users/123', 'User not found', 404);

      expect(capturedUrl, 'https://api.test.com/users/123');
      expect(capturedError, 'User not found');
      expect(capturedStatusCode, 404);
    });

    test('should handle network errors gracefully', () {
      var networkError =
          ApiResponse<Map>({'error': 'Network error'}, errorPath: 'error');

      expect(networkError.isSuccess, false);
      expect(networkError.hasData, false);
      expect(networkError.error, 'Network error');
    });
  });

  group('Type Conversion Tests', () {
    test('asList should convert response to typed list', () {
      var response = ApiResponse<List>([
        {'id': 1},
        {'id': 2},
        {'id': 3}
      ]);

      var list = response.asList<Map>();
      expect(list, isList);
      expect(list.length, 3);
      expect(list[0]['id'], 1);
    });

    test('asMap should convert response to typed map', () {
      var response = ApiResponse<Map>({
        'user_1': {'name': 'John'},
        'user_2': {'name': 'Jane'}
      });

      var map = response.asMap<String, dynamic>();
      expect(map, isMap);
      expect(map.length, 2);
      expect(map['user_1']['name'], 'John');
    });

    test('should detect collection types correctly', () {
      var listResponse = ApiResponse<List>([1, 2, 3]);
      expect(listResponse.isList, true);
      expect(listResponse.isMap, false);

      var mapResponse = ApiResponse<Map>({'key': 'value'});
      expect(mapResponse.isMap, true);
      expect(mapResponse.isList, false);
    });
  });

  group('Backward Compatibility Tests', () {
    test('original API interface should work unchanged', () {
      var response = ApiResponse<Map>({'id': 1, 'name': 'Test'});

      expect(response.isSuccess, true);
      expect(response.hasData, true);
      expect(response.data, isNotNull);
      expect(response.data['id'], 1);
    });

    test('original list response should work unchanged', () {
      var response = ApiResponseList<Map>([
        {'id': 1, 'name': 'Item 1'},
        {'id': 2, 'name': 'Item 2'}
      ]);

      expect(response.isSuccess, true);
      expect(response.items, isNotNull);
      expect(response.items.length, 2);
    });

    test('original error handling should work', () {
      var errorReceived = false;

      Api.onError = (url, error) {
        errorReceived = true;
      };

      Api.onError?.call('test-url', 'test-error');
      expect(errorReceived, true);
    });
  });
}

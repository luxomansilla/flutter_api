import 'api.dart';

dynamic _jsonValue(String path, dynamic json) {
  dynamic value = json;
  for (String i in path.split("/")) {
    while (value is Iterable) {
      if (value.isEmpty) return null;
      value = value.first;
    }
    if (value == null) return null;

    if (value is Map) {
      value = value[i];
    } else {
      return null;
    }
  }
  return value;
}

class ApiResponse<T extends dynamic> {
  String? _error;
  T? _data;
  late int _dataCount;
  int? _statusCode;
  Map<String, String>? _responseHeaders;

  bool get isSuccess => _error == null;
  String? get error => _error;
  bool get hasData => _data != null;
  T get data => _data!;
  int get count => _dataCount;

  int? get statusCode => _statusCode;
  Map<String, String>? get responseHeaders => _responseHeaders;
  bool get isEmpty =>
      !hasData ||
      (_data is Iterable && (_data as Iterable).isEmpty) ||
      (_data is Map && (_data as Map).isEmpty);

  ApiResponse(
    dynamic obj, {
    String? dataPath,
    String? errorPath,
    int? statusCode,
    Map<String, String>? responseHeaders,
  }) {
    _statusCode = statusCode;
    _responseHeaders = responseHeaders;

    _error = _jsonValue(errorPath ?? Api.globalErrorPath ?? 'error', obj);

    if (isSuccess) {
      if ((dataPath ?? Api.globalDataPath) != null) {
        _data = _jsonValue(dataPath ?? Api.globalDataPath ?? '', obj);
      } else {
        _data = obj as T;
      }
      if (_data is Iterable) {
        _dataCount = (_data as Iterable).length;
      } else if (_data is Map) {
        _dataCount = (_data as Map).length;
      } else {
        _dataCount = 0;
      }
    }
  }

  bool get isMap => _data is Map;
  bool get isList => _data is Iterable;

  List<T> asList<T>() {
    if (isSuccess && isList) return List.from(_data as Iterable);
    return [];
  }

  Map<K, V> asMap<K, V>() {
    if (isSuccess && isMap)
      return Map.castFrom<String, dynamic, K, V>(_data as Map<String, dynamic>);
    return {};
  }

  T? get dataOrNull => hasData ? _data : null;

  T dataOrDefault(T defaultValue) => hasData ? _data! : defaultValue;

  @override
  String toString() {
    return 'ApiResponse(isSuccess: $isSuccess, error: $error, hasData: $hasData, statusCode: $statusCode)';
  }
}

class ApiResponseList<T extends dynamic> {
  String? _error;
  List<T>? _items;
  int? _statusCode;
  Map<String, String>? _responseHeaders;

  bool get isSuccess => _error == null;
  String? get error => _error;
  bool get hasData => _items != null && _items!.isNotEmpty;
  List<T> get items => _items ?? <T>[];

  int? get statusCode => _statusCode;
  Map<String, String>? get responseHeaders => _responseHeaders;
  int get count => _items?.length ?? 0;
  bool get isEmpty => !hasData;

  ApiResponseList(
    dynamic obj, {
    String? dataPath,
    String? errorPath,
    int? statusCode,
    Map<String, String>? responseHeaders,
  }) {
    _statusCode = statusCode;
    _responseHeaders = responseHeaders;

    _error = _jsonValue(errorPath ?? Api.globalErrorPath ?? 'error', obj);

    if (isSuccess && (dataPath == null || dataPath.isEmpty)) {
      try {
        _items = List.from(obj);
      } catch (e) {
        _error = 'Invalid list format';
      }
    } else {
      var r = ApiResponse<dynamic>(
        obj,
        dataPath: dataPath,
        errorPath: errorPath,
        statusCode: statusCode,
        responseHeaders: responseHeaders,
      );
      _error = r.error;

      if (isSuccess && r.hasData) {
        try {
          _items = List.from(r.data);
        } catch (e) {
          _error = 'Invalid list format in data path';
        }
      }
    }
  }

  T? itemAt(int index) {
    if (hasData && index >= 0 && index < _items!.length) {
      return _items![index];
    }
    return null;
  }

  List<T> where(bool Function(T) test) {
    if (!hasData) return <T>[];
    return _items!.where(test).toList();
  }

  List<U> map<U>(U Function(T) transform) {
    if (!hasData) return <U>[];
    return _items!.map(transform).toList();
  }

  @override
  String toString() {
    return 'ApiResponseList(isSuccess: $isSuccess, error: $error, count: $count, statusCode: $statusCode)';
  }
}

class ApiResponseMap<K, V> {
  String? _error;
  Map<K, V>? _map;
  int? _statusCode;
  Map<String, String>? _responseHeaders;

  bool get isSuccess => _error == null;
  String? get error => _error;
  bool get hasData => _map != null && _map!.isNotEmpty;
  Map<K, V> get map => _map ?? <K, V>{};

  int? get statusCode => _statusCode;
  Map<String, String>? get responseHeaders => _responseHeaders;
  int get count => _map?.length ?? 0;
  bool get isEmpty => !hasData;

  ApiResponseMap(
    dynamic obj, {
    String? dataPath,
    String? errorPath,
    int? statusCode,
    Map<String, String>? responseHeaders,
  }) {
    _statusCode = statusCode;
    _responseHeaders = responseHeaders;

    _error = _jsonValue(errorPath ?? Api.globalErrorPath ?? 'error', obj);

    if (isSuccess) {
      if (dataPath == null || dataPath.isEmpty) {
        try {
          _map = Map.castFrom(obj);
        } catch (e) {
          _error = 'Invalid map format';
        }
      } else {
        var r = ApiResponse<dynamic>(
          obj,
          dataPath: dataPath,
          errorPath: errorPath,
          statusCode: statusCode,
          responseHeaders: responseHeaders,
        );
        _error = r.error;

        if (isSuccess && r.hasData) {
          try {
            _map = Map.castFrom(r.data);
          } catch (e) {
            _error = 'Invalid map format in data path';
          }
        }
      }
    }
  }

  V? getValue(K key) {
    if (hasData) {
      return _map![key];
    }
    return null;
  }

  V getValueOrDefault(K key, V defaultValue) {
    return getValue(key) ?? defaultValue;
  }

  bool containsKey(K key) {
    return hasData && _map!.containsKey(key);
  }

  @override
  String toString() {
    return 'ApiResponseMap(isSuccess: $isSuccess, error: $error, count: $count, statusCode: $statusCode)';
  }
}

import 'package:flutter/material.dart';

import 'responses.dart';
import 'api.dart';

class ApiBuilder<T extends dynamic> extends StatelessWidget {
  final Widget Function(ApiResponse<T> data) builder;
  final Widget? loading;
  final Widget Function(String error, VoidCallback retry)? errorBuilder;
  final String url;
  final Map<String, String>? args;
  final String method;
  final String? dataPath;
  final String? errorPath;
  final bool? showLoading;
  final Duration? timeout;
  final int? retries;
  final Map<String, String>? headers;

  const ApiBuilder({
    Key? key,
    required this.url,
    this.args,
    this.method = 'get',
    this.dataPath,
    required this.builder,
    this.loading,
    this.errorBuilder,
    this.showLoading,
    this.errorPath,
    this.timeout,
    this.retries,
    this.headers,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return _ApiBuilderInternal<T>(
      url: url,
      args: args,
      method: method,
      dataPath: dataPath,
      builder: builder,
      loading: loading,
      errorBuilder: errorBuilder,
      showLoading: showLoading,
      errorPath: errorPath,
      timeout: timeout,
      retries: retries,
      headers: headers,
    );
  }
}

class _ApiBuilderInternal<T extends dynamic> extends StatefulWidget {
  final Widget Function(ApiResponse<T> data) builder;
  final Widget? loading;
  final Widget Function(String error, VoidCallback retry)? errorBuilder;
  final String url;
  final Map<String, String>? args;
  final String method;
  final String? dataPath;
  final String? errorPath;
  final bool? showLoading;
  final Duration? timeout;
  final int? retries;
  final Map<String, String>? headers;

  const _ApiBuilderInternal({
    Key? key,
    required this.url,
    this.args,
    this.method = 'get',
    this.dataPath,
    required this.builder,
    this.loading,
    this.errorBuilder,
    this.showLoading,
    this.errorPath,
    this.timeout,
    this.retries,
    this.headers,
  }) : super(key: key);

  @override
  _ApiBuilderInternalState<T> createState() => _ApiBuilderInternalState<T>();
}

class _ApiBuilderInternalState<T> extends State<_ApiBuilderInternal<T>> {
  late Future<ApiResponse<T>> _future;

  @override
  void initState() {
    super.initState();
    _future = _makeRequest();
  }

  Future<ApiResponse<T>> _makeRequest() {
    return Api.get<T>(
      widget.url,
      args: widget.args,
      method: widget.method,
      dataPath: widget.dataPath,
      errorPath: widget.errorPath,
      timeout: widget.timeout,
      retries: widget.retries,
      headers: widget.headers,
    );
  }

  void _retry() {
    setState(() {
      _future = _makeRequest();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<ApiResponse<T>>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.done) {
          final response = snapshot.data!;
          if (!response.isSuccess && widget.errorBuilder != null) {
            return widget.errorBuilder!(
                response.error ?? 'Unknown error', _retry);
          }
          return widget.builder(response);
        } else if (snapshot.connectionState == ConnectionState.waiting &&
            (widget.showLoading ?? true)) {
          return widget.loading ??
              const Center(child: CircularProgressIndicator());
        }
        return Container();
      },
    );
  }
}

class ApiListBuilder<T extends dynamic> extends StatelessWidget {
  final Widget Function(ApiResponseList<T> data) builder;
  final Widget? loading;
  final Widget Function(String error, VoidCallback retry)? errorBuilder;
  final String url;
  final Map<String, String>? args;
  final String method;
  final String? dataPath;
  final String? errorPath;
  final bool showLoading;
  final Duration? timeout;
  final int? retries;
  final Map<String, String>? headers;

  const ApiListBuilder({
    Key? key,
    required this.url,
    this.args,
    this.method = 'get',
    this.dataPath,
    required this.builder,
    this.loading,
    this.errorBuilder,
    this.showLoading = true,
    this.errorPath,
    this.timeout,
    this.retries,
    this.headers,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return _ApiListBuilderInternal<T>(
      url: url,
      args: args,
      method: method,
      dataPath: dataPath,
      builder: builder,
      loading: loading,
      errorBuilder: errorBuilder,
      showLoading: showLoading,
      errorPath: errorPath,
      timeout: timeout,
      retries: retries,
      headers: headers,
    );
  }
}

class _ApiListBuilderInternal<T extends dynamic> extends StatefulWidget {
  final Widget Function(ApiResponseList<T> data) builder;
  final Widget? loading;
  final Widget Function(String error, VoidCallback retry)? errorBuilder;
  final String url;
  final Map<String, String>? args;
  final String method;
  final String? dataPath;
  final String? errorPath;
  final bool showLoading;
  final Duration? timeout;
  final int? retries;
  final Map<String, String>? headers;

  const _ApiListBuilderInternal({
    Key? key,
    required this.url,
    this.args,
    this.method = 'get',
    this.dataPath,
    required this.builder,
    this.loading,
    this.errorBuilder,
    this.showLoading = true,
    this.errorPath,
    this.timeout,
    this.retries,
    this.headers,
  }) : super(key: key);

  @override
  _ApiListBuilderInternalState<T> createState() =>
      _ApiListBuilderInternalState<T>();
}

class _ApiListBuilderInternalState<T>
    extends State<_ApiListBuilderInternal<T>> {
  late Future<ApiResponseList<T>> _future;

  @override
  void initState() {
    super.initState();
    _future = _makeRequest();
  }

  Future<ApiResponseList<T>> _makeRequest() {
    return Api.getList<T>(
      widget.url,
      args: widget.args,
      method: widget.method,
      dataPath: widget.dataPath,
      errorPath: widget.errorPath,
      timeout: widget.timeout,
      retries: widget.retries,
      headers: widget.headers,
    );
  }

  void _retry() {
    setState(() {
      _future = _makeRequest();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<ApiResponseList<T>>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.done) {
          final response = snapshot.data!;
          if (!response.isSuccess && widget.errorBuilder != null) {
            return widget.errorBuilder!(
                response.error ?? 'Unknown error', _retry);
          }
          return widget.builder(response);
        } else if (snapshot.connectionState == ConnectionState.waiting &&
            widget.showLoading) {
          return widget.loading ??
              const Center(child: CircularProgressIndicator());
        }
        return Container();
      },
    );
  }
}

class ApiMapBuilder<K, V> extends StatelessWidget {
  final Widget Function(ApiResponseMap<K, V> data) builder;
  final Widget? loading;
  final Widget Function(String error, VoidCallback retry)? errorBuilder;
  final String url;
  final Map<String, String>? args;
  final String method;
  final String? dataPath;
  final String? errorPath;
  final bool showLoading;
  final Duration? timeout;
  final int? retries;
  final Map<String, String>? headers;

  const ApiMapBuilder({
    Key? key,
    required this.url,
    this.args,
    this.method = 'get',
    this.dataPath,
    required this.builder,
    this.loading,
    this.errorBuilder,
    this.showLoading = true,
    this.errorPath,
    this.timeout,
    this.retries,
    this.headers,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return _ApiMapBuilderInternal<K, V>(
      url: url,
      args: args,
      method: method,
      dataPath: dataPath,
      builder: builder,
      loading: loading,
      errorBuilder: errorBuilder,
      showLoading: showLoading,
      errorPath: errorPath,
      timeout: timeout,
      retries: retries,
      headers: headers,
    );
  }
}

class _ApiMapBuilderInternal<K, V> extends StatefulWidget {
  final Widget Function(ApiResponseMap<K, V> data) builder;
  final Widget? loading;
  final Widget Function(String error, VoidCallback retry)? errorBuilder;
  final String url;
  final Map<String, String>? args;
  final String method;
  final String? dataPath;
  final String? errorPath;
  final bool showLoading;
  final Duration? timeout;
  final int? retries;
  final Map<String, String>? headers;

  const _ApiMapBuilderInternal({
    Key? key,
    required this.url,
    this.args,
    this.method = 'get',
    this.dataPath,
    required this.builder,
    this.loading,
    this.errorBuilder,
    this.showLoading = true,
    this.errorPath,
    this.timeout,
    this.retries,
    this.headers,
  }) : super(key: key);

  @override
  _ApiMapBuilderInternalState<K, V> createState() =>
      _ApiMapBuilderInternalState<K, V>();
}

class _ApiMapBuilderInternalState<K, V>
    extends State<_ApiMapBuilderInternal<K, V>> {
  late Future<ApiResponseMap<K, V>> _future;

  @override
  void initState() {
    super.initState();
    _future = _makeRequest();
  }

  Future<ApiResponseMap<K, V>> _makeRequest() {
    return Api.getMap<K, V>(
      widget.url,
      args: widget.args,
      method: widget.method,
      dataPath: widget.dataPath,
      errorPath: widget.errorPath,
      timeout: widget.timeout,
      retries: widget.retries,
      headers: widget.headers,
    );
  }

  void _retry() {
    setState(() {
      _future = _makeRequest();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<ApiResponseMap<K, V>>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.done) {
          final response = snapshot.data!;
          if (!response.isSuccess && widget.errorBuilder != null) {
            return widget.errorBuilder!(
                response.error ?? 'Unknown error', _retry);
          }
          return widget.builder(response);
        } else if (snapshot.connectionState == ConnectionState.waiting &&
            widget.showLoading) {
          return widget.loading ??
              const Center(child: CircularProgressIndicator());
        }
        return Container();
      },
    );
  }
}

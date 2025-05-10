import 'package:dio/dio.dart';

import '../utilities/globals.dart';

class ApiService {
  // ignore: unused_field
  static const _encryptData = false;

  static final _dio = getIt.get<Dio>();

  static Future<Response> get({
    required String url,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? queryParameters,
    Options? options,
    String? authToken,
  }) async {
    return await _dio.get(
      url,
      queryParameters: queryParameters,
      options:
          options ??
          Options(
            headers:
                (authToken != null)
                    ? {
                      'Accept': 'application/json',
                      'Authorization': 'Bearer $authToken',
                      if (headers != null) ...headers,
                    }
                    : {
                      'Accept': 'application/json',
                      if (headers != null) ...headers,
                    },
          ),
    );
  }

  static Future<Response> post({
    required String url,
    dynamic data,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? queryParameters,
    Options? options,
    String? authToken,
  }) async {
    return await _dio.post(
      url,
      queryParameters: queryParameters,
      options:
          options ??
          Options(
            contentType:
                (data == null)
                    ? null
                    : (data is FormData)
                    ? 'multipart/form-data'
                    : 'application/json',
            headers:
                (authToken != null)
                    ? {
                      'Accept': 'application/json',
                      'Authorization': 'Bearer $authToken',
                      if (headers != null) ...headers,
                    }
                    : {
                      'Accept': 'application/json',
                      if (headers != null) ...headers,
                    },
          ),
      data: data,
    );
  }

  static Future<Response> put({
    required String url,
    dynamic data,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? queryParameters,
    Options? options,
    String? authToken,
  }) async {
    return await _dio.put(
      url,
      queryParameters: queryParameters,
      options:
          options ??
          Options(
            contentType:
                (data == null)
                    ? null
                    : (data is FormData)
                    ? 'multipart/form-data'
                    : 'application/json',
            headers:
                (authToken != null)
                    ? {
                      'Accept': 'application/json',
                      'Authorization': 'Bearer $authToken',
                      if (headers != null) ...headers,
                    }
                    : {
                      'Accept': 'application/json',
                      if (headers != null) ...headers,
                    },
          ),
      data: data,
    );
  }

  static Future<Response> patch({
    required String url,
    dynamic data,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? queryParameters,
    Options? options,
    String? authToken,
  }) async {
    return await _dio.patch(
      url,
      queryParameters: queryParameters,
      options:
          options ??
          Options(
            contentType:
                (data == null)
                    ? null
                    : (data is FormData)
                    ? 'multipart/form-data'
                    : 'application/json',
            headers:
                (authToken != null)
                    ? {
                      'Accept': 'application/json',
                      'Authorization': 'Bearer $authToken',
                      if (headers != null) ...headers,
                    }
                    : {
                      'Accept': 'application/json',
                      if (headers != null) ...headers,
                    },
          ),
      data: data,
    );
  }

  static Future<Response> delete({
    required String url,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? queryParameters,
    Options? options,
    String? authToken,
  }) async {
    return await _dio.delete(
      url,
      queryParameters: queryParameters,
      options:
          options ??
          Options(
            headers:
                (authToken != null)
                    ? {
                      'Accept': 'application/json',
                      'Authorization': 'Bearer $authToken',
                      if (headers != null) ...headers,
                    }
                    : {
                      'Accept': 'application/json',
                      if (headers != null) ...headers,
                    },
          ),
    );
  }
}

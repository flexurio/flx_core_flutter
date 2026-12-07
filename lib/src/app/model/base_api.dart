import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flx_core_flutter/flx_core_flutter.dart';

class RequestHeader {
  static const String authorization = 'Authorization';
}

class ApiActivityInterceptor extends Interceptor {
  const ApiActivityInterceptor();

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (options.extra[Api.skipIdleTimerExtraKey] != true) {
      Api.notifyActivity();
    }
    super.onRequest(options, handler);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    if (response.requestOptions.extra[Api.skipIdleTimerExtraKey] != true) {
      Api.notifyActivity();
    }
    super.onResponse(response, handler);
  }
}

abstract class Api {
  static const String skipIdleTimerExtraKey = 'skipIdleTimer';
  static void Function()? onApiActivity;

  static void notifyActivity() {
    onApiActivity?.call();
  }

  static Dio attachActivityInterceptor(Dio dio) {
    final alreadyAttached = dio.interceptors.any(
      (interceptor) => interceptor is ApiActivityInterceptor,
    );
    if (!alreadyAttached) {
      dio.interceptors.add(const ApiActivityInterceptor());
    }
    return dio;
  }

  static String get urlApi => flavorConfig.apiUrl;
  static String get urlAuth => flavorConfig.authUrl ?? 'https://auth-api.flexurio.com';

  static final Dio dio = attachActivityInterceptor(
    Dio(
      BaseOptions(
        baseUrl: urlApi,
        connectTimeout: const Duration(minutes: 3),
        receiveTimeout: const Duration(minutes: 3),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    ),
  );
}

abstract class Repository {
  Repository({
    required this.onUnauthorized,
    Dio? dio,
  }) : dio = dio ?? Api.dio;

  final Dio dio;
  final void Function() onUnauthorized;

  Options bearer(String accessToken) {
    return Options(
      headers: {'Authorization': 'Bearer $accessToken'},
    );
  }

  Exception checkErrorApi(Object error) {
    if (error is DioException) {
      final statusCode = error.response?.statusCode;

      if (statusCode == 401) {
        onUnauthorized();
        return ApiException.fromType(ExceptionType.tokenExpired);
      }

      if (error.message?.contains('SocketException: Failed host lookup') ??
          false) {
        return error;
      }

      // Pesan dari backend untuk SEMUA status galat (dulu hanya 400/500, sehingga 403/404/409/422
      // tampil sebagai teks DioException mentah). Tambalan lokal ERP Plant CPOB, FF-22 (7 Des 2026).
      if (statusCode != null && statusCode >= 400) {
        final errorMessage = _backendMessage(error.response?.data);
        if (statusCode == 403) {
          return ApiException('$statusCode::${_pesanAksesDitolak(errorMessage)}');
        }
        if (errorMessage != null && errorMessage.isNotEmpty) {
          return ApiException('$statusCode::$errorMessage');
        }
      }

      // Tanpa respons: jaringan putus, server mati, atau diblokir CORS oleh browser.
      if (error.response == null &&
          (error.type == DioExceptionType.connectionError ||
              error.type == DioExceptionType.connectionTimeout ||
              error.type == DioExceptionType.unknown)) {
        return ApiException(
          'Tidak dapat terhubung ke server. Periksa jaringan, alamat server, '
          'atau izin CORS reverse proxy.',
        );
      }
    }

    return Exception('Error calling API: $error');
  }

  /// `message` (atau `error`/`detail`) dari body respons, baik Map maupun teks JSON.
  static String? _backendMessage(dynamic rawData) {
    Map<String, dynamic>? data;
    if (rawData is Map<String, dynamic>) {
      data = rawData;
    } else if (rawData is String) {
      try {
        final decoded = jsonDecode(rawData);
        if (decoded is Map<String, dynamic>) data = decoded;
      } catch (_) {
        final s = rawData.trim();
        return s.isEmpty ? null : s;
      }
    }
    final pesan = (data?['message'] ?? data?['error'] ?? data?['detail'])?.toString().trim();
    return (pesan == null || pesan.isEmpty) ? null : pesan;
  }

  /// 403 dari flx-nocode-api ("Forbidden: ...") -> kalimat Indonesia; rincian asli tetap disertakan.
  static String _pesanAksesDitolak(String? pesan) {
    const awal = 'Akses ditolak';
    if (pesan == null || pesan.isEmpty) {
      return '$awal: akun Anda tidak memiliki hak untuk tindakan ini.';
    }
    final isi = pesan.replaceFirst(RegExp(r'^forbidden:\s*', caseSensitive: false), '');
    final transisi = RegExp(
      r"role '([^']*)' is not permitted to transition from '([^']*)' to '([^']*)'",
    ).firstMatch(isi);
    if (transisi != null) {
      return '$awal: peran akun Anda (${transisi.group(1)}) tidak diizinkan '
          'mengubah status dari ${transisi.group(2)} ke ${transisi.group(3)}. '
          'Masuk dengan akun yang memiliki peran untuk tombol ini.';
    }
    if (isi.toLowerCase().startsWith('signature required')) {
      return '$awal: tanda tangan elektronik diperlukan atau tidak sah ($isi).';
    }
    return '$awal: $isi';
  }
}

// class BaseApi {
//   static const timeout = 60;
//   final baseUrl = 'https://api.your-domain.com/';
//   final authUrl = 'https://auth.your-domain.com/';
//   final dio = Dio();
//   Future<Map<String, dynamic>> request(
//     String url, {
//     required Map<String, String> headers,
//     dynamic body,
//     String method = 'GET',
//   }) async {
//     late Response<dynamic> response;
//     final options = Options(headers: headers);
//     const timeLimit = Duration(seconds: timeout);
//     final formData = jsonEncode(body);
//     try {
//       switch (method) {
//         case 'GET':
//           response = await dio
//               .get<dynamic>(url, options: options)
//               .timeout(timeLimit, onTimeout: _onTimeout);
//         case 'POST':
//           response = await dio
//               .post<dynamic>(url, data: formData, options: options)
//               .timeout(timeLimit, onTimeout: _onTimeout);
//         case 'DELETE':
//           response = await dio
//               .delete<dynamic>(
//                 url,
//                 data: formData,
//                 options: options,
//               )
//               .timeout(timeLimit, onTimeout: _onTimeout);
//         case 'PATCH':
//           response = await dio
//               .patch<dynamic>(
//                 url,
//                 data: formData,
//                 options: options,
//               )
//               .timeout(timeLimit, onTimeout: _onTimeout);
//         case 'PUT':
//           response = await dio
//               .put<dynamic>(url, data: formData, options: options)
//               .timeout(timeLimit, onTimeout: _onTimeout);
//         default:
//       }
//       try {
//         final result = response.data is String
//             ? json.decode(response.data as String) as Map<String, dynamic>
//             : response.data as Map<String, dynamic>;
//         return result;
//       } catch (e) {
//         return {};
//       }
//     } on DioException catch (e) {
//       if (e.response == null) {
//         throw PlatformException(
//           code: errorConnectionRefused,
//           message: e.message,
//         );
//       }
//       final response = e.response?.data as Map<String, dynamic>?;
//       var message = '';
//       if (response?.containsKey('message') ?? false) {
//         message = response!['message'] as String;
//       }
//       if (e.response?.statusCode == 401) {
//         throw PlatformException(code: errorUnauthorized, message: message);
//       } else {
//         throw PlatformException(code: errorInternalServer, message: message);
//       }
//     }
//   }
//
//   Future<Response<Map<String, dynamic>>> _onTimeout() {
//     throw PlatformException(code: 'TIMEOUT', message: 'Timeout during request');
//   }
// }

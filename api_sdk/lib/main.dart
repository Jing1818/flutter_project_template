import 'package:api_sdk/rest/api_helpers/api_base_helper.dart';
import 'package:api_sdk/socket/api_socket_service.dart';

export 'package:api_sdk/socket/api_socket_service.dart';
export 'package:cross_file/cross_file.dart';
export 'package:api_sdk/rest/api_helpers/api_base_helper.dart';

class ApiSdk {
  ApiSdk._();
  static final ApiSdk instance = ApiSdk._();

  ApiClient? _client;

  static ApiSocketService get socket => ApiSocketService.instance;

  void init({
    required String baseUrl,
    Duration timeout = const Duration(seconds: 30),
    TokenProvider? tokenProvider,
    UnauthorizedCallback? onUnauthorized,
    LogCallback? logCallback,
  }) {
    _client = ApiClient(
      baseUrl: baseUrl,
      timeout: timeout,
      tokenProvider: tokenProvider,
      onUnauthorized: onUnauthorized,
      logCallback: logCallback,
    );
    // Use the callback for this internal log too if available
    if (logCallback != null) {
      logCallback('ApiSdk initialized with baseUrl: $baseUrl');
    } else {
      // Fallback
      // print('[ApiSdk] Initialized with baseUrl: $baseUrl');
    }
  }

  ApiClient get client {
    if (_client == null) {
      throw Exception(
          'ApiSdk not initialized. Call ApiSdk.instance.init() first.');
    }
    return _client!;
  }

  /// 获取腾讯云 COS 临时上传凭证 (STS)
  /// Note: This is a specific business logic, but it's often shared.
  /// If user wants strict separation, this should also move to App side service.
  /// For now, keeping it here as a utility, but marking for review.
  static Future<Map<String, dynamic>> getCosStsCredential() async {
    // 模拟返回数据 (Mock)
    await Future.delayed(const Duration(milliseconds: 300));
    return {
      "tmpSecretId": "AKIDxxxxxxxxxxxxxxxxx",
      "tmpSecretKey": "xxxxxxxxxxxxxxxxxxxxx",
      "sessionToken": "xxxxxxxxxxxxxxxxxxxxx",
      "startTime": 1620000000,
      "expiredTime": 1620001800,
      "bucket": "example-bucket-1250000000",
      "region": "ap-guangzhou",
      "path": "avatars/${DateTime.now().millisecondsSinceEpoch}.jpg"
    };
  }
}

import 'package:api_sdk/main.dart';

class ApiClient {
  static final ApiClient instance = ApiClient._();
  ApiClient._();

  // Add your API methods here
  Future<dynamic> getExample() async {
    return await ApiSdk.instance.get('/example');
  }
}

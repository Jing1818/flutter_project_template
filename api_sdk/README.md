# API SDK

`api_sdk` 是一个通用的网络请求层封装，旨在提供统一的 HTTP 和 WebSocket 通信能力，与具体业务逻辑解耦。

## 功能特性

*   **HTTP 客户端 (`ApiClient`)**: 封装了 GET, POST, PUT, DELETE, UPLOAD 等常用方法，统一处理异常和超时。
*   **WebSocket 服务 (`ApiSocketService`)**: 提供 WebSocket 连接管理、心跳机制和消息订阅。
*   **单例管理 (`ApiSdk`)**: 提供全局访问点和初始化配置。
*   **可配置性**: 支持动态配置 Base URL、Token 获取方式和未授权回调。

## 快速开始

### 1. 初始化

在应用启动时（如 `main.dart`），调用 `ApiSdk.instance.init()` 进行初始化。

```dart
import 'package:api_sdk/main.dart';

void main() async {
  // ...
  
  ApiSdk.instance.init(
    baseUrl: 'https://api.example.com',
    timeout: const Duration(seconds: 30),
    // 可选：提供 Token 获取逻辑
    tokenProvider: () async {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString('auth_token');
    },
    // 可选：处理 401 未授权事件（如跳转登录页）
    onUnauthorized: () {
      // Navigator.pushNamed(context, '/login');
    },
  );
  
  // ...
}
```

### 2. HTTP 请求

使用 `ApiSdk.instance.client` 发起请求。

```dart
// GET 请求
final response = await ApiSdk.instance.client.get('/users/me');

// POST 请求
final result = await ApiSdk.instance.client.post('/posts', {
  'title': 'Hello World',
  'content': 'This is a test post.'
});

// 文件上传
final file = XFile('path/to/image.jpg');
await ApiSdk.instance.client.upload('/upload/avatar', file);
```

### 3. WebSocket 连接

使用 `ApiSdk.socket` 管理 WebSocket 连接。

```dart
// 初始化并连接
ApiSdk.socket.init('wss://ws.example.com/socket');
ApiSdk.socket.connect();

// 监听连接状态
ApiSdk.socket.connectionStream.listen((isConnected) {
  print('WebSocket Connected: $isConnected');
});

// 监听特定事件
ApiSdk.socket.on('new_message', (data) {
  print('Received message: $data');
});

// 发送消息
ApiSdk.socket.emit('send_message', {'text': 'Hello'});

// 断开连接
ApiSdk.socket.disconnect();
```

## 异常处理

`ApiClient` 会抛出自定义异常，建议在调用层进行捕获处理：

*   `UnauthorisedException`: 401/403 错误
*   `FetchDataException`: 网络连接失败、超时或其他 HTTP 错误

```dart
try {
  await ApiSdk.instance.client.get('/protected/resource');
} catch (e) {
  if (e is UnauthorisedException) {
    // Handle login
  } else {
    // Show error toast
  }
}
```

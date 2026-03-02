# Shared Utilities

`shared` 包含跨项目复用的通用工具类、UI 组件和主题定义。

## 目录结构

*   `lib/theme/`: 主题颜色定义 (`AppColors`)
*   `lib/utils/`: 实用工具类
    *   `Logger`: 统一日志管理
    *   `ToastUtils`: 消息提示工具
    *   `EncryptionHelper`: 加密解密助手

## 使用指南

### 1. Logger (日志工具)

统一管理应用日志，支持不同级别和标签。

```dart
import 'package:shared/utils/logger.dart';

// 初始化
Logger.instance.init(isDebug: true);

// 打印日志
Logger.instance.d('Tag', 'Debug message');
Logger.instance.i('Tag', 'Info message');
Logger.instance.e('Tag', 'Error message', error: e, stackTrace: s);
```

### 2. ToastUtils (消息提示)

封装了 Toast 显示逻辑，支持自定义位置和样式。

```dart
import 'package:shared/utils/toast_utils.dart';

// 显示普通 Toast
ToastUtils.show(context, '操作成功');

// 显示顶部 Toast (带图标)
ToastUtils.showTop(
  context,
  title: '保存成功',
  leading: Icon(Icons.check, color: Colors.white),
  color: Colors.green,
);

// 显示错误 Toast
ToastUtils.showError(context, '网络连接失败');
```

### 3. EncryptionHelper (加密工具)

提供 AES 加密解密功能，用于保护敏感数据。

```dart
import 'package:shared/utils/encryption_helper.dart';

// 初始化 (通常在 main.dart)
await EncryptionHelper.instance.init();

// 加密
String encrypted = EncryptionHelper.instance.encrypt('my_secret_data');

// 解密
String decrypted = EncryptionHelper.instance.decrypt(encrypted);

// 公开内容加密 (特定业务逻辑)
String publicEncrypted = EncryptionHelper.instance.encryptPublicContent('public_post');
```

### 4. AppColors (主题颜色)

集中管理应用颜色常量。

```dart
import 'package:shared/theme/app_colors.dart';

Container(
  color: AppColors.primary,
  child: Text('Hello', style: TextStyle(color: AppColors.textPrimary)),
);
```

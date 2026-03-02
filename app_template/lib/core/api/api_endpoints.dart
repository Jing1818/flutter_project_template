class ApiEndpoints {
  // AI
  static const String emotionAnalyze = '/api/v1/ai/emotion/analyze';

  // Device
  static const String deviceRegister = '/api/v1/device/register';

  // Gentle Wall
  static const String gentleWallList = '/api/v1/gentle-wall/list';
  static const String gentleWallLike = '/api/v1/gentle-wall/like';
  static const String gentleWallPublish = '/api/v1/gentle-wall/publish';
  static const String gentleWallReport = '/api/v1/gentle-wall/report';
  static const String gentleWallMyList = '/api/v1/gentle-wall/my-list';
  static const String gentleWallDelete = '/api/v1/gentle-wall/delete';

  // Notifications
  static const String notificationsStatus = '/api/v1/user/notifications/status';
  static const String notificationsList = '/api/v1/user/notifications/list';
  static const String notificationsRead = '/api/v1/user/notifications/read';
  static const String notificationsReadAll = '/api/v1/user/notifications/read-all';
  static const String echoCount = '/api/v1/user/notifications/echo-count';

  // Feedback
  static const String feedbackSubmit = '/api/v1/feedback/submit';
  static const String feedbackMyList = '/api/v1/feedback/my-list';
}

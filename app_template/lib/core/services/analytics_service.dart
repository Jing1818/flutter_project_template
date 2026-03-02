import 'package:mobpush_plugin/mobpush_plugin.dart';
import 'package:shared/utils/logger.dart';

class AnalyticsService {
  static final AnalyticsService _instance = AnalyticsService._internal();
  static AnalyticsService get instance => _instance;

  AnalyticsService._internal();

  /// Logs an event to the analytics backend (MobPush tags for now)
  /// Note: MobPush is primarily for Push, but we can use Tags/Alias for user segmentation.
  /// For true event tracking (like Firebase Analytics), we would need a dedicated SDK.
  /// Here we map "Events" to "Tags" loosely where applicable, or just log them for debug.
  ///
  /// Since MobPush Tags are limited and not for event streams,
  /// we will LOG all events to console/logger, and only use specific high-value events
  /// to update User Tags for segmentation (e.g., "active_user", "paid_user").
  Future<void> logEvent(String eventId,
      {String? eventName, Map<String, dynamic>? parameters}) async {
    // 1. Log to internal logger (for debug/development)
    Logger.instance.log('Analytics',
        'Event: [$eventId] $eventName ${parameters != null ? '- Params: $parameters' : ''}');

    // 2. Map specific events to MobPush Tags for segmentation
    // Example: If user publishes a record, tag them as "active_creator"
    if (eventId == 'record_publish') {
      _addTagSafe('active_creator');
    }

    // Example: If user enables cloud backup, tag them
    if (eventId == 'cloud_backup_on') {
      _addTagSafe('cloud_user');
    }

    // 3. (Optional) In future, send to real analytics backend here
  }

  Future<void> _addTagSafe(String tag) async {
    try {
      await MobpushPlugin.addTags([tag]);
    } catch (e) {
      Logger.instance.log('Analytics', 'Failed to add tag: $tag - $e');
    }
  }
}

// Event Constants
class AnalyticsEvents {
  // 1. App Lifecycle
  static const String appOpen = 'app_open'; // 001
  static const String appClose = 'app_close'; // 002
  static const String appFirstOpen = 'app_first_open'; // 003

  // 2. Page View
  static const String pageHome = 'page_home'; // 004
  static const String pageStar = 'page_star'; // 005
  static const String pageWrite = 'page_write'; // 006
  static const String pageEcho = 'page_echo'; // 007
  static const String pageMine = 'page_mine'; // 008

  // 3. Mood Star Interaction
  static const String starClick = 'star_click'; // 009
  static const String starLongClick = 'star_long_click'; // 010
  static const String starSwipeLeft = 'star_swipe_left'; // 011
  static const String starSwipeRight = 'star_swipe_right'; // 012
  static const String starZoomYear = 'star_zoom_year'; // 013
  static const String starBlankDayClick = 'star_blank_day_click'; // 014
  static const String starBlankDayAdd = 'star_blank_day_add'; // 015
  static const String starTodayWishAdd = 'star_today_wish_add'; // 016
  static const String starTodayWishView = 'star_today_wish_view'; // 017
  static const String starDayDelete = 'star_day_delete'; // 018

  // 4. Record Interaction
  static const String recordPublish = 'record_publish'; // 019
  static const String recordEdit = 'record_edit'; // 020
  static const String recordDeleteSingle = 'record_delete_single'; // 021
  static const String recordDeleteAll = 'record_delete_all'; // 022
  static const String echoSwitchOn = 'echo_switch_on'; // 023
  static const String echoSwitchOff = 'echo_switch_off'; // 024

  // 5. Push Notification
  static const String echoPushReceive = 'echo_push_receive'; // 025
  static const String echoPushClick = 'echo_push_click'; // 026
  static const String reminderPushReceive = 'reminder_push_receive'; // 027
  static const String reminderPushClick = 'reminder_push_click'; // 028

  // 6. Privacy & Settings
  static const String privacyLockOn = 'privacy_lock_on'; // 029
  static const String privacyLockOff = 'privacy_lock_off'; // 030
  static const String cloudBackupOn = 'cloud_backup_on'; // 031
  static const String cloudBackupOff = 'cloud_backup_off'; // 032
}

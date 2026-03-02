class MoodRecord {
  final String recordId; // device_id + timestamp
  final String deviceId;
  final String recordContent;
  final String recordMode; // text, voice, chat (default: text)
  final String moodTag; // comma separated
  final String coreMood;
  final bool echoSwitch; // 0 or 1
  final DateTime createTime;
  final DateTime? updateTime;
  final bool isDelete; // 0 or 1
  final bool isPublic; // 0 or 1, default false
  final int likeCount; // default 0

  MoodRecord({
    required this.recordId,
    required this.deviceId,
    required this.recordContent,
    this.recordMode = 'text',
    required this.moodTag,
    required this.coreMood,
    this.echoSwitch = false,
    required this.createTime,
    this.updateTime,
    this.isDelete = false,
    this.isPublic = false,
    this.likeCount = 0,
  });

  // Convert to Map for SQFlite
  Map<String, dynamic> toMap() {
    return {
      'record_id': recordId,
      'device_id': deviceId,
      'record_content': recordContent,
      'record_mode': recordMode,
      'mood_tag': moodTag,
      'core_mood': coreMood,
      'echo_switch': echoSwitch ? 1 : 0,
      'create_time': createTime.toIso8601String(),
      'update_time': updateTime?.toIso8601String(),
      'is_delete': isDelete ? 1 : 0,
      'is_public': isPublic ? 1 : 0,
      'like_count': likeCount,
    };
  }

  // Create from Map
  factory MoodRecord.fromMap(Map<String, dynamic> map) {
    return MoodRecord(
      recordId: map['record_id'],
      deviceId: map['device_id'],
      recordContent: map['record_content'],
      recordMode: map['record_mode'],
      moodTag: map['mood_tag'],
      coreMood: map['core_mood'],
      echoSwitch: map['echo_switch'] == 1,
      createTime: DateTime.parse(map['create_time']),
      updateTime: map['update_time'] != null ? DateTime.parse(map['update_time']) : null,
      isDelete: map['is_delete'] == 1,
      isPublic: map['is_public'] == 1,
      likeCount: map['like_count'] ?? 0,
    );
  }

  // Create a copy with updated fields
  MoodRecord copyWith({
    String? recordContent,
    String? moodTag,
    String? coreMood,
    bool? echoSwitch,
    DateTime? updateTime,
    bool? isDelete,
    bool? isPublic,
    int? likeCount,
  }) {
    return MoodRecord(
      recordId: recordId,
      deviceId: deviceId,
      recordContent: recordContent ?? this.recordContent,
      recordMode: recordMode,
      moodTag: moodTag ?? this.moodTag,
      coreMood: coreMood ?? this.coreMood,
      echoSwitch: echoSwitch ?? this.echoSwitch,
      createTime: createTime,
      updateTime: updateTime ?? this.updateTime,
      isDelete: isDelete ?? this.isDelete,
      isPublic: isPublic ?? this.isPublic,
      likeCount: likeCount ?? this.likeCount,
    );
  }
}

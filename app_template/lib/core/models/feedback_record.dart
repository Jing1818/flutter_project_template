import 'dart:convert';

class FeedbackRecord {
  final String id;
  final String content;
  final String type; // 'feature' (wish) or 'bug' (feedback)
  final String status; // 'pending', 'reviewed', 'implemented'
  final String? adminReply; // Admin reply content
  final DateTime createTime;
  final DateTime? updateTime;

  FeedbackRecord({
    required this.id,
    required this.content,
    required this.type,
    this.status = 'pending',
    this.adminReply,
    required this.createTime,
    this.updateTime,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'content': content,
      'type': type,
      'status': status,
      'admin_reply': adminReply,
      'create_time': createTime.toIso8601String(),
      'update_time': updateTime?.toIso8601String(),
    };
  }

  factory FeedbackRecord.fromMap(Map<String, dynamic> map) {
    return FeedbackRecord(
      id: map['id'],
      content: map['content'],
      type: map['type'],
      status: map['status'] ?? 'pending',
      adminReply: map['admin_reply'],
      createTime: DateTime.parse(map['create_time']),
      updateTime: map['update_time'] != null
          ? DateTime.parse(map['update_time'])
          : null,
    );
  }

  FeedbackRecord copyWith({
    String? id,
    String? content,
    String? type,
    String? status,
    String? adminReply,
    DateTime? createTime,
    DateTime? updateTime,
  }) {
    return FeedbackRecord(
      id: id ?? this.id,
      content: content ?? this.content,
      type: type ?? this.type,
      status: status ?? this.status,
      adminReply: adminReply ?? this.adminReply,
      createTime: createTime ?? this.createTime,
      updateTime: updateTime ?? this.updateTime,
    );
  }
}

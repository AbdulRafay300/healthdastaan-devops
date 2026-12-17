class TimelineItemModel {
  const TimelineItemModel({
    required this.recordId,
    required this.recordType,
    required this.timestamp,
    required this.isSelfReported,
    this.title,
    this.summary,
    this.sourceLabel,
    this.status,
    this.verificationStatus,
  });

  factory TimelineItemModel.fromJson(Map<String, dynamic> json) =>
      TimelineItemModel(
        recordId: json['recordId'] as String,
        recordType: json['recordType'] as String,
        timestamp: DateTime.parse(json['timestamp'] as String),
        isSelfReported: json['isSelfReported'] as bool,
        title: json['title'] as String?,
        summary: json['summary'] as String?,
        sourceLabel: json['sourceLabel'] as String?,
        status: json['status'] as String?,
        verificationStatus: json['verificationStatus'] as String?,
      );

  final String recordId;
  final String recordType;
  final DateTime timestamp;
  final bool isSelfReported;
  final String? title;
  final String? summary;
  final String? sourceLabel;
  final String? status;
  final String? verificationStatus;
}

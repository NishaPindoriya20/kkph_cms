class AnalyticsModel {
  AnalyticsModel({
    required this.pendingCount,
    required this.inProgressCount,
    required this.onHoldCount,
    required this.completedCount,
    required this.closedCount,
    required this.avgResolutionHours,
    required this.openCount,
    required this.totalCount,
  });

  factory AnalyticsModel.fromJson(Map<String, dynamic> json) => AnalyticsModel(
    totalCount: json['total_count'] as int? ?? 0,
    openCount: json['open_count'] as int? ?? 0,
    pendingCount: json['pending_count'] as int? ?? 0,
    inProgressCount: json['in_progress_count'] as int? ?? 0,
    onHoldCount: json['on_hold_count'] as int? ?? 0,
    completedCount: json['completed_count'] as int? ?? 0,
    closedCount: json['closed_count'] as int? ?? 0,
    avgResolutionHours: json['avg_resolution_hours']?.toString() ?? '',
  );

  int pendingCount;
  int inProgressCount;
  int onHoldCount;
  int completedCount;
  int closedCount;
  int openCount;
  int totalCount;
  String avgResolutionHours;

  AnalyticsModel copyWith({
    int? openCount,
    int? pendingCount,
    int? inProgressCount,
    int? onHoldCount,
    int? completedCount,
    int? closedCount,
    int? totalCount,
    String? avgResolutionHours,
  }) {
    return AnalyticsModel(
      totalCount: totalCount ?? this.totalCount,
      openCount: openCount ?? this.openCount,
      pendingCount: pendingCount ?? this.pendingCount,
      inProgressCount: inProgressCount ?? this.inProgressCount,
      onHoldCount: onHoldCount ?? this.onHoldCount,
      completedCount: completedCount ?? this.completedCount,
      closedCount: closedCount ?? this.closedCount,
      avgResolutionHours: avgResolutionHours ?? this.avgResolutionHours,
    );
  }

  Map<String, dynamic> toJson() => {
    'total_count': totalCount,
    'open_count': openCount,
    'pending_count': pendingCount,
    'in_progress_count': inProgressCount,
    'on_hold_count': onHoldCount,
    'completed_count': completedCount,
    'closed_count': closedCount,
    'avg_resolution_hours': avgResolutionHours,
  };
}

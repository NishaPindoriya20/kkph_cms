import 'package:material_ui/material_ui.dart';

enum StatusType {
  open('1', 'open', Icons.open_in_new, Colors.teal),
  assigned('2', 'assigned', Icons.schedule_outlined, Colors.orange),

  inProgress('3', 'in_progress', Icons.build_circle_outlined, Colors.blue),

  onHold('4', 'on_hold', Icons.pause_circle_outline, Colors.amber),

  completed('5', 'completed', Icons.check_circle_outline, Colors.green),

  closed('6', 'closed', Icons.close, Colors.grey);

  const StatusType(this.code, this.apiName, this.icon, this.color);
  final String code;
  final String apiName;
  final IconData icon;
  final Color color;

  static StatusType fromCode(String code) {
    return StatusType.values.firstWhere(
      (e) => e.code == code,
      orElse: () => StatusType.assigned,
    );
  }

  static StatusType fromApiName(String apiName) {
    return StatusType.values.firstWhere(
      (e) => e.apiName == apiName,
      orElse: () => StatusType.assigned,
    );
  }

  String get label {
    switch (this) {
      case StatusType.assigned:
        return 'pendingLbl';
      case StatusType.inProgress:
        return 'inProgressLbl';
      case StatusType.onHold:
        return 'onHoldLbl';
      case StatusType.completed:
        return 'completedLbl';
      case StatusType.closed:
        return 'closedLbl';
      case StatusType.open:
        return 'openLbl';
    }
  }
}

enum PriorityType {
  normal('1', 'normal', Icons.schedule_outlined, Colors.green),
  low('2', 'low', Icons.build_circle_outlined, Colors.blue),
  high('3', 'high', Icons.pause_circle_outline, Colors.orange),
  critical('4', 'critical', Icons.check_circle_outline, Color(0xFFD32F2F));

  const PriorityType(this.code, this.apiName, this.icon, this.color);
  final String code;
  final String apiName;
  final IconData icon;
  final Color color;

  static PriorityType fromCode(String code) {
    return PriorityType.values.firstWhere(
      (e) => e.code == code,
      orElse: () => PriorityType.normal,
    );
  }

  static PriorityType fromApiName(String apiName) {
    return PriorityType.values.firstWhere(
      (e) => e.apiName == apiName,
      orElse: () => PriorityType.normal,
    );
  }

  String get label {
    switch (this) {
      case PriorityType.normal:
        return 'normalLbl';
      case PriorityType.low:
        return 'lowLbl';
      case PriorityType.high:
        return 'highLbl';
      case PriorityType.critical:
        return 'criticalLbl';
    }
  }
}

class ComplaintListModel {
  ComplaintListModel({
    required this.id,
    required this.status,
    required this.referenceNumber,
    required this.priority,
    required this.complainantName,
    required this.complainantPhone,
    required this.holdReason,
    required this.completionNote,
    required this.technicianImages,
    required this.technicianVideo,
    required this.description,
    required this.departmentName,
    required this.wardName,
    required this.roomName,
    required this.bedName,
    required this.images,
    required this.video,
    required this.audio,
    required this.assignedAt,
    required this.startedAt,
    required this.completedAt,
    required this.closedAt,
    required this.createdAt,
    required this.assignedTo,
    required this.addedBy,
    required this.activityTimeline,
  });

  factory ComplaintListModel.fromJson(Map<String, dynamic> json) => ComplaintListModel(
    id: json['id'] as int? ?? 0,
    status: StatusType.fromApiName(
      json['status']?.toString() ?? 'open',
    ),
    priority: PriorityType.fromApiName(
      json['priority']?.toString() ?? 'normal',
    ),
    referenceNumber: json['reference'] as String? ?? '',
    complainantName: json['complainant_name'] as String? ?? '',
    complainantPhone: json['complainant_phone'] as String? ?? '',
    description: json['description'] as String? ?? '',
    holdReason: json['hold_reason'] as String? ?? '',
    completionNote: json['completion_note'] as String? ?? '',
    technicianImages: List<TechnicianImageModel>.from((json['technician_images'] as List? ?? []).map((x) => TechnicianImageModel.fromJson(x as Map<String, dynamic>))),
    technicianVideo: json['technician_video'] as String? ?? '',
    departmentName: json['department_name'] as String? ?? '',
    wardName: json['ward_name'] as String? ?? '',
    roomName: json['room_name'] as String? ?? '',
    bedName: json['bed_name'] as String? ?? '',
    images: List<ImageModel>.from((json['images'] as List? ?? []).map((x) => ImageModel.fromJson(x as Map<String, dynamic>))),
    video: json['video'] as String? ?? '',
    audio: json['audio'] as String? ?? '',
    assignedTo: json['assigned_to'] as String? ?? '',
    addedBy: json['added_by'] as String? ?? '',
    assignedAt: json['assigned_at'] as String? ?? '',
    startedAt: json['started_at'] as String? ?? '',
    completedAt: json['completed_at'] as String? ?? '',
    closedAt: json['closed_at'] as String? ?? '',
    createdAt: json['created_at'] as String? ?? '',
    activityTimeline: List<ActivityTimelineModel>.from(
      (json['activity_timeline'] as List? ?? []).map(
        (x) => ActivityTimelineModel.fromJson(
          x as Map<String, dynamic>,
        ),
      ),
    ),
  );
  int id;
  String referenceNumber;
  StatusType status;
  PriorityType priority;
  String complainantName;
  String complainantPhone;
  String description;
  String holdReason;
  String completionNote;
  String departmentName;
  String wardName;
  String roomName;
  String bedName;
  String assignedTo;
  String addedBy;
  List<ImageModel> images;
  List<TechnicianImageModel> technicianImages;
  String technicianVideo;
  String video;
  String audio;
  String assignedAt;
  String startedAt;
  String completedAt;
  String closedAt;
  String createdAt;
  List<ActivityTimelineModel> activityTimeline;

  ComplaintListModel copyWith({
    int? id,
    StatusType? status,
    String? referenceNumber,
    PriorityType? priority,
    String? complainantName,
    String? complainantPhone,
    String? description,
    String? departmentName,
    String? wardName,
    String? roomName,
    String? bedName,
    String? holdReason,
    String? completionNote,
    List<TechnicianImageModel>? technicianImages,
    String? technicianVideo,
    List<ImageModel>? images,
    String? assignedTo,
    String? addedBy,
    String? video,
    String? audio,
    String? assignedAt,
    String? startedAt,
    String? completedAt,
    String? closedAt,
    String? createdAt,
    List<ActivityTimelineModel>? activityTimeline,
  }) => ComplaintListModel(
    id: id ?? this.id,
    status: status ?? this.status,
    referenceNumber: referenceNumber ?? this.referenceNumber,
    priority: priority ?? this.priority,
    complainantName: complainantName ?? this.complainantName,
    complainantPhone: complainantPhone ?? this.complainantPhone,
    description: description ?? this.description,
    holdReason: holdReason ?? this.holdReason,
    roomName: roomName ?? this.roomName,
    completionNote: completionNote ?? this.completionNote,
    technicianImages: technicianImages ?? this.technicianImages,
    technicianVideo: technicianVideo ?? this.technicianVideo,
    departmentName: departmentName ?? this.departmentName,
    wardName: wardName ?? this.wardName,
    bedName: bedName ?? this.bedName,
    images: images ?? this.images,
    video: video ?? this.video,
    audio: audio ?? this.audio,
    assignedTo: assignedTo ?? this.assignedTo,
    addedBy: addedBy ?? this.addedBy,
    assignedAt: assignedAt ?? this.assignedAt,
    startedAt: startedAt ?? this.startedAt,
    completedAt: completedAt ?? this.completedAt,
    closedAt: closedAt ?? this.closedAt,
    createdAt: createdAt ?? this.createdAt,
    activityTimeline: activityTimeline ?? this.activityTimeline,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'status': status.code,
    'reference': referenceNumber,
    'priority': priority,
    'bed_name': bedName,
    'complainant_name': complainantName,
    'complainant_phone': complainantPhone,
    'description': description,
    'hold_reason': holdReason,
    'completion_note': completionNote,
    'technician_images': List<dynamic>.from(technicianImages.map((x) => x.toJson())),
    'technician_video': technicianVideo,
    'department_name': departmentName,
    'ward_name': wardName,
    'room_name': roomName,
    'assigned_to': assignedTo,
    'added_by': addedBy,
    'images': List<dynamic>.from(images.map((x) => x.toJson())),
    'video': video,
    'audio': audio,
    'assigned_at': assignedAt,
    'started_at': startedAt,
    'completed_at': completedAt,
    'closed_at': closedAt,
    'created_at': createdAt,
    'activity_timeline': List<dynamic>.from(activityTimeline.map((x) => x.toJson())),
  };
}

class ImageModel {
  ImageModel({
    required this.id,
    required this.image,
  });

  factory ImageModel.fromJson(Map<String, dynamic> json) => ImageModel(
    id: json['id'] as int? ?? 0,
    image: json['image'] as String? ?? '',
  );
  int id;
  String image;

  ImageModel copyWith({
    int? id,
    String? image,
  }) => ImageModel(
    id: id ?? this.id,
    image: image ?? this.image,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'image': image,
  };
}

class TechnicianImageModel {
  TechnicianImageModel({
    required this.id,
    required this.image,
  });

  factory TechnicianImageModel.fromJson(Map<String, dynamic> json) => TechnicianImageModel(
    id: json['id'] as int? ?? 0,
    image: json['image'] as String? ?? '',
  );
  int id;
  String image;

  TechnicianImageModel copyWith({
    int? id,
    String? image,
  }) => TechnicianImageModel(
    id: id ?? this.id,
    image: image ?? this.image,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'image': image,
  };
}

class ActivityTimelineModel {
  ActivityTimelineModel({
    required this.event,
    required this.eventKey,
    required this.actorName,
    required this.note,
    required this.createdAt,
    this.metadata,
  });

  factory ActivityTimelineModel.fromJson(Map<String, dynamic> json) {
    final metadataJson = json['metadata'];

    return ActivityTimelineModel(
      event: json['event'] as String? ?? '',
      eventKey: json['event_key'] as String? ?? '',
      actorName: json['actor_name'] as String? ?? '',
      note: json['note'] as String? ?? '',
      metadata: metadataJson is Map<String, dynamic> ? Metadata.fromJson(metadataJson) : null,
      createdAt: json['created_at'] as String? ?? '',
    );
  }

  final String event;
  final String eventKey;
  final String actorName;
  final String note;
  final Metadata? metadata;
  final String createdAt;

  Map<String, dynamic> toJson() => {
    'event': event,
    'event_key': eventKey,
    'actor_name': actorName,
    'note': note,
    'metadata': metadata?.toJson() ?? [],
    'created_at': createdAt,
  };
}

class Metadata {
  Metadata({
    this.technicianUserId,
    this.technicianName,
    this.to,
    this.from,
  });

  factory Metadata.fromJson(Map<String, dynamic> json) {
    return Metadata(
      technicianUserId: json['technician_user_id']?.toString(),
      technicianName: json['technician_name']?.toString(),
      to: json['to']?.toString(),
      from: json['from']?.toString(),
    );
  }

  final String? technicianUserId;
  final String? technicianName;
  final String? to;
  final String? from;

  Map<String, dynamic> toJson() => {
    if (technicianUserId != null) 'technician_user_id': technicianUserId,
    if (technicianName != null) 'technician_name': technicianName,
    if (to != null) 'to': to,
    if (from != null) 'from': from,
  };
}

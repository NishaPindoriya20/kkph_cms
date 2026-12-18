class MessageModel {
  MessageModel({
    required this.id,
    required this.message,
    required this.userName,
    required this.isMine,
    required this.createdAt,
  });

  factory MessageModel.fromJson(Map<String, dynamic> json) => MessageModel(
    id: json['id'] as int? ?? 0,
    message: json['message'] as String? ?? '',
    userName: json['user_name'] as String? ?? '',
    isMine: json['is_mine'] as bool? ?? false,
    createdAt: json['created_at'] as String? ?? '',
  );
  final int id;
  final String message;
  final String userName;
  final bool isMine;
  final String createdAt;

  Map<String, dynamic> toJson() => {
    'id': id,
    'message': message,
    'user_name': userName,
    'is_mine': isMine,
    'created_at': createdAt,
  };
}

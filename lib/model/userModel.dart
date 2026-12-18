class UserModel {
  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.profileImage,
    required this.phoneNumber,
    required this.isSuperAdmin,
    required this.isTechnician,
    required this.canComplain,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
    id: json['id'] as int? ?? 0,
    name: json['name'] as String? ?? '',
    email: json['email'] as String? ?? '',
    role: json['role'] as String? ?? '',
    profileImage: json['profile_image'] as String? ?? '',
    phoneNumber: json['phone'] as String? ?? '',
    isSuperAdmin: json['is_super_admin'] as bool? ?? false,
    isTechnician: json['is_technician'] as bool? ?? false,
    canComplain: json['can_complain'] as bool? ?? false,
  );
  int id;
  String name;
  String email;
  String role;
  String profileImage;
  String phoneNumber;
  bool isSuperAdmin;
  bool isTechnician;
  bool canComplain;

  UserModel copyWith({
    int? id,
    String? name,
    String? email,
    String? role,
    String? profileImage,
    String? phoneNumber,
    bool? isSuperAdmin,
    bool? isTechnician,
    bool? canComplain,
  }) => UserModel(
    id: id ?? this.id,
    name: name ?? this.name,
    email: email ?? this.email,
    role: role ?? this.role,
    profileImage: profileImage ?? this.profileImage,
    phoneNumber: phoneNumber ?? this.phoneNumber,
    isTechnician: isTechnician ?? this.isTechnician,
    canComplain: canComplain ?? this.canComplain,
    isSuperAdmin: isSuperAdmin ?? this.isSuperAdmin,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'role': role,
    'profile_image': profileImage,
    'phone': phoneNumber,
    'is_technician': isTechnician,
    'is_super_admin': isSuperAdmin,
    'can_complain': canComplain,
  };
}

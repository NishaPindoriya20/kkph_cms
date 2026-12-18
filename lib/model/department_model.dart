class DepartmentModel {
  DepartmentModel({
    required this.id,
    required this.name,
    required this.code,
  });

  factory DepartmentModel.fromJson(Map<String, dynamic> json) => DepartmentModel(
    id: json['id'] as int? ?? 0,
    name: json['name'] as String? ?? '',
    code: json['code'] as String? ?? '',
  );
  int id;
  String name;
  String code;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
     'code': code,
  };
}

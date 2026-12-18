class WardModel {
  WardModel({
    required this.id,
    required this.name,
    required this.rooms,
    required this.beds,
  });

  factory WardModel.fromJson(Map<String, dynamic> json) => WardModel(
    id: json['id'] as int? ?? 0,
    name: json['name'] as String? ?? '',
    rooms: List<Room>.from((json['rooms'] as List? ?? []).map((x) => Room.fromJson(x as Map<String, dynamic>))),
    beds: List<Beds>.from((json['beds'] as List? ?? []).map((x) => Beds.fromJson(x as Map<String, dynamic>))),
  );
  int id;
  String name;
  List<Room> rooms;
  List<Beds> beds;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'rooms': List<dynamic>.from(rooms.map((x) => x.toJson())),
    'beds': List<dynamic>.from(beds.map((x) => x.toJson())),
  };
}

class Room {
  Room({
    required this.id,
    required this.name,
    required this.beds,
  });

  factory Room.fromJson(Map<String, dynamic> json) => Room(
    id: json['id'] as int? ?? 0,
    name: json['name'] as String? ?? '',
    beds: List<Beds>.from((json['beds'] as List? ?? []).map((x) => Beds.fromJson(x as Map<String, dynamic>))),
  );
  int id;
  String name;
  List<Beds> beds;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'beds': List<dynamic>.from(beds.map((x) => x.toJson())),
  };
}

class Beds {
  Beds({
    required this.id,
    required this.name,
  });

  factory Beds.fromJson(Map<String, dynamic> json) => Beds(
    id: json['id'] as int? ?? 0,
    name: json['name'] as String? ?? '',
  );
  int id;
  String name;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
  };
}

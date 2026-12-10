class DepartmentModel {
  final int? id;
  final String name;
  final String? image;

  DepartmentModel({
    this.id,
    required this.name,
    this.image,
  });

  factory DepartmentModel.fromMap(Map<String, dynamic> map) {
    return DepartmentModel(
      id: map['id'] as int?,
      name: map['name'] as String,
      image: map['image'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'name': name,
      'image': image,
    };
    if (id != null) {
      map['id'] = id;
    }
    return map;
  }
}

class DoctorModel {
  final int? id;
  final int departmentId;
  final String name;
  final String? specialty;
  final int experience;
  final double rating;
  final double price;
  final String? image;

  DoctorModel({
    this.id,
    required this.departmentId,
    required this.name,
    this.specialty,
    required this.experience,
    required this.rating,
    required this.price,
    this.image,
  });

  factory DoctorModel.fromMap(Map<String, dynamic> map) {
    return DoctorModel(
      id: map['id'] as int?,
      departmentId: map['department_id'] as int,
      name: map['name'] as String,
      specialty: map['specialty'] as String?,
      experience: (map['experience'] as num?)?.toInt() ?? 0,
      rating: (map['rating'] as num?)?.toDouble() ?? 0,
      price: (map['price'] as num?)?.toDouble() ?? 0,
      image: map['image'] as String?,
    );
  }

  DoctorModel copyWith({double? rating}) {
    return DoctorModel(
      id: id,
      departmentId: departmentId,
      name: name,
      specialty: specialty,
      experience: experience,
      rating: rating ?? this.rating,
      price: price,
      image: image,
    );
  }

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'department_id': departmentId,
      'name': name,
      'specialty': specialty,
      'experience': experience,
      'rating': rating,
      'price': price,
      'image': image,
    };
    if (id != null) {
      map['id'] = id;
    }
    return map;
  }
}

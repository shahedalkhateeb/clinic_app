class ReviewModel {
  final int? id;
  final int doctorId;
  final int? userId;
  final String reviewerName;
  final double rating;
  final String? comment;
  final String createdAt;

  ReviewModel({
    this.id,
    required this.doctorId,
    this.userId,
    required this.reviewerName,
    required this.rating,
    this.comment,
    required this.createdAt,
  });

  factory ReviewModel.fromMap(Map<String, dynamic> map) {
    return ReviewModel(
      id: map['id'] as int?,
      doctorId: map['doctor_id'] as int,
      userId: map['user_id'] as int?,
      reviewerName: map['reviewer_name'] as String,
      rating: (map['rating'] as num).toDouble(),
      comment: map['comment'] as String?,
      createdAt: map['created_at'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'doctor_id': doctorId,
      'user_id': userId,
      'reviewer_name': reviewerName,
      'rating': rating,
      'comment': comment,
      'created_at': createdAt,
    };
    if (id != null) {
      map['id'] = id;
    }
    return map;
  }
}

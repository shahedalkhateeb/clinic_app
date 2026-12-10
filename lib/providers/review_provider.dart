import 'package:flutter/foundation.dart';

import '../database/database_helper.dart';
import '../models/review_model.dart';

class ReviewProvider extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper.instance;

  List<ReviewModel> _reviews = [];
  bool _isLoading = false;

  List<ReviewModel> get reviews => _reviews;
  bool get isLoading => _isLoading;

  int? latestDoctorId;
  double? latestRating;

  Future<void> loadReviews(int doctorId) async {
    _reviews = [];
    _isLoading = true;
    notifyListeners();

    _reviews = await _db.getReviews(doctorId);

    _isLoading = false;
    notifyListeners();
  }

  Future<double> addReview({
    required int doctorId,
    required int userId,
    required String reviewerName,
    required double rating,
    required String comment,
  }) async {
    final newRating = await _db.addReview(ReviewModel(
      doctorId: doctorId,
      userId: userId,
      reviewerName: reviewerName,
      rating: rating,
      comment: comment.trim().isEmpty ? null : comment.trim(),
      createdAt: DateTime.now().toIso8601String(),
    ));
    latestDoctorId = doctorId;
    latestRating = newRating;
    await loadReviews(doctorId);
    return newRating;
  }

  bool hasUserReviewed(int userId) =>
      _reviews.any((r) => r.userId == userId);
}

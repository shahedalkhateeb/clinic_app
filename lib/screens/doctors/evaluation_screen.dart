import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/doctor_model.dart';
import '../../models/review_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/doctor_provider.dart';
import '../../providers/review_provider.dart';
import '../../utils/app_strings.dart';
import '../../utils/app_theme.dart';
import '../../utils/date_formatter.dart';
import '../../widgets/app_background.dart';
import '../../widgets/app_image.dart';
import '../../widgets/screen_header.dart';
import '../../widgets/star_rating.dart';

class EvaluationScreen extends StatefulWidget {
  final DoctorModel doctor;

  const EvaluationScreen({super.key, required this.doctor});

  @override
  State<EvaluationScreen> createState() => _EvaluationScreenState();
}

class _EvaluationScreenState extends State<EvaluationScreen> {
  late double _rating;

  @override
  void initState() {
    super.initState();
    _rating = widget.doctor.rating;
    Future.microtask(
      () => context.read<ReviewProvider>().loadReviews(widget.doctor.id!),
    );
  }

  Future<void> _openAddReview() async {
    double selected = 5;
    final commentController = TextEditingController();

    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (sheetContext) => StatefulBuilder(
        builder: (sheetContext, setSheetState) => Padding(
          padding: EdgeInsets.fromLTRB(
              24, 20, 24, MediaQuery.of(sheetContext).viewInsets.bottom + 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(tr('Rate {name}', {'name': tr(widget.doctor.name)}),
                  style: AppStyles.sectionTitle),
              const SizedBox(height: 14),
              StarRating(
                rating: selected,
                size: 36,
                onChanged: (value) => setSheetState(() => selected = value),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: commentController,
                maxLines: 3,
                style: TextStyle(color: AppColors.textDark),
                decoration: AppStyles.inputDecoration(
                    hint: tr('Write your opinion (optional)')),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                style: AppStyles.primaryButton,
                onPressed: () => Navigator.of(sheetContext).pop(true),
                child: Text(tr('Send')),
              ),
            ],
          ),
        ),
      ),
    );

    final comment = commentController.text;
    Future.delayed(const Duration(milliseconds: 600), commentController.dispose);

    if (result != true || !mounted) return;

    final user = context.read<AuthProvider>().currentUser!;
    final newRating = await context.read<ReviewProvider>().addReview(
          doctorId: widget.doctor.id!,
          userId: user.id!,
          reviewerName: user.fullName,
          rating: selected,
          comment: comment,
        );
    if (!mounted) return;

    context.read<DoctorProvider>().updateRating(widget.doctor.id!, newRating);
    setState(() => _rating = newRating);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(tr('Thank you for your evaluation'))),
    );
  }

  @override
  Widget build(BuildContext context) {
    final reviewProvider = context.watch<ReviewProvider>();
    final user = context.watch<AuthProvider>().currentUser;
    final alreadyReviewed =
        user != null && reviewProvider.hasUserReviewed(user.id!);

    return Scaffold(
      body: AppBackground(
        child: Column(
          children: [
            ScreenHeader(title: tr('Evaluation')),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: AppStyles.tileDecoration,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _rating.toStringAsFixed(1),
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                    StarRating(rating: _rating, size: 16),
                    const SizedBox(height: 4),
                    Text(
                      tr('Based on {n} assessments and opinions',
                          {'n': '${reviewProvider.reviews.length}'}),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textDark,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: reviewProvider.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(28, 8, 28, 16),
                      itemCount: reviewProvider.reviews.length,
                      separatorBuilder: (_, __) =>
                          Divider(color: AppColors.border),
                      itemBuilder: (context, index) =>
                          _buildReview(reviewProvider.reviews[index]),
                    ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(28, 0, 28, 20),
              child: ElevatedButton(
                style: AppStyles.primaryButton,
                onPressed: alreadyReviewed ? null : _openAddReview,
                child: Text(alreadyReviewed
                    ? tr('You already evaluated this doctor')
                    : tr('Add your evaluation')),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReview(ReviewModel review) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LetterAvatar(name: review.reviewerName, size: 40),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        review.reviewerName,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textDark,
                        ),
                      ),
                    ),
                    Text(
                      DateFormatter.messageTime(review.createdAt),
                      style:
                          TextStyle(fontSize: 10, color: AppColors.textGrey),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                StarRating(rating: review.rating, size: 13),
                if (review.comment != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    tr(review.comment!),
                    style: TextStyle(fontSize: 11, color: AppColors.textGrey),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

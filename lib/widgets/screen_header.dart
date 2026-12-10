import 'package:flutter/material.dart';

import '../utils/app_theme.dart';

class ScreenHeader extends StatelessWidget {
  final String title;
  final VoidCallback? onBack;
  final Widget? action;
  final bool showBack;

  const ScreenHeader({
    super.key,
    required this.title,
    this.onBack,
    this.action,
    this.showBack = true,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(8, 36, 16, 12),
      child: Row(
        children: [
          if (showBack)
            IconButton(
              icon: Icon(Icons.arrow_back_ios_new,
                  size: 18, color: AppColors.textDark),
              onPressed: onBack ?? () => Navigator.of(context).pop(),
            )
          else
            const SizedBox(width: 16),
          Expanded(
            child: Text(
              title,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: AppColors.textDark,
              ),
            ),
          ),
          if (action != null) action!,
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../utils/app_theme.dart';

class MenuItem extends StatelessWidget {
  final String title;
  final VoidCallback? onTap;
  final bool? switchValue;
  final ValueChanged<bool>? onSwitchChanged;
  final int badge;

  const MenuItem({
    super.key,
    required this.title,
    this.onTap,
    this.switchValue,
    this.onSwitchChanged,
    this.badge = 0,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: switchValue != null
            ? () => onSwitchChanged?.call(!switchValue!)
            : onTap,
        borderRadius: BorderRadius.circular(6),
        child: Container(
          height: 50,
          padding: const EdgeInsets.symmetric(horizontal: 18),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(fontSize: 16, color: AppColors.textDark),
                ),
              ),
              if (badge > 0)
                Container(
                  margin: const EdgeInsetsDirectional.only(end: 8),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.danger,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '$badge',
                    style: const TextStyle(color: Colors.white, fontSize: 11),
                  ),
                ),
              if (switchValue != null)
                Transform.scale(
                  scale: 0.8,
                  child: Switch(
                    value: switchValue!,
                    onChanged: onSwitchChanged,
                    activeColor: Colors.white,
                    activeTrackColor: AppColors.primary,
                  ),
                )
              else
                Icon(Icons.arrow_forward_ios,
                    size: 16, color: AppColors.textDark),
            ],
          ),
        ),
      ),
    );
  }
}

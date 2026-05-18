import 'package:flutter/material.dart';
import 'package:p021/core/constants/app_constants.dart';
import 'package:p021/theme/colors.dart';
import 'package:p021/theme/typography.dart';

class BrandingHeader extends StatelessWidget {
  const BrandingHeader({
    super.key,
    this.compact = false,
    this.showTagline = true,
  });

  final bool compact;
  final bool showTagline;

  @override
  Widget build(BuildContext context) {
    final iconSize = compact ? 22.0 : 28.0;
    final circlePadding = compact ? 10.0 : 14.0;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          padding: EdgeInsets.all(circlePadding),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                AppColors.sage.withValues(alpha: 0.28),
                AppColors.sage.withValues(alpha: 0.06),
              ],
            ),
            border: Border.all(
              color: AppColors.sageLight.withValues(alpha: 0.35),
            ),
          ),
          child: Icon(
            Icons.spa_outlined,
            size: iconSize,
            color: AppColors.sageLight,
          ),
        ),
        SizedBox(width: compact ? 12 : 14),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppConstants.appName,
                style: compact
                    ? AppTypography.titleLarge(context)
                    : AppTypography.displayMedium(context).copyWith(fontSize: 22),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              if (showTagline)
                Text(
                  AppConstants.tagline,
                  style: AppTypography.bodyMedium(context),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
            ],
          ),
        ),
      ],
    );
  }
}

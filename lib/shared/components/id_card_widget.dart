import 'package:flutter/material.dart';
import 'package:p021/core/constants/app_constants.dart';
import 'package:p021/models/user_model.dart';
import 'package:p021/theme/colors.dart';
import 'package:qr_flutter/qr_flutter.dart';

class IdCardWidget extends StatelessWidget {
  const IdCardWidget({super.key, required this.user});

  final UserModel user;

  @override
  Widget build(BuildContext context) {
    final maxWidth = MediaQuery.sizeOf(context).width - 32;
    final cardWidth = 340.0 > maxWidth ? maxWidth : 340.0;

    return Container(
      width: cardWidth,
      height: 214 * (cardWidth / 340),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.bgDark3, AppColors.bgDark2, AppColors.bgDark1],
        ),
        border: Border.all(color: AppColors.glassBorder),
        boxShadow: [
          BoxShadow(
            color: AppColors.sage.withValues(alpha: 0.25),
            blurRadius: 24,
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppConstants.organization,
                    style: const TextStyle(
                      color: AppColors.sage,
                      fontSize: 9,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: AppColors.glass15,
                    backgroundImage: user.profilePhoto != null
                        ? NetworkImage(user.profilePhoto!)
                        : null,
                    child: user.profilePhoto == null
                        ? Text(
                            user.fullName.isNotEmpty
                                ? user.fullName[0].toUpperCase()
                                : '?',
                            style: const TextStyle(
                              fontSize: 24,
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          )
                        : null,
                  ),
                  const Spacer(),
                  Text(
                    user.fullName,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    user.positionName,
                    style: const TextStyle(color: AppColors.cyan, fontSize: 11),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${user.department} • ${user.workField}',
                    style: const TextStyle(color: AppColors.textSecondary, fontSize: 9),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (user.nfcUid != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      'NFC: ${user.nfcUid}',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 8,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
            if (user.qrCodeData != null)
              QrImageView(
                data: user.qrCodeData!,
                version: QrVersions.auto,
                size: cardWidth < 300 ? 72 : 88,
                backgroundColor: Colors.white,
                eyeStyle: const QrEyeStyle(
                  eyeShape: QrEyeShape.square,
                  color: AppColors.bgDark1,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

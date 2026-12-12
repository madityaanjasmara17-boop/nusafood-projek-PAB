import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_typography.dart';

/// Reusable row widget that displays a single labeled profile attribute.
///
/// Follows the modular `ProfileInfoItem` architecture (Pertemuan 13) with an
/// icon, label, value, and an optional edit action button so profile rows stay
/// consistent across Light and Dark themes.
class ProfileInfoItem extends StatelessWidget {
  /// Leading icon representing this profile attribute.
  final IconData icon;

  /// Descriptive field label shown next to [icon].
  final String label;

  /// Current attribute value rendered on the trailing side.
  final String value;

  /// Whether an inline edit icon button is shown after [value].
  final bool showEditIcon;

  /// Callback invoked when the user taps the edit icon button.
  final VoidCallback? onEditPressed;

  /// Accent color applied to [icon] and its subtle container badge.
  final Color iconColor;

  /// Optional widget key attached to the rendered [value] text.
  final Key? valueKey;

  /// Creates a [ProfileInfoItem] row.
  const ProfileInfoItem({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.showEditIcon = false,
    this.onEditPressed,
    required this.iconColor,
    this.valueKey,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryText =
        isDark ? AppColors.textPrimaryDark : AppColors.textLightPrimary;
    final secondaryText =
        isDark ? AppColors.textSecondaryDark : AppColors.textLightSecondary;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: MediaQuery.of(context).size.width * 0.34,
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    color: iconColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: iconColor, size: 18),
                ),
                const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.bodySmall().copyWith(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: secondaryText,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Text(
              ': $value',
              key: valueKey,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.bodyMedium().copyWith(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: primaryText,
              ),
            ),
          ),
          if (showEditIcon)
            IconButton(
              key: Key('profile_edit_${label.toLowerCase()}'),
              onPressed: onEditPressed,
              tooltip: 'Ubah $label',
              visualDensity: VisualDensity.compact,
              icon: const Icon(
                Icons.edit_rounded,
                size: 18,
                color: AppColors.primaryTerracotta,
              ),
            ),
        ],
      ),
    );
  }
}

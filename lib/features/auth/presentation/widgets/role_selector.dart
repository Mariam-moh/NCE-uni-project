import 'package:flutter/material.dart';
import '../../../../core/constants/user_role.dart';
import '../../../../core/theme/theme.dart';

/// Three-option role radio selector: Student, Dean, Monitor.
/// NOTE: UserRole.supervisor is intentionally excluded — the backend has no
/// seed credential for it and it has no distinct dashboard. Re-add it to
/// [_visibleRoles] once the role is fully supported server-side.
class RoleSelector extends StatelessWidget {
  final UserRole selectedRole;
  final ValueChanged<UserRole> onRoleChanged;

  const RoleSelector({super.key, required this.selectedRole, required this.onRoleChanged});

  static const List<UserRole> _visibleRoles = [
    UserRole.student,
    UserRole.monitor,
    UserRole.dean,
  ];

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment:  WrapAlignment.center,
      spacing:    0,
      runSpacing: 8,
      children: _visibleRoles.map((role) {
        final bool isSelected = selectedRole == role;
        return GestureDetector(
          onTap: () => onRoleChanged(role),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Custom radio circle
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isSelected
                          ? AppColors.primaryDark
                          : AppColors.primaryDark.withValues(alpha: 0.70),
                      width: isSelected ? 2.5 : 2.0,
                    ),
                  ),
                  child: isSelected
                      ? Center(
                          child: Container(
                            width: 11,
                            height: 11,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColors.primaryDark,
                            ),
                          ),
                        )
                      : null,
                ),
                const SizedBox(width: 7),
                Text(
                  role.label,
                  style: AppTextStyles.bodyText.copyWith(
                    color: isSelected ? AppColors.primaryDark : AppColors.subtitleText,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}

import 'package:flutter/material.dart';

class TaskStatusBadge extends StatelessWidget {
  const TaskStatusBadge({required this.status, super.key});

  final String status;

  @override
  Widget build(BuildContext context) {
    final colors = _colorsFor(status);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        status,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: colors.foreground,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  _BadgeColors _colorsFor(String status) {
    switch (status) {
      case 'Done':
        return const _BadgeColors(
          background: Color(0xFFDFF7E8),
          foreground: Color(0xFF157A3D),
        );
      case 'Doing':
        return const _BadgeColors(
          background: Color(0xFFFFF1C7),
          foreground: Color(0xFF8A5A00),
        );
      case 'Todo':
      default:
        return const _BadgeColors(
          background: Color(0xFFDCEAFE),
          foreground: Color(0xFF1D4ED8),
        );
    }
  }
}

class _BadgeColors {
  const _BadgeColors({required this.background, required this.foreground});

  final Color background;
  final Color foreground;
}

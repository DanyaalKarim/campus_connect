import 'package:flutter/material.dart';

/// Shared visual language for the CampusConnect admin web console.
///
/// Every admin screen and widget imports this file so colours, radii, spacing
/// and shadows stay consistent. Values mirror the approved dashboard design.
class AdminColors {
  static const Color blue = Color(0xFF2459B8);
  static const Color navy = Color(0xFF26365D);
  static const Color background = Color(0xFFF7F8FA);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color orange = Color(0xFFFF922E);
  static const Color green = Color(0xFF55B86A);
  static const Color purple = Color(0xFF7650C7);
  static const Color pink = Color(0xFFE84F83);
  static const Color lightGrey = Color(0xFFEDEFF3);
  static const Color border = Color(0xFFE4E8EF);

  static const Color text = navy;
  static const Color textSecondary = Color(0xFF6B768E);
  static const Color textMuted = Color(0xFF98A2B3);

  // Soft tints used for icon tiles and chart fills.
  static const Color blueSoft = Color(0xFFE9F0FC);
  static const Color orangeSoft = Color(0xFFFFF1E3);
  static const Color greenSoft = Color(0xFFE8F6EB);
  static const Color purpleSoft = Color(0xFFF1EBFB);
  static const Color pinkSoft = Color(0xFFFDEBF2);

  // Status colours: pending orange, approved green, rejected red.
  static const Color danger = Color(0xFFE05252);
  static const Color dangerSoft = Color(0xFFFDECEC);

  static const Color sidebarBorder = lightGrey;
  static const Color sidebarHover = Color(0xFFF4F6FA);
}

class AdminRadii {
  static const double small = 10;
  static const double medium = 14;
  static const double large = 18;
}

class AdminSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 24;
}

class AdminShadows {
  static const List<BoxShadow> card = [
    BoxShadow(
      color: Color(0x0A26365D),
      blurRadius: 14,
      offset: Offset(0, 4),
    ),
  ];
}

/// Common page heading used by every admin section.
class AdminPageHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final List<Widget> actions;

  const AdminPageHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.actions = const [],
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 4,
          height: 38,
          decoration: BoxDecoration(
            color: AdminColors.blue,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AdminColors.text,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 12.5,
                  color: AdminColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        for (final action in actions) ...[
          const SizedBox(width: 10),
          action,
        ],
      ],
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../../widgets/placeholder_screen.dart';

/// Placeholder for the Masail module (built in Phase 5).
class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      title: 'Aqaid-e-Ahle Sunnat ke Masail',
      subtitle:
          'Masla Cards mukammal dalail aur hawala ke sath. Ye module Phase 5 me tayyar hoga.',
      icon: Icons.article_rounded,
    );
  }
}

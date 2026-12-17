import 'package:material_ui/material_ui.dart';

import '../../widgets/placeholder_screen.dart';

/// Placeholder for the Hadith module (built in Phase 4).
class BooksScreen extends StatelessWidget {
  const BooksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      title: 'Hadith Books',
      subtitle:
          'Sahih Bukhari, Sahih Muslim aur Mishkat-ul-Masabih. Ye module Phase 4 me tayyar hoga.',
      icon: Icons.auto_stories_rounded,
    );
  }
}

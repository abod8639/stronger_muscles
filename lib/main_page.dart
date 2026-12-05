import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:stronger_muscles/features/home/home_feature.dart';

class MainPage extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const MainPage({super.key, required this.navigationShell});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: MainBottomNavigationBar(
        navigationShell: navigationShell,
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../router/app_route_names.dart';

class QFuelAboutButton extends StatelessWidget {
  const QFuelAboutButton({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'Tentang aplikasi dan lisensi',
      icon: const Icon(Icons.info_outline_rounded),
      onPressed: () => context.pushNamed(AppRouteNames.settings),
    );
  }
}

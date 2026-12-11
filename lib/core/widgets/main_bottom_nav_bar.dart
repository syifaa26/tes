import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import 'main_bottom_nav_item.dart';

class MainBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const MainBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.primaryNavy,
        border: Border(top: BorderSide(color: AppColors.primaryNavyLight)),
      ),
      child: SafeArea(
        top: false,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 64),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              MainBottomNavItem(
                index: 0,
                currentIndex: currentIndex,
                label: 'SPBU',
                selectedIcon: Icons.local_gas_station_rounded,
                unselectedIcon: Icons.local_gas_station_outlined,
                onTap: () => onTap(0),
              ),
              MainBottomNavItem(
                index: 1,
                currentIndex: currentIndex,
                label: 'Catatan BBM',
                selectedIcon: Icons.receipt_long_rounded,
                unselectedIcon: Icons.receipt_long_outlined,
                onTap: () => onTap(1),
              ),
              MainBottomNavItem(
                index: 2,
                currentIndex: currentIndex,
                label: 'Kendaraan',
                selectedIcon: Icons.directions_car_rounded,
                unselectedIcon: Icons.directions_car_outlined,
                onTap: () => onTap(2),
              ),
              MainBottomNavItem(
                index: 3,
                currentIndex: currentIndex,
                label: 'Laporan',
                selectedIcon: Icons.assessment_rounded,
                unselectedIcon: Icons.assessment_outlined,
                onTap: () => onTap(3),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'dart:ui';
import 'package:flutter/material.dart';
import 'dashboard/navigation_and_dashboard_screen.dart';
import 'catalog/catalog_screen.dart';
import 'history/transaction_history_screen.dart';
import 'profile/profile_screen.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _indeksSekarang = 0;

  final List<Widget> _halaman = [
    const DashboardScreen(),
    const CatalogScreen(),
    const HistoryScreen(),
    const ProfileScreen(),
  ];

  void _pilihTab(int indeks) {
    setState(() {
      _indeksSekarang = indeks;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final bgFooter = isDark ? const Color(0xFF1E1E1E).withValues(alpha: 0.6) : Colors.white.withValues(alpha: 0.8);
    final selected = isDark ? Theme.of(context).colorScheme.primaryContainer : const Color(0xFF106E00);
    final borderColor = selected.withValues(alpha: 0.3);
    final dividerColor = isDark ? const Color(0xFF4A4B4F) : const Color(0xFFE0E0E0);
    final unselected = isDark ? Colors.grey.shade500 : Colors.grey.shade600;

    // Data tab: (ikon outline, ikon solid, label)
    final tabs = [
      (Icons.home_outlined,         Icons.home,         'DASHBOARD'),
      (Icons.shopping_bag_outlined,  Icons.shopping_bag,  'CATALOG'),
      (Icons.receipt_long_outlined,  Icons.receipt_long,  'HISTORY'),
      (Icons.person_outline,         Icons.person,        'PROFILE'),
    ];

    return Scaffold(
      extendBody: true,
      body: _halaman[_indeksSekarang],
      bottomNavigationBar: ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            height: 70,
            decoration: BoxDecoration(
              color: bgFooter,
              border: Border(
                top: BorderSide(
                  color: borderColor,
                  width: 1.5,
                ),
              ),
            ),
            child: Row(
              children: List.generate(tabs.length * 2 - 1, (i) {
                // Indeks ganjil = sekat vertikal
                if (i.isOdd) {
                  return SizedBox(
                    height: 30,
                    child: VerticalDivider(
                      color: dividerColor,
                      width: 1,
                      thickness: 1,
                    ),
                  );
                }

                final tabIndex = i ~/ 2;
                final isActive = _indeksSekarang == tabIndex;
                final iconOutline = tabs[tabIndex].$1;
                final iconSolid   = tabs[tabIndex].$2;
                final label       = tabs[tabIndex].$3;

                return Expanded(
                  child: InkWell(
                    onTap: () => _pilihTab(tabIndex),
                    splashColor: selected.withValues(alpha: 0.12),
                    highlightColor: selected.withValues(alpha: 0.06),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          isActive ? iconSolid : iconOutline,
                          color: isActive ? selected : unselected,
                          size: 24,
                          shadows: isActive ? [
                            Shadow(
                              color: selected,
                              blurRadius: isDark ? 12 : 6,
                            ),
                          ] : null,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          label,
                          style: TextStyle(
                            color: isActive ? selected : unselected,
                            fontSize: 12,
                            fontWeight: isActive ? FontWeight.w900 : FontWeight.w500,
                            shadows: isActive ? [
                              Shadow(
                                color: selected.withValues(alpha: 0.5),
                                blurRadius: isDark ? 8 : 4,
                              ),
                            ] : null,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}


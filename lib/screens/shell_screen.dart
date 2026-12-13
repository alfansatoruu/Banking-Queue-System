import 'package:flutter/material.dart';

import '../widgets/app_nav_bar.dart';
import 'customer_screen.dart';
import 'monitor_screen.dart';
import 'staff_screen.dart';

/// Kerangka dengan navigasi bawah.
/// TODO(DB): setelah ada login, tampilkan tab Petugas & Monitor
/// hanya untuk akun berperan staff/admin.
class ShellScreen extends StatefulWidget {
  const ShellScreen({super.key});

  @override
  State<ShellScreen> createState() => _ShellScreenState();
}

class _ShellScreenState extends State<ShellScreen> {
  int _index = 0;

  static const _items = [
    NavItem(Icons.home_outlined, 'Nasabah'),
    NavItem(Icons.support_agent, 'Petugas'),
    NavItem(Icons.tv_outlined, 'Monitor'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: const [CustomerScreen(), StaffScreen(), MonitorScreen()],
      ),
      bottomNavigationBar: AppNavBar(
        currentIndex: _index,
        items: _items,
        onTap: (i) => setState(() => _index = i),
      ),
    );
  }
}

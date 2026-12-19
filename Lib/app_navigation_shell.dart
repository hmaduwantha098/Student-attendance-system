import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'account_store.dart';
import 'login_screen.dart';

class AppNavigationShell extends StatelessWidget {
  const AppNavigationShell({
    required this.currentRoute,
    required this.child,
    super.key,
  });

  final String currentRoute;
  final Widget child;

  static const _menuItems = [
    _MenuItem('Home', Icons.home_outlined, '/home'),
    _MenuItem('Features', Icons.widgets_outlined, '/features'),
    _MenuItem('About', Icons.info_outline_rounded, '/about'),
    _MenuItem('Contact', Icons.mail_outline_rounded, '/contact'),
    _MenuItem('Dashboard', Icons.dashboard_outlined, '/dashboard'),
    _MenuItem('Students', Icons.people_alt_outlined, '/students'),
    _MenuItem('Attendance', Icons.fact_check_outlined, '/attendance'),
    _MenuItem('Reports', Icons.bar_chart_outlined, '/reports'),
    _MenuItem('Categories', Icons.category_outlined, '/categories'),
    _MenuItem('Profile', Icons.person_outline_rounded, '/profile'),
    _MenuItem('Settings', Icons.settings_outlined, '/settings'),
    _MenuItem('Universities', Icons.account_balance_outlined, '/universities'),
    _MenuItem('Log out', Icons.logout_rounded, '/login'),
  ];

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 820) return child;

        return Scaffold(
          backgroundColor: const Color(0xFFF1F2F3),
          drawer: AppNavigationDrawer(currentRoute: currentRoute),
          body: SafeArea(
            child: Column(
              children: [
                Container(
                  key: const ValueKey('app-navigation-bar'),
                  height: 56,
                  width: double.infinity,
                  alignment: Alignment.centerLeft,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: const BoxDecoration(color: Color(0xFF2563EB)),
                  child: Builder(
                    builder: (menuContext) => IconButton(
                      tooltip: 'Open navigation menu',
                      onPressed: () => Scaffold.of(menuContext).openDrawer(),
                      icon: const Icon(Icons.menu_rounded, color: Colors.white),
                    ),
                  ),
                ),
                Expanded(child: child),
              ],
            ),
          ),
        );
      },
    );
  }
}

class AppNavigationDrawer extends StatelessWidget {
  const AppNavigationDrawer({required this.currentRoute, super.key});

  final String currentRoute;

  @override
  Widget build(BuildContext context) {
    return Drawer(
      key: const ValueKey('app-navigation-drawer'),
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 12, 16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Expanded(child: _NavigationProfileHeader()),
                  IconButton(
                    tooltip: 'Close navigation menu',
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: Color(0xFFE5E7EB)),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 20),
                child: Column(
                  children: [
                    for (final item in AppNavigationShell._menuItems)
                      if (item.label != 'Log out')
                        _buildDrawerItem(context, item),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8),
                      child: Divider(height: 1, color: Color(0xFFE5E7EB)),
                    ),
                    _buildDrawerItem(
                      context,
                      AppNavigationShell._menuItems.last,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawerItem(BuildContext context, _MenuItem item) {
    final isSelected = item.label == _menuLabelForRoute(currentRoute);

    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Semantics(
        button: true,
        selected: isSelected,
        label: item.label,
        child: Material(
          color: isSelected ? const Color(0xFFEEEEEE) : Colors.transparent,
          borderRadius: BorderRadius.circular(24),
          child: InkWell(
            key: ValueKey('app-menu-${item.label.toLowerCase()}'),
            borderRadius: BorderRadius.circular(24),
            onTap: () {
              if (item.label == 'Log out') {
                AppAuth.signOut();
                Navigator.of(
                  context,
                ).pushNamedAndRemoveUntil('/login', (route) => false);
                return;
              }

              final navigator = Navigator.of(context);
              navigator.pop();
              if (currentRoute != item.route) {
                navigator.pushNamed(item.route);
              }
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
              child: Row(
                children: [
                  Icon(
                    item.icon,
                    size: 20,
                    color: isSelected
                        ? const Color(0xFF111827)
                        : const Color(0xFF737A7C),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      item.label,
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: isSelected
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: const Color(0xFF111827),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavigationProfileHeader extends StatelessWidget {
  const _NavigationProfileHeader();

  @override
  Widget build(BuildContext context) {
    final profile = AccountStore.instance.profile;
    final name = profile.isCreated
        ? profile.displayName
        : (AppAuth.authenticatedEmail?.split('@').first ?? 'Admin User');
    final subtitle = profile.role.isNotEmpty ? profile.role : 'Administrator';
    final initials = profile.isCreated
        ? profile.initials
        : (name.isEmpty ? 'A' : name.substring(0, 1).toUpperCase());

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          radius: 25,
          backgroundColor: const Color(0xFFE5E7EB),
          child: Text(
            initials,
            style: GoogleFonts.inter(
              fontWeight: FontWeight.w700,
              color: const Color(0xFF374151),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF111827),
          ),
        ),
        const SizedBox(height: 3),
        Text(
          subtitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.inter(
            fontSize: 12,
            color: const Color(0xFF6B7280),
          ),
        ),
      ],
    );
  }
}

String _menuLabelForRoute(String route) {
  for (final item in AppNavigationShell._menuItems) {
    if (item.route == route) return item.label;
  }
  return 'Home';
}

class _MenuItem {
  const _MenuItem(this.label, this.icon, this.route);

  final String label;
  final IconData icon;
  final String route;
}

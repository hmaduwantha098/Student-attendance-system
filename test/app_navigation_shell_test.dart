import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:student_attendance_system/app_navigation_shell.dart';
import 'package:student_attendance_system/main.dart';

void main() {
  testWidgets('desktop navigation stays hidden until the left menu is opened', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: const AppNavigationShell(
          currentRoute: '/home',
          child: Scaffold(body: Text('Home screen')),
        ),
        routes: {
          '/home': (_) => const Scaffold(body: Text('Home screen')),
          '/features': (_) => const Scaffold(body: Text('Features screen')),
          '/about': (_) => const Scaffold(body: Text('About screen')),
          '/contact': (_) => const Scaffold(body: Text('Contact screen')),
          '/login': (_) => const Scaffold(body: Text('Login screen')),
        },
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Features'), findsNothing);
    expect(find.byTooltip('Open navigation menu'), findsOneWidget);
    expect(
      tester.getCenter(find.byTooltip('Open navigation menu')).dx,
      lessThan(100),
    );
    final menuBar = tester.widget<Container>(
      find.byKey(const ValueKey('app-navigation-bar')),
    );
    expect(
      (menuBar.decoration! as BoxDecoration).color,
      const Color(0xFF2563EB),
    );
    expect(
      tester
          .widget<Icon>(
            find.descendant(
              of: find.byTooltip('Open navigation menu'),
              matching: find.byType(Icon),
            ),
          )
          .color,
      Colors.white,
    );
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    expect(find.byType(Drawer), findsOneWidget);
    expect(
      tester.getRect(find.byKey(const ValueKey('app-navigation-drawer'))).left,
      closeTo(0, 1),
    );
    expect(
      tester.getCenter(find.byType(CircleAvatar).first).dy,
      lessThan(tester.getCenter(find.text('Home')).dy),
    );
    const labels = [
      'Home',
      'Features',
      'About',
      'Contact',
      'Dashboard',
      'Students',
      'Attendance',
      'Reports',
      'Categories',
      'Profile',
      'Settings',
      'Universities',
    ];
    final centers = [
      for (final label in labels) tester.getCenter(find.text(label)),
    ];
    expect(
      centers.map((point) => point.dy).toList(),
      orderedEquals(centers.map((point) => point.dy).toList()..sort()),
    );
    expect(find.text('Log out'), findsOneWidget);

    await tester.tap(find.text('Features'));
    await tester.pumpAndSettle();
    expect(find.text('Features screen'), findsOneWidget);
  });

  testWidgets('menu log out returns to login and clears authentication', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    AppAuth.isAuthenticated = true;
    await tester.pumpWidget(
      MaterialApp(
        home: const AppNavigationShell(
          currentRoute: '/dashboard',
          child: Scaffold(body: Text('Dashboard screen')),
        ),
        routes: {'/login': (_) => const Scaffold(body: Text('Login screen'))},
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Log out'));
    await tester.tap(find.text('Log out'));
    await tester.pumpAndSettle();

    expect(find.text('Login screen'), findsOneWidget);
    expect(AppAuth.isAuthenticated, isFalse);
  });

  testWidgets(
    'desktop navigation drawer remains available after route navigation',
    (tester) async {
      tester.view.physicalSize = const Size(1200, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      AppAuth.signOut();
      await tester.pumpWidget(const StudentAttendanceApp());
      await tester.enterText(
        find.byType(TextFormField).at(0),
        'admin@attendify.com',
      );
      await tester.enterText(find.byType(TextFormField).at(1), 'secure123');
      await tester.tap(find.text('Log In'));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Open navigation menu'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('app-menu-features')));
      await tester.pumpAndSettle();

      expect(find.text('Everything you need to stay on track'), findsOneWidget);
      expect(find.text('Dashboard'), findsNothing);
      await tester.tap(find.byTooltip('Open navigation menu'));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('app-menu-dashboard')), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'compact home navigation opens a blue left drawer with every page',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          home: const HomePage(),
          routes: {
            '/home': (_) => const Scaffold(body: Text('Home route')),
            '/features': (_) => const Scaffold(body: Text('Features route')),
            '/about': (_) => const Scaffold(body: Text('About route')),
            '/contact': (_) => const Scaffold(body: Text('Contact route')),
            '/dashboard': (_) => const Scaffold(body: Text('Dashboard route')),
            '/login': (_) => const Scaffold(body: Text('Login route')),
          },
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byTooltip('Open navigation menu'), findsOneWidget);
      expect(find.byKey(const ValueKey('app-menu-dashboard')), findsNothing);
      final menuBar = tester.widget<Container>(
        find.byKey(const ValueKey('home-navigation-bar')),
      );
      expect(
        (menuBar.decoration! as BoxDecoration).color,
        const Color(0xFF2563EB),
      );
      await tester.tap(find.byTooltip('Open navigation menu'));
      await tester.pumpAndSettle();
      expect(find.byType(Drawer), findsOneWidget);
      expect(
        tester
            .getRect(find.byKey(const ValueKey('app-navigation-drawer')))
            .left,
        closeTo(0, 1),
      );
      for (final label in const [
        'Home',
        'Features',
        'About',
        'Contact',
        'Dashboard',
        'Students',
        'Attendance',
        'Reports',
        'Categories',
        'Profile',
        'Settings',
        'Universities',
        'Log out',
      ]) {
        expect(
          find.byKey(ValueKey('app-menu-${label.toLowerCase()}')),
          findsOneWidget,
        );
      }

      await tester.tap(find.byKey(const ValueKey('app-menu-dashboard')));
      await tester.pumpAndSettle();
      expect(find.text('Dashboard route'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('compact screens keep the existing page layout', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        home: AppNavigationShell(
          currentRoute: '/home',
          child: Scaffold(body: Text('Home screen')),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Home screen'), findsOneWidget);
    expect(find.text('Features'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}

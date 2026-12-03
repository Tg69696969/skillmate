import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'screens/auth.dart';
import 'features/studio.dart';
import 'features/mbti/mbti_screen.dart';
import 'screens/chat.dart';
import 'screens/home.dart';
import 'screens/swipe.dart';
import 'screens/profile.dart';
import 'screens/requests.dart';
import 'theme.dart';
import 'widgets.dart';

/// Нэвтрэлтийн төлөв өөрчлөгдөхөд router-ийг дахин шалгуулна.
class _AuthRefresh extends ChangeNotifier {
  late final StreamSubscription _sub;
  _AuthRefresh() {
    _sub = Supabase.instance.client.auth.onAuthStateChange
        .listen((_) => notifyListeners());
  }
  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}

CustomTransitionPage<void> _page(GoRouterState state, Widget child) =>
    CustomTransitionPage<void>(
        key: state.pageKey,
        child: child,
        transitionDuration: const Duration(milliseconds: 240),
        reverseTransitionDuration: const Duration(milliseconds: 200),
        transitionsBuilder: (context, animation, secondary, child) {
          if (MediaQuery.of(context).disableAnimations) return child;
          final curve =
              CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
          return FadeTransition(
              opacity: curve,
              child: SlideTransition(
                  position: Tween<Offset>(
                          begin: const Offset(.025, 0), end: Offset.zero)
                      .animate(curve),
                  child: child));
        });

final appRouter = GoRouter(
  initialLocation: '/splash',
  refreshListenable: _AuthRefresh(),
  redirect: (context, state) {
    final loggedIn = Supabase.instance.client.auth.currentSession != null;
    final loc = state.matchedLocation;
    if (loc == '/splash') return null;
    final isAuth = loc == '/login' || loc == '/register';
    if (!loggedIn && !isAuth) return '/login';
    if (loggedIn && isAuth) return '/home';
    return null;
  },
  routes: [
    GoRoute(
        path: '/splash', pageBuilder: (_, s) => _page(s, const SplashScreen())),
    GoRoute(
        path: '/login', pageBuilder: (_, s) => _page(s, const LoginScreen())),
    GoRoute(
        path: '/register',
        pageBuilder: (_, s) => _page(s, const RegisterScreen())),
    ShellRoute(
      builder: (_, state, child) =>
          MainShell(location: state.matchedLocation, child: child),
      routes: [
        GoRoute(
            path: '/home',
            pageBuilder: (_, s) => _page(s, const DashboardScreen())),
        GoRoute(
            path: '/discover',
            pageBuilder: (_, s) => _page(s, const SwipeScreen())),
        GoRoute(
            path: '/create',
            pageBuilder: (_, s) => _page(s, const CreateScreen())),
        GoRoute(
            path: '/discover-list',
            pageBuilder: (_, s) => _page(s, const HomeScreen())),
        GoRoute(
            path: '/requests',
            pageBuilder: (_, s) => _page(s, const RequestsScreen())),
        GoRoute(
            path: '/chats',
            pageBuilder: (_, s) => _page(s, const ChatListScreen())),
        GoRoute(
            path: '/profile',
            pageBuilder: (_, s) => _page(s, const ProfileScreen())),
      ],
    ),
    GoRoute(
      path: '/chat/:id',
      pageBuilder: (_, s) => CustomTransitionPage<void>(
        key: s.pageKey,
        transitionDuration: const Duration(milliseconds: 300),
        reverseTransitionDuration: const Duration(milliseconds: 240),
        child: ChatScreen(
          requestId: int.parse(s.pathParameters['id']!),
          otherId: s.uri.queryParameters['other'] ?? '',
          otherName: s.uri.queryParameters['name'] ?? '',
        ),
        transitionsBuilder: (_, animation, __, child) {
          final curved =
              CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
          return FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position:
                  Tween<Offset>(begin: const Offset(0.08, 0), end: Offset.zero)
                      .animate(curved),
              child: child,
            ),
          );
        },
      ),
    ),
    GoRoute(
        path: '/comments/:id',
        pageBuilder: (_, s) =>
            _page(s, CommentsScreen(id: int.parse(s.pathParameters['id']!)))),
    GoRoute(
        path: '/feed', pageBuilder: (_, s) => _page(s, const PostsScreen())),
    GoRoute(
        path: '/portfolio',
        pageBuilder: (_, s) => _page(s, const PostsScreen(mine: true))),
    GoRoute(
        path: '/compose',
        builder: (_, s) =>
            ComposeScreen(kind: s.uri.queryParameters['kind'] ?? 'feed')),
    GoRoute(
        path: '/rooms', pageBuilder: (_, s) => _page(s, const RoomsScreen())),
    GoRoute(
        path: '/room-create',
        pageBuilder: (_, s) => _page(s, const RoomCreateScreen())),
    GoRoute(
        path: '/room/:id',
        builder: (_, s) => RoomScreen(
            id: int.parse(s.pathParameters['id']!),
            title: (s.extra as Map?)?['title']?.toString() ?? 'Skill Room')),
    GoRoute(
        path: '/calendar',
        pageBuilder: (_, s) => _page(s, const CalendarScreen())),
    GoRoute(
        path: '/session-book',
        pageBuilder: (_, s) => _page(s, const BookScreen())),
    GoRoute(
        path: '/review/:id',
        builder: (_, s) =>
            ReviewScreen(id: int.parse(s.pathParameters['id']!))),
    GoRoute(
        path: '/growth', pageBuilder: (_, s) => _page(s, const GrowthScreen())),
    GoRoute(
        path: '/xp-rules',
        pageBuilder: (_, s) => _page(s, const XpRulesScreen())),
    GoRoute(
        path: '/skill-tree',
        pageBuilder: (_, s) => _page(s, const SkillTreeScreen())),
    GoRoute(
        path: '/notifications',
        pageBuilder: (_, s) => _page(s, const NotificationsScreen())),
    GoRoute(
        path: '/appearance',
        pageBuilder: (_, s) => _page(s, const AppearanceScreen())),
    GoRoute(
        path: '/mbti',
        pageBuilder: (_, s) => _page(
            s,
            MbtiScreen(
                draft: s.uri.queryParameters['draft'] == '1',
                initial: s.extra is String ? s.extra as String : null))),
    GoRoute(
        path: '/profile/edit',
        pageBuilder: (_, s) => _page(s, const ProfileEditScreen())),
    GoRoute(
        path: '/skills', pageBuilder: (_, s) => _page(s, const SkillsScreen())),
    GoRoute(
        path: '/settings',
        pageBuilder: (_, s) => _page(s, const SettingsScreen())),
  ],
);

class MainShell extends StatelessWidget {
  final String location;
  final Widget child;
  const MainShell({super.key, required this.location, required this.child});

  static const _paths = ['/home', '/discover', '/create', '/chats', '/profile'];

  @override
  Widget build(BuildContext context) {
    final found = _paths.indexWhere((p) => location.startsWith(p));
    final idx = location == '/discover-list' ? 1 : (found < 0 ? 0 : found);
    return Scaffold(
      body: child,
      backgroundColor: location == '/discover' ? vibeBg : null,
      bottomNavigationBar: _NavBar(
          vibe: location == '/discover',
          index: idx,
          onTap: (i) => context.go(_paths[i])),
    );
  }
}

class _NavItem {
  final IconData icon, activeIcon;
  final String label;
  const _NavItem(this.icon, this.activeIcon, this.label);
}

/// Хөвөх pill хэлбэрийн навигаци: идэвхтэй таб нь градиентээр тэлж нэрээ харуулна.
class _NavBar extends StatelessWidget {
  final int index;
  final ValueChanged<int> onTap;
  final bool vibe;
  const _NavBar({required this.index, required this.onTap, this.vibe = false});

  static const _items = [
    _NavItem(Icons.home_outlined, Icons.home_rounded, 'Нүүр'),
    _NavItem(Icons.explore_outlined, Icons.explore_rounded, 'Match'),
    _NavItem(Icons.add_circle_outline, Icons.add_circle_rounded, 'Нэмэх'),
    _NavItem(
        Icons.chat_bubble_outline_rounded, Icons.chat_bubble_rounded, 'Чат'),
    _NavItem(Icons.person_outline_rounded, Icons.person_rounded, 'Профайл'),
  ];

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Container(
              height: 68,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                color: vibe ? vibePanel : p.surface,
                borderRadius: BorderRadius.circular(30),
                border: Border.all(
                    color: vibe ? vibeViolet.withAlpha(45) : p.border),
                boxShadow: softShadow(context),
              ),
              child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    for (var i = 0; i < _items.length; i++)
                      Flexible(
                          child: _NavButton(
                              vibe: vibe,
                              item: _items[i],
                              selected: i == index,
                              onTap: () => onTap(i))),
                  ]),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  final _NavItem item;
  final bool selected;
  final VoidCallback onTap;
  final bool vibe;
  const _NavButton(
      {required this.item,
      required this.selected,
      required this.onTap,
      this.vibe = false});

  @override
  Widget build(BuildContext context) => Pressable(
        onTap: onTap,
        scale: 0.92,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
          width: 58,
          height: 54,
          decoration: BoxDecoration(
              color: selected ? vibeLime : null,
              borderRadius: BorderRadius.circular(16)),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(selected ? item.activeIcon : item.icon,
                size: 22,
                color:
                    selected ? vibeBg : (vibe ? vibeMuted : context.pal.muted)),
            const SizedBox(height: 4),
            Text(item.label,
                style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: selected
                        ? vibeBg
                        : (vibe ? vibeMuted : context.pal.muted)))
          ]),
        ),
      );
}

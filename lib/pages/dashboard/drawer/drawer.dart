import 'dart:developer';

import 'package:digimag/utils/providers/bookmark_provider.dart';
import 'package:digimag/utils/providers/category_provider.dart';
import 'package:digimag/utils/services/auth_service.dart';
import 'package:digimag/utils/services/user_services.dart';
import 'package:provider/provider.dart';
import 'package:flutter/material.dart';
import 'package:digimag/utils/routes/routes.dart';
import 'package:digimag/widgets/masthead.dart';
import 'package:digimag/widgets/themes.dart';

class DrawerPage extends StatefulWidget {
  const DrawerPage({super.key, this.userService});

  final UserService? userService;

  @override
  State<DrawerPage> createState() => _DrawerPageState();
}

class _DrawerPageState extends State<DrawerPage> {
  Map<String, String?> _userInfo = {
    'Name': '',
    'Email': '',
  };

  @override
  void initState() {
    super.initState();
    _loadUserInfo();
  }

  Future<void> _loadUserInfo() async {
    try {
      final userInfo =
          await (widget.userService ?? UserService()).getUserInfo();
      if (!mounted) return;
      setState(() {
        _userInfo = userInfo;
      });
    } catch (e) {
      log("Failed to load user info: $e");
      if (!mounted) return;
      setState(() {
        _userInfo = {'Name': 'DigiMag reader', 'Email': ''};
      });
    }
  }

  Future<void> _logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sign out of DigiMag?'),
        content: const Text(
            'Your sections and saved stories stay with your account.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sign out'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final categories = context.read<CategoryProvider>();
    final bookmarks = context.read<BookmarkProvider>();
    await AuthService().signOut();
    categories.clear();
    bookmarks.clear();
    if (mounted) {
      Navigator.of(context)
          .pushNamedAndRemoveUntil(MyRoutes.landingRoute, (route) => false);
    }
  }

  /// Closes the drawer before opening a page, so it isn't still open when
  /// the reader comes back.
  void _open(String route) {
    Navigator.pop(context);
    Navigator.pushNamed(context, route);
  }

  static String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    if (parts.isEmpty) return 'D';
    return parts.take(2).map((p) => p.characters.first.toUpperCase()).join();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = NewsPalette.of(context);
    final name = (_userInfo['Name'] ?? '').trim();
    final email = (_userInfo['Email'] ?? '').trim();
    final bookmarkCount = context.watch<BookmarkProvider>().bookmarks.length;

    Widget item(IconData icon, String label, String route, {String? badge}) {
      return ListTile(
        leading: Icon(icon, color: palette.muted),
        title: Text(label, style: theme.textTheme.titleSmall),
        trailing: badge == null
            ? null
            : Text(badge,
                style: TextStyle(
                    color: palette.accent, fontWeight: FontWeight.w700)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 24),
        onTap: () => _open(route),
      );
    }

    return Drawer(
      backgroundColor: theme.colorScheme.surface,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
              child: const Masthead(size: 30),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 4, 24, 20),
              child: Text('Stories worth your time',
                  style: TextStyle(
                      fontFamily: AppFonts.serif,
                      fontStyle: FontStyle.italic,
                      color: palette.muted)),
            ),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: palette.sunken,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: palette.accent,
                    child: Text(
                      _initials(name),
                      style: TextStyle(
                          color: theme.colorScheme.onPrimary,
                          fontWeight: FontWeight.w700),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(name.isEmpty ? 'DigiMag reader' : name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleSmall),
                        if (email.isNotEmpty)
                          Text(email,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                  fontSize: 13, color: palette.muted)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  item(Icons.bookmark_border_rounded, 'Saved stories',
                      MyRoutes.bookmarksRoute,
                      badge: bookmarkCount == 0 ? null : '$bookmarkCount'),
                  item(Icons.rate_review_outlined, 'Send feedback',
                      MyRoutes.feedbackRoute),
                  item(Icons.mail_outline_rounded, 'Contact us',
                      MyRoutes.contactRoute),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 24),
                    child: Divider(),
                  ),
                  item(Icons.info_outline_rounded, 'About DigiMag',
                      MyRoutes.aboutRoute),
                  item(Icons.privacy_tip_outlined, 'Privacy policy',
                      MyRoutes.privacypolicyRoute),
                ],
              ),
            ),
            const Divider(height: 1),
            ListTile(
              leading: Icon(Icons.logout_rounded, color: palette.accent),
              title: Text('Sign out',
                  style: theme.textTheme.titleSmall
                      ?.copyWith(color: palette.accent)),
              contentPadding: const EdgeInsets.symmetric(horizontal: 24),
              onTap: _logout,
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

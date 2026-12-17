import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_scope.dart';
import '../theme/app_theme.dart';
import '../widgets/add_entry_sheet.dart';
import '../widgets/bottom_nav.dart';
import 'review_page.dart';
import 'today_page.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> with WidgetsBindingObserver {
  int _index = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      AppScope.of(context).controller.refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
        systemNavigationBarColor: AppColors.surface,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: AppColors.bg,
        resizeToAvoidBottomInset: false,
        extendBody: true,
        body: IndexedStack(
          index: _index,
          children: const [
            TodayPage(),
            ReviewPage(),
          ],
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
        floatingActionButton: FloatingActionButton.extended(
          key: const Key('add_entry_fab'),
          onPressed: () {
            HapticFeedback.selectionClick();
            showAddEntrySheet(context);
          },
          backgroundColor: AppColors.selfColor,
          foregroundColor: Colors.white,
          elevation: 2,
          highlightElevation: 3,
          extendedPadding: const EdgeInsets.symmetric(horizontal: 20),
          shape: const StadiumBorder(),
          icon: const Icon(Icons.add_rounded, size: 22),
          label: Text(
            '记一笔',
            style: AppText.sans(
              size: 14,
              weight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ),
        bottomNavigationBar: XianjiNavBar(
          selectedIndex: _index,
          onSelected: (value) {
            if (value == _index) return;
            HapticFeedback.selectionClick();
            setState(() => _index = value);
          },
        ),
      ),
    );
  }
}

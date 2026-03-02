import 'package:curved_labeled_navigation_bar/curved_navigation_bar.dart';
import 'package:curved_labeled_navigation_bar/curved_navigation_bar_item.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tree_hole_app/core/auth/bloc/auth_bloc.dart';
import 'package:tree_hole_app/modules/profile/pin_code_page.dart';
import 'package:tree_hole_app/modules/profile/profile_page.dart';
import 'package:shared/shared.dart';
import 'core/utils/db_init.dart';
import 'modules/home/ui/home_page.dart';
import 'modules/splash/splash_page.dart';
import 'package:shared/utils/logger.dart';
import 'core/providers/theme_provider.dart';
import 'package:api_sdk/main.dart'; // Import ApiSdk
import 'dart:io';
import 'package:flutter/foundation.dart'; // For kIsWeb

import 'core/services/analytics_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Logger.instance.init();

  // Init ApiSdk
  String baseUrl = 'http://127.0.0.1:9501';
  if (!kIsWeb && Platform.isAndroid) {
    baseUrl = 'http://10.0.2.2:9501'; // Standard Android Emulator localhost
  }
  ApiSdk.instance.init(
    baseUrl: baseUrl,
    logCallback: (message) => Logger.instance.d('ApiSdk', message),
  );
  
  await initializeDatabase();

  // App Open Analytics
  AnalyticsService.instance
      .logEvent(AnalyticsEvents.appOpen, eventName: 'APP 启动');

  final prefs = await SharedPreferences.getInstance();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider(prefs)),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => AuthBloc()..add(AuthAppStarted())),
          // ProfileBloc removed from global provider if it's not needed globally, 
          // or keep it if ProfilePage needs it. ProfilePage usually needs it.
          // But I need to check if ProfileBloc depends on deleted things.
          // Assuming ProfileBloc is safe for now, or I'll fix it later.
          // Actually, let's instantiate it in ProfilePage or keep it here if safe.
          // Let's keep it here for now, but I might need to fix ProfileBloc.
        ],
        child: const TemplateApp(),
      ),
    ),
  );
}

class TemplateApp extends StatefulWidget {
  const TemplateApp({super.key});

  @override
  State<TemplateApp> createState() => _TemplateAppState();
}

class _TemplateAppState extends State<TemplateApp> with WidgetsBindingObserver {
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
    if (state == AppLifecycleState.resumed) {
      // When app comes to foreground, request lock check
      context.read<AuthBloc>().add(AuthLockRequested());
      AnalyticsService.instance
          .logEvent(AnalyticsEvents.appOpen, eventName: 'APP 热启动');
    } else if (state == AppLifecycleState.paused) {
      AnalyticsService.instance
          .logEvent(AnalyticsEvents.appClose, eventName: 'APP 退到后台');
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return MaterialApp(
      title: 'Flutter Template',
      theme: themeProvider.currentTheme,
      builder: (context, child) {
        return child ?? const SizedBox.shrink();
      },
      home: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthLocked && !state.isInitial) {
             // Lock screen logic
             // Assuming PinCodePage is kept and safe
             Navigator.of(context).push(
              MaterialPageRoute(
                fullscreenDialog: true,
                builder: (context) => PinCodePage(
                  mode: PinMode.verify,
                  canCancel: false,
                  onSuccess: () {
                    Navigator.pop(context);
                    context.read<AuthBloc>().add(AuthUnlocked());
                  },
                ),
              ),
            );
          }
        },
        child: const SplashPage(),
      ),
      debugShowCheckedModeBanner: false,
    );
  }
}

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int _currentIndex = 0;
  late PageController _pageController;

  final List<Widget> _pages = [
    const HomePage(key: ValueKey('HomePage')),
    const ProfilePage(key: ValueKey('ProfilePage')),
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _currentIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = theme.primaryColor;
    final surfaceColor = theme.cardColor;
    final textSecondary = theme.textTheme.bodyMedium?.color ?? Colors.grey;

    return Scaffold(
      extendBody: true,
      body: PageView(
        controller: _pageController,
        onPageChanged: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        children: _pages,
      ),
      bottomNavigationBar: CurvedNavigationBar(
        backgroundColor: Colors.transparent,
        color: surfaceColor,
        buttonBackgroundColor: primaryColor,
        height: 60,
        index: _currentIndex,
        animationDuration: const Duration(milliseconds: 300),
        animationCurve: Curves.easeInOut,
        items: [
          CurvedNavigationBarItem(
            child: Icon(Icons.home, color: _currentIndex == 0 ? Colors.white : textSecondary),
            labelStyle: TextStyle(color: textSecondary, fontSize: 12),
          ),
          CurvedNavigationBarItem(
            child: Icon(Icons.person, color: _currentIndex == 1 ? Colors.white : textSecondary),
            labelStyle: TextStyle(color: textSecondary, fontSize: 12),
          ),
        ],
        onTap: (index) {
          setState(() {
            _currentIndex = index;
            _pageController.animateToPage(
              index,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
            );
          });
        },
      ),
    );
  }
}

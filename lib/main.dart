import 'dart:async';
import 'package:app_links/app_links.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:avtotest/core/constants/supabase_constants.dart';

import 'package:package_info_plus/package_info_plus.dart';
import 'core/theme/app_theme.dart';
import 'core/utils/app_router.dart';
import 'core/providers/flavor_provider.dart';
import 'features/auth/presentation/providers/auth_providers.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  EasyLocalization.logger.enableBuildModes = [];

  await Supabase.initialize(
    url: SupabaseConstants.url,
    anonKey: SupabaseConstants.anonKey,
  );

  final packageInfo = await PackageInfo.fromPlatform();
  final flavor = packageInfo.packageName == 'uz.avtotest.admin' 
      ? AppFlavor.admin 
      : AppFlavor.user;

  // Status bar rangini sozlash
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Color(0xFF0A1628),
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  // Portrait orientation
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Services initialization
  final prefs = await SharedPreferences.getInstance();
  await MobileAds.instance.initialize();

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        appFlavorProvider.overrideWithValue(flavor),
      ],
      child: EasyLocalization(
        supportedLocales: const [Locale('uz'), Locale('ru')],
        path: 'assets/translations',
        fallbackLocale: const Locale('uz'),
        child: const UzAvtoTestApp(),
      ),
    ),
  );
}

class UzAvtoTestApp extends ConsumerStatefulWidget {
  const UzAvtoTestApp({super.key});

  @override
  ConsumerState<UzAvtoTestApp> createState() => _UzAvtoTestAppState();
}

class _UzAvtoTestAppState extends ConsumerState<UzAvtoTestApp> {
  late AppLinks _appLinks;
  StreamSubscription<Uri>? _linkSubscription;

  @override
  void initState() {
    super.initState();
    _initDeepLinks();
  }

  void _initDeepLinks() {
    _appLinks = AppLinks();
    _linkSubscription = _appLinks.uriLinkStream.listen((uri) {
      _handleDeepLink(uri);
    });
  }

  void _handleDeepLink(Uri uri) {
    if (uri.scheme == 'uz.avtotest.pro' && uri.host == 'reset-password') {
      // Supabase handles the session from the URL fragment automatically.
      // We just need to navigate to the reset password page.
      ref.read(routerProvider).go('/reset-password');
    }
  }

  @override
  void dispose() {
    _linkSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'AvtoTest',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      routerConfig: router,
      localizationsDelegates: context.localizationDelegates,
      supportedLocales: context.supportedLocales,
      locale: context.locale,
    );
  }
}

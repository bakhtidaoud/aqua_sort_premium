import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'services/game_state_manager.dart';
import 'services/ad_service.dart';
import 'services/audio_service.dart';
import 'screens/splash_screen.dart';

import 'constants/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive for local storage
  await Hive.initFlutter();
  await Hive.openBox('settings');
  await Hive.openBox('progress');

  // Initialize Audio
  await AudioService.init();
  AudioService.startBackgroundMusic();

  // Initialize Mobile Ads
  if (AdService.enabled) {
    await MobileAds.instance.initialize();
    AdService.loadInterstitialAd();
  }

  // Lock orientation to portrait
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  runApp(
    MultiProvider(
      providers: [ChangeNotifierProvider(create: (_) => GameStateManager())],
      child: const AquaSortApp(),
    ),
  );
}

class AquaSortApp extends StatelessWidget {
  const AquaSortApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Aqua Sort Premium',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: const SplashScreen(),
    );
  }
}

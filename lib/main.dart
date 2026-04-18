import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'app_theme.dart';
import 'intents/definitions/alarm_intent.dart';
import 'intents/definitions/calendar_intent.dart';
import 'intents/definitions/camera_intent.dart';
import 'intents/definitions/open_app_intent.dart';
import 'intents/definitions/phone_call_intent.dart';
import 'intents/definitions/sms_intent.dart';
import 'intents/intent_executor.dart';
import 'intents/intent_registry.dart';
import 'services/agent_service.dart';
import 'services/ai_service.dart';
import 'services/permission_service.dart';
import 'services/tts_service.dart';
import 'state/chat_notifier.dart';
import 'ui/home_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Immersive dark status bar
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: AppTheme.bgDark,
    systemNavigationBarIconBrightness: Brightness.light,
  ));

  // Build the intent registry
  final registry = IntentRegistry()
    ..register(buildAlarmIntent())
    ..register(buildTimerIntent())
    ..register(buildCameraIntent())
    ..register(buildPhoneCallIntent())
    ..register(buildSmsIntent())
    ..register(buildOpenAppIntent())
    ..register(buildCalendarIntent());

  // Wire up services
  final aiService = AiService();
  final permissionService = PermissionService();
  final executor = IntentExecutor(permissionService);
  final agentService = AgentService(aiService, registry, executor);
  final ttsService = TtsService();

  runApp(
    ChangeNotifierProvider(
      create: (_) => ChatNotifier(agentService, ttsService),
      child: const AuraApp(),
    ),
  );
}

class AuraApp extends StatelessWidget {
  const AuraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Aura',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: const HomeScreen(),
    );
  }
}

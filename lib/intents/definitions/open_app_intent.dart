import 'package:installed_apps/installed_apps.dart';
import 'package:installed_apps/app_info.dart';
import '../intent_registry.dart';
import '../param_types.dart';
import '../../models/intent_result.dart';

IntentDefinition buildOpenAppIntent() => IntentDefinition(
      id: 'open_app',
      name: 'Open App',
      description: 'Opens an installed app by its name',
      triggerExamples: [
        'Open Spotify',
        'Launch YouTube',
        'Open WhatsApp',
        'Start Instagram',
      ],
      params: [
        const IntentParam(
          name: 'app_name',
          description: 'The name of the app to open (common name like "spotify", "youtube")',
          type: ParamType.string,
          exampleValue: 'spotify',
        ),
      ],
      executor: (params) async {
        final appName = (params['app_name'] as String).toLowerCase();

        try {
          final List<AppInfo> apps = await InstalledApps.getInstalledApps(
            true,  // exclude system apps
            true,  // with icon
            '',    // package name prefix
          );

          AppInfo? match;
          for (final app in apps) {
            if (app.name.toLowerCase() == appName ||
                app.name.toLowerCase().contains(appName) ||
                app.packageName.toLowerCase().contains(appName)) {
              match = app;
              break;
            }
          }

          if (match != null) {
            await InstalledApps.startApp(match.packageName);
            return IntentResult.ok('Opened ${match.name}');
          }

          return IntentResult.error(
              'App "$appName" not found. Make sure it\'s installed.');
        } catch (e) {
          return IntentResult.error('Could not open app: $e');
        }
      },
    );

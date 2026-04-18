import 'package:android_intent_plus/android_intent.dart';
import 'package:android_intent_plus/flag.dart';
import '../intent_registry.dart';
import '../param_types.dart';
import '../../models/intent_result.dart';

IntentDefinition buildAlarmIntent() => IntentDefinition(
      id: 'set_alarm',
      name: 'Set Alarm',
      description: 'Sets an alarm at a specific time on the device clock app',
      triggerExamples: [
        'Wake me up at 6',
        'Set alarm for 7:30 AM',
        'Alarm at 5:45',
      ],
      params: [
        const IntentParam(
          name: 'hour',
          description: 'Hour in 24-hour format (0-23)',
          type: ParamType.integer,
          exampleValue: '7',
        ),
        const IntentParam(
          name: 'minute',
          description: 'Minute (0-59)',
          type: ParamType.integer,
          exampleValue: '30',
        ),
        const IntentParam(
          name: 'message',
          description: 'Label for the alarm',
          type: ParamType.string,
          required: false,
          exampleValue: 'Wake up',
        ),
      ],
      executor: (params) async {
        final hour = params['hour'] as int;
        final minute = params['minute'] as int;
        final message = params['message'] as String? ?? 'Aura Alarm';

        final intent = AndroidIntent(
          action: 'android.intent.action.SET_ALARM',
          arguments: <String, dynamic>{
            'android.intent.extra.alarm.HOUR': hour,
            'android.intent.extra.alarm.MINUTES': minute,
            'android.intent.extra.alarm.MESSAGE': message,
            'android.intent.extra.alarm.SKIP_UI': true,
          },
          flags: <int>[Flag.FLAG_ACTIVITY_NEW_TASK],
        );
        await intent.launch();
        final period = hour >= 12 ? 'PM' : 'AM';
        final displayHour = hour == 0 ? 12 : (hour > 12 ? hour - 12 : hour);
        final displayMinute = minute.toString().padLeft(2, '0');
        return IntentResult.ok(
            'Alarm set for $displayHour:$displayMinute $period');
      },
    );

IntentDefinition buildTimerIntent() => IntentDefinition(
      id: 'set_timer',
      name: 'Set Timer',
      description: 'Sets a countdown timer for a specified duration',
      triggerExamples: [
        'Set timer for 5 minutes',
        'Timer 30 seconds',
        'Count down 10 minutes',
      ],
      params: [
        const IntentParam(
          name: 'seconds',
          description: 'Duration in seconds',
          type: ParamType.integer,
          exampleValue: '300',
        ),
        const IntentParam(
          name: 'message',
          description: 'Label for the timer',
          type: ParamType.string,
          required: false,
          exampleValue: 'Cooking timer',
        ),
      ],
      executor: (params) async {
        final seconds = params['seconds'] as int;
        final message = params['message'] as String? ?? 'Aura Timer';

        final intent = AndroidIntent(
          action: 'android.intent.action.SET_TIMER',
          arguments: <String, dynamic>{
            'android.intent.extra.alarm.LENGTH': seconds,
            'android.intent.extra.alarm.MESSAGE': message,
            'android.intent.extra.alarm.SKIP_UI': true,
          },
          flags: <int>[Flag.FLAG_ACTIVITY_NEW_TASK],
        );
        await intent.launch();

        if (seconds >= 60) {
          final mins = seconds ~/ 60;
          final secs = seconds % 60;
          final display =
              secs > 0 ? '$mins min $secs sec' : '$mins min';
          return IntentResult.ok('Timer set for $display');
        }
        return IntentResult.ok('Timer set for $seconds seconds');
      },
    );

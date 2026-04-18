import 'package:android_intent_plus/android_intent.dart';
import 'package:android_intent_plus/flag.dart';
import '../intent_registry.dart';
import '../param_types.dart';
import '../../models/intent_result.dart';

IntentDefinition buildCalendarIntent() => IntentDefinition(
      id: 'create_event',
      name: 'Create Calendar Event',
      description:
          'Creates a new event in the device calendar app',
      triggerExamples: [
        'Create a meeting tomorrow at 3pm',
        'Add event: dentist appointment on Friday',
        'Schedule lunch at 12:30',
        'Remind me about standup at 9 AM',
      ],
      params: [
        const IntentParam(
          name: 'title',
          description: 'Title of the calendar event',
          type: ParamType.string,
          exampleValue: 'Team meeting',
        ),
        const IntentParam(
          name: 'begin_time',
          description:
              'Start time as ISO 8601 string (e.g. 2026-04-19T15:00:00)',
          type: ParamType.datetime,
          exampleValue: '2026-04-19T15:00:00',
        ),
        const IntentParam(
          name: 'end_time',
          description:
              'End time as ISO 8601 string (defaults to 1 hour after begin)',
          type: ParamType.datetime,
          required: false,
          exampleValue: '2026-04-19T16:00:00',
        ),
        const IntentParam(
          name: 'location',
          description: 'Location of the event',
          type: ParamType.string,
          required: false,
          exampleValue: 'Office',
        ),
      ],
      executor: (params) async {
        final title = params['title'] as String;
        final beginStr = params['begin_time'] as String;
        final begin = DateTime.parse(beginStr);
        final endStr = params['end_time'] as String?;
        final end = endStr != null
            ? DateTime.parse(endStr)
            : begin.add(const Duration(hours: 1));
        final location = params['location'] as String?;

        final intent = AndroidIntent(
          action: 'android.intent.action.INSERT',
          data: 'content://com.android.calendar/events',
          arguments: <String, dynamic>{
            'title': title,
            'beginTime': begin.millisecondsSinceEpoch,
            'endTime': end.millisecondsSinceEpoch,
            // ignore: use_null_aware_elements
            if (location != null) 'eventLocation': location,
          },
          flags: <int>[Flag.FLAG_ACTIVITY_NEW_TASK],
        );
        await intent.launch();
        return IntentResult.ok('Calendar event "$title" created');
      },
    );

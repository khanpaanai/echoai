import 'package:url_launcher/url_launcher.dart';
import '../intent_registry.dart';
import '../param_types.dart';
import '../../models/intent_result.dart';

IntentDefinition buildSmsIntent() => IntentDefinition(
      id: 'send_sms',
      name: 'Send SMS',
      description: 'Opens SMS app with a pre-filled message to a phone number',
      triggerExamples: [
        'Text 555-0123 hello',
        'Send a message to mom',
        'SMS John saying I will be late',
      ],
      params: [
        const IntentParam(
          name: 'phone_number',
          description: 'The phone number to text',
          type: ParamType.phoneNumber,
          exampleValue: '+15550123',
        ),
        const IntentParam(
          name: 'message',
          description: 'The text message content',
          type: ParamType.string,
          exampleValue: 'Hello!',
        ),
      ],
      executor: (params) async {
        final number = params['phone_number'] as String;
        final message = params['message'] as String;
        final uri = Uri.parse(
            'sms:$number?body=${Uri.encodeComponent(message)}');
        if (await canLaunchUrl(uri)) {
          await launchUrl(uri);
          return IntentResult.ok('SMS ready to send to $number');
        }
        return IntentResult.error('Could not open SMS for $number');
      },
    );

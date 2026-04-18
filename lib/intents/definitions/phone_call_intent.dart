import 'package:url_launcher/url_launcher.dart';
import '../intent_registry.dart';
import '../param_types.dart';
import '../../models/intent_result.dart';

IntentDefinition buildPhoneCallIntent() => IntentDefinition(
      id: 'phone_call',
      name: 'Phone Call',
      description: 'Makes a phone call to a given number',
      triggerExamples: [
        'Call 555-0123',
        'Phone mom',
        'Dial +1 234 567 8901',
        'Make a call',
      ],
      params: [
        const IntentParam(
          name: 'phone_number',
          description: 'The phone number to call (digits, may include +country code)',
          type: ParamType.phoneNumber,
          exampleValue: '+15550123',
        ),
      ],
      executor: (params) async {
        final number = params['phone_number'] as String;
        final uri = Uri.parse('tel:$number');
        if (await canLaunchUrl(uri)) {
          await launchUrl(uri);
          return IntentResult.ok('Calling $number...');
        }
        return IntentResult.error('Could not initiate call to $number');
      },
    );

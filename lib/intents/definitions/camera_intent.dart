import 'package:android_intent_plus/android_intent.dart';
import 'package:android_intent_plus/flag.dart';
import '../intent_registry.dart';

import '../../models/intent_result.dart';

IntentDefinition buildCameraIntent() => IntentDefinition(
      id: 'capture_photo',
      name: 'Capture Photo',
      description: 'Opens the camera app to take a picture',
      triggerExamples: [
        'Open camera',
        'Take a picture',
        'Click a photo',
        'Capture image',
      ],
      params: [],
      executor: (params) async {
        final intent = AndroidIntent(
          action: 'android.media.action.IMAGE_CAPTURE',
          flags: <int>[Flag.FLAG_ACTIVITY_NEW_TASK],
        );
        await intent.launch();
        return IntentResult.ok('Camera opened');
      },
    );

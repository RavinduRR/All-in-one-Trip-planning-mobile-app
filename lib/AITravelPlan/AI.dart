/*
  You'll need a Firebase project and the `firebase-ai` dependency to run this code.
  Learn how to set up your environment: https://firebase.google.com/docs/ai-logic/get-started
 */

import 'package:firebase_ai/firebase_ai.dart';

Future<void> generateContent() async {
  throw """
    Your prompt includes a grounding parameter, which is not currently supported by the Firebase AI Logic SDK.
    If it's OK to not have grounding as part of your request, you can remove this exception.
  """;

  throw """
    Your prompt includes a thinking config, which is not currently supported by the Firebase AI Logic SDK.
    If it's OK to not have a thinking config as part of your request, you can remove this exception.
  """;

  final generationConfig = GenerationConfig();

  final model = FirebaseAI.googleAI().generativeModel(
    model: 'gemini-2.5-pro',
    generationConfig: generationConfig,
  );
  final message = Content('user', [TextPart('INSERT_INPUT_HERE')]);

  final chat = model.startChat();

  final response = await chat.sendMessage(message);
  print(response.text);
}

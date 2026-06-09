import 'package:flutter_dotenv/flutter_dotenv.dart';

import '../../cache/cache.dart';

class AiConstantsContent {
  const AiConstantsContent._();

  static List<String> prompts() {
    final prompts = <String>[];
    for (var i = 1; i <= 9; i++) {
      final text = dotenv.env['TEXT_$i']?.trim();
      if (text != null && text.isNotEmpty) {
        prompts.add(text);
      }
    }
    final userName = (CacheData.getMapData(key: 'userData'))['name'] ?? 'User';
    prompts.add('User name: $userName');
    return prompts;
  }
}

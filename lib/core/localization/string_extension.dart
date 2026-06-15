import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'translation_provider.dart';

extension LocalizationExtension on String {
  /// Returns the translated string for this key.
  /// If the translation is still loading or not found, it returns the key itself.
  String tr(WidgetRef ref) {
    final translationsState = ref.watch(translationProvider);
    
    return translationsState.maybeWhen(
      data: (translations) => translations[this] ?? this,
      orElse: () => this,
    );
  }
}

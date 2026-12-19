/// The languages a child can play in.
enum AppLanguage {
  gujarati('gu', 'gu-IN', 'ગુજરાતી', 'Gujarati'),
  hindi('hi', 'hi-IN', 'हिन्दी', 'Hindi'),
  english('en', 'en-IN', 'English', 'English');

  const AppLanguage(this.code, this.ttsLocale, this.nativeName, this.englishName);

  /// Short code stored in settings.
  final String code;

  /// Locale handed to text-to-speech.
  final String ttsLocale;

  /// Name of the language written in that language.
  final String nativeName;

  /// Name of the language in English, for parents.
  final String englishName;

  static AppLanguage fromCode(String? code) => AppLanguage.values.firstWhere((l) => l.code == code, orElse: () => AppLanguage.gujarati);
}

/// One thing to say in one language: the native text, how it is spelt in
/// Latin letters (read out when the phone has no voice for the language),
/// and an optional clip key for a recorded native-speaker file.
class Say {
  const Say(this.text, this.latin, {this.clip});

  final String text;
  final String latin;

  /// Recorded clip at `assets/voice/<lang>/<clip>.mp3`, when one exists.
  final String? clip;
}

/// The same idea in all three languages.
class Phrase {
  const Phrase({required this.gu, required this.hi, required this.en});

  /// A phrase that reads the same in every language (numbers in English, names).
  Phrase.same(String text) : this(gu: Say(text, text), hi: Say(text, text), en: Say(text, text));

  final Say gu;
  final Say hi;
  final Say en;

  Say of(AppLanguage language) => switch (language) {
    AppLanguage.gujarati => gu,
    AppLanguage.hindi => hi,
    AppLanguage.english => en,
  };
}

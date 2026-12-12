enum AppLanguage {
  en('en', 'English', 'Welcome'),
  pcm('pcm', 'Naijá (Pidgin)', 'You don come'),
  yo('yo', 'Yorùbá', 'Ẹ káàbọ̀'),
  ig('ig', 'Igbo', 'Nnọọ'),
  ha('ha', 'Hausa', 'Barka da zuwa');

  const AppLanguage(this.code, this.nativeName, this.greeting);

  final String code;
  final String nativeName;
  final String greeting;

  static AppLanguage fromCode(String? code) =>
      AppLanguage.values.firstWhere((l) => l.code == code, orElse: () => AppLanguage.en);
}

enum DisplayOutcome { won, partly, lost, notDecided }

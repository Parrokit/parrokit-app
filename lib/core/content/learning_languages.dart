class LearningLanguage {
  const LearningLanguage({
    required this.code,
    required this.label,
    required this.nativeLabel,
    required this.flag,
    required this.searchTerms,
  });

  final String code;
  final String label;
  final String nativeLabel;
  final String flag;
  final String searchTerms;
}

const availableLearningLanguages = <LearningLanguage>[
  LearningLanguage(
    code: 'en',
    label: '영어',
    nativeLabel: 'English',
    flag: '🇺🇸',
    searchTerms: '영어 english en 미국',
  ),
  LearningLanguage(
    code: 'ja',
    label: '일본어',
    nativeLabel: '日本語',
    flag: '🇯🇵',
    searchTerms: '일본어 japanese ja 日本語',
  ),
  LearningLanguage(
    code: 'zh',
    label: '중국어',
    nativeLabel: '中文',
    flag: '🇨🇳',
    searchTerms: '중국어 chinese zh 中文',
  ),
];

/// 아는 언어 이름인지(6차 반복 71).
///
/// [learningLanguageFor]는 모르는 이름이 오면 **말없이 첫 언어로** 돌려준다.
/// 저장할 값을 가릴 때는 그 되돌림이 위험하다 - 모르는 이름을 받아 두면
/// 낱말이 어느 탭에도 안 보이고, 첫 언어로 바꿔 버리면 사용자가 고르지도
/// 않은 언어로 옮겨 간다. 그래서 가리기만 하는 것을 따로 둔다.
bool knownLearningLanguage(String label) =>
    availableLearningLanguages.any((language) => language.label == label);

LearningLanguage learningLanguageFor(String label) =>
    availableLearningLanguages.firstWhere(
      (language) => language.label == label,
      orElse: () => availableLearningLanguages.first,
    );

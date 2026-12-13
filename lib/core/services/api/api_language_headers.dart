import '../../utils/api_config.dart';
import '../../utils/app_strings.dart';

class ApiLanguageHeaders {
  ApiLanguageHeaders._();

  /// The selected app language as `ar` or `en`. Anything else uses Arabic.
  static String current() => ApiConfig.language?.name == AppStrings.englishCode
      ? AppStrings.englishCode
      : AppStrings.arabicCode;

  static Map<String, dynamic> arabicOrEnglish() => {
    AppStrings.acceptLanguage: current(),
  };
}

import '../../utils/api_config.dart';
import '../../utils/app_strings.dart';

class ApiLanguageHeaders {
  ApiLanguageHeaders._();

  // Opt in only for requests covered by the Promotions API contract.
  static Map<String, dynamic> arabicOrEnglish() => {
    AppStrings.acceptLanguage: ApiConfig.language?.name == 'en' ? 'en' : 'ar',
  };
}

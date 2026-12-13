class EndPoints {
  ////////////////////// Public ///////////////////
  static const String sliders = "banners";
  static const String homeSections = "home-sections";
  static String homeSectionItems(num id) => "home-sections/$id/items";
  static const String categories = "categories";
  static const String activeSubstances = "active-substances";
  static const String brands = "brands";
  static const String subCategory = "sub-categories";
  static const String subDivision = "division-categories";
  static const String insuranceCompany = "insurance-companies";
  static const String insuranceProfile = "insurance-profile";
  static const String intro = "image-intros";

  /////////////////////// Location //////////////////

  static const String governorates = "governorates";
  static const String addresses = "addresses";
  static const String makeAddressDefault = "make-default-address";
  static const String pharmacyBranches = "pharmacy-branches";

  static const String prescriptionOrders = "prescription-orders";
  static const String insuranceOrder = "insurance-orders";

  ///////// Auth ////////////////////////
  static const String register = "auth/register";
  static const String login = "auth/login";
  static const String update = "profile/update";
  static const String socialLogin = "auth/social";
  static const String verifyRegister = "auth/verify-register";
  static const String verifyLogin = "auth/verify-login";
  static const String resendLogin = "auth/resend-login-otp";
  static const String resendRegister = "auth/resend-register-otp";
  static const String forgotPassword = "auth/forgot-password";
  static const String verifyForgotPassword = "auth/verify-forgot-password";
  static String logOut = "profile/logout";
  static String getUserData = "user/profile";
  static String deleteUser = "profile/delete-account";
  static const String profile = "profile/me";

  ///////////////// Settings////////////////
  static const String appSettings = "app-settings";

  //////////////////////////// Notification //////////////////
  static const String notfications = "notification";
  static const String updateNotfications = "profile/update-notification";
  static const String markAllAsRead = "mark-all-notifications-as-read";

  //////////////////// Settings /////////////////////////////
  static const String language = "profile/language";
  static String pages(String id) => "pages/$id";

  //////////////////// Support Tickets ///////////////////////
  static const String realtimeToken = "realtime/token";
  static const String tickets = "tickets";
  static String ticketMessages(int ticketId) => "tickets/$ticketId/messages";
  static String ticketDetails(int ticketId) => "tickets/$ticketId";

  static const String promotions = "promotions";
  static String promotionDetails(num id) => "$promotions/$id";
  static String promotionProducts(num id) => "$promotions/$id/products";
  static const String bundles = "bundles";
  static String bundleDetails(num id) => "$bundles/$id";
  static const String orderQuote = "orders/quote";

  static const String products = "products";
  static String similarProducts(num id) => "$products/$id/similar";
  static const String productCompare = "products/compare";
  static const String validateCoupon = "coupons/validate";
  static const String orders = "orders";
  static const String favourites = "wishlist";
  static const String reviews = "reviews";
  static const String checkOrderPoints = "check-order-points";
  static const String checkProduct = "check-products";
  static String notifyWhenAvailable(num productId) =>
      "products/$productId/notify-when-available";
}

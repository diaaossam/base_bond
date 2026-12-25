// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a en locale. All the
// messages from the main program should be duplicated here with the same
// function name.

// Ignore issues from commonly used lints in this file.
// ignore_for_file:unnecessary_brace_in_string_interps, unnecessary_new
// ignore_for_file:prefer_single_quotes,comment_references, directives_ordering
// ignore_for_file:annotate_overrides,prefer_generic_function_type_aliases
// ignore_for_file:unused_import, file_names, avoid_escaping_inner_quotes
// ignore_for_file:unnecessary_string_interpolations, unnecessary_string_escapes

import 'package:intl/intl.dart';
import 'package:intl/message_lookup_by_library.dart';

final messages = new MessageLookup();

typedef String MessageIfAbsent(String messageStr, List<dynamic> args);

class MessageLookup extends MessageLookupByLibrary {
  String get localeName => 'en';

  static String m0(count) =>
      "${Intl.plural(count, one: '1 item', other: '${count} items')}";

  static String m1(count) =>
      "${Intl.plural(count, one: '1 bundle', other: '${count} bundles')}";

  static String m2(percent) => "Save ${percent}";

  static String m3(count) =>
      "${Intl.plural(count, one: '${count} product', other: '${count} products')}";

  static String m4(count, max) => "${count} of ${max}";

  static String m5(count) => "New messages (${count})";

  static String m6(count) =>
      "${Intl.plural(count, one: '1 active offer', other: '${count} active offers')}";

  static String m7(buy, get) => "Buy ${buy}, get ${get} free";

  static String m8(buy, get) => "${buy}+${get} free";

  static String m9(buy, percent) =>
      "Buy ${buy}, get ${percent} off a reward item";

  static String m10(percent) => "${percent} off";

  static String m11(days) =>
      "${Intl.plural(days, one: 'Ends in 1 day', other: 'Ends in ${days} days')}";

  static String m12(type) => "No ${type} offers";

  static String m13(amount) => "Min. spend ${amount}";

  static String m14(amount) => "${amount} off";

  static String m15(value) => "Save ${value}";

  static String m16(amount) => "Spend ${amount}";

  static String m17(date) => "Starts ${date}";

  static String m18(date) => "Until ${date}";

  static String m19(phone) =>
      "Code sent to ${phone}. Edit below to resend to a new number.";

  static String m20(target) => "We\'ve sent a 6-digit code to ${target}";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "activeSubstance": MessageLookupByLibrary.simpleMessage(
      "Active Substances",
    ),
    "activeSubstances": MessageLookupByLibrary.simpleMessage(
      "Active Substances",
    ),
    "addAddressDeleivery": MessageLookupByLibrary.simpleMessage(
      "Add Delivery Address",
    ),
    "addComment": MessageLookupByLibrary.simpleMessage(
      "Add a comment (optional)",
    ),
    "addNewAddress": MessageLookupByLibrary.simpleMessage("Add New Address"),
    "addNote": MessageLookupByLibrary.simpleMessage("Add Note"),
    "addNoteHint": MessageLookupByLibrary.simpleMessage(
      "Add a note to the order",
    ),
    "addToCart": MessageLookupByLibrary.simpleMessage("Add to Cart"),
    "addedToCart": MessageLookupByLibrary.simpleMessage("Added to cart"),
    "additionalNotes": MessageLookupByLibrary.simpleMessage("Additional Notes"),
    "address": MessageLookupByLibrary.simpleMessage("Address"),
    "addressDeleted": MessageLookupByLibrary.simpleMessage(
      "Address deleted successfully",
    ),
    "addressDetails": MessageLookupByLibrary.simpleMessage("Address Details"),
    "addressName": MessageLookupByLibrary.simpleMessage("Address Name"),
    "addressSaved": MessageLookupByLibrary.simpleMessage(
      "Address saved successfully",
    ),
    "addressUpdated": MessageLookupByLibrary.simpleMessage(
      "Address updated successfully",
    ),
    "all": MessageLookupByLibrary.simpleMessage("All"),
    "allActiveSubstances": MessageLookupByLibrary.simpleMessage(
      "All Active Substances",
    ),
    "allCategories": MessageLookupByLibrary.simpleMessage("All Categories"),
    "alreadyHaveAccount": MessageLookupByLibrary.simpleMessage(
      "Already have an account?",
    ),
    "apply": MessageLookupByLibrary.simpleMessage("Apply"),
    "applyFilter": MessageLookupByLibrary.simpleMessage("Apply Filter"),
    "arabic": MessageLookupByLibrary.simpleMessage("Arabic"),
    "available": MessageLookupByLibrary.simpleMessage("Available"),
    "availableQuantity": MessageLookupByLibrary.simpleMessage(
      "Available quantity only",
    ),
    "back": MessageLookupByLibrary.simpleMessage("Back"),
    "backToLogin": MessageLookupByLibrary.simpleMessage("Back to Login"),
    "bestDeals": MessageLookupByLibrary.simpleMessage("Best Deals"),
    "bestSellers": MessageLookupByLibrary.simpleMessage("Best Sellers"),
    "boardingDescription1": MessageLookupByLibrary.simpleMessage(
      "Discover thousands of products and choose what suits you quickly and easily from anywhere.",
    ),
    "boardingDescription2": MessageLookupByLibrary.simpleMessage(
      "Don’t miss the strongest discounts and exclusive offers that get updated every day.",
    ),
    "boardingDescription3": MessageLookupByLibrary.simpleMessage(
      "Pay safely and enjoy fast delivery right to your doorstep without any hassle.",
    ),
    "boardingTitle1": MessageLookupByLibrary.simpleMessage("Easier Shopping"),
    "boardingTitle2": MessageLookupByLibrary.simpleMessage("Daily Deals"),
    "boardingTitle3": MessageLookupByLibrary.simpleMessage(
      "Secure Payment & Fast Delivery",
    ),
    "brand": MessageLookupByLibrary.simpleMessage("Brand"),
    "brands": MessageLookupByLibrary.simpleMessage("Brands"),
    "browseDivisions": MessageLookupByLibrary.simpleMessage("Browse divisions"),
    "bundle": MessageLookupByLibrary.simpleMessage("Bundle"),
    "bundleAddToCart": MessageLookupByLibrary.simpleMessage(
      "Add bundle to cart",
    ),
    "bundleAvailability": MessageLookupByLibrary.simpleMessage(
      "Reported availability",
    ),
    "bundleAvailabilityUnknown": MessageLookupByLibrary.simpleMessage(
      "Availability is confirmed when pricing your cart",
    ),
    "bundleAvailableUnits": MessageLookupByLibrary.simpleMessage(
      "Available units",
    ),
    "bundleCheckoutPending": MessageLookupByLibrary.simpleMessage(
      "Bundle checkout is not available yet. Your selections are saved.",
    ),
    "bundleComponentQuantity": MessageLookupByLibrary.simpleMessage("Quantity"),
    "bundleComponents": MessageLookupByLibrary.simpleMessage(
      "Included in this bundle",
    ),
    "bundleDecrease": MessageLookupByLibrary.simpleMessage("Remove one bundle"),
    "bundleDetailsTitle": MessageLookupByLibrary.simpleMessage(
      "Bundle details",
    ),
    "bundleInCart": MessageLookupByLibrary.simpleMessage("In cart"),
    "bundleIncrease": MessageLookupByLibrary.simpleMessage("Add one bundle"),
    "bundleItemCount": m0,
    "bundleListFailure": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t load bundles. Check your connection and try again.",
    ),
    "bundleNoneBody": MessageLookupByLibrary.simpleMessage(
      "Bundle deals will show up here when they\'re available.",
    ),
    "bundleNoneTitle": MessageLookupByLibrary.simpleMessage("No bundles yet"),
    "bundleQuantity": MessageLookupByLibrary.simpleMessage("Bundle quantity"),
    "bundleReferencePrice": MessageLookupByLibrary.simpleMessage(
      "Reference price (not final)",
    ),
    "bundleResultCount": m1,
    "bundleSavePercent": m2,
    "bundleSavings": MessageLookupByLibrary.simpleMessage("Savings"),
    "bundleSelectionFailed": MessageLookupByLibrary.simpleMessage(
      "Could not update this bundle. Check availability or try again.",
    ),
    "bundleSelectionUpdated": MessageLookupByLibrary.simpleMessage(
      "Bundle selection updated",
    ),
    "bundleSnapshotNotice": MessageLookupByLibrary.simpleMessage(
      "Bundle details may have changed. Price and availability require confirmation.",
    ),
    "bundleSortLabel": MessageLookupByLibrary.simpleMessage("Sort bundles"),
    "bundleSortNewest": MessageLookupByLibrary.simpleMessage("Newest"),
    "bundleSortPrice": MessageLookupByLibrary.simpleMessage("Lowest price"),
    "bundleSortSavings": MessageLookupByLibrary.simpleMessage(
      "Biggest savings",
    ),
    "bundleUnavailable": MessageLookupByLibrary.simpleMessage(
      "Currently unavailable",
    ),
    "bundlesTitle": MessageLookupByLibrary.simpleMessage("Bundles"),
    "cancel": MessageLookupByLibrary.simpleMessage("Cancel"),
    "cancelOrder": MessageLookupByLibrary.simpleMessage("Cancel Order"),
    "cancelOrderConfirm": MessageLookupByLibrary.simpleMessage(
      "Are you sure you want to cancel the order?",
    ),
    "canceled": MessageLookupByLibrary.simpleMessage("Canceled"),
    "canceled_desc": MessageLookupByLibrary.simpleMessage(
      "The order has been canceled",
    ),
    "cart": MessageLookupByLibrary.simpleMessage("Cart"),
    "cash": MessageLookupByLibrary.simpleMessage("Cash"),
    "categories": MessageLookupByLibrary.simpleMessage("Categories"),
    "category": MessageLookupByLibrary.simpleMessage("Category"),
    "categoryProductCount": m3,
    "changeProfilePicture": MessageLookupByLibrary.simpleMessage(
      "Change Profile Picture",
    ),
    "checkoutCardBlocked": MessageLookupByLibrary.simpleMessage(
      "Card checkout is blocked in this preview until trusted payment verification is available. Cash checkout remains available.",
    ),
    "checkoutCartRetained": MessageLookupByLibrary.simpleMessage(
      "Your cart was retained because its selections changed or cleanup could not be confirmed. Check the created order before ordering these items again.",
    ),
    "checkoutConfirmPrices": MessageLookupByLibrary.simpleMessage(
      "I have reviewed the updated prices",
    ),
    "checkoutInternalPreview": MessageLookupByLibrary.simpleMessage(
      "Internal checkout preview — not available in release builds",
    ),
    "checkoutPaymentRecovery": MessageLookupByLibrary.simpleMessage(
      "Order created; payment is not confirmed. Payment verification is unavailable in this preview. Keep this order number and contact support; do not create another order.",
    ),
    "checkoutPaymentUrlMissing": MessageLookupByLibrary.simpleMessage(
      "Order created, but its payment link is missing or invalid. Payment is not confirmed. Keep the order number and contact support; do not submit again.",
    ),
    "checkoutReviewPrices": MessageLookupByLibrary.simpleMessage(
      "Prices or offers changed. Review the updated totals and confirm before placing your order again.",
    ),
    "checkoutStorageFailure": MessageLookupByLibrary.simpleMessage(
      "Could not save the checkout recovery marker. No order was submitted.",
    ),
    "checkoutSubmitting": MessageLookupByLibrary.simpleMessage(
      "Creating your order. Please wait; do not submit again.",
    ),
    "checkoutUncertain": MessageLookupByLibrary.simpleMessage(
      "The order result could not be confirmed. Do not submit again. Check your orders or contact support to reconcile this attempt.",
    ),
    "chooseAnotherBranch": MessageLookupByLibrary.simpleMessage(
      "Choose Another Branch",
    ),
    "chooseFromGallery": MessageLookupByLibrary.simpleMessage(
      "Choose From Gallery",
    ),
    "chooseFromGallery1": MessageLookupByLibrary.simpleMessage("Choose Image"),
    "chooseFromGallery2": MessageLookupByLibrary.simpleMessage("Choose video"),
    "choosePharmacyBranch": MessageLookupByLibrary.simpleMessage(
      "Choose Pharmacy Branch",
    ),
    "clickToReplacePoints": MessageLookupByLibrary.simpleMessage(
      "Click to replace points",
    ),
    "cm": MessageLookupByLibrary.simpleMessage("cm"),
    "compare": MessageLookupByLibrary.simpleMessage("Compare"),
    "compareClear": MessageLookupByLibrary.simpleMessage("Clear all"),
    "compareDifferencesOnly": MessageLookupByLibrary.simpleMessage(
      "Show differences only",
    ),
    "compareLimit": MessageLookupByLibrary.simpleMessage(
      "You can compare up to 4 products",
    ),
    "compareNoDifferences": MessageLookupByLibrary.simpleMessage(
      "No differences in the listed details",
    ),
    "compareNotInterchangeable": MessageLookupByLibrary.simpleMessage(
      "This comparison lists product details side by side. It does not mean these products can replace each other.",
    ),
    "compareProducts": MessageLookupByLibrary.simpleMessage("Compare products"),
    "compareRemove": MessageLookupByLibrary.simpleMessage("Remove"),
    "compareSelectMore": MessageLookupByLibrary.simpleMessage(
      "Select at least 2 products to compare",
    ),
    "compareSelectedCount": m4,
    "confirm": MessageLookupByLibrary.simpleMessage("Confirm"),
    "confirmOrder": MessageLookupByLibrary.simpleMessage(
      "Are you sure you want to place this order?",
    ),
    "confirmOrderTitle": MessageLookupByLibrary.simpleMessage("Confirm Order"),
    "confirmed": MessageLookupByLibrary.simpleMessage("Confirmed"),
    "confirmed_desc": MessageLookupByLibrary.simpleMessage(
      "Your order has been confirmed and is being prepared",
    ),
    "copy": MessageLookupByLibrary.simpleMessage("Copy"),
    "createFile": MessageLookupByLibrary.simpleMessage("Create Insurance File"),
    "createInsuranceProfile": MessageLookupByLibrary.simpleMessage(
      "Create Insurance Profile",
    ),
    "createNewAccount": MessageLookupByLibrary.simpleMessage(
      "Create New Account",
    ),
    "createNewTicket": MessageLookupByLibrary.simpleMessage(
      "Create New Ticket",
    ),
    "createTicket": MessageLookupByLibrary.simpleMessage("Create Ticket"),
    "createTicketHint": MessageLookupByLibrary.simpleMessage(
      "Tap + to create a new support ticket and contact our customer service team",
    ),
    "create_insurance_profile_button": MessageLookupByLibrary.simpleMessage(
      "Create Insurance Profile",
    ),
    "currentPrice": MessageLookupByLibrary.simpleMessage("Current Price"),
    "currentStatus": MessageLookupByLibrary.simpleMessage("Current"),
    "customCompanyName": MessageLookupByLibrary.simpleMessage("Company Name"),
    "customerSupport": MessageLookupByLibrary.simpleMessage("Customer Support"),
    "darkMode": MessageLookupByLibrary.simpleMessage("Dark Mode"),
    "defaultAddress": MessageLookupByLibrary.simpleMessage("Default Address"),
    "defaultProductSort": MessageLookupByLibrary.simpleMessage("Default order"),
    "deleiverd": MessageLookupByLibrary.simpleMessage("Delivered"),
    "deleiveryType": MessageLookupByLibrary.simpleMessage("Delivery Method"),
    "delete": MessageLookupByLibrary.simpleMessage("Delete"),
    "deleteAccount": MessageLookupByLibrary.simpleMessage("Delete Account"),
    "deleteAddress": MessageLookupByLibrary.simpleMessage("Delete Address"),
    "deleteAddressConfirm": MessageLookupByLibrary.simpleMessage(
      "Are you sure you want to delete this address?",
    ),
    "deleteBody": MessageLookupByLibrary.simpleMessage(
      "Are you sure you want to Delete ?",
    ),
    "delivered_desc": MessageLookupByLibrary.simpleMessage(
      "Your order has been delivered successfully",
    ),
    "deliveryMethod": MessageLookupByLibrary.simpleMessage("Delivery Method"),
    "description": MessageLookupByLibrary.simpleMessage("Description"),
    "details": MessageLookupByLibrary.simpleMessage("Details"),
    "dimensions": MessageLookupByLibrary.simpleMessage("Dimensions"),
    "discount": MessageLookupByLibrary.simpleMessage("Discount"),
    "discountApplied": MessageLookupByLibrary.simpleMessage(
      "Discount applied successfully",
    ),
    "discoveryAll": MessageLookupByLibrary.simpleMessage("All offers"),
    "discoveryBrowse": MessageLookupByLibrary.simpleMessage("Browse products"),
    "discoveryDetails": MessageLookupByLibrary.simpleMessage("View details"),
    "discoveryEmpty": MessageLookupByLibrary.simpleMessage(
      "Nothing to show here yet. Check back soon.",
    ),
    "discoveryLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Could not load this page. Please try again.",
    ),
    "discoveryMore": MessageLookupByLibrary.simpleMessage("Load more"),
    "discoveryNo": MessageLookupByLibrary.simpleMessage("No"),
    "discoveryPaginationPending": MessageLookupByLibrary.simpleMessage(
      "Additional results are not available in this preview yet.",
    ),
    "discoveryPreviewOnly": MessageLookupByLibrary.simpleMessage(
      "Offers and bundles are available in the internal preview only.",
    ),
    "discoveryQuoteNotice": MessageLookupByLibrary.simpleMessage(
      "Final prices and availability are confirmed by the server when your cart is quoted.",
    ),
    "discoveryRefresh": MessageLookupByLibrary.simpleMessage("Refresh"),
    "discoveryTryAgain": MessageLookupByLibrary.simpleMessage("Try again"),
    "discoveryUnavailable": MessageLookupByLibrary.simpleMessage(
      "This offer is unavailable. It may have ended or been removed.",
    ),
    "discoveryYes": MessageLookupByLibrary.simpleMessage("Yes"),
    "division": MessageLookupByLibrary.simpleMessage("Division"),
    "doYouHaveDiscount": MessageLookupByLibrary.simpleMessage(
      "Do you have a discount code?",
    ),
    "doYouHaveDiscountHint": MessageLookupByLibrary.simpleMessage(
      "Enter discount code",
    ),
    "doneSelected": MessageLookupByLibrary.simpleMessage("Selected ✓"),
    "dontHaveAccount": MessageLookupByLibrary.simpleMessage(
      "Don’t have an account?",
    ),
    "dontReceiveCode": MessageLookupByLibrary.simpleMessage(
      "Didn’t receive the code?",
    ),
    "edit": MessageLookupByLibrary.simpleMessage("Edit"),
    "editAddress": MessageLookupByLibrary.simpleMessage("Edit Address"),
    "editFile": MessageLookupByLibrary.simpleMessage("Edit Insurance File"),
    "editInsuranceProfile": MessageLookupByLibrary.simpleMessage(
      "Edit Insurance Profile",
    ),
    "egp": MessageLookupByLibrary.simpleMessage("EGP"),
    "email": MessageLookupByLibrary.simpleMessage("Email"),
    "emailValidation": MessageLookupByLibrary.simpleMessage(
      "Invalid email address",
    ),
    "emptyBranches": MessageLookupByLibrary.simpleMessage(
      "No Available Branches",
    ),
    "emptyCartHint": MessageLookupByLibrary.simpleMessage(
      "Your shopping cart is empty. Please add products first.",
    ),
    "emptyWishHint": MessageLookupByLibrary.simpleMessage(
      "Your favorites list is empty. Please add products first.",
    ),
    "english": MessageLookupByLibrary.simpleMessage("English"),
    "enterAddressDetails": MessageLookupByLibrary.simpleMessage(
      "Enter address details",
    ),
    "enterCustomCompanyName": MessageLookupByLibrary.simpleMessage(
      "Enter company name",
    ),
    "enterEmailToReset": MessageLookupByLibrary.simpleMessage(
      "Enter your registered email and we’ll send you a verification code",
    ),
    "enterInsuranceNumber": MessageLookupByLibrary.simpleMessage(
      "Enter insurance number",
    ),
    "enterNotes": MessageLookupByLibrary.simpleMessage(
      "Enter additional notes (optional)",
    ),
    "enterOtpCode": MessageLookupByLibrary.simpleMessage(
      "Enter verification code",
    ),
    "error_bad_request": MessageLookupByLibrary.simpleMessage("Bad Request"),
    "error_bad_response": MessageLookupByLibrary.simpleMessage(
      "Bad response from server",
    ),
    "error_conflict": MessageLookupByLibrary.simpleMessage("Conflict occurred"),
    "error_fetch_data": MessageLookupByLibrary.simpleMessage(
      "Error during communication",
    ),
    "error_internal_server": MessageLookupByLibrary.simpleMessage(
      "Internal server error",
    ),
    "error_no_internet": MessageLookupByLibrary.simpleMessage(
      "No internet connection",
    ),
    "error_not_found": MessageLookupByLibrary.simpleMessage("Not Found"),
    "error_unauthorized": MessageLookupByLibrary.simpleMessage(
      "Unauthorized access",
    ),
    "favorites": MessageLookupByLibrary.simpleMessage("Favorites"),
    "featured": MessageLookupByLibrary.simpleMessage("Featured"),
    "filter": MessageLookupByLibrary.simpleMessage("Filter"),
    "forgetPassword": MessageLookupByLibrary.simpleMessage("Forgot Password?"),
    "forgotPasswordBody": MessageLookupByLibrary.simpleMessage(
      "Enter your email to reset your password",
    ),
    "freeDeleivery": MessageLookupByLibrary.simpleMessage("Free Delivery"),
    "from": MessageLookupByLibrary.simpleMessage("From"),
    "fullName": MessageLookupByLibrary.simpleMessage("Full Name"),
    "goToCart": MessageLookupByLibrary.simpleMessage("Go to Cart"),
    "goToHome": MessageLookupByLibrary.simpleMessage("Go to Home"),
    "governorate": MessageLookupByLibrary.simpleMessage("Governorate"),
    "guest": MessageLookupByLibrary.simpleMessage("Guest"),
    "guestLogin": MessageLookupByLibrary.simpleMessage(
      "Sorry, this feature requires login. Please log in to continue enjoying all the app\'s features.",
    ),
    "hideDivisions": MessageLookupByLibrary.simpleMessage("Hide divisions"),
    "hideRating": MessageLookupByLibrary.simpleMessage("Hide Rating"),
    "home": MessageLookupByLibrary.simpleMessage("Home"),
    "homeDelivery": MessageLookupByLibrary.simpleMessage("Home Delivery"),
    "idCard": MessageLookupByLibrary.simpleMessage("ID Card"),
    "idCardBack": MessageLookupByLibrary.simpleMessage("ID Card Back"),
    "idCardFront": MessageLookupByLibrary.simpleMessage("ID Card Front"),
    "id_card_back_hint": MessageLookupByLibrary.simpleMessage(
      "Tap to capture the back of your ID card",
    ),
    "id_card_back_title": MessageLookupByLibrary.simpleMessage("ID Card Back"),
    "id_card_front_hint": MessageLookupByLibrary.simpleMessage(
      "Tap to capture the front of your ID card",
    ),
    "id_card_front_title": MessageLookupByLibrary.simpleMessage(
      "ID Card Front",
    ),
    "imageSelected": MessageLookupByLibrary.simpleMessage("Selected"),
    "inProgress": MessageLookupByLibrary.simpleMessage("In Progress"),
    "inProgress_desc": MessageLookupByLibrary.simpleMessage(
      "Your order is being prepared",
    ),
    "insuranceCard": MessageLookupByLibrary.simpleMessage("Insurance Card"),
    "insuranceCardBack": MessageLookupByLibrary.simpleMessage(
      "Insurance Card Back",
    ),
    "insuranceCardFront": MessageLookupByLibrary.simpleMessage(
      "Insurance Card Front",
    ),
    "insuranceCompany": MessageLookupByLibrary.simpleMessage(
      "Insurance Company",
    ),
    "insuranceNumber": MessageLookupByLibrary.simpleMessage("Insurance Number"),
    "insuranceOrders": MessageLookupByLibrary.simpleMessage("Insurance Orders"),
    "insuranceProfile": MessageLookupByLibrary.simpleMessage(
      "Insurance Profile",
    ),
    "insuranceProfileCreated": MessageLookupByLibrary.simpleMessage(
      "Insurance profile created successfully",
    ),
    "insuranceProfileUpdated": MessageLookupByLibrary.simpleMessage(
      "Insurance profile updated successfully",
    ),
    "insuranceProfileValidation": MessageLookupByLibrary.simpleMessage(
      "Insurance profile is required",
    ),
    "insurance_card_back_hint": MessageLookupByLibrary.simpleMessage(
      "Tap to capture the back of the insurance card",
    ),
    "insurance_card_back_title": MessageLookupByLibrary.simpleMessage(
      "Insurance Card Back",
    ),
    "insurance_card_front_hint": MessageLookupByLibrary.simpleMessage(
      "Tap to capture the front of the insurance card",
    ),
    "insurance_card_front_title": MessageLookupByLibrary.simpleMessage(
      "Insurance Card Front",
    ),
    "insurance_card_section_title": MessageLookupByLibrary.simpleMessage(
      "Insurance Card",
    ),
    "insurance_feature_coverage": MessageLookupByLibrary.simpleMessage(
      "Comprehensive Insurance Coverage",
    ),
    "insurance_feature_discount": MessageLookupByLibrary.simpleMessage(
      "Discounts on Medications",
    ),
    "insurance_feature_tracking": MessageLookupByLibrary.simpleMessage(
      "Easily Track Your Orders",
    ),
    "invalidProductPriceRange": MessageLookupByLibrary.simpleMessage(
      "Enter nonnegative prices with the minimum at or below the maximum.",
    ),
    "invoice": MessageLookupByLibrary.simpleMessage("Invoice"),
    "iqd": MessageLookupByLibrary.simpleMessage("EGP"),
    "kg": MessageLookupByLibrary.simpleMessage("kg"),
    "km": MessageLookupByLibrary.simpleMessage("km"),
    "language": MessageLookupByLibrary.simpleMessage("Language"),
    "languageHint": MessageLookupByLibrary.simpleMessage(
      "Choose your preferred app language",
    ),
    "lightMode": MessageLookupByLibrary.simpleMessage("Light Mode"),
    "loadOlderMessages": MessageLookupByLibrary.simpleMessage("Older messages"),
    "loading": MessageLookupByLibrary.simpleMessage("Loading"),
    "loadingText": MessageLookupByLibrary.simpleMessage("Loading..."),
    "locationOnMap": MessageLookupByLibrary.simpleMessage("Location on Map"),
    "locationPickedSuccessFully": MessageLookupByLibrary.simpleMessage(
      "Address saved successfully",
    ),
    "locationValidation": MessageLookupByLibrary.simpleMessage(
      "Please add a delivery address",
    ),
    "logOut": MessageLookupByLibrary.simpleMessage("Log Out"),
    "login": MessageLookupByLibrary.simpleMessage("Login"),
    "loginAsGuest": MessageLookupByLibrary.simpleMessage("Continue as Guest"),
    "loginBody": MessageLookupByLibrary.simpleMessage(
      "Enter your phone number to log in",
    ),
    "loginTitle": MessageLookupByLibrary.simpleMessage("Welcome !"),
    "loginViaApple": MessageLookupByLibrary.simpleMessage("Login with Apple"),
    "loginViaGoogle": MessageLookupByLibrary.simpleMessage("Login with Google"),
    "logoutBody": MessageLookupByLibrary.simpleMessage(
      "Are you sure you want to log out?",
    ),
    "makeDefault": MessageLookupByLibrary.simpleMessage("Set as Default"),
    "maxPrice": MessageLookupByLibrary.simpleMessage("Max Price"),
    "messagesLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t load messages",
    ),
    "minPrice": MessageLookupByLibrary.simpleMessage("Min Price"),
    "mode": MessageLookupByLibrary.simpleMessage("Mode"),
    "more": MessageLookupByLibrary.simpleMessage("More"),
    "myAddresses": MessageLookupByLibrary.simpleMessage("My Addresses"),
    "myOrders": MessageLookupByLibrary.simpleMessage("My Orders"),
    "myPoints": MessageLookupByLibrary.simpleMessage("My Points"),
    "nationalId": MessageLookupByLibrary.simpleMessage("National ID"),
    "nearest": MessageLookupByLibrary.simpleMessage("Nearest"),
    "newArrivals": MessageLookupByLibrary.simpleMessage("New Arrivals"),
    "newPassword": MessageLookupByLibrary.simpleMessage("New Password"),
    "newTicketMessages": m5,
    "next": MessageLookupByLibrary.simpleMessage("Next"),
    "noCart": MessageLookupByLibrary.simpleMessage("Cart is empty"),
    "noCategories": MessageLookupByLibrary.simpleMessage(
      "No categories available",
    ),
    "noData": MessageLookupByLibrary.simpleMessage(
      "No Data Found , please try again later",
    ),
    "noDescription": MessageLookupByLibrary.simpleMessage(
      "No description available",
    ),
    "noInsuranceProfile": MessageLookupByLibrary.simpleMessage(
      "No Insurance Profile",
    ),
    "noInsuranceProfileHint": MessageLookupByLibrary.simpleMessage(
      "Create your insurance profile now to benefit from health insurance services and get exclusive discounts",
    ),
    "noLocation": MessageLookupByLibrary.simpleMessage("No saved addresses"),
    "noNotificationBody": MessageLookupByLibrary.simpleMessage(
      "Your notifications will appear here when you receive them",
    ),
    "noNotificationTitle": MessageLookupByLibrary.simpleMessage(
      "No Notifications",
    ),
    "noOrdersFound": MessageLookupByLibrary.simpleMessage("No orders found"),
    "noProductsBody": MessageLookupByLibrary.simpleMessage(
      "No matching products found",
    ),
    "noProductsTitle": MessageLookupByLibrary.simpleMessage("No Products"),
    "noTicketsBody": MessageLookupByLibrary.simpleMessage(
      "You haven\'t created any support tickets yet. Tap the button below to contact our support team",
    ),
    "noTicketsTitle": MessageLookupByLibrary.simpleMessage(
      "No Support Tickets",
    ),
    "noWithList": MessageLookupByLibrary.simpleMessage(
      "Favorites list is empty",
    ),
    "no_insurance_profile_description": MessageLookupByLibrary.simpleMessage(
      "Create your insurance profile now to benefit from health insurance services and get exclusive discounts",
    ),
    "no_insurance_profile_title": MessageLookupByLibrary.simpleMessage(
      "No Insurance Profile",
    ),
    "notAvailable": MessageLookupByLibrary.simpleMessage("Not Available"),
    "notifications": MessageLookupByLibrary.simpleMessage("Notifications"),
    "notifyWhenAvailable": MessageLookupByLibrary.simpleMessage(
      "Notify me when available",
    ),
    "notifyWhenAvailableSuccess": MessageLookupByLibrary.simpleMessage(
      "We will notify you when the product is available",
    ),
    "offerActiveCount": m6,
    "offerAllProducts": MessageLookupByLibrary.simpleMessage(
      "Applies to all products",
    ),
    "offerBuyDiscount": MessageLookupByLibrary.simpleMessage("Rewards"),
    "offerBuyFreeTitle": m7,
    "offerBuyFreeValue": m8,
    "offerBuyGet": MessageLookupByLibrary.simpleMessage("Buy & get"),
    "offerBuyProducts": MessageLookupByLibrary.simpleMessage("Buy products"),
    "offerBuyQuantity": MessageLookupByLibrary.simpleMessage("Buy quantity"),
    "offerBuyRewardTitle": m9,
    "offerClearFilter": MessageLookupByLibrary.simpleMessage("Clear filter"),
    "offerConditions": MessageLookupByLibrary.simpleMessage("Offer conditions"),
    "offerCoupons": MessageLookupByLibrary.simpleMessage(
      "Combinable with coupons",
    ),
    "offerCustomerLimit": MessageLookupByLibrary.simpleMessage(
      "Per customer limit",
    ),
    "offerDirectDiscount": MessageLookupByLibrary.simpleMessage(
      "Direct discount",
    ),
    "offerDiscountAmount": MessageLookupByLibrary.simpleMessage(
      "Discount amount",
    ),
    "offerDiscountPercentage": MessageLookupByLibrary.simpleMessage(
      "Discount percentage",
    ),
    "offerDiscountProducts": MessageLookupByLibrary.simpleMessage(
      "Discounted products",
    ),
    "offerDiscountValue": m10,
    "offerEligibleProducts": MessageLookupByLibrary.simpleMessage(
      "Offer products",
    ),
    "offerEnds": MessageLookupByLibrary.simpleMessage("Ends"),
    "offerEndsSoon": m11,
    "offerExclusive": MessageLookupByLibrary.simpleMessage("Exclusive offer"),
    "offerExpired": MessageLookupByLibrary.simpleMessage("Expired"),
    "offerFilteredBody": MessageLookupByLibrary.simpleMessage(
      "Try another type or see all offers.",
    ),
    "offerFilteredTitle": m12,
    "offerGetQuantity": MessageLookupByLibrary.simpleMessage("Reward quantity"),
    "offerIncludedProducts": MessageLookupByLibrary.simpleMessage(
      "Included products",
    ),
    "offerListFailure": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t load offers. Check your connection and try again.",
    ),
    "offerMinimum": m13,
    "offerMoneyOff": m14,
    "offerNoneBody": MessageLookupByLibrary.simpleMessage(
      "New deals are added regularly. Check back soon.",
    ),
    "offerNoneTitle": MessageLookupByLibrary.simpleMessage(
      "No offers right now",
    ),
    "offerOrderLimit": MessageLookupByLibrary.simpleMessage(
      "Maximum applications per order",
    ),
    "offerRewardDiscount": MessageLookupByLibrary.simpleMessage(
      "Reward discount",
    ),
    "offerRewardProducts": MessageLookupByLibrary.simpleMessage(
      "Reward products",
    ),
    "offerSameProducts": MessageLookupByLibrary.simpleMessage(
      "Reward uses the same products",
    ),
    "offerSaveValue": m15,
    "offerShopNow": MessageLookupByLibrary.simpleMessage("Shop now"),
    "offerSpendReward": MessageLookupByLibrary.simpleMessage("Spend & get"),
    "offerSpendThreshold": MessageLookupByLibrary.simpleMessage(
      "Spend threshold",
    ),
    "offerSpendTitle": m16,
    "offerStarts": MessageLookupByLibrary.simpleMessage("Starts"),
    "offerStartsDate": m17,
    "offerUntilDate": m18,
    "offersTitle": MessageLookupByLibrary.simpleMessage("Offers"),
    "optional": MessageLookupByLibrary.simpleMessage("(optional)"),
    "or": MessageLookupByLibrary.simpleMessage("Or"),
    "orderCanceled": MessageLookupByLibrary.simpleMessage(
      "Order has been canceled",
    ),
    "orderCheckoutTitle": MessageLookupByLibrary.simpleMessage(
      "Review & place order",
    ),
    "orderConfirmed": MessageLookupByLibrary.simpleMessage(
      "Your order is confirmed and being prepared",
    ),
    "orderDelivered": MessageLookupByLibrary.simpleMessage(
      "Your order has been delivered",
    ),
    "orderDeliveryDetails": MessageLookupByLibrary.simpleMessage(
      "Delivery & payment",
    ),
    "orderDetails": MessageLookupByLibrary.simpleMessage("Order Details"),
    "orderDetailsLatest": MessageLookupByLibrary.simpleMessage(
      "Latest order details",
    ),
    "orderDetailsSaved": MessageLookupByLibrary.simpleMessage(
      "Saved order details",
    ),
    "orderOnTheWay": MessageLookupByLibrary.simpleMessage(
      "Your order is on the way",
    ),
    "orderPaymentStatus": MessageLookupByLibrary.simpleMessage(
      "Payment status",
    ),
    "orderPlacedSuccess": MessageLookupByLibrary.simpleMessage(
      "Order Placed Successfully",
    ),
    "orderPlacedSuccess2": MessageLookupByLibrary.simpleMessage(
      "Thank you! Your order has been received and will be processed soon",
    ),
    "orderReceiptTitle": MessageLookupByLibrary.simpleMessage("ORDER RECEIPT"),
    "orderReturned": MessageLookupByLibrary.simpleMessage(
      "Order has been returned",
    ),
    "orderThanks": MessageLookupByLibrary.simpleMessage("THANK YOU"),
    "orderWithYourInsurance": MessageLookupByLibrary.simpleMessage(
      "Request with your insurance",
    ),
    "orders": MessageLookupByLibrary.simpleMessage("Orders"),
    "otherCompany": MessageLookupByLibrary.simpleMessage("Other"),
    "otpBody": MessageLookupByLibrary.simpleMessage(
      "We’ve sent a 6-digit code to your phone number",
    ),
    "otpBodyPhone": m19,
    "otpSentTo": m20,
    "otpTitle": MessageLookupByLibrary.simpleMessage(
      "Enter Verification Code (OTP)",
    ),
    "ourBranches": MessageLookupByLibrary.simpleMessage("Our Branches"),
    "ourServices": MessageLookupByLibrary.simpleMessage("Our Services"),
    "outForDeleivery": MessageLookupByLibrary.simpleMessage("Out for Delivery"),
    "outForDelivery_desc": MessageLookupByLibrary.simpleMessage(
      "Your order is on the way",
    ),
    "outOfStock": MessageLookupByLibrary.simpleMessage("Out of Stock"),
    "outOfStock1": MessageLookupByLibrary.simpleMessage(
      "One of the products is out of stock",
    ),
    "password": MessageLookupByLibrary.simpleMessage("Password"),
    "passwordConfirmation": MessageLookupByLibrary.simpleMessage(
      "Confirm Password",
    ),
    "passwordLengthValidation": MessageLookupByLibrary.simpleMessage(
      "Password must be at least 6 characters long",
    ),
    "passwordValidation": MessageLookupByLibrary.simpleMessage(
      "Password and confirmation do not match",
    ),
    "paymentSuccess": MessageLookupByLibrary.simpleMessage(
      "Payment Successful",
    ),
    "paymentSuccessMessage": MessageLookupByLibrary.simpleMessage(
      "Your payment was completed successfully and your order has been placed.",
    ),
    "paymentType": MessageLookupByLibrary.simpleMessage("Payment Method"),
    "paymentValidation": MessageLookupByLibrary.simpleMessage(
      "Please select a payment method",
    ),
    "personalInfo": MessageLookupByLibrary.simpleMessage(
      "Personal Information",
    ),
    "pharmacyAddress": MessageLookupByLibrary.simpleMessage("Pharmacy Address"),
    "pharmacyPickup": MessageLookupByLibrary.simpleMessage("Pharmacy Pickup"),
    "phoneNumber": MessageLookupByLibrary.simpleMessage("Phone Number"),
    "pickImage": MessageLookupByLibrary.simpleMessage("Pick Image"),
    "pickVideo": MessageLookupByLibrary.simpleMessage("Pick video"),
    "placeOrder": MessageLookupByLibrary.simpleMessage("Place Order"),
    "pleaseSelectAddress": MessageLookupByLibrary.simpleMessage(
      "Please select an address",
    ),
    "pleaseSelectRating": MessageLookupByLibrary.simpleMessage(
      "Please select a rating",
    ),
    "point": MessageLookupByLibrary.simpleMessage("Point"),
    "pointHint": MessageLookupByLibrary.simpleMessage(
      "Use this code to redeem your points",
    ),
    "preparingOrder": MessageLookupByLibrary.simpleMessage(
      "Preparing your order",
    ),
    "prescription": MessageLookupByLibrary.simpleMessage("Prescription"),
    "prescriptionBody": MessageLookupByLibrary.simpleMessage(
      "Upload your prescription and we\'ll prepare your order",
    ),
    "prescriptionNote": MessageLookupByLibrary.simpleMessage(
      "Prescription Notes",
    ),
    "prescriptionNoteHint": MessageLookupByLibrary.simpleMessage(
      "Add any additional notes for the pharmacist",
    ),
    "prescriptionOrder": MessageLookupByLibrary.simpleMessage(
      "Prescription Order",
    ),
    "prescriptionOrders": MessageLookupByLibrary.simpleMessage(
      "Prescription Orders",
    ),
    "prescriptionRequired": MessageLookupByLibrary.simpleMessage(
      "Please upload prescription image",
    ),
    "prescriptionSubmitted": MessageLookupByLibrary.simpleMessage(
      "Your order has been submitted successfully",
    ),
    "prescriptionTitle": MessageLookupByLibrary.simpleMessage(
      "Order your medicines easily",
    ),
    "priceRange": MessageLookupByLibrary.simpleMessage("Price Range"),
    "privacyPolicy": MessageLookupByLibrary.simpleMessage("Privacy Policy"),
    "productAddedToCartSuccess": MessageLookupByLibrary.simpleMessage(
      "Product added to cart successfully",
    ),
    "productDetails": MessageLookupByLibrary.simpleMessage("Product Details"),
    "productInfo": MessageLookupByLibrary.simpleMessage("Product Information"),
    "products": MessageLookupByLibrary.simpleMessage("Products"),
    "profile": MessageLookupByLibrary.simpleMessage("Profile"),
    "profileImage": MessageLookupByLibrary.simpleMessage("Profile Picture"),
    "profileUpdated": MessageLookupByLibrary.simpleMessage(
      "Profile updated successfully",
    ),
    "promotionDetailsTitle": MessageLookupByLibrary.simpleMessage(
      "Offer details",
    ),
    "quoteAddressNeeded": MessageLookupByLibrary.simpleMessage(
      "Select a delivery address to confirm shipping.",
    ),
    "quoteCouponDiscount": MessageLookupByLibrary.simpleMessage(
      "Coupon discount",
    ),
    "quoteFailure": MessageLookupByLibrary.simpleMessage(
      "Prices could not be updated. Please try again.",
    ),
    "quoteGuest": MessageLookupByLibrary.simpleMessage(
      "Sign in to calculate current offer prices.",
    ),
    "quoteHintBuy": MessageLookupByLibrary.simpleMessage(
      "Add more qualifying items to unlock the offer",
    ),
    "quoteHintLimit": MessageLookupByLibrary.simpleMessage(
      "You have reached the limit for this offer.",
    ),
    "quoteHintReward": MessageLookupByLibrary.simpleMessage(
      "Add your reward items",
    ),
    "quoteHintSpend": MessageLookupByLibrary.simpleMessage(
      "Spend more to unlock the offer",
    ),
    "quotePickupUnsupported": MessageLookupByLibrary.simpleMessage(
      "Pickup pricing is not supported by the current Quote API contract.",
    ),
    "quotePreviewCheckoutBlocked": MessageLookupByLibrary.simpleMessage(
      "Pricing preview only. Checkout is unavailable until the new order flow is integrated.",
    ),
    "quotePromotionDiscount": MessageLookupByLibrary.simpleMessage(
      "Promotion discounts",
    ),
    "quoteRateLimited": MessageLookupByLibrary.simpleMessage(
      "Pricing requests are temporarily limited. Please wait before retrying.",
    ),
    "quoteRetry": MessageLookupByLibrary.simpleMessage("Retry pricing"),
    "quoteStale": MessageLookupByLibrary.simpleMessage(
      "These prices are out of date and are not confirmed.",
    ),
    "quoteSubtotal": MessageLookupByLibrary.simpleMessage("Subtotal"),
    "quoteUpdating": MessageLookupByLibrary.simpleMessage("Updating prices…"),
    "rateProduct": MessageLookupByLibrary.simpleMessage("Rate Product"),
    "rated": MessageLookupByLibrary.simpleMessage("Rated"),
    "ratingError": MessageLookupByLibrary.simpleMessage(
      "Error submitting rating",
    ),
    "realtimeConnecting": MessageLookupByLibrary.simpleMessage("Reconnecting"),
    "realtimeDelayed": MessageLookupByLibrary.simpleMessage(
      "Updates may be delayed",
    ),
    "realtimeLive": MessageLookupByLibrary.simpleMessage("Live updates"),
    "recommendedProducts": MessageLookupByLibrary.simpleMessage("Recommended"),
    "region": MessageLookupByLibrary.simpleMessage("Region"),
    "register": MessageLookupByLibrary.simpleMessage("Register"),
    "registerBody": MessageLookupByLibrary.simpleMessage(
      "Just a few quick steps to start your journey with us",
    ),
    "registerTitle": MessageLookupByLibrary.simpleMessage(
      "We’re happy to have you with us!",
    ),
    "resendCode": MessageLookupByLibrary.simpleMessage("Resend"),
    "reset": MessageLookupByLibrary.simpleMessage("Reset"),
    "resetPassword": MessageLookupByLibrary.simpleMessage("Reset Password"),
    "resetPasswordBody": MessageLookupByLibrary.simpleMessage(
      "Enter the verification code and your new password",
    ),
    "returns": MessageLookupByLibrary.simpleMessage("Returned"),
    "returns_desc": MessageLookupByLibrary.simpleMessage(
      "The order has been returned",
    ),
    "reviewingOrder": MessageLookupByLibrary.simpleMessage(
      "Reviewing your order",
    ),
    "saveChanges": MessageLookupByLibrary.simpleMessage("Save Changes"),
    "saveLocation": MessageLookupByLibrary.simpleMessage("Save Address"),
    "searchHint": MessageLookupByLibrary.simpleMessage("Search ... "),
    "seeAll": MessageLookupByLibrary.simpleMessage("See All"),
    "seeMore": MessageLookupByLibrary.simpleMessage("See More"),
    "selectInsuranceCompany": MessageLookupByLibrary.simpleMessage(
      "Select Insurance Company",
    ),
    "selectProvince": MessageLookupByLibrary.simpleMessage("Select Province"),
    "selectRegion": MessageLookupByLibrary.simpleMessage("Select Region"),
    "selectSortMethod": MessageLookupByLibrary.simpleMessage(
      "Select Sort Method",
    ),
    "sendCode": MessageLookupByLibrary.simpleMessage("Send Code"),
    "settings": MessageLookupByLibrary.simpleMessage("Settings"),
    "shippingCost": MessageLookupByLibrary.simpleMessage("Shipping Cost"),
    "shopAllProducts": MessageLookupByLibrary.simpleMessage(
      "Shop All Products",
    ),
    "showLess": MessageLookupByLibrary.simpleMessage("Show Less"),
    "showMore": MessageLookupByLibrary.simpleMessage("Show More"),
    "similarProducts": MessageLookupByLibrary.simpleMessage("Similar products"),
    "similarProductsNote": MessageLookupByLibrary.simpleMessage(
      "Listed for browsing only. This does not mean these products can replace each other.",
    ),
    "skip": MessageLookupByLibrary.simpleMessage("Skip"),
    "sku": MessageLookupByLibrary.simpleMessage("SKU"),
    "somethingWentWrong": MessageLookupByLibrary.simpleMessage(
      "Something went wrong",
    ),
    "sortBy": MessageLookupByLibrary.simpleMessage("Sort By"),
    "sortNewest": MessageLookupByLibrary.simpleMessage("Newest"),
    "sortOldest": MessageLookupByLibrary.simpleMessage("Oldest"),
    "sortPopular": MessageLookupByLibrary.simpleMessage("Most Popular"),
    "sortPriceAsc": MessageLookupByLibrary.simpleMessage("Price: Low to High"),
    "sortPriceDesc": MessageLookupByLibrary.simpleMessage("Price: High to Low"),
    "specialOptions": MessageLookupByLibrary.simpleMessage("Special Options"),
    "startConversation": MessageLookupByLibrary.simpleMessage(
      "Start Conversation",
    ),
    "startConversationHint": MessageLookupByLibrary.simpleMessage(
      "Write your message to contact support team",
    ),
    "startNow": MessageLookupByLibrary.simpleMessage("Start Now"),
    "stock": MessageLookupByLibrary.simpleMessage("Stock"),
    "subCategory": MessageLookupByLibrary.simpleMessage("Sub Category"),
    "submitPrescription": MessageLookupByLibrary.simpleMessage("Submit Order"),
    "submitRating": MessageLookupByLibrary.simpleMessage("Submit Rating"),
    "supportTeam": MessageLookupByLibrary.simpleMessage("Support Team"),
    "supportTickets": MessageLookupByLibrary.simpleMessage("Support Tickets"),
    "tapToCapture": MessageLookupByLibrary.simpleMessage("Tap to capture"),
    "termsAndCon": MessageLookupByLibrary.simpleMessage("Terms & Conditions"),
    "thankYouForRating": MessageLookupByLibrary.simpleMessage(
      "Thank you for rating!",
    ),
    "thereIsError": MessageLookupByLibrary.simpleMessage("There is An Error"),
    "ticketClosed": MessageLookupByLibrary.simpleMessage("Closed"),
    "ticketClosedReply": MessageLookupByLibrary.simpleMessage(
      "This ticket is closed",
    ),
    "ticketInProgress": MessageLookupByLibrary.simpleMessage("In Progress"),
    "ticketMessage": MessageLookupByLibrary.simpleMessage("Issue Details"),
    "ticketMessageHint": MessageLookupByLibrary.simpleMessage(
      "Describe the issue in detail...",
    ),
    "ticketOpen": MessageLookupByLibrary.simpleMessage("Open"),
    "ticketPending": MessageLookupByLibrary.simpleMessage("Pending"),
    "ticketTitle": MessageLookupByLibrary.simpleMessage("Ticket Title"),
    "ticketTitleHint": MessageLookupByLibrary.simpleMessage(
      "Write a brief title for the issue",
    ),
    "ticketToday": MessageLookupByLibrary.simpleMessage("Today"),
    "ticketYesterday": MessageLookupByLibrary.simpleMessage("Yesterday"),
    "to": MessageLookupByLibrary.simpleMessage("To"),
    "total": MessageLookupByLibrary.simpleMessage("Total"),
    "totalPrice": MessageLookupByLibrary.simpleMessage("Total Price"),
    "trackOnMap": MessageLookupByLibrary.simpleMessage("Track on Map"),
    "trackOrder": MessageLookupByLibrary.simpleMessage("Track Order"),
    "tryAgain": MessageLookupByLibrary.simpleMessage("Try again"),
    "typeMessage": MessageLookupByLibrary.simpleMessage("Type your message..."),
    "underReview": MessageLookupByLibrary.simpleMessage("Under Review"),
    "underReview_desc": MessageLookupByLibrary.simpleMessage(
      "Your order is under review",
    ),
    "updateBody": MessageLookupByLibrary.simpleMessage(
      "A new version of the app has been released with important improvements and fixes.",
    ),
    "updateBody1": MessageLookupByLibrary.simpleMessage(
      "Faster performance and UI enhancements.",
    ),
    "updateBody2": MessageLookupByLibrary.simpleMessage("Bug fixes."),
    "updateBody3": MessageLookupByLibrary.simpleMessage("Update Now"),
    "updateProfile": MessageLookupByLibrary.simpleMessage("Update Profile"),
    "updateTitle": MessageLookupByLibrary.simpleMessage("Update Available"),
    "uploadPrescription": MessageLookupByLibrary.simpleMessage(
      "Upload Prescription",
    ),
    "uploadPrescriptionHint": MessageLookupByLibrary.simpleMessage(
      "Tap to capture or choose from gallery",
    ),
    "validation": MessageLookupByLibrary.simpleMessage(
      "This field is required",
    ),
    "viewConversation": MessageLookupByLibrary.simpleMessage(
      "View Conversation",
    ),
    "visa": MessageLookupByLibrary.simpleMessage("Debit / Credit Card"),
    "weight": MessageLookupByLibrary.simpleMessage("Weight"),
    "welcome": MessageLookupByLibrary.simpleMessage("Welcome"),
    "youHave": MessageLookupByLibrary.simpleMessage("You have"),
    "youWillWin": MessageLookupByLibrary.simpleMessage("You will get"),
    "youWillWin2": MessageLookupByLibrary.simpleMessage("points"),
  };
}

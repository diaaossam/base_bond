import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:crypto/crypto.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:injectable/injectable.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

import '../../../features/auth/data/models/request/social_model.dart';

@LazySingleton()
class AppleAccountLoginService {
  final FirebaseAuth firebaseAuth;

  AppleAccountLoginService({required this.firebaseAuth});

  Future<SocialModel> signIn() async {
    final credential = await SignInWithApple.getAppleIDCredential(
      scopes: [
        AppleIDAuthorizationScopes.email,
        AppleIDAuthorizationScopes.fullName,
      ],
    );
    final oauthCredential = OAuthProvider("apple.com").credential(
      idToken: credential.identityToken,
      accessToken: credential.authorizationCode,
    );

    final response = await FirebaseAuth.instance.signInWithCredential(
      oauthCredential,
    );
    return SocialModel(
      name: response.user?.displayName,
      email: response.user?.email,
      phone: response.user?.phoneNumber,
      publicName: response.user?.displayName,
      uid: response.user?.uid,
      ulid: response.user?.uid,
    );
  }
}

import 'package:bloc/bloc.dart';
import 'package:bond/core/bloc/helper/base_state.dart';
import 'package:bond/core/bloc/helper/either_extensions.dart';
import 'package:bond/features/auth/data/repositories/auth_repo_impl.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';

import '../../../data/models/request/otp_params.dart';

part 'otp_state.dart';

@injectable
class OtpCubit extends Cubit<BaseState<void>> with AsyncHandler<void> {
  final AuthRepositoryImpl authRepositoryImpl;

  OtpCubit(this.authRepositoryImpl) : super(BaseState());

  Future<void> verifyOtp({required OtpParams params}) async {
    await handleAsync(
      call: () => authRepositoryImpl.verifyOtp(otpParams: params),
      identifier: 'verifyOtp',
      onSuccess: (data) => data,
    );
  }

  Future<bool> resendOtp({required String phone, required bool isLogin}) async {
    final result = await handleAsync(
      call: () => authRepositoryImpl.resendOtp(isLogin: isLogin, phone: phone),
      identifier: 'resendOtp',
      onSuccess: (data) => data,
    );
    return result != null;
  }
}

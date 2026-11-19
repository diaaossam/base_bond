import 'package:equatable/equatable.dart';
import '../../../../../core/services/network/error/failures.dart';
import '../../../data/models/response/orders.dart';

enum CheckoutPhase {
  idle,
  submitting,
  reviewRequired,
  failure,
  uncertain,
  paymentRecovery,
  success,
}

class CheckoutStateData extends Equatable {
  final CheckoutPhase phase;
  final Orders? order;
  final Failure? failure;
  final String? message;
  final DateTime? retryAt;
  final bool cartCleared;
  const CheckoutStateData({
    this.phase = CheckoutPhase.idle,
    this.order,
    this.failure,
    this.message,
    this.retryAt,
    this.cartCleared = false,
  });
  bool get blocksSubmission => [
    CheckoutPhase.submitting,
    CheckoutPhase.reviewRequired,
    CheckoutPhase.uncertain,
    CheckoutPhase.paymentRecovery,
    CheckoutPhase.success,
  ].contains(phase);
  @override
  List<Object?> get props => [
    phase,
    order,
    failure,
    message,
    retryAt,
    cartCleared,
  ];
}

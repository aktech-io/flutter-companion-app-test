import 'package:chapasdk/chapasdk.dart';
import 'package:flutter/material.dart';

/// Wrapper around the Chapa Flutter SDK for launching payment checkout.
///
/// Replace the placeholder key with your real Chapa test/live public key.
class ChapaPaymentService {
  /// Chapa test public key — swap for real key in production.
  static const _publicKey = 'CHAPUBK_TEST-JoSrPwlYLILri3eCf3Q1bA8rGRQOYaeR';

  /// Launches the Chapa native checkout flow.
  ///
  /// [context] — BuildContext for navigation.
  /// [amount] — Payment amount as string (e.g. "150.00").
  /// [email] — Customer email.
  /// [phone] — Customer phone.
  /// [firstName] / [lastName] — Customer name.
  /// [txRef] — Unique transaction reference (from backend paymentRef).
  /// [onFinished] — Callback with (status, txRef, message).
  static void pay({
    required BuildContext context,
    required String amount,
    required String email,
    required String phone,
    required String firstName,
    required String lastName,
    required String txRef,
    required void Function(String status, String txRef, String message)
        onFinished,
  }) {
    Chapa.paymentParameters(
      context: context,
      publicKey: _publicKey,
      currency: 'ETB',
      amount: amount,
      email: email,
      phone: phone,
      firstName: firstName,
      lastName: lastName,
      txRef: txRef,
      title: 'ALPA Tennis Court Booking',
      desc: 'Court booking payment',
      namedRouteFallBack: '/booking/confirm',
      nativeCheckout: true,
      onPaymentFinished: (status, ref, message) {
        onFinished(status, ref, message);
      },
    );
  }
}

import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:flutter_stripe/flutter_stripe.dart';

final class StripeService {
  StripeService._();
  static final StripeService instance = StripeService._();

  static const _configuredPublishableKey = String.fromEnvironment(
    'RACE_REALM_STRIPE_PUBLISHABLE_KEY',
  );

  /// Present Stripe's Official Native Payment Sheet UI
  Future<bool> presentStripePaymentSheet({
    required String clientSecret,
    String? publishableKey,
    String merchantDisplayName = "Aaron Gonzales",
  }) async {
    try {
      final providedKey = publishableKey?.trim();
      final key = providedKey == null || providedKey.isEmpty
          ? _configuredPublishableKey
          : providedKey;
      if (key.isEmpty) return false;
      Stripe.publishableKey = key;
      await Stripe.instance.applySettings();

      // 1. Initialize Payment Sheet with official Stripe UI styling
      await Stripe.instance.initPaymentSheet(
        paymentSheetParameters: SetupPaymentSheetParameters(
          paymentIntentClientSecret: clientSecret,
          merchantDisplayName: merchantDisplayName,
          style: ThemeMode.dark,
          appearance: const PaymentSheetAppearance(
            colors: PaymentSheetAppearanceColors(
              primary: Color(0xFF2490FF),
              background: Color(0xFF13222E),
              componentBackground: Color(0xFF061115),
              componentBorder: Color(0x33FFFFFF),
              componentDivider: Color(0x33FFFFFF),
              primaryText: Colors.white,
              secondaryText: Color(0xFFD5D6D6),
              placeholderText: Colors.white38,
              icon: Colors.white,
            ),
            shapes: PaymentSheetShape(
              borderRadius: 14.0,
            ),
          ),
        ),
      );

      // 2. Open Stripe's official UI
      await Stripe.instance.presentPaymentSheet();
      return true;
    } on StripeException catch (e) {
      log("StripeException: ${e.error.localizedMessage}");
      if (e.error.code == FailureCode.Canceled) {
        log("Payment canceled by user");
        return false;
      }
      return false;
    } catch (e) {
      log("Stripe payment could not be completed.");
      return false;
    }
  }
}

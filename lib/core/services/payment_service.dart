import 'package:flutter/material.dart';

/// TEMPORARY STUB — Razorpay temporarily disabled.
///
/// Reason: razorpay_flutter ships two internal Android modules that both
/// declare the namespace 'com.razorpay' (com.razorpay:standard-core and
/// com.razorpay:core), which newer Android Gradle Plugin versions reject
/// as a duplicate-namespace error. This is a known packaging bug on
/// Razorpay's end, not a problem with this project's configuration.
///
/// Property, City Guide, and Handyman features do not depend on payments,
/// so this stub keeps the app buildable while a proper fix (patched
/// version pin or manual namespace exclusion) is worked out separately.
class PaymentService {
  void initialize() {
    debugPrint('PaymentService: Razorpay temporarily disabled (namespace conflict).');
  }

  void dispose() {}
}

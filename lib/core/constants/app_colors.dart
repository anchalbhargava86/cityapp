import 'package:flutter/material.dart';

/// [APP NAME] — Color System
///
/// Palette rationale:
///   Primary (Saffron-Amber)  — warmth, India, trust, energy
///   Secondary (Deep Teal)    — stability, civic, calm
///   Safety (Alert Red)       — women safety SOS, urgent alerts
///   Success (Leaf Green)     — verified badges, confirmed bookings
///   Surface (Off-White)      — easy on eyes for outdoor/sunlight use
abstract class AppColors {
  // ── Brand ────────────────────────────────────────────────────────────────
  static const Color primary = Color(0xFFE8871A);       // Saffron amber
  static const Color primaryDark = Color(0xFFC4710F);   // Pressed / dark variant
  static const Color primaryLight = Color(0xFFFFF3E0);  // Background tint

  static const Color secondary = Color(0xFF1A6E6E);     // Deep teal
  static const Color secondaryDark = Color(0xFF0F4F4F);
  static const Color secondaryLight = Color(0xFFE0F2F2);

  // ── Semantic ─────────────────────────────────────────────────────────────
  static const Color safetyRed = Color(0xFFD32F2F);     // SOS, emergency
  static const Color safetyRedLight = Color(0xFFFFEBEE);
  static const Color success = Color(0xFF2E7D32);        // Verified, confirmed
  static const Color successLight = Color(0xFFE8F5E9);
  static const Color warning = Color(0xFFF57C00);        // Pending, flagged
  static const Color warningLight = Color(0xFFFFF3E0);
  static const Color error = Color(0xFFC62828);

  // ── Neutral ──────────────────────────────────────────────────────────────
  static const Color textPrimary = Color(0xFF1A1A1A);
  static const Color textSecondary = Color(0xFF616161);
  static const Color textHint = Color(0xFF9E9E9E);
  static const Color divider = Color(0xFFEEEEEE);
  static const Color border = Color(0xFFE0E0E0);

  // ── Surface ──────────────────────────────────────────────────────────────
  static const Color background = Color(0xFFF8F7F4);    // Warm off-white
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFF5F5F5);

  // ── Feature-specific ─────────────────────────────────────────────────────
  static const Color womenSafety = Color(0xFFAD1457);   // Deep pink — safety feature
  static const Color womenSafetyLight = Color(0xFFFCE4EC);
  static const Color bloodDonor = Color(0xFFB71C1C);    // Blood red
  static const Color verified = Color(0xFF1565C0);       // Blue — Aadhaar verified badge
}

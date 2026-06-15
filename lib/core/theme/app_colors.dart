// ═══════════════════════════════════════════
//  TayAI Flutter — App Colors
//  نفس الألوان من index.css بالضبط
// ═══════════════════════════════════════════

import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // ─── Dark Theme (default) ───────────────
  static const darkBackground = Color(0xFF000000);
  static const darkForeground = Color(0xFFFFFFFF);
  static const darkSurface100 = Color(0xFF0A0A0A);
  static const darkSurface200 = Color(0xFF121212);
  static const darkSurface300 = Color(0xFF1A1A1A);
  static const darkBorderSubtle = Color(0x1FFFFFFF); // rgba(255,255,255,0.12)
  static const darkBorderStrong = Color(0x40FFFFFF); // rgba(255,255,255,0.25)
  static const darkAccent = Color(0xFF8B5CF6); // purple
  static const darkAccentGlow = Color(0x268B5CF6);

  // ─── Light Theme ────────────────────────
  static const lightBackground = Color(0xFFFFFFFF);
  static const lightForeground = Color(0xFF0F1115);
  static const lightSurface100 = Color(0xFFF4F5F7);
  static const lightSurface200 = Color(0xFFEEF0F3);
  static const lightSurface300 = Color(0xFFE2E5EB);
  static const lightBorderSubtle = Color(0x14000000); // rgba(0,0,0,0.08)
  static const lightBorderStrong = Color(0x26000000); // rgba(0,0,0,0.15)
  static const lightAccent = Color(0xFF3B82F6); // blue
  static const lightAccentGlow = Color(0x263B82F6);

  // ─── Universal Colors ───────────────────
  static const blue = Color(0xFF1A88FF);
  static const blueHover = Color(0xFF258EFF);
  static const indigo = Color(0xFF2B5AED);
  static const purple = Color(0xFF8B5CF6);
  static const cyan = Color(0xFF06B6D4);
  static const green = Color(0xFF34A853);
  static const red = Color(0xFFEA4335);
  static const yellow = Color(0xFFFBBC05);

  // ─── Sidebar specific ───────────────────
  static const sidebarBg = Color(0xFF111112);
  static const sidebarBorder = Color(0xFF1E1E20);
  static const navItemActive = Color(0xFF2A2A2C);
  static const navItemText = Color(0xFF8A8A8C);
  static const navItemTextHover = Color(0xFFE1E1E1);

  // ─── Chat specific ───────────────────────
  static const userBubble = Color(0xFF252527);
  static const aiAvatar = Color(0xFF1A88FF);
}

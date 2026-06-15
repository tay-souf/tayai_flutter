// ═══════════════════════════════════════════════════════════════════════════════
//  TayAI — Policy Modal (Terms of Service & Privacy Policy)
//  Displays rich HTML content fetched dynamically from the backend.
// ═══════════════════════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/i18n/app_state.dart';

enum PolicyType { privacy, terms }

class PolicyModal extends StatelessWidget {
  final PolicyType type;

  const PolicyModal({super.key, required this.type});

  static Future<void> show(BuildContext context, PolicyType type) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => PolicyModal(type: type),
    );
  }

  String _title() => type == PolicyType.privacy ? 'Privacy Policy' : 'Terms of Service';

  String _getContent(AppState app) {
    final policies = app.mobileConfig['policies'];
    if (policies == null) return '';
    if (type == PolicyType.privacy) {
      return policies['privacy_policy']?.toString() ?? '';
    }
    return policies['terms_of_service']?.toString() ?? '';
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final content = _getContent(app);

    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      maxChildSize: 0.95,
      minChildSize: 0.5,
      builder: (_, scrollController) => Container(
        decoration: const BoxDecoration(
          color: Color(0xFF111118),
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          children: [
            // Handle bar
            Container(
              margin: const EdgeInsets.only(top: 12),
              width: 44,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(2),
              ),
            ),

            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 16, 0),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF6366F1).withOpacity(0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      type == PolicyType.privacy
                          ? Icons.shield_rounded
                          : Icons.description_rounded,
                      color: const Color(0xFF6366F1),
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    _title(),
                    style: GoogleFonts.outfit(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close_rounded, color: Colors.white54),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),

            const Divider(color: Colors.white10, height: 24),

            // Content
            Expanded(
              child: content.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.article_outlined, color: Colors.white24, size: 48),
                          const SizedBox(height: 16),
                          Text(
                            'No content available yet.',
                            style: GoogleFonts.outfit(color: Colors.white38, fontSize: 15),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Admin can add content from the dashboard.',
                            style: GoogleFonts.outfit(color: Colors.white24, fontSize: 13),
                          ),
                        ],
                      ),
                    )
                  : SingleChildScrollView(
                      controller: scrollController,
                      padding: const EdgeInsets.fromLTRB(24, 0, 24, 40),
                      child: _HtmlText(html: content),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Simple HTML-to-Flutter text renderer for rich editor output.
/// Handles bold, italic, headings, and lists from Filament RichEditor.
class _HtmlText extends StatelessWidget {
  final String html;

  const _HtmlText({required this.html});

  @override
  Widget build(BuildContext context) {
    // Strip HTML tags and render as plain formatted text
    // For production, consider using flutter_widget_from_html package
    final plainText = html
        .replaceAll(RegExp(r'<h[1-3][^>]*>'), '\n')
        .replaceAll(RegExp(r'</h[1-3]>'), '\n')
        .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n')
        .replaceAll(RegExp(r'<li[^>]*>'), '\n• ')
        .replaceAll(RegExp(r'</li>'), '')
        .replaceAll(RegExp(r'<[^>]+>'), '')
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&nbsp;', ' ')
        .replaceAll(RegExp(r'\n{3,}'), '\n\n')
        .trim();

    return Text(
      plainText,
      style: GoogleFonts.outfit(
        color: Colors.white70,
        fontSize: 15,
        height: 1.8,
      ),
    );
  }
}

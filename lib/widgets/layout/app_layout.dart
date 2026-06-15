// ═══════════════════════════════════════════
//  TayAI Flutter — App Layout
//  ترجمة Layout.tsx الكامل
// ═══════════════════════════════════════════

import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../core/i18n/app_state.dart';
import '../../screens/pro/pro_screen.dart';
import '../../core/theme/app_colors.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'sidebar.dart';
import '../modals/rewards_modal.dart';

class AppLayout extends StatefulWidget {
  final Widget child;
  final bool isChat;
  final ValueChanged<String> onNavigate;

  const AppLayout({
    super.key,
    required this.child,
    this.isChat = false,
    required this.onNavigate,
  });

  @override
  State<AppLayout> createState() => _AppLayoutState();
}

class _AppLayoutState extends State<AppLayout>
    with SingleTickerProviderStateMixin {
  bool _desktopSidebarOpen = true;
  bool _mobileSidebarOpen = false;
  late AnimationController _overlayCtrl;
  late Animation<double> _overlayAnim;

  @override
  void initState() {
    super.initState();
    _overlayCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 300));
    _overlayAnim =
        CurvedAnimation(parent: _overlayCtrl, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _overlayCtrl.stop();
    _overlayCtrl.dispose();
    super.dispose();
  }

  void _openSidebar() {
    final isDesktop = MediaQuery.of(context).size.width > 768;
    if (isDesktop) {
      setState(() => _desktopSidebarOpen = true);
    } else {
      setState(() => _mobileSidebarOpen = true);
      _overlayCtrl.forward();
    }
  }

  void _closeSidebar() {
    final isDesktop = MediaQuery.of(context).size.width > 768;
    if (isDesktop) {
      setState(() => _desktopSidebarOpen = false);
    } else {
      _overlayCtrl.reverse().then((_) {
        if (mounted) setState(() => _mobileSidebarOpen = false);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final isRtl = app.isRtl;
    final isDesktop = MediaQuery.of(context).size.width > 768;
    final desktopSidebarWidth =
        (isDesktop && _desktopSidebarOpen) ? 280.0 : 0.0;

    return Directionality(
      textDirection: isRtl ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: AppColors.sidebarBg,
        body: Stack(
          children: [
            // ── Subtle Background Glow ─────────────
            Positioned(
              top: -MediaQuery.of(context).size.height * 0.1,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  width: MediaQuery.of(context).size.width * 0.7,
                  height: MediaQuery.of(context).size.height * 0.5,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFF1D4ED8).withOpacity(0.04),
                  ),
                  child: BackdropFilter(
                    filter: _blurFilter(150),
                    child: const SizedBox.expand(),
                  ),
                ),
              ),
            ),

            // ── Main Row (sidebar + content) ───────
            Row(
              children: [
                // Sidebar (hidden off-screen when closed)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 350),
                  curve: const Cubic(0.25, 1, 0.5, 1),
                  width: desktopSidebarWidth,
                  child: OverflowBox(
                    maxWidth: 280,
                    alignment: Alignment.centerLeft,
                    child: TaySidebar(
                      activeTab: app.activeTab,
                      onNavigate: widget.onNavigate,
                      onTabChange: (tab) {
                        app.setActiveTab(tab);
                        if (!isDesktop) _closeSidebar();
                      },
                      onNewChat: () {
                        widget.onNavigate('/chat');
                        if (!isDesktop) _closeSidebar();
                      },
                      onClose: _closeSidebar,
                    ),
                  ),
                ),

                // Main Content
                Expanded(
                  child: _MainContent(
                    isChat: widget.isChat,
                    activeTab: app.activeTab,
                    lang: app.lang,
                    isLoggedIn: app.isLoggedIn,
                    isDesktop: isDesktop,
                    sidebarOpen: isDesktop ? _desktopSidebarOpen : _mobileSidebarOpen,
                    onMenuTap: _openSidebar,
                    onNavigate: widget.onNavigate,
                    child: widget.child,
                  ),
                ),
              ],
            ),

            // ── Mobile Overlay when sidebar open ───
            if (!isDesktop && _mobileSidebarOpen)
              Stack(
                children: [
                  FadeTransition(
                    opacity: _overlayAnim,
                    child: GestureDetector(
                      onTap: _closeSidebar,
                      child: Container(
                        color: Colors.black.withOpacity(0.6),
                      ),
                    ),
                  ),
                  SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(-1, 0),
                      end: Offset.zero,
                    ).animate(CurvedAnimation(
                      parent: _overlayCtrl,
                      curve: Curves.easeOutCubic,
                    )),
                    child: SizedBox(
                      width: MediaQuery.of(context).size.width * 0.8,
                      child: TaySidebar(
                        activeTab: app.activeTab,
                        onNavigate: widget.onNavigate,
                        onTabChange: (tab) {
                          app.setActiveTab(tab);
                          _closeSidebar();
                        },
                        onNewChat: () {
                          widget.onNavigate('/chat');
                          _closeSidebar();
                        },
                        onClose: _closeSidebar,
                      ),
                    ),
                  ),
                ],
              ),

          ],
        ),
      ),
    );
  }

  static ImageFilter _blurFilter(double sigma) =>
      ImageFilter.blur(sigmaX: sigma, sigmaY: sigma);
}

// ─── Main Content Area ────────────────────
class _MainContent extends StatelessWidget {
  final Widget child;
  final bool isChat;
  final String activeTab;
  final String lang;
  final bool isLoggedIn;
  final bool isDesktop;
  final bool sidebarOpen;
  final VoidCallback onMenuTap;
  final ValueChanged<String> onNavigate;

  const _MainContent({
    required this.child,
    required this.isChat,
    required this.activeTab,
    required this.lang,
    required this.isLoggedIn,
    required this.isDesktop,
    required this.sidebarOpen,
    required this.onMenuTap,
    required this.onNavigate,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF000000),
      child: Stack(
        children: [
          // Content
          Padding(
            padding: EdgeInsets.only(
              top: isChat ? (MediaQuery.of(context).padding.top + 56) : (isDesktop ? 64 : (56 + MediaQuery.of(context).padding.top)),
              bottom: 0,
            ),
            child: child,
          ),



          if (!sidebarOpen)
            Positioned(
              top: MediaQuery.of(context).padding.top + 8,
              left: 16,
              right: 16,
              child: Row(
                children: [
                  GestureDetector(
                    onTap: onMenuTap,
                    child: SvgPicture.string(
                      '''<svg xmlns="http://www.w3.org/2000/svg" width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#A0A0A0" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><rect width="18" height="18" x="3" y="3" rx="2"></rect><path d="M9 3v18"></path><path d="m16 15-3-3 3-3"></path></svg>''',
                      width: 22,
                      height: 22,
                    ),
                  ),
                  const SizedBox(width: 16),
                  const _AgentSelector(),
                  const Spacer(),
                  GestureDetector(
                    onTap: () {
                      final app = context.read<AppState>();
                      app.toggleVoiceMuted();
                      if (app.isVoiceMuted) {
                        app.tts.stop();
                      }
                    },
                    child: Builder(
                      builder: (ctx) {
                        final app = ctx.watch<AppState>();
                        if (app.isVoiceMuted) {
                          return const Icon(Icons.volume_off_outlined, color: Color(0xFFD0D0D0), size: 24);
                        } else if (app.isSpeaking) {
                          return const Icon(Icons.volume_up, color: Color(0xFF6366F1), size: 24); // Active color
                        } else {
                          return const Icon(Icons.volume_up_outlined, color: Color(0xFFD0D0D0), size: 24);
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  const Icon(Icons.add_comment_outlined, color: Color(0xFFD0D0D0), size: 24),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _HeaderButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final bool isOutlined;
  final VoidCallback onTap;

  const _HeaderButton({
    required this.icon,
    required this.label,
    required this.color,
    this.isOutlined = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isOutlined ? Colors.transparent : color.withOpacity(0.1),
          border: Border.all(
            color: isOutlined
                ? Colors.white.withOpacity(0.2)
                : color.withOpacity(0.3),
          ),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.white, size: 16),
            const SizedBox(width: 8),
            Text(label, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}

class _AgentSelector extends StatefulWidget {
  const _AgentSelector();
  @override
  _AgentSelectorState createState() => _AgentSelectorState();
}

class _AgentSelectorState extends State<_AgentSelector> {
  String _selectedAgent = 'TayAI K2.6 Instant';

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      color: const Color(0xFF1E1E1E),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      offset: const Offset(0, 30),
      onSelected: (val) => setState(() => _selectedAgent = val),
      itemBuilder: (context) => [
        const PopupMenuItem(value: 'TayAI K2.6 Instant', child: Text('TayAI K2.6 Instant', style: TextStyle(color: Colors.white))),
        const PopupMenuItem(value: 'Google AI Agent', child: Text('Google AI Agent', style: TextStyle(color: Colors.white))),
        const PopupMenuItem(value: 'OpenAI ChatGPT', child: Text('OpenAI ChatGPT', style: TextStyle(color: Colors.white))),
      ],
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Row(
          children: [
            Text(_selectedAgent, style: const TextStyle(color: Color(0xFFD0D0D0), fontSize: 16, fontWeight: FontWeight.w500)),
            const SizedBox(width: 4),
            const Icon(Icons.keyboard_arrow_down_rounded, color: Color(0xFFD0D0D0), size: 18),
          ],
        ),
      ),
    );
  }
}

// ─── Upgrade Banner ───────────────────────
class _UpgradeBanner extends StatelessWidget {
  final String lang;
  const _UpgradeBanner({required this.lang});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(MaterialPageRoute(
          builder: (context) => const ProScreen(),
        ));
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withOpacity(0.1)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.emoji_events_rounded,
              color: Color(0xFF3B82F6), size: 14),
          const SizedBox(width: 6),
          Text(
            context.read<AppState>().t('Upgrade your plan'),
            style: const TextStyle(
              color: Color(0xFF3B82F6),
              fontSize: 11,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
      ),
    );
  }
}


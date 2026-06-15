import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/i18n/app_state.dart';
import '../../screens/settings/settings_screen.dart';
import '../../screens/pro/pro_screen.dart';

class TaySidebar extends StatelessWidget {
  final String activeTab;
  final ValueChanged<String> onTabChange;
  final ValueChanged<String>? onNavigate;
  final VoidCallback onNewChat;
  final VoidCallback onClose;

  const TaySidebar({
    super.key,
    required this.activeTab,
    required this.onTabChange,
    this.onNavigate,
    required this.onNewChat,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    
    return Container(
      width: MediaQuery.of(context).size.width * 0.8,
      decoration: const BoxDecoration(
        color: Color(0xFF111111),
      ),
      child: Column(
        children: [
          // Header / Profile Area
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.only(top: 16, left: 16, right: 16),
              child: _ProfileHeader(
                user: app.user,
                onLogin: () => onTabChange('login'),
                onSettings: () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen()));
                },
              ),
            ),
          ),
          
          const SizedBox(height: 16),

          // Upgrade Plan Block
          if (app.isLoggedIn && !app.isHighestPlan)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _UpgradePlanBlock(
                onTap: () {
                  Navigator.of(context).push(MaterialPageRoute(
                    builder: (context) => const ProScreen(),
                  ));
                },
              ),
            ),

          const SizedBox(height: 16),

          // New Chat Block
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: _NewChatBlock(onTap: onNewChat),
          ),

          const SizedBox(height: 16),

          // Chat History Title
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Chat history',
                  style: TextStyle(
                    color: Color(0xFFD0D0D0),
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                GestureDetector(
                  onTap: () {},
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1A1A1A),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: const [
                        Icon(Icons.search_rounded, color: Color(0xFF888888), size: 12),
                        SizedBox(width: 4),
                        Text('Search', style: TextStyle(color: Color(0xFF888888), fontSize: 12)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Divider(color: Color(0xFF2A2A2A), height: 24),
          ),

          // Chat History List
          Expanded(
            child: !app.isLoggedIn 
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.lock_person_rounded, color: Color(0xFF666666), size: 40),
                        const SizedBox(height: 12),
                        Text(
                          app.t('Login to view history'),
                          style: const TextStyle(color: Color(0xFF666666), fontSize: 14, fontWeight: FontWeight.w500),
                        ),
                        const SizedBox(height: 12),
                        TextButton(
                          onPressed: () => onNavigate?.call('/login'),
                          style: TextButton.styleFrom(
                            foregroundColor: const Color(0xFF3B82F6),
                          ),
                          child: Text(app.t('Sign In')),
                        ),
                      ],
                    ),
                  )
                : app.chatSessions.isEmpty
                    ? Center(
                        child: Text(
                          app.t('No chat history'),
                          style: const TextStyle(
                            color: Color(0xFF666666),
                            fontSize: 14,
                          ),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.only(bottom: 20),
                        itemCount: app.chatSessions.length,
                        itemBuilder: (context, index) {
                          final session = app.chatSessions[index];
                          final prevSession = index > 0 ? app.chatSessions[index - 1] : null;
                          
                          String getDateGroup(String? dateStr) {
                             if (dateStr == null) return '';
                             try {
                               final date = DateTime.parse(dateStr).toLocal();
                               final now = DateTime.now();
                               final today = DateTime(now.year, now.month, now.day);
                               final yesterday = today.subtract(const Duration(days: 1));
                               final target = DateTime(date.year, date.month, date.day);
                               if (target == today) return app.t('Today');
                               if (target == yesterday) return app.t('Yesterday');
                               return '${target.day.toString().padLeft(2, '0')}/${target.month.toString().padLeft(2, '0')}/${target.year}';
                             } catch(e) {
                               return '';
                             }
                          }
                          
                          final currentGroup = getDateGroup(session['updated_at'] ?? session['created_at']);
                          final prevGroup = prevSession != null ? getDateGroup(prevSession['updated_at'] ?? prevSession['created_at']) : '';
                          final bool showHeader = currentGroup != prevGroup && currentGroup.isNotEmpty;

                          final item = _ChatHistoryItem(
                            session: session,
                            onTap: () {
                              onNavigate?.call('/chat?session_id=${session['id']}');
                              if (MediaQuery.of(context).size.width <= 768) {
                                onClose();
                              }
                            },
                            onDelete: () {
                              app.deleteChatSession(session['id'].toString());
                            },
                          );

                          if (!showHeader) return item;

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(left: 24, right: 24, top: 16, bottom: 8),
                                child: Text(
                                  currentGroup.toUpperCase(),
                                  style: const TextStyle(
                                    color: Color(0xFF666666),
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 1.2,
                                  ),
                                ),
                              ),
                              item,
                            ],
                          );
                        },
                      ),
          ),

          // Boundary for chat history
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Divider(color: Color(0xFF2A2A2A), height: 24),
          ),

          // ─── Rewards / Bottom Banner ───
          Container(
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.amber.withOpacity(0.15), Colors.orange.withOpacity(0.05)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.amber.withOpacity(0.3), width: 1),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.amber.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.stars_rounded, color: Colors.amber, size: 24),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        app.t('Daily Rewards'),
                        style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        app.t('Claim free AI credits'),
                        style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 11),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  final Map<String, dynamic>? user;
  final VoidCallback onLogin;
  final VoidCallback onSettings;

  const _ProfileHeader({
    this.user,
    required this.onLogin,
    required this.onSettings,
  });

  @override
  Widget build(BuildContext context) {
    if (user == null) {
      return GestureDetector(
        onTap: onLogin,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xFF1A1A1A),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: const BoxDecoration(
                  color: Color(0xFF2D2D2D),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.person_outline, color: Colors.white, size: 18),
              ),
              const SizedBox(width: 10),
              const Text(
                'Sign In',
                style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w500),
              ),
              const Spacer(),
              const Icon(Icons.chevron_right_rounded, color: Color(0xFF888888), size: 18),
            ],
          ),
        ),
      );
    }

    return GestureDetector(
      onTap: onSettings,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xFF1A1A1A),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: const Color(0xFF3B82F6),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Center(
                child: Text(
                  user!['name'][0].toUpperCase(),
                  style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    user!['name'],
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 4),
                  Builder(
                    builder: (context) {
                      final isSubscribed = user!['is_subscribed'] == true;
                      final currentPlan = user!['current_plan'] as Map<String, dynamic>?;
                      final planName = currentPlan?['name'] ?? 'Free Plan';
                      
                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: isSubscribed 
                              ? const Color(0xFF3B82F6).withOpacity(0.15) 
                              : Colors.white.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(
                            color: isSubscribed 
                                ? const Color(0xFF3B82F6).withOpacity(0.3) 
                                : Colors.white.withOpacity(0.2),
                          ),
                        ),
                        child: Text(
                          planName,
                          style: TextStyle(
                            color: isSubscribed ? const Color(0xFF60A5FA) : Colors.white70, 
                            fontSize: 10, 
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      );
                    }
                  ),
                ],
              ),
            ),
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.03),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white.withOpacity(0.08)),
              ),
              child: const Center(
                child: Icon(Icons.settings_outlined, color: Color(0xFFA0A0A0), size: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _UpgradePlanBlock extends StatelessWidget {
  final VoidCallback onTap;

  const _UpgradePlanBlock({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFF161B2E),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: const [
            Icon(Icons.music_note_rounded, color: Color(0xFF60A5FA), size: 16),
            SizedBox(width: 10),
            Text(
              'Upgrade Plan',
              style: TextStyle(
                color: Color(0xFF60A5FA),
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            Spacer(),
            Icon(Icons.chevron_right_rounded, color: Color(0xFF60A5FA), size: 16),
          ],
        ),
      ),
    );
  }
}

class _NewChatBlock extends StatelessWidget {
  final VoidCallback onTap;

  const _NewChatBlock({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFF1A1A1A),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: const [
            Icon(Icons.add, color: Color(0xFFD0D0D0), size: 18),
            SizedBox(width: 10),
            Text(
              'New Chat',
              style: TextStyle(color: Color(0xFFD0D0D0), fontSize: 14, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChatHistoryItem extends StatefulWidget {
  final Map<String, dynamic> session;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _ChatHistoryItem({
    super.key,
    required this.session,
    required this.onTap,
    required this.onDelete,
  });

  @override
  State<_ChatHistoryItem> createState() => _ChatHistoryItemState();
}

class _ChatHistoryItemState extends State<_ChatHistoryItem> {
  bool _isHovering = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovering = true),
      onExit: (_) => setState(() => _isHovering = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: _isHovering ? const Color(0xFF1E1E1E) : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              const Icon(Icons.chat_bubble_outline_rounded, color: Color(0xFF888888), size: 16),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  widget.session['title'] ?? 'New Chat',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFFD0D0D0),
                    fontSize: 14,
                  ),
                ),
              ),
              if (_isHovering)
                GestureDetector(
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        backgroundColor: const Color(0xFF1E1E1E),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        title: const Text('Delete Chat', style: TextStyle(color: Colors.white, fontFamily: 'Outfit')),
                        content: const Text('Are you sure you want to delete this chat?', style: TextStyle(color: Color(0xFFD0D0D0), fontFamily: 'Outfit')),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx),
                            child: const Text('Cancel', style: TextStyle(color: Color(0xFF888888), fontFamily: 'Outfit')),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.pop(ctx);
                              widget.onDelete();
                            },
                            child: const Text('Delete', style: TextStyle(color: Color(0xFFEF4444), fontFamily: 'Outfit')),
                          ),
                        ],
                      ),
                    );
                  },
                  child: const Icon(Icons.delete_outline_rounded, color: Color(0xFFEF4444), size: 16),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../core/i18n/app_state.dart';
import '../../core/theme/app_colors.dart';
import '../../widgets/layout/app_layout.dart';
import '../../screens/pro/pro_screen.dart';
import '../../core/services/chat_service.dart';
import '../../widgets/tayai_avatar.dart';
import 'package:flutter_tts/flutter_tts.dart';

class ChatScreen extends StatefulWidget {
  final String? initialQuery;
  final String agent;
  final String? sessionId;

  const ChatScreen({
    super.key,
    this.initialQuery,
    this.agent = 'general',
    this.sessionId,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final List<ChatMessage> _messages = [];
  final _inputCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  bool _isTyping = false;
  String? _sessionId;

  @override
  void initState() {
    super.initState();
    if (widget.sessionId != null) {
      _sessionId = widget.sessionId;
      _loadHistory();
    } else if (widget.initialQuery?.isNotEmpty == true) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _sendInitial(widget.initialQuery!);
      });
    }
  }

  Future<void> _speakText(String text) async {
    if (context.read<AppState>().isVoiceMuted) return;

    // Remove markdown characters like #, *, `, _, [, ]
    String cleanText = text.replaceAll(RegExp(r'[#*`_\[\]]'), '').trim();

    // If text is extremely long, Android TTS might fail or cut off (4000 char limit).
    // So we split it into smaller chunks and speak them sequentially.
    final maxLength = 3000;
    List<String> chunks = [];
    int start = 0;
    
    while (start < cleanText.length) {
      int end = start + maxLength;
      if (end >= cleanText.length) {
        chunks.add(cleanText.substring(start));
        break;
      }
      // Try to break at a sentence or word boundary
      int lastBoundary = cleanText.lastIndexOf(RegExp(r'[.\n]'), end);
      if (lastBoundary <= start) {
        lastBoundary = cleanText.lastIndexOf(' ', end);
      }
      if (lastBoundary <= start) {
        lastBoundary = end;
      }
      chunks.add(cleanText.substring(start, lastBoundary));
      start = lastBoundary + 1;
    }

    final appState = context.read<AppState>();
    for (var chunk in chunks) {
      if (!mounted || appState.isVoiceMuted) {
        await appState.tts.stop();
        break;
      }
      await appState.tts.speak(chunk.trim());
    }
  }

  Future<void> _loadHistory() async {
    setState(() => _isTyping = true);
    final history = await ChatService.getMessages(_sessionId!);
    if (mounted) {
      setState(() {
        _messages.addAll(history);
        _isTyping = false;
      });
      _scrollToBottom();
    }
  }

  @override
  void dispose() {
    _inputCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _checkAuthAndExecute(VoidCallback action) {
    final app = context.read<AppState>();
    if (!app.isLoggedIn) {
      app.setActiveTab('login');
    } else {
      action();
    }
  }

  Future<void> _sendInitial(String query) async {
    _checkAuthAndExecute(() async {
      final initMsg = ChatMessage(id: 'init', role: 'user', content: query);
      setState(() {
        _messages.add(initMsg);
        _isTyping = true;
      });

      if (_sessionId == null) {
        _sessionId = await ChatService.createSession(agent: widget.agent, title: query);
        if (_sessionId != null && mounted) {
          context.read<AppState>().fetchChatSessions();
        }
      }
      if (_sessionId == null) return;

      final response = await ChatService.sendMessage(
        content: query,
        sessionId: _sessionId!,
      );
      if (mounted) {
        setState(() {
          _messages.add(response);
          _isTyping = false;
        });
        _scrollToBottom();
        _speakText(response.content);
      }
    });
  }

  Future<void> _handleSend() async {
    final text = _inputCtrl.text.trim();
    if (text.isEmpty || _isTyping) return;

    _checkAuthAndExecute(() async {
      final userMsg = ChatMessage(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        role: 'user',
        content: text,
      );

      setState(() {
        _messages.add(userMsg);
        _inputCtrl.clear();
        _isTyping = true;
      });
      _scrollToBottom();

      if (_sessionId == null) {
        _sessionId = await ChatService.createSession(agent: widget.agent, title: text);
        if (_sessionId != null && mounted) {
          context.read<AppState>().fetchChatSessions();
        }
      }

      if (_sessionId == null) {
        setState(() => _isTyping = false);
        return;
      }

      try {
        final response = await ChatService.sendMessage(
          content: text,
          sessionId: _sessionId!,
        );
        if (mounted) {
          setState(() {
            _messages.add(response);
            _isTyping = false;
          });
          _scrollToBottom();
          _speakText(response.content);
        }
      } catch (e) {
        if (mounted) {
          setState(() => _isTyping = false);
        }
      }
    });
  }
  void _showAddFilesModal() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1E1E1E),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Add Attachment', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600)),
              const SizedBox(height: 16),
              ListTile(
                leading: const Icon(Icons.insert_drive_file_outlined, color: Color(0xFFD0D0D0)),
                title: const Text('Upload Document', style: TextStyle(color: Colors.white)),
                onTap: () => Navigator.pop(context),
              ),
              ListTile(
                leading: const Icon(Icons.image_outlined, color: Color(0xFFD0D0D0)),
                title: const Text('Upload Image', style: TextStyle(color: Colors.white)),
                onTap: () => Navigator.pop(context),
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt_outlined, color: Color(0xFFD0D0D0)),
                title: const Text('Take Photo', style: TextStyle(color: Colors.white)),
                onTap: () => Navigator.pop(context),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasMessages = _messages.isNotEmpty;

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0C0D14), Color(0xFF000000)],
        ),
      ),
      child: Column(
        children: [
          Expanded(
            child: hasMessages
                ? ListView.builder(
                    controller: _scrollCtrl,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
                    itemCount: _messages.length + (_isTyping ? 1 : 0),
                    itemBuilder: (ctx, i) {
                      if (_isTyping && i == _messages.length) {
                         return const _TypingIndicator();
                      }
                      return _MessageBubble(
                        message: _messages[i],
                        onCopy: () => Clipboard.setData(ClipboardData(text: _messages[i].content)),
                      );
                    },
                  )
                : _buildEmptyState(context.watch<AppState>()),
          ),
          _buildInputArea(),
        ],
      ),
    );
  }

  Widget _buildEmptyState(AppState app) {
    final userName = app.isLoggedIn && app.user != null ? app.user!['name'] : null;
    final greetingText = userName != null ? "Hi $userName, let's build something" : "Hi, let's build something";

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // AI Avatar
          const TayAIAvatar(size: 56, isAnimated: true),
          const SizedBox(height: 32),
          
          Text(
            greetingText,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.w600,
              fontFamily: 'Outfit',
            ),
          ),
          const SizedBox(height: 24),
          
          if (app.isLoggedIn && !app.isHighestPlan) ...[
            Wrap(
              children: [
                _SuggestionChip(
                  text: 'Upgrade Plan',
                  icon: Icons.music_note_rounded,
                  isBlue: true,
                  onTap: () {
                    Navigator.of(context).push(MaterialPageRoute(
                      builder: (context) => const ProScreen(),
                    ));
                  },
                ),
              ],
            ),
            const SizedBox(height: 12),
          ],
          
          // Suggestions
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _SuggestionChip(
                text: 'Pick Your Champion, Get TayAI Benefits!',
                icon: Icons.stars_rounded,
                isGreen: true,
                onTap: () => _sendInitial('Pick Your Champion, Get TayAI Benefits!'),
              ),
              if (app.isLoggedIn)
                _SuggestionChip(
                  text: 'What You Can Actually Build with TayAI',
                  onTap: () => _sendInitial('What You Can Actually Build with TayAI'),
                )
              else ...[
                _SuggestionChip(
                  text: 'Create a 3D interactive world with unique effects...',
                  onTap: () => _sendInitial('Create a 3D interactive world with unique effects'),
                ),
                _SuggestionChip(
                  text: 'What powers TayAI K2.6?',
                  onTap: () => _sendInitial('What powers TayAI K2.6?'),
                ),
              ]
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInputArea() {
    return Container(
      color: Colors.transparent,
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).padding.bottom,
        top: 8,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Tools Carousel Row
          _ToolsCarousel(onTapAuth: (action) => _checkAuthAndExecute(action)),
          const SizedBox(height: 12),
          
          // Input Box
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFF151515),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: const Color(0xFF1E1E1E)),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(bottom: 2),
                    child: GestureDetector(
                      onTap: () => _checkAuthAndExecute(() => _showAddFilesModal()),
                      child: const Icon(Icons.add_circle_outline_rounded, color: Color(0xFF888888), size: 24),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 150),
                      child: TextField(
                        controller: _inputCtrl,
                        style: const TextStyle(color: Colors.white, fontSize: 16),
                        onTap: () => _checkAuthAndExecute((){}),
                        maxLines: null,
                        keyboardType: TextInputType.multiline,
                        decoration: const InputDecoration(
                          hintText: 'Ask anything...',
                          hintStyle: TextStyle(color: Color(0xFF666666)),
                          border: InputBorder.none,
                          isCollapsed: true,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 2),
                    child: ValueListenableBuilder<TextEditingValue>(
                      valueListenable: _inputCtrl,
                      builder: (context, value, child) {
                        if (_isTyping) {
                          return GestureDetector(
                            onTap: () {
                              // TODO: Add cancel logic if needed
                            },
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: const Color(0xFF2D2D2D),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.stop_rounded,
                                color: const Color(0xFFEF4444),
                                size: 20,
                              ),
                            ),
                          );
                        }

                        final hasText = value.text.trim().isNotEmpty;
                        return GestureDetector(
                          onTap: () {
                            if (hasText) {
                              _checkAuthAndExecute(() {
                                 _handleSend();
                              });
                            }
                          },
                          child: Icon(
                            Icons.arrow_upward_rounded,
                            color: hasText ? const Color(0xFF60A5FA) : const Color(0xFF555555),
                            size: 24,
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}

class _SuggestionChip extends StatelessWidget {
  final String text;
  final IconData? icon;
  final bool isGreen;
  final bool isBlue;
  final VoidCallback onTap;

  const _SuggestionChip({required this.text, this.icon, this.isGreen = false, this.isBlue = false, required this.onTap});

  @override
  Widget build(BuildContext context) {
    Color bgColor = const Color(0xFF161616);
    Color borderColor = const Color(0xFF2D2D2D);
    Color textColor = const Color(0xFFD0D0D0);
    Color iconColor = const Color(0xFF888888);

    if (isGreen) {
      bgColor = const Color(0xFF0F291E);
      borderColor = const Color(0xFF22543D);
      textColor = const Color(0xFF4ADE80);
      iconColor = const Color(0xFF4ADE80);
    } else if (isBlue) {
      bgColor = const Color(0xFF0F172A);
      borderColor = const Color(0xFF1E3A8A);
      textColor = const Color(0xFF60A5FA);
      iconColor = const Color(0xFF60A5FA);
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: bgColor,
          border: Border.all(color: borderColor),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, color: iconColor, size: 16),
              const SizedBox(width: 8),
            ],
            Flexible(
              child: Text(
                text,
                style: TextStyle(
                  color: textColor,
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ToolButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ToolButton({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xFF121212),
          border: Border.all(color: const Color(0xFF1E1E1E)),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Icon(icon, color: const Color(0xFF999999), size: 14),
            const SizedBox(width: 6),
            Text(label, style: const TextStyle(color: Color(0xFFB0B0B0), fontSize: 13, fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  final ChatMessage message;
  final VoidCallback onCopy;
  const _MessageBubble({required this.message, required this.onCopy});

  @override
  Widget build(BuildContext context) {
    final isUser = message.role == 'user';
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: [
          if (!isUser) ...[
            const TayAIAvatar(size: 28, isAnimated: true),
            const SizedBox(width: 12),
          ],
          Flexible(
            child: Container(
              padding: isUser ? const EdgeInsets.symmetric(horizontal: 16, vertical: 10) : const EdgeInsets.only(top: 4, left: 4),
              decoration: isUser
                  ? const BoxDecoration(
                      color: Color(0xFF2D2D2D),
                      borderRadius: BorderRadius.only(topLeft: Radius.circular(20), topRight: Radius.circular(4), bottomLeft: Radius.circular(20), bottomRight: Radius.circular(20)),
                    )
                  : null,
              child: _ParsedMessage(
                text: message.content,
                isUser: isUser,
              ),
            ),
          ),
          if (isUser) ...[
            const SizedBox(width: 12),
            Builder(
              builder: (context) {
                final app = context.watch<AppState>();
                final avatarUrl = app.user?['avatar'];
                return Container(
                  width: 28, height: 28,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFF333333),
                    image: avatarUrl != null
                        ? DecorationImage(
                            image: NetworkImage(avatarUrl),
                            fit: BoxFit.cover,
                          )
                        : null,
                  ),
                  child: avatarUrl == null
                      ? const Icon(Icons.person, color: Colors.white, size: 16)
                      : null,
                );
              }
            ),
          ],
        ],
      ),
    );
  }
}

class _ParsedMessage extends StatelessWidget {
  final String text;
  final bool isUser;

  const _ParsedMessage({required this.text, required this.isUser});

  @override
  Widget build(BuildContext context) {
    if (isUser) {
      return SelectableText(
        text,
        style: const TextStyle(color: Color(0xFFEAEAEA), fontSize: 15, height: 1.6),
      );
    }

    final parts = text.split('```');
    if (parts.length == 1) {
      return SelectableText(
        text,
        style: const TextStyle(color: Color(0xFFE0E0E6), fontSize: 15, height: 1.6),
      );
    }

    final children = <Widget>[];
    for (int i = 0; i < parts.length; i++) {
      if (i % 2 == 0) {
        // Text part
        if (parts[i].trim().isNotEmpty) {
          children.add(
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: SelectableText(
                parts[i].trim(),
                style: const TextStyle(color: Color(0xFFE0E0E6), fontSize: 15, height: 1.6),
              ),
            ),
          );
        }
      } else {
        // Code part
        final codePart = parts[i];
        final firstLineBreak = codePart.indexOf('\n');
        String lang = 'CODE';
        String code = codePart;

        if (firstLineBreak != -1) {
          final firstLine = codePart.substring(0, firstLineBreak).trim();
          if (firstLine.isNotEmpty && !firstLine.contains(' ')) {
            lang = firstLine;
            code = codePart.substring(firstLineBreak + 1);
          }
        }

        // remove trailing newline
        if (code.endsWith('\n')) code = code.substring(0, code.length - 1);

        children.add(_CodeBlock(language: lang, code: code));
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: children,
    );
  }
}

class _CodeBlock extends StatelessWidget {
  final String language;
  final String code;

  const _CodeBlock({required this.language, required this.code});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF0D0D12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF2A2A35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: const BoxDecoration(
              color: Color(0xFF1E1E28),
              borderRadius: BorderRadius.only(topLeft: Radius.circular(11), topRight: Radius.circular(11)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  language.toUpperCase(),
                  style: const TextStyle(color: Color(0xFF9999A1), fontSize: 12, fontWeight: FontWeight.w600, fontFamily: 'Outfit'),
                ),
                Row(
                  children: [
                    InkWell(
                      onTap: () {
                        Clipboard.setData(ClipboardData(text: code));
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Code copied!'), backgroundColor: Color(0xFF3B82F6)));
                      },
                      child: Row(
                        children: const [
                          Icon(Icons.copy_rounded, size: 14, color: Color(0xFF9999A1)),
                          SizedBox(width: 4),
                          Text('Copy', style: TextStyle(color: Color(0xFF9999A1), fontSize: 12)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    InkWell(
                      onTap: () {
                        // Dummy download functionality for now
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Downloading code...'), backgroundColor: Color(0xFF3B82F6)));
                      },
                      child: Row(
                        children: const [
                          Icon(Icons.download_rounded, size: 14, color: Color(0xFF9999A1)),
                          SizedBox(width: 4),
                          Text('Download', style: TextStyle(color: Color(0xFF9999A1), fontSize: 12)),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Code Content
          Container(
            padding: const EdgeInsets.all(16),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SelectableText(
                code,
                style: const TextStyle(
                  color: Color(0xFFE2E8F0),
                  fontFamily: 'Consolas',
                  fontSize: 13,
                  height: 1.6,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TypingIndicator extends StatelessWidget {
  const _TypingIndicator();
  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.only(bottom: 24),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 28, height: 28,
            child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF60A5FA)),
          ),
          SizedBox(width: 12),
          Text('TayAI is typing...', style: TextStyle(color: Color(0xFF888888), fontSize: 13)),
        ],
      ),
    );
  }
}

class _ToolsCarousel extends StatefulWidget {
  final void Function(VoidCallback) onTapAuth;
  const _ToolsCarousel({required this.onTapAuth});

  @override
  _ToolsCarouselState createState() => _ToolsCarouselState();
}

class _ToolsCarouselState extends State<_ToolsCarousel> {
  final ScrollController _scrollCtrl = ScrollController();
  bool _canScrollLeft = false;
  bool _canScrollRight = true;

  @override
  void initState() {
    super.initState();
    _scrollCtrl.addListener(_updateScrollButtons);
    WidgetsBinding.instance.addPostFrameCallback((_) => _updateScrollButtons());
  }

  void _updateScrollButtons() {
    if (!_scrollCtrl.hasClients) return;
    setState(() {
      _canScrollLeft = _scrollCtrl.position.pixels > 0;
      _canScrollRight = _scrollCtrl.position.pixels < _scrollCtrl.position.maxScrollExtent;
    });
  }

  void _scrollBy(double dx) {
    if (!_scrollCtrl.hasClients) return;
    _scrollCtrl.animateTo(
      (_scrollCtrl.position.pixels + dx).clamp(0.0, _scrollCtrl.position.maxScrollExtent),
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        ScrollConfiguration(
          behavior: ScrollConfiguration.of(context).copyWith(
            dragDevices: {
              PointerDeviceKind.touch,
              PointerDeviceKind.mouse,
            },
          ),
          child: SingleChildScrollView(
            controller: _scrollCtrl,
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            physics: const BouncingScrollPhysics(),
            child: Row(
              children: [
                _ToolButton(icon: Icons.smart_toy_outlined, label: 'Agent', onTap: () => widget.onTapAuth((){})),
                const SizedBox(width: 8),
                _ToolButton(icon: Icons.slideshow_rounded, label: 'Slides', onTap: () => widget.onTapAuth((){})),
                const SizedBox(width: 8),
                _ToolButton(icon: Icons.cloud_outlined, label: 'TayAI Claw', onTap: () => widget.onTapAuth((){})),
                const SizedBox(width: 8),
                _ToolButton(icon: Icons.groups_outlined, label: 'Agent Swarm', onTap: () => widget.onTapAuth((){})),
                const SizedBox(width: 8),
                _ToolButton(icon: Icons.code_rounded, label: 'Dev Tools', onTap: () => widget.onTapAuth((){})),
                const SizedBox(width: 8),
                _ToolButton(icon: Icons.data_object_rounded, label: 'API Builder', onTap: () => widget.onTapAuth((){})),
              ],
            ),
          ),
        ),
        if (_canScrollLeft)
          Positioned(
            left: 0,
            child: _buildArrow(Icons.chevron_left_rounded, () => _scrollBy(-200)),
          ),
        if (_canScrollRight)
          Positioned(
            right: 0,
            child: _buildArrow(Icons.chevron_right_rounded, () => _scrollBy(200)),
          ),
      ],
    );
  }

  Widget _buildArrow(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 28,
        height: 28,
        margin: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: const Color(0xFF161616).withOpacity(0.8),
          border: Border.all(color: Colors.white.withOpacity(0.1)),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.5), blurRadius: 4)],
        ),
        child: Icon(icon, color: Colors.white, size: 18),
      ),
    );
  }
}

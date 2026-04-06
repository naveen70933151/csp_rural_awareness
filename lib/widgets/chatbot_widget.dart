/// Chatbot Widget - Floating Chatbot UI for Government Portal Awareness
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/chatbot_service.dart';
import '../services/enhanced_language_service.dart';
import '../models/chatbot_models.dart';
import '../utils/app_colors.dart';

/// Wrapper widget to add chatbot FAB to any screen
/// Only shows on authenticated screens, not splash/login
class GlobalChatbotWrapper extends StatelessWidget {
  final Widget child;
  final bool showChatbot;

  const GlobalChatbotWrapper({
    super.key,
    required this.child,
    this.showChatbot = true,
  });

  @override
  Widget build(BuildContext context) {
    if (!showChatbot) return child;

    return Stack(
      children: [
        child,
        const Positioned(
          right: 16,
          bottom: 16,
          child: FloatingChatbotButton(),
        ),
      ],
    );
  }
}

/// Floating Chatbot Button Widget with shake animation
class FloatingChatbotButton extends StatefulWidget {
  const FloatingChatbotButton({super.key});

  @override
  State<FloatingChatbotButton> createState() => _FloatingChatbotButtonState();
}

class _FloatingChatbotButtonState extends State<FloatingChatbotButton>
    with TickerProviderStateMixin {
  late AnimationController _scaleController;
  late Animation<double> _scaleAnimation;
  late AnimationController _shakeController;
  late Animation<double> _shakeAnimation;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  bool _showBadge = true;

  @override
  void initState() {
    super.initState();

    // Scale animation for tap
    _scaleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.9).animate(
      CurvedAnimation(parent: _scaleController, curve: Curves.easeInOut),
    );

    // Shake animation - periodic attention grab
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _shakeAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 8.0), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 8.0, end: -8.0), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -8.0, end: 6.0), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 6.0, end: -4.0), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -4.0, end: 2.0), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 2.0, end: 0.0), weight: 1),
    ]).animate(CurvedAnimation(
      parent: _shakeController,
      curve: Curves.easeInOut,
    ));

    // Pulse glow animation
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 0.3, end: 0.7).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    // Initialize chatbot service
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ChatbotService.instance.initialize();
    });

    // Periodic shake every 8 seconds
    _startPeriodicShake();
  }

  void _startPeriodicShake() {
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted && _showBadge) {
        _shakeController.forward(from: 0);
      }
    });
    Future.delayed(const Duration(seconds: 8), () {
      if (mounted) _triggerShake();
    });
  }

  void _triggerShake() {
    if (!mounted) return;
    _shakeController.forward(from: 0);
    Future.delayed(const Duration(seconds: 12), () {
      if (mounted) _triggerShake();
    });
  }

  @override
  void dispose() {
    _scaleController.dispose();
    _shakeController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  void _openChatbot() {
    setState(() {
      _showBadge = false;
    });

    final screenWidth = MediaQuery.of(context).size.width;
    final isWide = screenWidth > 600;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      constraints: isWide
          ? BoxConstraints(
              maxWidth: 500,
              minWidth: 400,
            )
          : null,
      builder: (context) => const ChatbotSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation:
          Listenable.merge([_shakeAnimation, _scaleAnimation, _pulseAnimation]),
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(_shakeAnimation.value, 0),
          child: Transform.scale(
            scale: _scaleAnimation.value,
            child: child,
          ),
        );
      },
      child: GestureDetector(
        onTapDown: (_) => _scaleController.forward(),
        onTapUp: (_) {
          _scaleController.reverse();
          _openChatbot();
        },
        onTapCancel: () => _scaleController.reverse(),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // Pulse glow ring
            AnimatedBuilder(
              animation: _pulseAnimation,
              builder: (context, _) {
                return Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.primaryGreen
                          .withValues(alpha: _pulseAnimation.value * 0.3),
                      width: 2,
                    ),
                  ),
                );
              },
            ),
            // Main button
            Positioned(
              left: 2,
              top: 2,
              child: Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFF2E7D32),
                      Color(0xFF43A047),
                      Color(0xFF66BB6A)
                    ],
                  ),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryGreen.withValues(alpha: 0.45),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                      spreadRadius: 1,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.support_agent_rounded,
                  color: Colors.white,
                  size: 30,
                ),
              ),
            ),
            // Notification badge
            if (_showBadge)
              Positioned(
                right: -2,
                top: -2,
                child: Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFE53935), Color(0xFFFF5252)],
                    ),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.red.withValues(alpha: 0.4),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Center(
                    child:
                        Icon(Icons.chat_rounded, size: 10, color: Colors.white),
                  ),
                ),
              ),
            // "Ask me" tooltip
            if (_showBadge)
              Positioned(
                right: 68,
                top: 12,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.1),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Ask me!',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primaryGreen,
                        ),
                      ),
                      const SizedBox(width: 2),
                      const Text('💬', style: TextStyle(fontSize: 10)),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Chatbot Bottom Sheet
class ChatbotSheet extends StatefulWidget {
  const ChatbotSheet({super.key});

  @override
  State<ChatbotSheet> createState() => _ChatbotSheetState();
}

class _ChatbotSheetState extends State<ChatbotSheet> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isTyping = false;

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _sendMessage(String message) async {
    if (message.trim().isEmpty) return;

    _messageController.clear();
    setState(() {
      _isTyping = true;
    });
    _scrollToBottom();

    await ChatbotService.instance.processMessage(message);

    setState(() {
      _isTyping = false;
    });
    _scrollToBottom();
  }

  void _handleSuggestion(ChatSuggestion suggestion) {
    _sendMessage(suggestion.text);
  }

  void _handleAction(ChatAction action) {
    switch (action.actionType) {
      case 'navigate':
        Navigator.pop(context);
        // Navigate to the appropriate screen based on action value
        _navigateToScreen(action.actionValue);
        break;
      case 'call':
        // Handle phone call
        _makePhoneCall(action.actionValue);
        break;
      case 'link':
        // Handle external link
        _openExternalLink(action.actionValue);
        break;
      default:
        break;
    }
  }

  void _navigateToScreen(String screenId) {
    // This will be handled by the parent screen
    // For now, just close the chatbot
  }

  void _makePhoneCall(String phoneNumber) {
    // Implement phone call functionality
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Calling $phoneNumber...')),
    );
  }

  void _openExternalLink(String url) {
    // Implement external link opening
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Opening $url...')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final languageService = Provider.of<LanguageService>(context);
    final isEnglish = languageService.currentLanguageCode == 'en';

    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              // Handle bar
              Container(
                margin: const EdgeInsets.symmetric(vertical: 10),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),

              // Header
              _buildHeader(isEnglish),

              // Chat messages
              Expanded(
                child: ListenableBuilder(
                  listenable: ChatbotService.instance,
                  builder: (context, _) {
                    final session = ChatbotService.instance.currentSession;
                    final messages = session?.messages ?? [];

                    return ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      itemCount: messages.length + (_isTyping ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index == messages.length && _isTyping) {
                          return _buildTypingIndicator();
                        }
                        return _buildMessageBubble(messages[index], isEnglish);
                      },
                    );
                  },
                ),
              ),

              // Input area
              _buildInputArea(isEnglish),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader(bool isEnglish) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.primaryGreen,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.support_agent,
              color: Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isEnglish ? 'Portal Assistant' : 'పోర్టల్ సహాయకుడు',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  isEnglish
                      ? 'Ask me about government portals'
                      : 'ప్రభుత్వ పోర్టల్స్ గురించి అడగండి',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: () {
              ChatbotService.instance.clearChat();
            },
            tooltip: isEnglish ? 'New conversation' : 'కొత్త సంభాషణ',
          ),
          IconButton(
            icon: const Icon(Icons.close, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessage message, bool isEnglish) {
    final content = isEnglish
        ? message.content
        : (message.contentTelugu.isNotEmpty
            ? message.contentTelugu
            : message.content);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment:
            message.isBot ? CrossAxisAlignment.start : CrossAxisAlignment.end,
        children: [
          // Message bubble
          Container(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width * 0.8,
            ),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: message.isBot ? Colors.grey[100] : AppColors.primaryGreen,
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(16),
                topRight: const Radius.circular(16),
                bottomLeft: Radius.circular(message.isBot ? 4 : 16),
                bottomRight: Radius.circular(message.isBot ? 16 : 4),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Message content with markdown-like formatting
                _buildFormattedText(
                  content,
                  message.isBot ? Colors.black87 : Colors.white,
                ),

                // Disclaimer
                if (message.hasDisclaimer && message.disclaimerText != null)
                  Container(
                    margin: const EdgeInsets.only(top: 8),
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.orange.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.orange.withOpacity(0.3)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.info_outline,
                            color: Colors.orange, size: 16),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            message.disclaimerText!,
                            style: const TextStyle(
                              color: Colors.orange,
                              fontSize: 11,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),

          // Actions
          if (message.actions != null && message.actions!.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: message.actions!.map((action) {
                  return ElevatedButton.icon(
                    onPressed: () => _handleAction(action),
                    icon: Icon(_getIconForAction(action.icon), size: 16),
                    label: Text(
                      isEnglish
                          ? action.label
                          : (action.labelTelugu.isNotEmpty
                              ? action.labelTelugu
                              : action.label),
                      style: const TextStyle(fontSize: 12),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryGreen,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),

          // Suggestions
          if (message.suggestions != null && message.suggestions!.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: message.suggestions!.map((suggestion) {
                  return OutlinedButton(
                    onPressed: () => _handleSuggestion(suggestion),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primaryGreen,
                      side: const BorderSide(color: AppColors.primaryGreen),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    child: Text(
                      isEnglish
                          ? suggestion.text
                          : (suggestion.textTelugu.isNotEmpty
                              ? suggestion.textTelugu
                              : suggestion.text),
                      style: const TextStyle(fontSize: 12),
                    ),
                  );
                }).toList(),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildFormattedText(String text, Color color) {
    // Simple markdown-like formatting
    final lines = text.split('\n');
    final widgets = <Widget>[];

    for (final line in lines) {
      if (line.startsWith('**') && line.endsWith('**')) {
        // Bold header
        widgets.add(Text(
          line.replaceAll('**', ''),
          style: TextStyle(
            color: color,
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ));
      } else if (line.startsWith('• ') || line.startsWith('- ')) {
        // Bullet point
        widgets.add(Padding(
          padding: const EdgeInsets.only(left: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('• ', style: TextStyle(color: color)),
              Expanded(
                child: Text(
                  line.substring(2),
                  style: TextStyle(color: color, fontSize: 13),
                ),
              ),
            ],
          ),
        ));
      } else if (line.contains('✓') ||
          line.contains('✗') ||
          line.contains('✅') ||
          line.contains('❌')) {
        // Checklist item
        widgets.add(Text(
          line,
          style: TextStyle(color: color, fontSize: 13),
        ));
      } else if (line.startsWith('#')) {
        // Heading
        widgets.add(Text(
          line.replaceAll('#', '').trim(),
          style: TextStyle(
            color: color,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ));
      } else {
        // Regular text
        widgets.add(Text(
          line,
          style: TextStyle(color: color, fontSize: 13),
        ));
      }

      if (line.isEmpty) {
        widgets.add(const SizedBox(height: 8));
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: widgets,
    );
  }

  Widget _buildTypingIndicator() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildDot(0),
                const SizedBox(width: 4),
                _buildDot(1),
                const SizedBox(width: 4),
                _buildDot(2),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDot(int index) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 600 + (index * 200)),
      builder: (context, value, child) {
        return Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: Colors.grey[400],
            shape: BoxShape.circle,
          ),
        );
      },
    );
  }

  Widget _buildInputArea(bool isEnglish) {
    return Container(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 12,
        bottom: MediaQuery.of(context).viewInsets.bottom + 12,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _messageController,
              decoration: InputDecoration(
                hintText: isEnglish
                    ? 'Type your question...'
                    : 'మీ ప్రశ్న టైప్ చేయండి...',
                hintStyle: TextStyle(color: Colors.grey[400]),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide(color: Colors.grey[300]!),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide(color: Colors.grey[300]!),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: const BorderSide(color: AppColors.primaryGreen),
                ),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
              textInputAction: TextInputAction.send,
              onSubmitted: _sendMessage,
            ),
          ),
          const SizedBox(width: 8),
          Container(
            decoration: const BoxDecoration(
              color: AppColors.primaryGreen,
              shape: BoxShape.circle,
            ),
            child: IconButton(
              icon: const Icon(Icons.send, color: Colors.white),
              onPressed: () => _sendMessage(_messageController.text),
            ),
          ),
        ],
      ),
    );
  }

  IconData _getIconForAction(String? iconName) {
    switch (iconName) {
      case 'book':
        return Icons.menu_book;
      case 'check':
      case 'check_circle':
        return Icons.check_circle;
      case 'phone':
        return Icons.phone;
      case 'search':
        return Icons.search;
      case 'map':
        return Icons.map;
      case 'agriculture':
        return Icons.agriculture;
      default:
        return Icons.arrow_forward;
    }
  }
}

/// Quick Action FAB for Chatbot
class ChatbotQuickActions extends StatelessWidget {
  const ChatbotQuickActions({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<LanguageService>(
      builder: (context, languageService, _) {
        final isEnglish = languageService.currentLanguageCode == 'en';

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            _buildQuickAction(
              context,
              icon: Icons.description,
              label: isEnglish ? 'Land Records' : 'భూమి రికార్డులు',
              onTap: () => _quickAsk(context, 'How to check land records?'),
            ),
            const SizedBox(height: 8),
            _buildQuickAction(
              context,
              icon: Icons.agriculture,
              label: isEnglish ? 'PM Kisan' : 'పిఎం కిసాన్',
              onTap: () => _quickAsk(context, 'Tell me about PM Kisan'),
            ),
            const SizedBox(height: 8),
            _buildQuickAction(
              context,
              icon: Icons.phone,
              label: isEnglish ? 'Helplines' : 'హెల్ప్‌లైన్లు',
              onTap: () => _quickAsk(context, 'Government helpline numbers'),
            ),
            const SizedBox(height: 16),
            const FloatingChatbotButton(),
          ],
        );
      },
    );
  }

  Widget _buildQuickAction(
    BuildContext context, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: AppColors.primaryGreen),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                color: AppColors.primaryGreen,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _quickAsk(BuildContext context, String question) async {
    await ChatbotService.instance.initialize();
    await ChatbotService.instance.processMessage(question);

    if (context.mounted) {
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (context) => const ChatbotSheet(),
      );
    }
  }
}

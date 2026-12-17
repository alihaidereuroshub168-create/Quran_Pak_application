import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../widgets/mosque_logo.dart';

/// AI Assistant chat screen (Phase 2: UI with demo replies).
/// Input, messages, suggestions and typing indicator work locally.
/// Real AI (RAG over verified content) comes after launch, as per the TRD.
class AiChatScreen extends StatefulWidget {
  const AiChatScreen({super.key});

  @override
  State<AiChatScreen> createState() => _AiChatScreenState();
}

class _AiChatScreenState extends State<AiChatScreen> {
  static const List<String> _suggestions = [
    'Milad manana kya hai?',
    'Tawassul kya hota hai?',
    'Ilm-e-Ghaib kya hai?',
  ];

  static const String _demoNote =
      'Demo jawab hai. Asli AI launch ke baad app ke verified masail se '
      'dalil aur hawale ke sath jawab degi.';

  static const List<_ChatMessage> _initialMessages = [
    _ChatMessage(
      text:
          'Assalam-o-Alaikum! Main AI Assistant hoon. Abhi ye demo mode hai — '
          'jawab sirf UI dikhane ke liye hain.',
      isUser: false,
    ),
    _ChatMessage(
      text:
          'Jawab sirf app ke verified masail se, dalil aur hawala ke sath diya '
          'jayega. Maloomat na milne par saaf inkaar hoga aur mustanad Mufti '
          'sahab se rujoo ki hidayat di jayegi. Fatwa kabhi khud se nahi banaya '
          'jayega.',
      isUser: false,
    ),
  ];

  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  final List<_ChatMessage> _messages = List.of(_initialMessages);
  Timer? _replyTimer;
  bool _isTyping = false;
  bool _canSend = false;

  @override
  void dispose() {
    _replyTimer?.cancel();
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onInputChanged(String value) {
    final canSend = value.trim().isNotEmpty && !_isTyping;
    if (canSend != _canSend) {
      setState(() => _canSend = canSend);
    }
  }

  void _send({String? preset}) {
    final text = (preset ?? _inputController.text).trim();
    if (text.isEmpty || _isTyping) return;

    setState(() {
      _messages.add(_ChatMessage(text: text, isUser: true));
      if (preset == null) {
        _inputController.clear();
      }
      _canSend = false;
      _isTyping = true;
    });
    _scrollToBottom();

    _replyTimer?.cancel();
    _replyTimer = Timer(const Duration(milliseconds: 700), () {
      if (!mounted) return;
      setState(() {
        _isTyping = false;
        _messages.add(
          _ChatMessage(text: _demoReply(text), isUser: false),
        );
        _canSend = _inputController.text.trim().isNotEmpty;
      });
      _scrollToBottom();
    });
  }

  void _clearChat() {
    _replyTimer?.cancel();
    _inputController.clear();
    setState(() {
      _messages
        ..clear()
        ..addAll(_initialMessages);
      _isTyping = false;
      _canSend = false;
    });
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  String _demoReply(String question) {
    final q = question.toLowerCase();
    if (q.contains('milad') || q.contains('meelad')) {
      return 'Milad-un-Nabi ka zikr Quran aur Hadith me hai. Mukammal dalail '
          'Masail module me ayenge.\n\n$_demoNote';
    }
    if (q.contains('tawassul') || q.contains('waseela')) {
      return 'Tawassul ka matlab hai Nabi ya Auliya ko wasila banana. Is ke '
          'dalail Masail module me ayenge.\n\n$_demoNote';
    }
    if (q.contains('ghaib') || q.contains('ilm-e-ghaib')) {
      return 'Ilm-e-Ghaib par tafseeli dalail aur aitraz ke jawab Masail '
          'module me ayenge.\n\n$_demoNote';
    }
    return 'Is sawal ka mukammal jawab abhi mojood nahi. Ye sirf demo reply '
        'hai — asli AI launch ke baad verified content se jawab dega.\n\n'
        '$_demoNote';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final showSuggestions = _messages.length == _initialMessages.length &&
        !_isTyping;
    final showClear = _messages.length > _initialMessages.length || _isTyping;

    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Assistant'),
        actions: [
          if (showClear)
            IconButton(
              key: const Key('ai_clear'),
              tooltip: 'Chat clear karein',
              onPressed: _clearChat,
              icon: const Icon(Icons.delete_outline_rounded),
            ),
        ],
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: isDark
                ? const [
                    AppColors.darkBackgroundStart,
                    AppColors.darkBackgroundEnd,
                  ]
                : const [
                    AppColors.lightBackgroundStart,
                    AppColors.lightBackgroundEnd,
                  ],
          ),
        ),
        child: Column(
          children: [
            Expanded(
              child: ListView(
                key: const Key('ai_messages'),
                controller: _scrollController,
                padding: const EdgeInsets.all(20),
                children: [
                  Center(
                    child: MosqueLogo(
                      size: 84,
                      color: AppColors.accent,
                      secondaryColor: AppColors.accentLight,
                      doorColor: isDark
                          ? AppColors.darkBackgroundStart
                          : AppColors.lightBackgroundStart,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'AI Assistant',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleLarge,
                  ),
                  const SizedBox(height: 6),
                  Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.accent.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.accent.withValues(alpha: 0.6),
                        ),
                      ),
                      child: const Text(
                        'DEMO MODE',
                        style: TextStyle(
                          fontFamily: AppStrings.fontRoman,
                          fontSize: 9.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.8,
                          color: AppColors.accent,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  for (final message in _messages) ...[
                    _MessageBubble(
                      text: message.text,
                      isUser: message.isUser,
                    ),
                    const SizedBox(height: 12),
                  ],
                  if (_isTyping) ...[
                    const _TypingBubble(),
                    const SizedBox(height: 12),
                  ],
                  if (showSuggestions) ...[
                    const SizedBox(height: 4),
                    Text(
                      'Pooch kar dekhein',
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final suggestion in _suggestions)
                          ActionChip(
                            label: Text(suggestion),
                            onPressed: () => _send(preset: suggestion),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                  ],
                ],
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppColors.darkCard
                              : AppColors.lightCard,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: theme.dividerColor),
                        ),
                        child: TextField(
                          key: const Key('ai_input'),
                          controller: _inputController,
                          enabled: !_isTyping,
                          textInputAction: TextInputAction.send,
                          onChanged: _onInputChanged,
                          onSubmitted: (_) => _send(),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.textTheme.bodyLarge?.color,
                          ),
                          decoration: InputDecoration(
                            border: InputBorder.none,
                            hintText: 'Sawal likhein...',
                            hintStyle: TextStyle(
                              fontFamily: AppStrings.fontRoman,
                              fontSize: 13,
                              color: theme.textTheme.bodyMedium?.color,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Material(
                      color: _canSend
                          ? AppColors.accent
                          : AppColors.accent.withValues(alpha: 0.4),
                      shape: const CircleBorder(),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        key: const Key('ai_send'),
                        onTap: _canSend ? _send : null,
                        child: const SizedBox(
                          width: 46,
                          height: 46,
                          child: Icon(
                            Icons.send_rounded,
                            color: AppColors.onAccent,
                            size: 20,
                          ),
                        ),
                      ),
                    ),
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

class _ChatMessage {
  const _ChatMessage({required this.text, required this.isUser});

  final String text;
  final bool isUser;
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.text, required this.isUser});

  final String text;
  final bool isUser;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 320),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: isUser
              ? theme.colorScheme.primary
              : theme.cardTheme.color ?? theme.colorScheme.surface,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(isUser ? 16 : 4),
            bottomRight: Radius.circular(isUser ? 4 : 16),
          ),
          border: isUser ? null : Border.all(color: theme.dividerColor),
        ),
        child: Text(
          text,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: isUser
                ? theme.colorScheme.onPrimary
                : theme.textTheme.bodyLarge?.color,
            height: 1.5,
          ),
        ),
      ),
    );
  }
}

class _TypingBubble extends StatelessWidget {
  const _TypingBubble();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: theme.cardTheme.color ?? theme.colorScheme.surface,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(16),
            topRight: Radius.circular(16),
            bottomLeft: Radius.circular(4),
            bottomRight: Radius.circular(16),
          ),
          border: Border.all(color: theme.dividerColor),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.accent,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              'Jawab taiyar ho raha hai...',
              style: theme.textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}

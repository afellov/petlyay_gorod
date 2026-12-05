import 'package:flutter/material.dart';
import 'package:walk_city/core/theme/app_visuals.dart';
import 'package:walk_city/core/widgets/custom_app_bar.dart';

class SupportChatScreen extends StatefulWidget {
  const SupportChatScreen({super.key});

  @override
  State<SupportChatScreen> createState() => _SupportChatScreenState();
}

class _SupportChatScreenState extends State<SupportChatScreen> {
  static const String _stubReply =
      'Спасибо! Ваше сообщение получено и передано специалисту. '
      'Ответ придёт в течение 24 часов.';

  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  final List<_ChatMessage> _messages = [
    const _ChatMessage(
      text: 'Здравствуйте! Вас приветствует служба поддержки проекта '
          '«ГуляйГород». Пожалуйста, опишите вашу проблему, и мы поможем '
          'во всём разобраться.',
      isMine: false,
    ),
    const _ChatMessage(
      text: 'Здравствуйте, у меня не прогружаются маршруты на карте, '
          'нажимаю «выполнить задание» и ничего не происходит',
      isMine: true,
    ),
    const _ChatMessage(
      text: 'Здравствуйте! Благодарим за обратную связь. Пожалуйста, '
          'подскажите, какая у вас модель телефона и какая версия приложения '
          'открыта?',
      isMine: false,
    ),
  ];

  int _pendingReplies = 0;

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _messages.add(_ChatMessage(text: text, isMine: true));
      _controller.clear();
      _pendingReplies++;
    });
    _scrollToBottom();

    await Future<void>.delayed(const Duration(milliseconds: 1200));
    if (!mounted) return;

    setState(() {
      _pendingReplies--;
      _messages.add(const _ChatMessage(text: _stubReply, isMine: false));
    });
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    final isDark = visuals.dark;

    return Scaffold(
      backgroundColor: visuals.page,
      body: Stack(
        children: [
          const AppPageBackground(),
          Column(
            children: [
              const CustomAppBar(title: 'ПОДДЕРЖКА'),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
                child: Row(
                  children: [
                    Material(
                      color: isDark ? const Color(0xFF2D2530) : Colors.white,
                      borderRadius: BorderRadius.circular(6),
                      elevation: isDark ? 0 : 2,
                      child: InkWell(
                        onTap: () => Navigator.of(context).maybePop(),
                        borderRadius: BorderRadius.circular(6),
                        child: SizedBox(
                          width: 32,
                          height: 32,
                          child: Icon(
                            Icons.arrow_back_ios_new_rounded,
                            size: 20,
                            color: visuals.heading,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          vertical: 8,
                          horizontal: 10,
                        ),
                        decoration: BoxDecoration(
                          color: visuals.pill,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: AppVisuals.accent.withValues(alpha: 0.45),
                            width: 1.2,
                          ),
                        ),
                        child: Text(
                          'ОТВЕЧАЕМ В ТЕЧЕНИЕ 24 ЧАСОВ',
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.6,
                            color: visuals.accentText,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                  itemCount: _messages.length + (_pendingReplies > 0 ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index >= _messages.length) {
                      return _TypingBubble(visuals: visuals);
                    }
                    return _ChatBubble(
                      message: _messages[index],
                      visuals: visuals,
                    );
                  },
                ),
              ),
              SafeArea(
                top: false,
                child: _MessageInput(
                  visuals: visuals,
                  controller: _controller,
                  onSend: _send,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ChatMessage {
  const _ChatMessage({required this.text, required this.isMine});

  final String text;
  final bool isMine;
}

class _ChatBubble extends StatelessWidget {
  const _ChatBubble({required this.message, required this.visuals});

  final _ChatMessage message;
  final AppVisuals visuals;

  @override
  Widget build(BuildContext context) {
    final maxWidth = MediaQuery.sizeOf(context).width * 0.74;

    if (message.isMine) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Align(
          alignment: Alignment.centerRight,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: Container(
              padding: const EdgeInsets.fromLTRB(14, 11, 14, 11),
              decoration: BoxDecoration(
                color: AppVisuals.accent,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                  bottomLeft: Radius.circular(16),
                  bottomRight: Radius.circular(4),
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppVisuals.accent.withValues(alpha: 0.30),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Text(
                message.text,
                style: const TextStyle(
                  fontSize: 12.5,
                  height: 1.35,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 17,
            backgroundColor: visuals.pill,
            child: const Icon(
              Icons.support_agent_rounded,
              color: AppVisuals.accent,
              size: 19,
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxWidth),
              child: Container(
                padding: const EdgeInsets.fromLTRB(14, 11, 14, 11),
                decoration: BoxDecoration(
                  color: visuals.card,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(4),
                    topRight: Radius.circular(16),
                    bottomLeft: Radius.circular(16),
                    bottomRight: Radius.circular(16),
                  ),
                  border: Border.all(
                    color: visuals.heading.withValues(alpha: 0.14),
                  ),
                ),
                child: Text(
                  message.text,
                  style: TextStyle(
                    fontSize: 12.5,
                    height: 1.35,
                    color: visuals.heading,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TypingBubble extends StatelessWidget {
  const _TypingBubble({required this.visuals});

  final AppVisuals visuals;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          CircleAvatar(
            radius: 17,
            backgroundColor: visuals.pill,
            child: const Icon(
              Icons.support_agent_rounded,
              color: AppVisuals.accent,
              size: 19,
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: visuals.card,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: visuals.heading.withValues(alpha: 0.14),
              ),
            ),
            child: const Text(
              'Печатает…',
              style: TextStyle(
                fontSize: 12,
                fontStyle: FontStyle.italic,
                color: AppVisuals.accent,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MessageInput extends StatelessWidget {
  const _MessageInput({
    required this.visuals,
    required this.controller,
    required this.onSend,
  });

  final AppVisuals visuals;
  final TextEditingController controller;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 6, 16, 14),
      padding: const EdgeInsets.only(left: 14, right: 6),
      height: 52,
      decoration: BoxDecoration(
        color: visuals.card,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(
          color: visuals.heading.withValues(alpha: 0.22),
          width: 1.1,
        ),
        boxShadow: [BoxShadow(color: visuals.shadow, blurRadius: 8)],
      ),
      child: Row(
        children: [
          Icon(Icons.attach_file_rounded, size: 20, color: visuals.muted),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: controller,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => onSend(),
              cursorColor: AppVisuals.accent,
              style: TextStyle(fontSize: 13.5, color: visuals.heading),
              decoration: InputDecoration(
                isDense: true,
                filled: false,
                border: InputBorder.none,
                contentPadding: EdgeInsets.zero,
                hintText: 'Введите текст...',
                hintStyle: TextStyle(fontSize: 13.5, color: visuals.muted),
              ),
            ),
          ),
          SizedBox(
            width: 40,
            height: 40,
            child: Material(
              color: Colors.transparent,
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onSend,
                child: Ink(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        AppVisuals.accent,
                        AppVisuals.accent.withValues(alpha: 0.78),
                      ],
                    ),
                  ),
                  child: const Icon(
                    Icons.send_rounded,
                    size: 18,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

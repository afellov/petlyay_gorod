import 'package:flutter/material.dart';
import 'package:walk_city/core/layout/app_responsive.dart';
import 'package:walk_city/core/theme/app_visuals.dart';
import 'package:walk_city/core/widgets/custom_app_bar.dart';
import 'package:walk_city/core/widgets/smooth_motion.dart';

const _pink = Color(0xFFDC3978);

class SupportScreen extends StatefulWidget {
  const SupportScreen({super.key, required this.onBack});

  final VoidCallback onBack;

  @override
  State<SupportScreen> createState() => _SupportScreenState();
}

class _SupportScreenState extends State<SupportScreen> {
  final TextEditingController _controller = TextEditingController();
  final List<_ChatMessage> _messages = [
    const _ChatMessage(
      text:
          'Здравствуйте! Вас приветствует служба поддержки проекта «ГуляйГород». Пожалуйста, опишите вашу проблему, и мы поможем во всём разобраться.',
      fromSupport: true,
    ),
    const _ChatMessage(
      text:
          'Здравствуйте, у меня не прогружаются маршруты на карте, нажимаю “выполнить задание” и ничего не происходит',
      fromSupport: false,
      attachments: 3,
    ),
    const _ChatMessage(
      text:
          'Здравствуйте! Благодарим за обращение. Подскажите, пожалуйста, какая у вас модель телефона и какая версия приложения открыта? Попробуем разобраться, почему зависло выполнение задания.',
      fromSupport: true,
    ),
  ];

  void _send() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _messages.add(_ChatMessage(text: text, fromSupport: false));
      _controller.clear();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    final r = AppResponsive(context);
    final sidePad = r.screenWidth <= 500 ? r.x(16) : 16.0;
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      backgroundColor: visuals.page,
      body: Stack(
        children: [
          const AppPageBackground(),
          Column(
            children: [
              const CustomAppBar(title: 'ПОДДЕРЖКА'),
              Padding(
                padding: EdgeInsets.fromLTRB(sidePad, r.y(12), sidePad, r.y(10)),
                child: Row(
                  children: [
                    PressScale(
                      onTap: widget.onBack,
                      pressedScale: 0.92,
                      child: Container(
                        width: r.s(32),
                        height: r.s(32),
                        decoration: BoxDecoration(
                          color: visuals.card,
                          borderRadius: BorderRadius.circular(r.s(6)),
                          boxShadow: visuals.cardShadow,
                        ),
                        child: Icon(
                          Icons.chevron_left,
                          size: r.s(22),
                          color: visuals.heading,
                        ),
                      ),
                    ),
                    SizedBox(width: r.x(14)),
                    Expanded(
                      child: Text(
                        'ОТВЕЧАЕМ В ТЕЧЕНИИ 24 ЧАСОВ',
                        style: TextStyle(
                          fontFamily: 'UNCAGE',
                          fontSize: r.f(13),
                          fontWeight: FontWeight.w700,
                          color: _pink,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.separated(
                  padding: EdgeInsets.fromLTRB(
                    sidePad,
                    r.y(12),
                    sidePad,
                    r.y(16),
                  ),
                  itemCount: _messages.length,
                  separatorBuilder: (_, _) => SizedBox(height: r.y(14)),
                  itemBuilder: (context, index) => _ChatBubble(
                    r: r,
                    message: _messages[index],
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  sidePad,
                  r.y(6),
                  sidePad,
                  bottomInset + r.y(14),
                ),
                child: Container(
                  height: r.y(52),
                  padding: EdgeInsets.symmetric(horizontal: r.x(12)),
                  decoration: BoxDecoration(
                    color: visuals.card,
                    borderRadius: BorderRadius.circular(r.s(26)),
                    boxShadow: visuals.cardShadow,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.attach_file_rounded,
                        size: r.s(22),
                        color: visuals.heading,
                      ),
                      SizedBox(width: r.x(10)),
                      Expanded(
                        child: TextField(
                          controller: _controller,
                          onSubmitted: (_) => _send(),
                          style: TextStyle(
                            fontFamily: 'Arial',
                            fontSize: r.f(14),
                            color: visuals.heading,
                          ),
                          decoration: InputDecoration(
                            hintText: 'Введите текст...',
                            hintStyle: TextStyle(
                              fontFamily: 'Arial',
                              fontSize: r.f(14),
                              color: visuals.muted,
                            ),
                            border: InputBorder.none,
                            isDense: true,
                          ),
                        ),
                      ),
                      PressScale(
                        onTap: _send,
                        pressedScale: 0.90,
                        child: Container(
                          width: r.s(36),
                          height: r.s(36),
                          decoration: BoxDecoration(
                            color: visuals.pill,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.send_rounded,
                            size: r.s(18),
                            color: _pink,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ChatBubble extends StatelessWidget {
  const _ChatBubble({required this.r, required this.message});

  final AppResponsive r;
  final _ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    if (message.fromSupport) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: r.s(36),
            height: r.s(36),
            decoration: BoxDecoration(
              color: visuals.pill,
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.call_outlined, size: r.s(18), color: _pink),
          ),
          SizedBox(width: r.x(10)),
          Flexible(
            child: Container(
              padding: EdgeInsets.all(r.s(14)),
              decoration: BoxDecoration(
                color: visuals.card,
                borderRadius: BorderRadius.circular(r.s(16)),
                boxShadow: visuals.cardShadow,
              ),
              child: Text(
                message.text,
                style: TextStyle(
                  fontFamily: 'Arial',
                  fontSize: r.f(13),
                  height: 1.35,
                  color: visuals.heading,
                ),
              ),
            ),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (message.attachments > 0)
          Padding(
            padding: EdgeInsets.only(bottom: r.y(6), right: r.x(6)),
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: r.x(8),
                vertical: r.y(3),
              ),
              decoration: BoxDecoration(
                color: visuals.pill,
                borderRadius: BorderRadius.circular(r.s(10)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.filter_none_rounded, size: r.s(12), color: _pink),
                  SizedBox(width: r.x(4)),
                  Text(
                    '${message.attachments}',
                    style: TextStyle(
                      fontFamily: 'Arial',
                      fontSize: r.f(11),
                      fontWeight: FontWeight.w700,
                      color: _pink,
                    ),
                  ),
                ],
              ),
            ),
          ),
        Container(
          constraints: BoxConstraints(maxWidth: r.x(290)),
          padding: EdgeInsets.all(r.s(14)),
          decoration: BoxDecoration(
            color: visuals.pill,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(r.s(16)),
              topRight: Radius.circular(r.s(16)),
              bottomLeft: Radius.circular(r.s(16)),
              bottomRight: Radius.circular(r.s(4)),
            ),
            boxShadow: visuals.cardShadow,
          ),
          child: Text(
            message.text,
            style: TextStyle(
              fontFamily: 'Arial',
              fontSize: r.f(13),
              height: 1.35,
              fontWeight: FontWeight.w600,
              color: _pink,
            ),
          ),
        ),
      ],
    );
  }
}

class _ChatMessage {
  const _ChatMessage({
    required this.text,
    required this.fromSupport,
    this.attachments = 0,
  });

  final String text;
  final bool fromSupport;
  final int attachments;
}
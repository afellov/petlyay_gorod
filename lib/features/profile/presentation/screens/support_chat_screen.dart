import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:walk_city/core/theme/app_visuals.dart';
import 'package:walk_city/core/widgets/custom_app_bar.dart';
import 'package:walk_city/core/widgets/custom_bottom_nav_bar.dart';
import 'package:walk_city/core/widgets/smooth_motion.dart';

const _pink = Color(0xFFDC3978);

/// Экран «Поддержка» по макетам Figma (`458:625` светлая / `870:1747` тёмная).
class SupportScreen extends StatefulWidget {
  const SupportScreen({super.key, required this.onBack});

  final VoidCallback onBack;

  @override
  State<SupportScreen> createState() => _SupportScreenState();
}

class _SupportScreenState extends State<SupportScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  int _pendingAttachments = 0;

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
    if (text.isEmpty && _pendingAttachments == 0) return;
    final outgoingText = text.isEmpty ? 'Прикреплённые фото' : text;
    final attachments = _pendingAttachments;
    setState(() {
      _messages.add(
        _ChatMessage(
          text: outgoingText,
          fromSupport: false,
          attachments: attachments,
        ),
      );
      _controller.clear();
      _pendingAttachments = 0;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    final isDark = visuals.dark;
    final isLandscape = CustomBottomNavBar.isLandscapeDock(context);
    final navClearance = BottomNavClearance.of(context);

    return Scaffold(
      backgroundColor: visuals.page,
      body: Stack(
        children: [
          const AppPageBackground(),
          Column(
            children: [
              const CustomAppBar(title: 'ПОДДЕРЖКА'),
              Expanded(
                child: SafeArea(
                  top: false,
                  bottom: false,
                  child: SideRailInset(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final availW = constraints.maxWidth;
                        final frameW = math.min(
                          availW,
                          isLandscape ? 800.0 : 520.0,
                        );
                        final s = isLandscape ? 1.0 : frameW / 440.0;
                        final cardShadow = const [
                          BoxShadow(
                            color: Color(0x40000000),
                            blurRadius: 4,
                          ),
                        ];

                        return Center(
                          child: SizedBox(
                            width: frameW,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Padding(
                                  padding: EdgeInsets.fromLTRB(
                                    20.0 * s,
                                    12.0 * s,
                                    16.0 * s,
                                    10.0 * s,
                                  ),
                                  child: Row(
                                    children: [
                                      PressScale(
                                        onTap: widget.onBack,
                                        pressedScale: 0.92,
                                        child: Container(
                                          width: 32.0 * s,
                                          height: 32.0 * s,
                                          decoration: BoxDecoration(
                                            color: isDark
                                                ? const Color(0xFF362C38)
                                                : Colors.white,
                                            borderRadius: BorderRadius.circular(
                                              5.0 * s,
                                            ),
                                            boxShadow: cardShadow,
                                          ),
                                          alignment: const Alignment(-0.12, 0),
                                          child: CustomPaint(
                                            size: Size(
                                              11.23 * s,
                                              16.84 * s,
                                            ),
                                            painter: _SupportChevronPainter(
                                              color: visuals.heading,
                                              strokeWidth: 2.0 * s,
                                            ),
                                          ),
                                        ),
                                      ),
                                      SizedBox(width: 24.0 * s),
                                      Expanded(
                                        child: Text(
                                          'отвечаем в течении 24 часов',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontFamily: 'UNCAGE',
                                            fontSize: 16.0 * s,
                                            height: 1.15,
                                            fontWeight: FontWeight.w700,
                                            color: _pink,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Expanded(
                                  child: Padding(
                                    padding: EdgeInsets.fromLTRB(
                                      16.0 * s,
                                      8.0 * s,
                                      16.0 * s,
                                      navClearance + 10.0 * s,
                                    ),
                                    child: RepaintBoundary(
                                      child: Container(
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(
                                            32.0 * s,
                                          ),
                                          boxShadow: cardShadow,
                                        ),
                                        child: ClipRRect(
                                          borderRadius: BorderRadius.circular(
                                            32.0 * s,
                                          ),
                                          child: Stack(
                                            children: [
                                              Positioned.fill(
                                                child: ColoredBox(
                                                  color: isDark
                                                      ? const Color(0xFF151216)
                                                      : Colors.white,
                                                ),
                                              ),
                                              Positioned.fill(
                                                child: IgnorePointer(
                                                  child: Image.asset(
                                                    visuals.background,
                                                    fit: BoxFit.cover,
                                                    opacity: const AlwaysStoppedAnimation<double>(0.40),
                                                    cacheWidth: 960,
                                                    gaplessPlayback: true,
                                                  ),
                                                ),
                                              ),
                                              Column(
                                                children: [
                                                  Expanded(
                                                    child: ListView.separated(
                                                      controller:
                                                          _scrollController,
                                                      padding:
                                                          EdgeInsets.fromLTRB(
                                                        16.0 * s,
                                                        16.0 * s,
                                                        16.0 * s,
                                                        14.0 * s,
                                                      ),
                                                      itemCount:
                                                          _messages.length,
                                                      separatorBuilder:
                                                          (_, _) => SizedBox(
                                                            height: 24.0 * s,
                                                          ),
                                                      itemBuilder: (
                                                        context,
                                                        index,
                                                      ) {
                                                        final msg =
                                                            _messages[index];
                                                        return StaggeredEntrance(
                                                          key: ValueKey<int>(
                                                            index,
                                                          ),
                                                          delay: Duration(
                                                            milliseconds:
                                                                index < 3
                                                                    ? index * 45
                                                                    : 0,
                                                          ),
                                                          child: _ChatBubble(
                                                            s: s,
                                                            isLandscape:
                                                                isLandscape,
                                                            maxWidth:
                                                                frameW - 64 * s,
                                                            message: msg,
                                                          ),
                                                        );
                                                      },
                                                    ),
                                                  ),
                                                  Padding(
                                                    padding:
                                                        EdgeInsets.fromLTRB(
                                                      10.0 * s,
                                                      6.0 * s,
                                                      10.0 * s,
                                                      12.0 * s,
                                                    ),
                                                    child: Container(
                                                      height: 56.0 * s,
                                                      padding: EdgeInsets.only(
                                                        left: 15.0 * s,
                                                        right: 7.0 * s,
                                                      ),
                                                      decoration: BoxDecoration(
                                                        color: isDark
                                                            ? const Color(
                                                                0xFF1F1A20,
                                                              )
                                                            : Colors.white,
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(
                                                                  50.0 * s,
                                                                ),
                                                        boxShadow: cardShadow,
                                                      ),
                                                      child: Row(
                                                        children: [
                                                          GestureDetector(
                                                            onTap: () => setState(
                                                              () => _pendingAttachments =
                                                                  (_pendingAttachments +
                                                                      1) %
                                                                  4,
                                                            ),
                                                            behavior:
                                                                HitTestBehavior
                                                                    .opaque,
                                                            child: Row(
                                                              mainAxisSize:
                                                                  MainAxisSize
                                                                      .min,
                                                              children: [
                                                                Icon(
                                                                  Icons
                                                                      .attach_file_rounded,
                                                                  size:
                                                                      26.0 * s,
                                                                  color:
                                                                      _pendingAttachments >
                                                                          0
                                                                      ? _pink
                                                                      : visuals
                                                                            .heading,
                                                                ),
                                                                if (_pendingAttachments >
                                                                    0)
                                                                  Padding(
                                                                    padding:
                                                                        EdgeInsets.only(
                                                                      left:
                                                                          2.0 *
                                                                          s,
                                                                    ),
                                                                    child: Text(
                                                                      '$_pendingAttachments',
                                                                      style: TextStyle(
                                                                        fontFamily:
                                                                            'Arial',
                                                                        fontSize:
                                                                            11.0 *
                                                                            s,
                                                                        fontWeight:
                                                                            FontWeight.w700,
                                                                        color:
                                                                            _pink,
                                                                      ),
                                                                    ),
                                                                  ),
                                                              ],
                                                            ),
                                                          ),
                                                          SizedBox(
                                                            width: 18.0 * s,
                                                          ),
                                                          Expanded(
                                                            child: TextField(
                                                              controller:
                                                                  _controller,
                                                              onSubmitted:
                                                                  (_) => _send(),
                                                              style: TextStyle(
                                                                fontFamily:
                                                                    'Arial',
                                                                fontSize:
                                                                    15.0 * s,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w700,
                                                                color: visuals
                                                                    .heading,
                                                              ),
                                                              decoration:
                                                                  InputDecoration(
                                                                hintText:
                                                                    'Введите текст...',
                                                                hintStyle:
                                                                    TextStyle(
                                                                  fontFamily:
                                                                      'Arial',
                                                                  fontSize:
                                                                      15.0 * s,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w700,
                                                                  color: isDark
                                                                      ? const Color(
                                                                          0xFF8F8F8F,
                                                                        )
                                                                      : const Color(
                                                                          0xFF686868,
                                                                        ),
                                                                ),
                                                                border:
                                                                    InputBorder
                                                                        .none,
                                                                isDense: true,
                                                              ),
                                                            ),
                                                          ),
                                                          SizedBox(
                                                            width: 8.0 * s,
                                                          ),
                                                          PressScale(
                                                            onTap: _send,
                                                            pressedScale: 0.90,
                                                            child: Container(
                                                              width: 42.0 * s,
                                                              height: 42.0 * s,
                                                              decoration:
                                                                  BoxDecoration(
                                                                color: isDark
                                                                    ? const Color(
                                                                        0xFF4D2739,
                                                                      )
                                                                    : const Color(
                                                                        0xFFF7D6E3,
                                                                      ),
                                                                shape: BoxShape
                                                                    .circle,
                                                              ),
                                                              child: Icon(
                                                                Icons
                                                                    .send_rounded,
                                                                size: 22.0 * s,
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
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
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
  const _ChatBubble({
    required this.s,
    required this.isLandscape,
    required this.maxWidth,
    required this.message,
  });

  final double s;
  final bool isLandscape;
  final double maxWidth;
  final _ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final pinkSurface = isDark
        ? const Color(0xFF4D2739)
        : const Color(0xFFF7D6E3);

    if (message.fromSupport) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(top: 8.0 * s),
            child: Container(
              width: 42.0 * s,
              height: 42.0 * s,
              decoration: BoxDecoration(
                color: pinkSurface,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.phone_in_talk_outlined,
                size: 24.0 * s,
                color: _pink,
              ),
            ),
          ),
          SizedBox(width: 12.0 * s),
          Flexible(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: isLandscape ? math.min(maxWidth * 0.72, 460.0) : 306.0 * s,
              ),
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 14.0 * s,
                  vertical: 12.0 * s,
                ),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1F1A20) : Colors.white,
                  borderRadius: BorderRadius.circular(20.0 * s),
                  boxShadow: const [
                    BoxShadow(color: Color(0x40000000), blurRadius: 4),
                  ],
                ),
                child: Text(
                  message.text,
                  style: TextStyle(
                    fontFamily: 'Arial',
                    fontSize: 14.0 * s,
                    height: 16 / 14,
                    fontWeight: FontWeight.w700,
                    color: isDark
                        ? const Color(0xFFC7C7C7)
                        : const Color(0xFF3D3D3D),
                  ),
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
            padding: EdgeInsets.only(bottom: 4.0 * s, right: 14.0 * s),
            child: Container(
              height: 18.0 * s,
              padding: EdgeInsets.symmetric(horizontal: 6.0 * s),
              decoration: BoxDecoration(
                color: pinkSurface,
                borderRadius: BorderRadius.circular(15.0 * s),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.image_outlined, size: 14.0 * s, color: _pink),
                  SizedBox(width: 4.0 * s),
                  Text(
                    '${message.attachments}',
                    style: TextStyle(
                      fontFamily: 'Arial',
                      fontSize: 12.0 * s,
                      height: 1.1,
                      fontWeight: FontWeight.w700,
                      color: _pink,
                    ),
                  ),
                ],
              ),
            ),
          ),
        Container(
          constraints: BoxConstraints(
            maxWidth: isLandscape ? math.min(maxWidth * 0.72, 460.0) : 306.0 * s,
          ),
          padding: EdgeInsets.symmetric(
            horizontal: 14.0 * s,
            vertical: 12.0 * s,
          ),
          decoration: BoxDecoration(
            color: pinkSurface,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20.0 * s),
              topRight: Radius.circular(20.0 * s),
              bottomLeft: Radius.circular(20.0 * s),
              bottomRight: Radius.zero,
            ),
          ),
          child: Text(
            message.text,
            style: TextStyle(
              fontFamily: 'Arial',
              fontSize: 14.0 * s,
              height: 16 / 14,
              fontWeight: FontWeight.w700,
              color: _pink,
            ),
          ),
        ),
      ],
    );
  }
}

class _SupportChevronPainter extends CustomPainter {
  const _SupportChevronPainter({
    required this.color,
    required this.strokeWidth,
  });

  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    final path = Path()
      ..moveTo(size.width * 0.85, size.height * 0.1)
      ..lineTo(size.width * 0.15, size.height * 0.5)
      ..lineTo(size.width * 0.85, size.height * 0.9);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_SupportChevronPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.strokeWidth != strokeWidth;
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

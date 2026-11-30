import 'package:flutter/material.dart';
import 'package:walk_city/core/theme/palette.dart';
import 'package:walk_city/core/widgets/header.dart';

class SupportChatScreen extends StatefulWidget {
  const SupportChatScreen({super.key});

  @override
  State<SupportChatScreen> createState() => _SupportChatScreenState();
}

class _SupportChatScreenState extends State<SupportChatScreen> {
  /// Заглушка вместо ответа сервера. Когда появится API — удалится.
  static const String _stubReply =
      'Спасибо! Ваше сообщение получено и передано специалисту. '
      'Ответ придёт в течение 24 часов.';

  /// Контроллер поля ввода: хранит текст и уведомляет об изменениях.
  final TextEditingController _controller = TextEditingController();

  /// Контроллер прокрутки списка — чтобы доскроллить к новому сообщению.
  final ScrollController _scrollController = ScrollController();

  /// Сообщения чата
  final List<_Message> _messages = [
    const _Message(
      text: 'Здравствуйте! Вас приветствует служба поддержки проекта '
          '«ГуляйГород». Пожалуйста, опишите вашу проблему, и мы поможем '
          'во всём разобраться.',
      isMine: false,
    ),
    const _Message(
      text: 'Здравствуйте, у меня не прогружаются маршруты на карте, '
          'нажимаю «выполнить задание» и ничего не происходит',
      isMine: true,
    ),
    const _Message(
      text: 'Здравствуйте! Благодарим за обратную связь. Пожалуйста, '
          'подскажите, какая у вас модель телефона и какая версия приложения '
          'открыта? Дальнейшее выяснение причины будет зависеть от '
          'выполнения задания.',
      isMine: false,
    ),
  ];

  /// Сколько ответов поддержки сейчас «в пути».
  int _pendingReplies = 0;

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  // ─── ОТПРАВКА ───────────────────────────────────────────────────────────

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _messages.add(_Message(text: text, isMine: true));
      _controller.clear(); // очищаем поле сразу после отправки
      _pendingReplies++;
    });
    _scrollToBottom();

    // ЗАГЛУШКА: вместо запроса на сервер ждём 1.4 секунды.
    await Future<void>.delayed(const Duration(milliseconds: 1400));

    // ВАЖНО: после await виджет мог быть удалён (пользователь ушёл с экрана).
    // Обращение к setState у удалённого виджета — исключение, поэтому проверяем.
    if (!mounted) return;

    setState(() {
      _pendingReplies--;
      _messages.add(const _Message(text: _stubReply, isMine: false));
    });
    _scrollToBottom();
  }

  /// Прокрутка вниз.
  ///
  /// addPostFrameCallback — «выполни после ближайшей отрисовки кадра».
  /// Нужен потому, что сразу после setState список ещё не перестроен и
  /// maxScrollExtent содержит старое значение.
  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return; // список ещё не на экране
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOut,
      );
    });
  }

  // ─── BUILD ──────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);

    return Scaffold(
      backgroundColor: palette.background,
      // resizeToAvoidBottomInset по умолчанию true: при открытии клавиатуры
      // колонка сжимается, и поле ввода оказывается над клавиатурой.
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/images/profile/bg_profile.png',
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => const SizedBox.shrink(),
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                Header(text: 'ПОДДЕРЖКА', palette: palette),
                _BackAndBanner(palette: palette),

                // Список сообщений занимает всё свободное место.
                Expanded(
                  child: ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                    itemCount: _messages.length + (_pendingReplies > 0 ? 1 : 0),
                    itemBuilder: (context, index) {
                      // Последний «виртуальный» элемент — индикатор набора.
                      if (index >= _messages.length) {
                        return _TypingBubble(palette: palette);
                      }
                      return _ChatBubble(
                        message: _messages[index],
                        palette: palette,
                      );
                    },
                  ),
                ),

                _MessageInput(
                  palette: palette,
                  controller: _controller,
                  onSend: _send,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Message {
  const _Message({required this.text, required this.isMine});

  final String text;
  final bool isMine;
}

// ─────────────────────────────────────────────────────────────────────────────
// СТРЕЛКА НАЗАД + ПЛАШКА «ОТВЕЧАЕМ В ТЕЧЕНИИ 24 ЧАСОВ»
// ─────────────────────────────────────────────────────────────────────────────

class _BackAndBanner extends StatelessWidget {
  const _BackAndBanner({required this.palette});

  final Palette palette;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 16, 8),
      child: Row(
        children: [
          ProfileBackButton(palette: palette),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 9),
              decoration: BoxDecoration(
                color: palette.bannerFill,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: palette.bannerBorder, width: 1.2),
              ),
              child: Text(
                'ОТВЕЧАЕМ В ТЕЧЕНИИ 24 ЧАСОВ',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.8,
                  color: palette.pink,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// ОДНО СООБЩЕНИЕ
// ─────────────────────────────────────────────────────────────────────────────

class _ChatBubble extends StatelessWidget {
  const _ChatBubble({required this.message, required this.palette});

  final _Message message;
  final Palette palette;

  @override
  Widget build(BuildContext context) {
    // Ограничиваем ширину пузыря, чтобы он не растягивался на весь экран.
    // sizeOf(context).width — ширина окна без учёта отступов.
    final maxWidth = MediaQuery.sizeOf(context).width * 0.76;

    if (message.isMine) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Align(
          alignment: Alignment.centerRight,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxWidth),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(14, 11, 14, 11),
                  decoration: BoxDecoration(
                    color: palette.pink,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(16),
                      topRight: Radius.circular(16),
                      bottomLeft: Radius.circular(16),
                      bottomRight: Radius.circular(4), // «хвостик»
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: palette.pink.withValues(alpha: 0.35),
                        blurRadius: 14,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Text(
                    message.text,
                    style: const TextStyle(
                      fontSize: 12,
                      height: 1.35,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),

              // Индикатор статуса под сообщением — как в макете.
              // Функционально ничего не значит, чисто декор.
              Container(
                margin: const EdgeInsets.only(top: 4, right: 2),
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: palette.pink,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const _Dots(color: Colors.white, size: 2.5),
              ),
            ],
          ),
        ),
      );
    }

    // Сообщение поддержки: аватар слева + пузырь.
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SupportAvatar(palette: palette),
          const SizedBox(width: 8),
          Flexible(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxWidth),
              child: Container(
                padding: const EdgeInsets.fromLTRB(14, 11, 14, 11),
                decoration: BoxDecoration(
                  color: palette.fieldFill,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(4),
                    topRight: Radius.circular(16),
                    bottomLeft: Radius.circular(16),
                    bottomRight: Radius.circular(16),
                  ),
                  border: Border.all(color: palette.fieldBorder, width: 1),
                ),
                child: Text(
                  message.text,
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.35,
                    color: palette.ink,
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

/// Кружок с «!» слева от сообщения поддержки.
class _SupportAvatar extends StatelessWidget {
  const _SupportAvatar({required this.palette});

  final Palette palette;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [palette.pink, palette.pink.withValues(alpha: 0.7)],
        ),
      ),
      child: const Icon(
        Icons.priority_high_rounded,
        size: 16,
        color: Colors.white,
      ),
    );
  }
}

/// «Печатает…» — три точки в пузыре поддержки.
class _TypingBubble extends StatelessWidget {
  const _TypingBubble({required this.palette});

  final Palette palette;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          _SupportAvatar(palette: palette),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: palette.fieldFill,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: palette.fieldBorder, width: 1),
            ),
            child: _Dots(color: palette.hint, size: 3.5),
          ),
        ],
      ),
    );
  }
}

/// Ряд из трёх точек. Вынесен отдельно, чтобы использовать и в статусе,
/// и в индикаторе набора.
class _Dots extends StatelessWidget {
  const _Dots({required this.color, required this.size});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < 3; i++)
          Padding(
            padding: EdgeInsets.only(right: i == 2 ? 0 : size),
            child: Container(
              width: size,
              height: size,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
          ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// ПОЛЕ ВВОДА С КНОПКОЙ ОТПРАВКИ
// ─────────────────────────────────────────────────────────────────────────────

class _MessageInput extends StatelessWidget {
  const _MessageInput({
    required this.palette,
    required this.controller,
    required this.onSend,
  });

  final Palette palette;
  final TextEditingController controller;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 6, 16, 12),
      padding: const EdgeInsets.only(left: 14, right: 6),
      height: 52,
      decoration: BoxDecoration(
        color: palette.fieldFill,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: palette.fieldBorder, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Скрепка. Прикрепление файлов пока не реализовано,
          // поэтому обычная иконка без обработчика.
          Icon(Icons.attach_file_rounded, size: 20, color: palette.hint),
          const SizedBox(width: 10),

          Expanded(
            child: TextField(
              controller: controller,
              textInputAction: TextInputAction.send,
              // onSubmitted срабатывает по кнопке «отправить» на клавиатуре.
              onSubmitted: (_) => onSend(),
              cursorColor: palette.pink,
              style: TextStyle(fontSize: 13, color: palette.ink),
              decoration: InputDecoration(
                isDense: true,
                border: InputBorder.none,
                contentPadding: EdgeInsets.zero,
                hintText: 'Введите текст...',
                hintStyle: TextStyle(fontSize: 13, color: palette.hint),
              ),
            ),
          ),

          // Круглая кнопка отправки.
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
                        palette.pink,
                        palette.pink.withValues(alpha: 0.75),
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

// Когда появится API — в _send() вместо Future.delayed:
//   final reply = await repository.sendMessage(text);
//   setState(() => _messages.add(_Message(text: reply, isMine: false)));
// ─────────────────────────────────────────────────────────────────────────────
import 'package:flutter/material.dart';
import 'package:walk_city/core/layout/app_responsive.dart';
import 'package:walk_city/core/theme/app_visuals.dart';
import 'package:walk_city/core/widgets/smooth_motion.dart';

void showAddLegendSheet(BuildContext context) {
  final visuals = AppVisuals.of(context);
  final r = AppResponsive(context);
  final titleCtrl = TextEditingController();
  final textCtrl = TextEditingController();
  showFluidModalSheet<void>(
    context: context,
    barrierLabel: 'Закрыть окно',
    builder: (sheetCtx) => Material(
        color: Colors.transparent,
        child: SafeArea(
          top: false,
          child: Container(
            width: double.infinity,
            constraints: const BoxConstraints(maxWidth: 560),
            padding: EdgeInsets.fromLTRB(
              20,
              14,
              20,
              MediaQuery.viewInsetsOf(sheetCtx).bottom + 24,
            ),
            decoration: BoxDecoration(
              color: visuals.card,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(r.s(26)),
              ),
              border: Border(
                top: BorderSide(
                  color: AppVisuals.accent.withValues(alpha: 0.22),
                ),
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x28000000),
                  blurRadius: 18,
                  offset: Offset(0, -4),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 14),
                    decoration: BoxDecoration(
                      color: visuals.heading.withValues(alpha: 0.22),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'НОВАЯ ЛЕГЕНДА',
                        style: TextStyle(
                          fontFamily: 'UNCAGE',
                          fontSize: r.f(20, min: 17, max: 23),
                          fontWeight: FontWeight.w700,
                          color: visuals.heading,
                        ),
                      ),
                    ),
                    PressScale(
                      onTap: () => Navigator.of(sheetCtx).pop(),
                      child: Container(
                        width: r.s(28),
                        height: r.s(28),
                        decoration: BoxDecoration(
                          color: visuals.pill,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.close_rounded,
                          size: r.s(16),
                          color: AppVisuals.accent,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: titleCtrl,
                  style: TextStyle(
                    fontFamily: 'Arial',
                    color: visuals.heading,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Заголовок места или истории',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: textCtrl,
                  maxLines: 3,
                  style: TextStyle(
                    fontFamily: 'Arial',
                    color: visuals.heading,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Расскажите свою городскую легенду…',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                PressScale(
                  pressedScale: 0.97,
                  onTap: () {
                    if (titleCtrl.text.trim().isEmpty ||
                        textCtrl.text.trim().isEmpty) {
                      GlassToast.show(
                        sheetCtx,
                        message: 'Заполните заголовок и текст легенды',
                        icon: Icons.info_outline_rounded,
                      );
                      return;
                    }
                    Navigator.of(sheetCtx).pop();
                    GlassToast.show(
                      context,
                      message: 'Легенда отправлена на модерацию!',
                    );
                  },
                  child: Container(
                    height: 48,
                    decoration: const ShapeDecoration(
                      color: AppVisuals.accent,
                      shape: StadiumBorder(),
                    ),
                    alignment: Alignment.center,
                    child: const Text(
                      'ОТПРАВИТЬ',
                      style: TextStyle(
                        fontFamily: 'Russo One',
                        fontSize: 15,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
  ).whenComplete(() {
    titleCtrl.dispose();
    textCtrl.dispose();
  });
}

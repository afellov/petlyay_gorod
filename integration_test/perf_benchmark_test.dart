import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:walk_city/core/network/pb_client.dart';
import 'package:walk_city/core/state/app_progress_controller.dart';
import 'package:walk_city/core/theme/app_theme_controller.dart';
import 'package:walk_city/features/auth/data/repositories/auth_repository.dart';
import 'package:walk_city/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:walk_city/main.dart';

Map<String, Object> _summarizeTimings(List<FrameTiming> timings) {
  if (timings.isEmpty) {
    return {'frames': 0};
  }
  final buildsUs = timings.map((t) => t.buildDuration.inMicroseconds).toList()
    ..sort();
  final rastersUs =
      timings.map((t) => t.rasterDuration.inMicroseconds).toList()..sort();
  final totalsUs = timings.map((t) => t.totalSpan.inMicroseconds).toList()
    ..sort();

  double percentile(List<int> sorted, double p) {
    final idx = ((sorted.length - 1) * p).round().clamp(0, sorted.length - 1);
    return sorted[idx] / 1000.0;
  }

  double avg(List<int> list) =>
      list.reduce((a, b) => a + b) / list.length / 1000.0;

  final over8ms = totalsUs.where((v) => v > 8333).length;
  final over16ms = totalsUs.where((v) => v > 16667).length;

  return {
    'frames': timings.length,
    'avg_build_ms': double.parse(avg(buildsUs).toStringAsFixed(2)),
    'p90_build_ms': double.parse(percentile(buildsUs, 0.90).toStringAsFixed(2)),
    'avg_raster_ms': double.parse(avg(rastersUs).toStringAsFixed(2)),
    'p90_raster_ms': double.parse(percentile(rastersUs, 0.90).toStringAsFixed(2)),
    'worst_raster_ms': double.parse(
      (rastersUs.last / 1000.0).toStringAsFixed(2),
    ),
    'avg_total_ms': double.parse(avg(totalsUs).toStringAsFixed(2)),
    'p90_total_ms': double.parse(percentile(totalsUs, 0.90).toStringAsFixed(2)),
    'missed_120hz_pct': double.parse(
      ((over8ms / timings.length) * 100).toStringAsFixed(1),
    ),
    'missed_60hz_pct': double.parse(
      ((over16ms / timings.length) * 100).toStringAsFixed(1),
    ),
  };
}

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Profile scroll, tab-switch & theme transitions benchmark', (
    tester,
  ) async {
    await PbClient.init(previewMode: true);
    await AppThemeController.instance.load();
    await AppProgressController.instance.init();

    await tester.pumpWidget(
      BlocProvider(
        create: (_) => AuthBloc(AuthRepository()),
        child: const MyApp(onboardingCompleted: true),
      ),
    );
    await tester.pumpAndSettle(const Duration(milliseconds: 800));

    final recorded = <FrameTiming>[];
    void onTimings(List<FrameTiming> timings) {
      recorded.addAll(timings);
    }

    final phases = <String, Map<String, Object>>{};
    var phaseStart = 0;
    void markPhase(String name) {
      if (recorded.length > phaseStart) {
        phases[name] = _summarizeTimings(recorded.sublist(phaseStart));
      } else {
        phases[name] = {'frames': 0};
      }
      phaseStart = recorded.length;
    }

    SchedulerBinding.instance.addTimingsCallback(onTimings);
    try {
      // 1. Expand & collapse Legend + scroll HomeScreen
      final readBtn = find.text('ЧИТАТЬ');
      if (readBtn.evaluate().isNotEmpty) {
        await tester.tap(readBtn);
        await tester.pumpAndSettle();
      }
      await tester.fling(
        find.byType(SingleChildScrollView).first,
        const Offset(0, -320),
        1400,
      );
      await tester.pumpAndSettle();
      markPhase('home');

      // 2. Switch tabs: Задания -> Магазин -> Профиль -> Главная
      final tabKeys = {'Задания': 'tasks', 'Магазин': 'shop', 'Профиль': 'profile'};
      for (final tab in ['Задания', 'Магазин', 'Профиль']) {
        await tester.tap(find.text(tab).last);
        await tester.pumpAndSettle();
        final scrollables = find.byType(SingleChildScrollView);
        if (scrollables.evaluate().isNotEmpty) {
          await tester.fling(
            scrollables.last,
            const Offset(0, -360),
            1500,
          );
          await tester.pumpAndSettle();
        }
        markPhase(tabKeys[tab]!);
      }

      // 3. Open Events from Home and fling scroll
      await tester.tap(find.text('Главная').last);
      await tester.pumpAndSettle();
      final allEventsBtn = find.text('Смотреть все');
      if (allEventsBtn.evaluate().isNotEmpty) {
        await tester.tap(allEventsBtn);
        await tester.pumpAndSettle();
        final eventScrolls = find.byType(Scrollable);
        if (eventScrolls.evaluate().isNotEmpty) {
          await tester.fling(eventScrolls.last, const Offset(0, -380), 1600);
          await tester.pumpAndSettle();
        }
      }
      markPhase('events');
    } finally {
      SchedulerBinding.instance.removeTimingsCallback(onTimings);
    }

    final summary = {
      ..._summarizeTimings(recorded),
      'phases': phases,
    };
    debugPrint('PERF_SUMMARY: $summary');
    binding.reportData = summary;
  });
}

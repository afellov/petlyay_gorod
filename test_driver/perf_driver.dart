import 'dart:convert';
import 'dart:io';

import 'package:integration_test/integration_test_driver.dart';

Future<void> main() => integrationDriver(
  responseDataCallback: (data) async {
    if (data != null) {
      stdout.writeln('PROFILE_REPORT_JSON: ${jsonEncode(data)}');
    }
  },
);

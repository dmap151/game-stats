import 'dart:io';
import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../utils/wrapped_calculator.dart';

/// Hands the Wrapped summary image to the system share sheet.
class WrappedShareService {
  const WrappedShareService();

  /// [origin] anchors the share popover, which iPads require.
  Future<void> shareImage(Uint8List png, {Rect? origin}) async {
    final dir = await getTemporaryDirectory();
    final file = File(p.join(dir.path, 'wrapped_$wrappedYear.png'));
    await file.writeAsBytes(png, flush: true);
    await Share.shareXFiles(
      [XFile(file.path, mimeType: 'image/png')],
      sharePositionOrigin: origin,
    );
  }
}

final wrappedShareServiceProvider = Provider<WrappedShareService>(
  (ref) => const WrappedShareService(),
);

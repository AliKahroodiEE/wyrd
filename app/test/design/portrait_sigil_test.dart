import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wyrd/design/sigils.dart';

void main() {
  testWidgets('every saved portrait ID paints distinct visible artwork', (tester) async {
    final keys = {for (final id in portraitIds) id: GlobalKey()};
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Align(
          alignment: AlignmentDirectional.topStart,
          child: Wrap(
            children: [
              for (final id in portraitIds)
                RepaintBoundary(
                  key: keys[id],
                  child: PortraitSigil(id, size: 48, color: const Color(0xFF000000)),
                ),
            ],
          ),
        ),
      ),
    );

    final images = (await tester.runAsync(() async {
      final result = <String, Uint8List>{};
      for (final MapEntry(:key, :value) in keys.entries) {
        final boundary = value.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final image = await boundary.toImage();
        try {
          final data = (await image.toByteData(format: ui.ImageByteFormat.rawRgba))!;
          result[key] = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
        } finally {
          image.dispose();
        }
      }
      return result;
    }))!;

    final silhouettes = <String>{};
    for (final MapEntry(:key, :value) in images.entries) {
      final alpha = [
        for (var i = 3; i < value.length; i += 4)
          if (value[i] > 128) i,
      ];
      expect(alpha.length, greaterThan(50), reason: '$key should be visible at normal size');
      expect(silhouettes.add(alpha.join(',')), isTrue, reason: '$key should have its own silhouette');
    }
  });
}

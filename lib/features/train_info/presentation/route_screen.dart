import 'dart:math';

import 'package:flutter/material.dart';

import '../../../core/config/cache_ttl.dart';
import '../../../shared/widgets/empty_state.dart';
import '../data/train_info_parsers.dart';
import '../domain/train_info.dart';
import 'info_page.dart';

class RouteScreen extends StatelessWidget {
  const RouteScreen({super.key, required this.number});

  final String number;

  @override
  Widget build(BuildContext context) => InfoPage(
        title: 'Route',
        number: number,
        query: (path: '/v1/trains/$number/route?stops=true', ttl: CacheTtl.schedule),
        builder: (context, data) {
          final route = parseRoute(data);
          if (route.line.length < 2) {
            return const [EmptyState(icon: Icons.map_outlined, title: 'No route data')];
          }
          final scheme = Theme.of(context).colorScheme;
          return [
            Card(
              child: SizedBox(
                height: 420,
                child: InteractiveViewer(
                  maxScale: 8,
                  child: CustomPaint(
                    size: Size.infinite,
                    painter: _RoutePainter(route, scheme.primary, scheme.onSurface),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            for (final stop in route.stops)
              ListTile(dense: true, title: Text(stop.name), trailing: Text(stop.code)),
          ];
        },
      );
}

class _RoutePainter extends CustomPainter {
  _RoutePainter(this.route, this.accent, this.text);

  final RouteMap route;
  final Color accent, text;

  @override
  void paint(Canvas canvas, Size size) {
    const pad = 28.0;
    final xs = route.line.map((p) => p.x);
    final ys = route.line.map((p) => p.y);
    final minX = xs.reduce(min), maxX = xs.reduce(max);
    final minY = ys.reduce(min), maxY = ys.reduce(max);
    // Longitude degrees are narrower than latitude degrees away from the equator.
    final k = cos((minY + maxY) / 2 * pi / 180);
    final width = max((maxX - minX) * k, 1e-6);
    final height = max(maxY - minY, 1e-6);
    final scale = min((size.width - pad * 2) / width, (size.height - pad * 2) / height);
    final left = (size.width - width * scale) / 2;
    final top = (size.height - height * scale) / 2;

    Offset place(Point<double> p) =>
        Offset(left + (p.x - minX) * k * scale, top + (maxY - p.y) * scale);

    final path = Path()..moveTo(place(route.line.first).dx, place(route.line.first).dy);
    for (final point in route.line.skip(1)) {
      path.lineTo(place(point).dx, place(point).dy);
    }
    canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeJoin = StrokeJoin.round
          ..color = accent);

    for (final stop in route.stops) {
      canvas.drawCircle(place(stop.at), 3, Paint()..color = text);
    }

    // Label only the two ends to avoid clutter.
    for (final stop in [route.stops.firstOrNull, route.stops.lastOrNull].nonNulls) {
      final label = TextPainter(
        text: TextSpan(text: stop.code, style: TextStyle(color: text, fontSize: 12, fontWeight: FontWeight.w700)),
        textDirection: TextDirection.ltr,
      )..layout();
      label.paint(canvas, place(stop.at) + const Offset(6, -6));
    }
  }

  @override
  bool shouldRepaint(_RoutePainter old) => old.route != route || old.accent != accent || old.text != text;
}

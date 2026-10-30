import 'package:flutter/material.dart';
import '../qibla_compass_view.dart';

export '../qibla_compass_view.dart';

/// Legacy alias / wrapper for QiblaCompassView
class QiblaCompassWidget extends StatelessWidget {
  const QiblaCompassWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return const QiblaCompassView();
  }
}

import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_gauges/gauges.dart';

class CloudCoverageGauge extends StatelessWidget {
  final int cloudCoverage; // 0-100 percentage
  final double size;

  const CloudCoverageGauge({
    super.key,
    required this.cloudCoverage,
    this.size = 200,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Cloud Coverage',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: SfRadialGauge(
              axes: <RadialAxis>[
                RadialAxis(
                  minimum: 0,
                  maximum: 100,
                  showLabels: false,
                  showTicks: false,
                  startAngle: 180,
                  endAngle: 0,
                  radiusFactor: 0.8,
                  axisLineStyle: const AxisLineStyle(
                    thickness: 0.1,
                    thicknessUnit: GaugeSizeUnit.factor,
                    color: Colors.grey,
                  ),
                  pointers: <GaugePointer>[
                    RangePointer(
                      value: cloudCoverage.toDouble(),
                      width: 0.1,
                      sizeUnit: GaugeSizeUnit.factor,
                      color: _getCloudColor(cloudCoverage),
                      enableAnimation: true,
                      animationDuration: 1000,
                    ),
                  ],
                  annotations: <GaugeAnnotation>[
                    GaugeAnnotation(
                      widget: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '$cloudCoverage%',
                            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: _getCloudColor(cloudCoverage),
                            ),
                          ),
                          Text(
                            _getCloudDescription(cloudCoverage),
                            style: Theme.of(context).textTheme.bodySmall,
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                      angle: 90,
                      positionFactor: 0.5,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _getCloudColor(int coverage) {
    if (coverage < 25) {
      return Colors.blue.shade300; // Clear
    } else if (coverage < 50) {
      return Colors.grey.shade400; // Partly cloudy
    } else if (coverage < 75) {
      return Colors.grey.shade600; // Cloudy
    } else {
      return Colors.grey.shade800; // Overcast
    }
  }

  String _getCloudDescription(int coverage) {
    if (coverage < 25) {
      return 'Clear';
    } else if (coverage < 50) {
      return 'Partly Cloudy';
    } else if (coverage < 75) {
      return 'Cloudy';
    } else {
      return 'Overcast';
    }
  }
}


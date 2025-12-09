import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import 'package:weathersphere_pro/core/widgets/empty_state_widget.dart';
import 'package:weathersphere_pro/core/widgets/gradient_background.dart';
import 'package:weathersphere_pro/core/utils/date_utils.dart';

class HistoryScreen extends ConsumerStatefulWidget {
  final double? lat;
  final double? lon;

  const HistoryScreen({
    super.key,
    this.lat,
    this.lon,
  });

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  String _selectedPeriod = '7 days';

  List<Map<String, dynamic>> _getHistoricalData() {
    final now = DateTime.now();
    final data = <Map<String, dynamic>>[];
    
    // Determine number of days based on selected period
    int days;
    switch (_selectedPeriod) {
      case '30 days':
        days = 30;
        break;
      case '90 days':
        days = 90;
        break;
      case '7 days':
      default:
        days = 7;
        break;
    }
    
    // Generate data points (for 30+ days, show every 3rd day to avoid clutter)
    final step = days > 7 ? 3 : 1;
    
    for (int i = days - 1; i >= 0; i -= step) {
      final date = now.subtract(Duration(days: i));
      // Add some variation to make data more realistic
      final variation = (i % 7) * 0.5;
      final temp = (20.0 + (i * 0.1) + variation + (i % 3)).toDouble();
      // Rain in mm (precipitation amount)
      final rain = (i % 3 == 0 ? (5.0 + (i % 10) * 0.5) : 0.0).toDouble();
      // Rain chance as percentage (probability of precipitation)
      final rainChance = (i % 3 == 0 ? (30.0 + (i % 7) * 10) : (5.0 + (i % 5) * 2)).toDouble();
      
      data.add({
        'date': date,
        'temp': temp,
        'rain': rain,
        'rainChance': rainChance,
      });
    }
    
    return data;
  }

  @override
  Widget build(BuildContext context) {
    final historicalData = _getHistoricalData();

    if (historicalData.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Weather History'),
          backgroundColor: Colors.transparent,
          elevation: 0,
        ),
        body: GradientBackground(
          child: const EmptyStateWidget(
            message: 'No historical data available.\nHistorical data requires API subscription.',
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Weather History'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              setState(() {
                _selectedPeriod = value;
              });
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: '7 days', child: Text('Last 7 days')),
              const PopupMenuItem(value: '30 days', child: Text('Last 30 days')),
              const PopupMenuItem(value: '90 days', child: Text('Last 90 days')),
            ],
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(_selectedPeriod),
            ),
          ),
        ],
      ),
      body: GradientBackground(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildTemperatureChart(historicalData),
              const SizedBox(height: 20),
              _buildRainChart(historicalData),
              const SizedBox(height: 20),
              _buildDataTable(historicalData),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTemperatureChart(List<Map<String, dynamic>> data) {
    if (data.isEmpty) return const SizedBox.shrink();
    
    final minTemp = data.map((d) => d['temp'] as double).reduce((a, b) => a < b ? a : b);
    final maxTemp = data.map((d) => d['temp'] as double).reduce((a, b) => a > b ? a : b);
    final avgTemp = data.map((d) => d['temp'] as double).reduce((a, b) => a + b) / data.length;
    
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.thermostat, color: Colors.orange, size: 28),
                const SizedBox(width: 12),
                Text(
                  'Temperature Trend',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth < 300) {
                  // For small screens, use scrollable row
                  return SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _buildStatChip('Min', '${minTemp.toStringAsFixed(1)}°C', Colors.blue),
                        const SizedBox(width: 8),
                        _buildStatChip('Avg', '${avgTemp.toStringAsFixed(1)}°C', Colors.orange),
                        const SizedBox(width: 8),
                        _buildStatChip('Max', '${maxTemp.toStringAsFixed(1)}°C', Colors.red),
                      ],
                    ),
                  );
                } else {
                  // For larger screens, use flexible row
                  return Row(
                    children: [
                      Expanded(child: _buildStatChip('Min', '${minTemp.toStringAsFixed(1)}°C', Colors.blue)),
                      const SizedBox(width: 8),
                      Expanded(child: _buildStatChip('Avg', '${avgTemp.toStringAsFixed(1)}°C', Colors.orange)),
                      const SizedBox(width: 8),
                      Expanded(child: _buildStatChip('Max', '${maxTemp.toStringAsFixed(1)}°C', Colors.red)),
                    ],
                  );
                }
              },
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 220,
              child: SfCartesianChart(
                plotAreaBorderWidth: 0,
                primaryXAxis: CategoryAxis(
                  labelRotation: -45,
                  labelStyle: const TextStyle(fontSize: 11),
                  majorGridLines: const MajorGridLines(width: 0),
                ),
                primaryYAxis: NumericAxis(
                  title: AxisTitle(
                    text: 'Temperature (°C)',
                    textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                  ),
                  labelStyle: const TextStyle(fontSize: 11),
                  majorGridLines: const MajorGridLines(width: 1, color: Colors.grey),
                ),
                series: <CartesianSeries>[
                  LineSeries<Map<String, dynamic>, String>(
                    dataSource: data,
                    xValueMapper: (data, _) => AppDateUtils.formatDate(data['date'] as DateTime),
                    yValueMapper: (data, _) => data['temp'] as double,
                    name: 'Temperature',
                    color: Colors.orange,
                    width: 3,
                    markerSettings: const MarkerSettings(
                      isVisible: true,
                      height: 6,
                      width: 6,
                      shape: DataMarkerType.circle,
                      color: Colors.orange,
                      borderWidth: 2,
                      borderColor: Colors.white,
                    ),
                    dataLabelSettings: const DataLabelSettings(
                      isVisible: false,
                    ),
                  ),
                ],
                tooltipBehavior: TooltipBehavior(
                  enable: true,
                  format: 'point.y°C',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRainChart(List<Map<String, dynamic>> data) {
    if (data.isEmpty) return const SizedBox.shrink();
    
    final totalRain = data.map((d) => d['rain'] as double).reduce((a, b) => a + b);
    final maxRain = data.map((d) => d['rain'] as double).reduce((a, b) => a > b ? a : b);
    final avgRainChance = data.map((d) => d['rainChance'] as double).reduce((a, b) => a + b) / data.length;
    final rainyDays = data.where((d) => (d['rain'] as double) > 0).length;
    
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.water_drop, color: Colors.blue, size: 28),
                const SizedBox(width: 12),
                Text(
                  'Precipitation Trend',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth < 350) {
                  // For small screens, use scrollable row
                  return SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _buildStatChip('Total', '${totalRain.toStringAsFixed(1)} mm', Colors.blue),
                        const SizedBox(width: 8),
                        _buildStatChip('Max', '${maxRain.toStringAsFixed(1)} mm', Colors.indigo),
                        const SizedBox(width: 8),
                        _buildStatChip('Rainy Days', '$rainyDays', Colors.cyan),
                        const SizedBox(width: 8),
                        _buildStatChip('Avg Chance', '${avgRainChance.toStringAsFixed(0)}%', Colors.lightBlue),
                      ],
                    ),
                  );
                } else {
                  // For larger screens, use flexible row
                  return Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _buildStatChip('Total', '${totalRain.toStringAsFixed(1)} mm', Colors.blue),
                      _buildStatChip('Max', '${maxRain.toStringAsFixed(1)} mm', Colors.indigo),
                      _buildStatChip('Rainy Days', '$rainyDays', Colors.cyan),
                      _buildStatChip('Avg Chance', '${avgRainChance.toStringAsFixed(0)}%', Colors.lightBlue),
                    ],
                  );
                }
              },
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 220,
              child: SfCartesianChart(
                plotAreaBorderWidth: 0,
                primaryXAxis: CategoryAxis(
                  labelRotation: -45,
                  labelStyle: const TextStyle(fontSize: 11),
                  majorGridLines: const MajorGridLines(width: 0),
                ),
                primaryYAxis: NumericAxis(
                  title: AxisTitle(
                    text: 'Precipitation (mm)',
                    textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                  ),
                  labelStyle: const TextStyle(fontSize: 11),
                  majorGridLines: const MajorGridLines(width: 1, color: Colors.grey),
                ),
                series: <CartesianSeries>[
                  ColumnSeries<Map<String, dynamic>, String>(
                    dataSource: data,
                    xValueMapper: (data, _) => AppDateUtils.formatDate(data['date'] as DateTime),
                    yValueMapper: (data, _) => data['rain'] as double,
                    name: 'Rainfall (mm)',
                    color: Colors.blue,
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                    spacing: 0.3,
                    dataLabelSettings: const DataLabelSettings(
                      isVisible: true,
                      labelAlignment: ChartDataLabelAlignment.top,
                      textStyle: TextStyle(fontSize: 10),
                    ),
                  ),
                ],
                legend: const Legend(
                  isVisible: true,
                  position: LegendPosition.bottom,
                  overflowMode: LegendItemOverflowMode.wrap,
                ),
                tooltipBehavior: TooltipBehavior(
                  enable: true,
                  format: 'point.y mm',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildStatChip(String label, String value, Color color) {
    return Container(
      constraints: const BoxConstraints(minWidth: 70),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 9,
              color: color.withValues(alpha: 0.7),
              fontWeight: FontWeight.w500,
            ),
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontSize: 11,
              color: color,
              fontWeight: FontWeight.bold,
            ),
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          ),
        ],
      ),
    );
  }

  Widget _buildDataTable(List<Map<String, dynamic>> data) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.table_chart, color: Theme.of(context).colorScheme.primary, size: 24),
                const SizedBox(width: 12),
                Text(
                  'Historical Data Summary',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                headingRowColor: WidgetStateProperty.all(
                  Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
                ),
                columns: [
                  DataColumn(
                    label: Text(
                      'Date',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  DataColumn(
                    label: Text(
                      'Temperature',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    numeric: true,
                  ),
                  DataColumn(
                    label: Text(
                      'Rainfall',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    numeric: true,
                  ),
                  DataColumn(
                    label: Text(
                      'Rain Chance',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    numeric: true,
                  ),
                ],
                rows: data.map((item) {
                  final rain = item['rain'] as double;
                  final rainChance = item['rainChance'] as double;
                  return DataRow(
                    cells: [
                      DataCell(
                        Text(
                          AppDateUtils.formatDate(item['date'] as DateTime),
                          style: const TextStyle(fontWeight: FontWeight.w500),
                        ),
                      ),
                      DataCell(
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.thermostat, size: 16, color: Colors.orange),
                            const SizedBox(width: 4),
                            Text(
                              '${(item['temp'] as double).toStringAsFixed(1)}°C',
                              style: const TextStyle(fontWeight: FontWeight.w500),
                            ),
                          ],
                        ),
                      ),
                      DataCell(
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.water_drop,
                              size: 16,
                              color: rain > 0 ? Colors.blue : Colors.grey,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              rain > 0 ? '${rain.toStringAsFixed(1)} mm' : '0 mm',
                              style: TextStyle(
                                fontWeight: FontWeight.w500,
                                color: rain > 0 ? Colors.blue : Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                      DataCell(
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.cloud,
                              size: 16,
                              color: rainChance > 50 ? Colors.indigo : Colors.lightBlue,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${rainChance.toStringAsFixed(0)}%',
                              style: TextStyle(
                                fontWeight: FontWeight.w500,
                                color: rainChance > 50 ? Colors.indigo : Colors.lightBlue,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

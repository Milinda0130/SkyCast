import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:weather_app/features/home/provider/weather_provider.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';

class ForecastScreen extends StatelessWidget {
  const ForecastScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('5-Day Forecast')),
      body: Consumer<WeatherProvider>(
        builder: (context, provider, child) {
          if (provider.forecast.isEmpty) {
            return const Center(child: Text('No forecast data available'));
          }

          return Column(
            children: [
              // Chart Section
              Container(
                height: 250,
                padding: const EdgeInsets.all(16),
                width: double.infinity,
                child: LineChart(
                  LineChartData(
                    gridData: const FlGridData(show: false),
                    titlesData: FlTitlesData(
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (value, meta) {
                            int index = value.toInt();
                            if (index >= 0 &&
                                index < provider.forecast.length) {
                              return Padding(
                                padding: const EdgeInsets.only(top: 8.0),
                                child: Text(
                                  DateFormat(
                                    'E',
                                  ).format(provider.forecast[index].date),
                                  style: const TextStyle(fontSize: 10),
                                ),
                              );
                            }
                            return const SizedBox.shrink();
                          },
                        ),
                      ),
                      leftTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                    ),
                    borderData: FlBorderData(show: false),
                    lineBarsData: [
                      LineChartBarData(
                        spots: provider.forecast.asMap().entries.map((e) {
                          return FlSpot(e.key.toDouble(), e.value.temperature);
                        }).toList(),
                        isCurved: true,
                        color: Colors.blueAccent,
                        barWidth: 4,
                        isStrokeCapRound: true,
                        dotData: const FlDotData(show: true),
                        belowBarData: BarAreaData(
                          show: true,
                          color: Colors.blueAccent.withOpacity(0.2),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Divider(),
              // List Section
              Expanded(
                child: ListView.builder(
                  itemCount: provider.forecast.length,
                  itemBuilder: (context, index) {
                    final day = provider.forecast[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      child: ListTile(
                        leading: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              DateFormat('EEE').format(day.date),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              DateFormat('MM/dd').format(day.date),
                              style: const TextStyle(fontSize: 10),
                            ),
                          ],
                        ),
                        title: Row(
                          children: [
                            Image.network(
                              'https://openweathermap.org/img/wn/${day.iconCode}.png', // standard size
                              width: 30,
                              height: 30,
                              errorBuilder: (context, error, stackTrace) =>
                                  const Icon(Icons.cloud, size: 20),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              '${day.temperature.toStringAsFixed(1)}°C',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
                            ),
                          ],
                        ),
                        subtitle: Text(day.description),
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text('H: ${day.maxTemp.toStringAsFixed(0)}°'),
                            Text('L: ${day.minTemp.toStringAsFixed(0)}°'),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

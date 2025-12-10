import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:weather_app/features/home/provider/weather_provider.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:weather_app/data/models/weather_model.dart';

class DetailedForecastScreen extends StatefulWidget {
  const DetailedForecastScreen({super.key});

  @override
  DetailedForecastScreenState createState() => DetailedForecastScreenState();
}

class DetailedForecastScreenState extends State<DetailedForecastScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detailed Forecast'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Hourly'),
            Tab(text: 'Daily'),
            Tab(text: 'Compare'),
          ],
        ),
      ),
      body: Consumer<WeatherProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (provider.forecast.isEmpty) {
            return const Center(child: Text('No data'));
          }

          return TabBarView(
            controller: _tabController,
            children: [
              _buildHourlyView(provider),
              _buildDailyView(provider),
              _buildComparisonView(provider),
            ],
          );
        },
      ),
    );
  }

  Widget _buildHourlyView(WeatherProvider provider) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: provider.hourlyForecast.length,
      itemBuilder: (context, index) {
        final hour = provider.hourlyForecast[index];
        return Card(
          child: ListTile(
            leading: Text(DateFormat('hh a').format(hour.date)),
            title: Row(
              children: [
                Image.network(
                  'https://openweathermap.org/img/wn/${hour.iconCode}.png',
                  width: 30,
                  height: 30,
                  errorBuilder: (context, error, stackTrace) =>
                      const Icon(Icons.cloud, size: 20),
                ),
                const SizedBox(width: 8),
                Text('${hour.temperature.toStringAsFixed(1)}°C'),
              ],
            ),
            subtitle: Text(hour.description),
            trailing: Text('H: ${hour.humidity}% W: ${hour.windSpeed}'),
          ),
        );
      },
    );
  }

  Widget _buildDailyView(WeatherProvider provider) {
    // Reusing the chart logic but maybe more detailed
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          SizedBox(
            height: 250,
            child: LineChart(
              LineChartData(
                titlesData: FlTitlesData(
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (val, meta) {
                        int idx = val.toInt();
                        if (idx >= 0 && idx < provider.forecast.length) {
                          return Padding(
                            padding: const EdgeInsets.only(top: 8.0),
                            child: Text(
                              DateFormat(
                                'E',
                              ).format(provider.forecast[idx].date),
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
                gridData: const FlGridData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: provider.forecast
                        .asMap()
                        .entries
                        .map(
                          (e) => FlSpot(e.key.toDouble(), e.value.temperature),
                        )
                        .toList(),
                    isCurved: true,
                    color: Colors.orange,
                    barWidth: 3,
                  ),
                  LineChartBarData(
                    spots: provider.forecast
                        .asMap()
                        .entries
                        .map(
                          (e) => FlSpot(
                            e.key.toDouble(),
                            e.value.humidity.toDouble() / 4,
                          ),
                        )
                        .toList(), // Scale down humidity
                    isCurved: true,
                    color: Colors.blue,
                    barWidth: 3,
                    dotData: const FlDotData(show: false),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.circle, color: Colors.orange, size: 10),
              SizedBox(width: 4),
              Text("Temp"),
              SizedBox(width: 16),
              Icon(Icons.circle, color: Colors.blue, size: 10),
              SizedBox(width: 4),
              Text("Humidity (Scaled)"),
            ],
          ),
          const SizedBox(height: 20),
          ...provider.forecast.map(
            (day) => Card(
              child: ListTile(
                title: Text(DateFormat('EEEE, MMM d').format(day.date)),
                subtitle: Text(day.description),
                trailing: Text(
                  '${day.maxTemp.toStringAsFixed(0)}° / ${day.minTemp.toStringAsFixed(0)}°',
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildComparisonView(WeatherProvider provider) {
    return _ComparisonWidget(forecast: provider.forecast);
  }
}

class _ComparisonWidget extends StatefulWidget {
  final List<WeatherModel> forecast;
  const _ComparisonWidget({required this.forecast});

  @override
  State<_ComparisonWidget> createState() => _ComparisonWidgetState();
}

class _ComparisonWidgetState extends State<_ComparisonWidget> {
  WeatherModel? day1;
  WeatherModel? day2;

  @override
  void initState() {
    super.initState();
    if (widget.forecast.length >= 2) {
      day1 = widget.forecast[0];
      day2 = widget.forecast[1];
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.forecast.length < 2) {
      return const Center(child: Text("Not enough data to compare"));
    }

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: DropdownButton<WeatherModel>(
                  isExpanded: true,
                  value: day1,
                  items: widget.forecast
                      .map(
                        (e) => DropdownMenuItem(
                          value: e,
                          child: Text(DateFormat('E, d').format(e.date)),
                        ),
                      )
                      .toList(),
                  onChanged: (val) => setState(() => day1 = val),
                ),
              ),
              const SizedBox(width: 16),
              const Text("VS"),
              const SizedBox(width: 16),
              Expanded(
                child: DropdownButton<WeatherModel>(
                  isExpanded: true,
                  value: day2,
                  items: widget.forecast
                      .map(
                        (e) => DropdownMenuItem(
                          value: e,
                          child: Text(DateFormat('E, d').format(e.date)),
                        ),
                      )
                      .toList(),
                  onChanged: (val) => setState(() => day2 = val),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          if (day1 != null && day2 != null)
            Expanded(
              child: SingleChildScrollView(
                child: Table(
                  border: TableBorder.all(color: Colors.grey.shade300),
                  children: [
                    _buildTableRow(
                      "Date",
                      DateFormat('MMM d').format(day1!.date),
                      DateFormat('MMM d').format(day2!.date),
                      isHeader: true,
                    ),
                    _buildTableRow(
                      "Temp",
                      "${day1!.temperature}°",
                      "${day2!.temperature}°",
                    ),
                    _buildTableRow(
                      "Humidity",
                      "${day1!.humidity}%",
                      "${day2!.humidity}%",
                    ),
                    _buildTableRow(
                      "Wind",
                      "${day1!.windSpeed}",
                      "${day2!.windSpeed}",
                    ),
                    _buildTableRow(
                      "Condition",
                      day1!.description,
                      day2!.description,
                    ),
                    _buildTableRow(
                      "High/Low",
                      "${day1!.maxTemp}/${day1!.minTemp}",
                      "${day2!.maxTemp}/${day2!.minTemp}",
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  TableRow _buildTableRow(
    String label,
    String val1,
    String val2, {
    bool isHeader = false,
  }) {
    final style = TextStyle(
      fontWeight: isHeader ? FontWeight.bold : FontWeight.normal,
      fontSize: isHeader ? 16 : 14,
    );
    return TableRow(
      decoration: BoxDecoration(color: isHeader ? Colors.grey.shade200 : null),
      children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Text(label, style: style),
        ),
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Text(val1, style: style),
        ),
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Text(val2, style: style),
        ),
      ],
    );
  }
}

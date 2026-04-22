import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import 'individual_bar.dart';

class MyBarGraph extends StatefulWidget {
  final List<double> monthlySummary;
  final int startMonth;

  const MyBarGraph({
    super.key,
    required this.monthlySummary,
    required this.startMonth,
  });

  @override
  State<MyBarGraph> createState() => _MyBarGraphState();
}

class _MyBarGraphState extends State<MyBarGraph> {
  List<IndividualBar> bars = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((timestamp) => scrollToEnd());
  }

  void initializeIndividualBars() {
    bars = List.generate(
      widget.monthlySummary.length,
          (index) => IndividualBar(
        x: index,
        toY: widget.monthlySummary[index],
      ),
    );
  }

  final ScrollController _scrollController = ScrollController();

  void scrollToEnd() {
    _scrollController.animateTo(
      _scrollController.position.maxScrollExtent,
      duration: const Duration(seconds: 1),
      curve: Curves.fastOutSlowIn,
    );
  }

  @override
  Widget build(BuildContext context) {
    initializeIndividualBars();

    double barWidth = 20;
    double spaceBetweenBars = 15;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      controller: _scrollController,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 25),
        child: SizedBox(
          width: bars.length * (barWidth + spaceBetweenBars),
          child: BarChart(
            BarChartData(
              minY: 0,
              maxY: widget.monthlySummary
                  .reduce((a, b) => a > b ? a : b) *
                  1.2,
              gridData: const FlGridData(show: false),
              borderData: FlBorderData(show: false),
              titlesData: FlTitlesData(
                show: true,
                topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false)),
                leftTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false)),
                rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false)),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    getTitlesWidget: (value, meta) {
                      int monthIndex =
                          widget.startMonth + value.toInt() - 1;
                      int month = monthIndex % 12 + 1;
                      return Text(
                        getMonthAbbr(month),
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 14,
                        ),
                      );
                    },
                  ),
                ),
              ),
              barGroups: bars
                  .map(
                    (bar) => BarChartGroupData(
                  x: bar.x,
                  barRods: [
                    BarChartRodData(
                      toY: bar.toY,
                      width: barWidth,
                      borderRadius: BorderRadius.circular(4),
                      color: Colors.grey.shade800,
                      backDrawRodData: BackgroundBarChartRodData(
                        show: true,
                        toY: widget.monthlySummary
                            .reduce((a, b) => a > b ? a : b) *
                            1.2,
                        color: Colors.grey.shade200,
                      ),
                    ),
                  ],
                ),
              )
                  .toList(),
            ),
          ),
        ),
      ),
    );
  }

  String getMonthAbbr(int month) {
    const months = [
      'J', 'F', 'M', 'A', 'M', 'J',
      'J', 'A', 'S', 'O', 'N', 'D'
    ];
    return months[month - 1];
  }
}
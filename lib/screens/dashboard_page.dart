import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/finance_controller.dart';

class DashboardPage extends StatelessWidget {
  final List<Color> colors = [
    Colors.red,
    Colors.orange,
    Colors.blue,
    Colors.purple,
    Colors.teal,
    Colors.pink,
    Colors.brown,
    Colors.indigo,
  ];

  Widget summaryCard(String title, double amount, Color color, IconData icon) {
    return Container(
      padding: EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: Colors.white),
              SizedBox(width: 8),
              Text(title, style: TextStyle(color: Colors.white, fontSize: 16)),
            ],
          ),
          SizedBox(height: 10),
          Text(
            "Rs ${amount.toStringAsFixed(2)}",
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget emptyBox(String message) {
    return Container(
      height: 120,
      alignment: Alignment.center,
      child: Text(message, style: TextStyle(color: Colors.grey, fontSize: 16)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final FinanceController controller = Get.find<FinanceController>();

    return SingleChildScrollView(
      padding: EdgeInsets.all(15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          GetBuilder<FinanceController>(
            id: 'summary',
            builder: (c) {
              return Column(
                children: [
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.teal,
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Available Balance",
                          style: TextStyle(color: Colors.white70, fontSize: 16),
                        ),
                        SizedBox(height: 8),
                        Text(
                          "Rs ${c.balance.toStringAsFixed(2)}",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: summaryCard(
                          "Income",
                          c.totalIncome,
                          Colors.green,
                          Icons.arrow_downward,
                        ),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: summaryCard(
                          "Expenses",
                          c.totalExpense,
                          Colors.red,
                          Icons.arrow_upward,
                        ),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
          SizedBox(height: 25),

          Text(
            "Expenses by Category",
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 10),
          Obx(() {
            var data = controller.expenseByCategory;

            if (data.isEmpty) {
              return emptyBox("No expenses to show yet");
            }

            double total = controller.totalExpense;
            List<String> names = data.keys.toList();
            List<PieChartSectionData> sections = [];

            for (int i = 0; i < names.length; i++) {
              double value = data[names[i]]!;
              int colorIndex = controller.expenseCategories.indexOf(names[i]);

              sections.add(
                PieChartSectionData(
                  value: value,
                  color: colors[colorIndex % colors.length],
                  title: "${(value / total * 100).toStringAsFixed(0)}%",
                  radius: 60,
                  titleStyle: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              );
            }

            return Column(
              children: [
                SizedBox(
                  height: 220,
                  child: PieChart(
                    PieChartData(
                      sections: sections,
                      centerSpaceRadius: 40,
                      sectionsSpace: 2,
                    ),
                  ),
                ),
                SizedBox(height: 10),
                // legend
                for (int i = 0; i < names.length; i++)
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 3),
                    child: Row(
                      children: [
                        Container(
                          width: 14,
                          height: 14,
                          color: colors[
                          controller.expenseCategories.indexOf(names[i]) %
                              colors.length],
                        ),
                        SizedBox(width: 8),
                        Text(names[i], style: TextStyle(fontSize: 16)),
                        Spacer(),
                        Text(
                          "Rs ${data[names[i]]!.toStringAsFixed(0)}",
                          style: TextStyle(fontSize: 16),
                        ),
                      ],
                    ),
                  ),
              ],
            );
          }),
          SizedBox(height: 25),

          // ---------- Bar chart: spending of the last 7 days (Obx) ----------
          Text(
            "Last 7 Days Spending",
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 10),
          Obx(() {
            var values = controller.last7DaysExpense;

            double maxValue = 0;
            for (var v in values) {
              if (v > maxValue) {
                maxValue = v;
              }
            }

            if (maxValue == 0) {
              return emptyBox("No spending in the last 7 days");
            }

            List<String> dayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
            DateTime today = DateTime.now();

            List<BarChartGroupData> groups = [];
            for (int i = 0; i < 7; i++) {
              groups.add(
                BarChartGroupData(
                  x: i,
                  barRods: [
                    BarChartRodData(
                      toY: values[i],
                      color: Colors.red,
                      width: 18,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ],
                ),
              );
            }

            return SizedBox(
              height: 220,
              child: BarChart(
                BarChartData(
                  maxY: maxValue * 1.2,
                  barGroups: groups,
                  gridData: FlGridData(show: false),
                  borderData: FlBorderData(show: false),
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          // bar 6 is today, bar 0 is 6 days ago
                          DateTime day = today.subtract(Duration(days: 6 - value.toInt()));
                          return Padding(
                            padding: EdgeInsets.only(top: 8),
                            child: Text(
                              dayNames[day.weekday - 1],
                              style: TextStyle(fontSize: 12),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),
            );
          }),
          SizedBox(height: 10),
        ],
      ),
    );
  }
}
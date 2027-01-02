import 'package:flutter/material.dart';
import 'package:ovulla/features/promil/jadwal_promil/model/jadwal_promil_models.dart';
import 'package:ovulla/features/promil/jadwal_promil/screen/pages/jadwal_promil_detail_page.dart';
import 'package:ovulla/features/promil/jadwal_promil/screen/widgets/jadwal_promil_card.dart';

class JadwalPromilSection extends StatelessWidget {
  final DateTime cycleStartDate;
  final int cycleLength;
  final int periodLength;
  final int initialTabIndex;

  const JadwalPromilSection({
    super.key,
    required this.cycleStartDate,
    this.cycleLength = 28,
    this.periodLength = 5,
    this.initialTabIndex = 0,
  });

  factory JadwalPromilSection.fromCycleDay({
    Key? key,
    required int cycleDay,
    required int cycleLength,
    required int periodLength,
    int initialTabIndex = 0,
  }) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final safeDay = cycleDay.clamp(1, cycleLength);
    final derivedStart = today.subtract(Duration(days: safeDay - 1));

    return JadwalPromilSection(
      key: key,
      cycleStartDate: derivedStart,
      cycleLength: cycleLength,
      periodLength: periodLength,
      initialTabIndex: initialTabIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    final schedule = JadwalPromilCalculator.calculate(
      cycleStartDate: cycleStartDate,
      cycleLength: cycleLength,
      periodLength: periodLength,
    );

    return JadwalPromilCard(
      schedule: schedule,
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => JadwalPromilDetailPage(
              schedule: schedule,
              initialTabIndex: initialTabIndex,
            ),
          ),
        );
      },
    );
  }
}
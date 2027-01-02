import 'dart:io';

import 'package:flutter/material.dart';
import 'package:ovulla/features/promil/jadwal_promil/model/jadwal_promil_models.dart';
import 'package:ovulla/features/promil/jadwal_promil/screen/widgets/hcg/promil_hcg_palette.dart';

class PromilHcgFormCard extends StatelessWidget {
  final String? scanPath;
  final TestResultStatus? detectedResult;
  final bool isAnalyzing;
  final TimeOfDay time;
  final VoidCallback onRescan;
  final VoidCallback onPickTime;
  final VoidCallback onSave;

  const PromilHcgFormCard({
    super.key,
    required this.scanPath,
    required this.detectedResult,
    required this.isAnalyzing,
    required this.time,
    required this.onRescan,
    required this.onPickTime,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    final isPositive = detectedResult == TestResultStatus.positif;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: PromilHcgPalette.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Hasil Analisis Tes hCG',
                style: PromilHcgPalette.font(15.5, FontWeight.w800),
              ),
              TextButton(
                onPressed: onRescan,
                child: Text(
                  'Scan Ulang',
                  style: PromilHcgPalette.font(
                    12.5,
                    FontWeight.w700,
                    color: PromilHcgPalette.peakPink,
                  ),
                ),
              ),
            ],
          ),
          if (scanPath != null) ...[
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.file(
                File(scanPath!),
                width: double.infinity,
                height: 64,
                fit: BoxFit.cover,
              ),
            ),
          ],
          const SizedBox(height: 12),
          if (isAnalyzing)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: PromilHcgPalette.surfaceSoft,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: PromilHcgPalette.cardBorder),
              ),
              child: Row(
                children: [
                  const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: PromilHcgPalette.peakPink,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'AI sedang membaca garis hasil tes hCG...',
                    style: PromilHcgPalette.font(
                      12.5,
                      FontWeight.w600,
                      color: PromilHcgPalette.slateBlue,
                    ),
                  ),
                ],
              ),
            )
          else if (detectedResult != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: isPositive
                    ? PromilHcgPalette.positiveBg
                    : PromilHcgPalette.pinkSoft,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isPositive
                      ? PromilHcgPalette.positiveBorder
                      : PromilHcgPalette.peakPink.withValues(alpha: 0.35),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Hasil terbaca AI',
                    style: PromilHcgPalette.font(
                      12.5,
                      FontWeight.w600,
                      color: PromilHcgPalette.slateBlue,
                    ),
                  ),
                  Text(
                    detectedResult!.label,
                    style: PromilHcgPalette.font(
                      13.5,
                      FontWeight.w800,
                      color: isPositive
                          ? PromilHcgPalette.positiveGreen
                          : PromilHcgPalette.peakPink,
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 14),
          InkWell(
            onTap: onPickTime,
            borderRadius: BorderRadius.circular(14),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: PromilHcgPalette.surfaceSoft,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: PromilHcgPalette.cardBorder),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Jam melakukan tes hCG',
                    style: PromilHcgPalette.font(
                      12.5,
                      FontWeight.w600,
                      color: PromilHcgPalette.mutedGrey,
                    ),
                  ),
                  Text(
                    PromilHcgPalette.formatClock(time),
                    style: PromilHcgPalette.font(13.5, FontWeight.w800),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            height: 46,
            child: ElevatedButton(
              onPressed: isAnalyzing ? null : onSave,
              style: ElevatedButton.styleFrom(
                backgroundColor: PromilHcgPalette.navy,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: Text(
                'Simpan',
                style: PromilHcgPalette.font(
                  13.5,
                  FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
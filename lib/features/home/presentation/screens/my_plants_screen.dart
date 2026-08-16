import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:percent_indicator/percent_indicator.dart';

import '../../data/services/plant_service.dart';
import '../../data/models/plant_model.dart';
import 'add_plant_profile_screen.dart';
import 'plant_details_screen.dart';

const _kDark   = Color(0xFF2D6A4F);
const _kMed    = Color(0xFF52B788);
const _kLight  = Color(0xFFD8F3DC);
const _kBg     = Color(0xFFF2F7EE);
const _kText   = Color(0xFF1B3A2D);

class MyPlantsScreen extends StatelessWidget {
  final bool isTab;
  const MyPlantsScreen({super.key, this.isTab = false});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _kBg,
      body: SafeArea(
        child: Column(
          children: [
            // ── Header ────────────────────────────────────────────────────
            Container(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [_kDark, _kMed],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
              ),
              child: Row(
                children: [
                  if (!isTab) ...[
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 22),
                    ),
                    SizedBox(width: 14),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('My Plants 🌿',
                            style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                        Text('Track & care for your plants',
                            style: TextStyle(color: Colors.white70, fontSize: 13)),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => const AddPlantProfileScreen())),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(Icons.add, color: Colors.white, size: 24),
                    ),
                  ),
                ],
              ),
            ),

            // ── Plant list ────────────────────────────────────────────────
            Expanded(
              child: StreamBuilder<List<PlantModel>>(
                stream: PlantService().getUserPlantsStream(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Center(child: CircularProgressIndicator(color: _kMed));
                  }

                  final userPlants = snapshot.data ?? [];
                  final allPlants = [...userPlants];

                  if (allPlants.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.local_florist_outlined, size: 64, color: _kMed),
                          SizedBox(height: 16),
                          Text('No plants yet', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: _kDark)),
                          SizedBox(height: 8),
                          Text('Add your first plant to start tracking', style: TextStyle(color: Colors.grey)),
                          SizedBox(height: 20),
                          ElevatedButton.icon(
                            onPressed: () => Navigator.push(context,
                                MaterialPageRoute(builder: (_) => const AddPlantProfileScreen())),
                            icon: Icon(Icons.add),
                            label: Text('Add Plant'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _kDark,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  // Overall garden health banner
                  final avgScore = allPlants.isEmpty
                      ? 0
                      : allPlants.map((p) => p.healthScore).reduce((a, b) => a + b) ~/
                          allPlants.length;
                  int avgColorVal;
                  if (avgScore >= 80) avgColorVal = 0xFF52B788;
                  else if (avgScore >= 60) avgColorVal = 0xFF97B647;
                  else if (avgScore >= 40) avgColorVal = 0xFFE8935A;
                  else avgColorVal = 0xFFE85A5A;

                  return Column(
                    children: [
                      // Garden health summary card
                      Container(
                        margin: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Color(avgColorVal).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: Color(avgColorVal).withOpacity(0.3)),
                        ),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 56, height: 56,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  CircularProgressIndicator(
                                    value: avgScore / 100,
                                    strokeWidth: 5,
                                    backgroundColor: Color(avgColorVal).withOpacity(0.2),
                                    valueColor: AlwaysStoppedAnimation<Color>(Color(avgColorVal)),
                                  ),
                                  Text('$avgScore',
                                      style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.bold,
                                          color: Color(avgColorVal))),
                                ],
                              ),
                            ),
                            SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Garden Health',
                                      style: TextStyle(fontWeight: FontWeight.bold, color: _kText, fontSize: 14)),
                                  SizedBox(height: 3),
                                  Text(
                                    avgScore >= 80
                                        ? 'Your garden is thriving! 🌿'
                                        : avgScore >= 60
                                            ? 'Looking good, a few plants need care'
                                            : 'Some plants need attention today',
                                    style: TextStyle(color: Color(avgColorVal), fontSize: 12),
                                  ),
                                ],
                              ),
                            ),
                            Text('${allPlants.length} plants',
                                style: TextStyle(color: Colors.grey, fontSize: 11)),
                          ],
                        ),
                      ),
                      Expanded(
                        child: ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: allPlants.length,
                          itemBuilder: (context, index) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 14),
                              child: _PlantCard(plant: allPlants[index]),
                            );
                          },
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlantCard extends StatelessWidget {
  final PlantModel plant;
  const _PlantCard({required this.plant});

  Widget _plantImage() {
    const size = 90.0;
    if (plant.imageUrl.isNotEmpty) {
      return CachedNetworkImage(imageUrl: plant.imageUrl, width: size, height: size, fit: BoxFit.cover,
          errorWidget: (_, __, ___) => _placeholder(size));
    }
    if (plant.imagePath.startsWith('assets/')) {
      return Image.asset(plant.imagePath, width: size, height: size, fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _placeholder(size));
    }
    if (plant.imagePath.isNotEmpty) {
      return Image.file(File(plant.imagePath), width: size, height: size, fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _placeholder(size));
    }
    return _placeholder(size);
  }

  Widget _placeholder(double size) => Container(
    width: size, height: size, color: _kLight,
    child: Icon(Icons.local_florist_outlined, color: _kMed, size: 36),
  );

  @override
  Widget build(BuildContext context) {
    final daysLeft = plant.daysUntilWatering;

    return GestureDetector(
      onTap: () => Navigator.push(context,
          MaterialPageRoute(builder: (_) => PlantDetailsScreen(plant: plant))),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.07), blurRadius: 12, offset: const Offset(0, 4))],
        ),
        child: Column(
          children: [
            // ── Top: image + info ──────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: _plantImage(),
                  ),
                  SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(plant.name,
                                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: _kText)),
                            ),
                            // ── Health Score badge ──────────────────────
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: Color(plant.healthColorValue).withOpacity(0.15),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.favorite_rounded,
                                      size: 11, color: Color(plant.healthColorValue)),
                                  SizedBox(width: 4),
                                  Text('${plant.healthScore}%',
                                      style: TextStyle(
                                          color: Color(plant.healthColorValue),
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold)),
                                ],
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(Icons.location_on_outlined, size: 13, color: Colors.grey),
                            SizedBox(width: 3),
                            Text(plant.room, style: TextStyle(fontSize: 12, color: Colors.grey)),
                          ],
                        ),
                        SizedBox(height: 8),
                        // Water level bar
                        Row(
                          children: [
                            Icon(Icons.water_drop_rounded, size: 14, color: Color(0xFF3A9EDD)),
                            SizedBox(width: 4),
                            Expanded(
                              child: LinearPercentIndicator(
                                padding: EdgeInsets.zero,
                                lineHeight: 6,
                                percent: plant.waterLevel.clamp(0.0, 1.0),
                                backgroundColor: const Color(0xFFE3F4FF),
                                progressColor: const Color(0xFF3A9EDD),
                                barRadius: const Radius.circular(4),
                              ),
                            ),
                            SizedBox(width: 6),
                            Text('${(plant.waterLevel * 100).toInt()}%',
                                style: TextStyle(fontSize: 11, color: Color(0xFF3A9EDD))),
                          ],
                        ),
                        SizedBox(height: 4),
                        // Light level bar
                        Row(
                          children: [
                            Icon(Icons.wb_sunny_rounded, size: 14, color: Color(0xFFFFB547)),
                            SizedBox(width: 4),
                            Expanded(
                              child: LinearPercentIndicator(
                                padding: EdgeInsets.zero,
                                lineHeight: 6,
                                percent: plant.lightLevel.clamp(0.0, 1.0),
                                backgroundColor: const Color(0xFFFFF3E0),
                                progressColor: const Color(0xFFFFB547),
                                barRadius: const Radius.circular(4),
                              ),
                            ),
                            SizedBox(width: 6),
                            Text('${(plant.lightLevel * 100).toInt()}%',
                                style: TextStyle(fontSize: 11, color: Color(0xFFFFB547))),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // ── Bottom: watering info ──────────────────────────────────────
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: plant.needsWater ? const Color(0xFFFFF3E8) : _kLight,
                borderRadius: const BorderRadius.vertical(bottom: Radius.circular(20)),
              ),
              child: Row(
                children: [
                  Icon(
                    plant.needsWater ? Icons.water_drop_rounded : Icons.check_circle_outline,
                    size: 16,
                    color: plant.needsWater ? const Color(0xFFE8935A) : _kMed,
                  ),
                  SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      plant.needsWater
                          ? 'Needs water today!'
                          : 'Next watering in $daysLeft day${daysLeft == 1 ? '' : 's'}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: plant.needsWater ? const Color(0xFFE8935A) : _kDark,
                      ),
                    ),
                  ),
                  Text(plant.lightRequirement + ' light',
                      style: TextStyle(fontSize: 11, color: Colors.grey)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

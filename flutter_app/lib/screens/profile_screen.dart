import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/app_state.dart';

/// Plant Profile & Soil Setup — species, soil compactness, irrigation frequency.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  static const _soils = ['High clay', 'Dense topsoil', 'Loam', 'Sandy'];
  static const _species = ['Tomato', 'Pepper', 'Lettuce', 'Ornamental', 'Herbs'];

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final p = state.profile;

    return Scaffold(
      appBar: AppBar(title: const Text('Plant Profile & Soil Setup')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Plant species',
                      style: TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  DropdownButton<String>(
                    isExpanded: true,
                    value: p.species,
                    items: _species
                        .map((s) =>
                            DropdownMenuItem(value: s, child: Text(s)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) {
                        p.species = v;
                        state.updateProfile();
                      }
                    },
                  ),
                  const SizedBox(height: 16),
                  const Text('Soil compactness / type',
                      style: TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: _soils
                        .map((s) => ChoiceChip(
                              label: Text(s),
                              selected: p.soilType == s,
                              onSelected: (_) {
                                p.soilType = s;
                                state.updateProfile();
                              },
                            ))
                        .toList(),
                  ),
                ],
              ),
            ),
          ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Irrigation frequency: ${p.irrigationTimesPerDay}× / day',
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  Slider(
                    value: p.irrigationTimesPerDay.toDouble(),
                    min: 1,
                    max: 6,
                    divisions: 5,
                    label: '${p.irrigationTimesPerDay}',
                    onChanged: (v) {
                      p.irrigationTimesPerDay = v.round();
                      state.updateProfile();
                    },
                  ),
                  Text(
                    'Denser soils (high clay / dense topsoil) benefit from '
                    'longer, more frequent pre-watering aeration.',
                    style: TextStyle(
                        color: Colors.grey.shade600, fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

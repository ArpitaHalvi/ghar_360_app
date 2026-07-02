import 'package:flutter/material.dart';
import '../models/tour_model.dart';

// ─────────────────────────────────────────────────────────────────────────────
// TRUE 360° EQUIRECTANGULAR HOUSE INTERIOR IMAGES
// Source: Poly Haven (polyhaven.com) — 100% free, CC0 licensed
//
// MORE FREE 360° INTERIOR IMAGES:
//   • https://polyhaven.com/hdris  (filter by "Indoor")
//   • https://www.hdri-hub.com/free-samples
//   • https://dl.polyhaven.org/file/ph-assets/HDRIs/extra/Panorama_Photos/
//   • https://momento360.com/explore  (free hosting + download)
//   • https://kuula.co/explore  (search "house interior")
// ─────────────────────────────────────────────────────────────────────────────

final List<TourScene> tourScenes = [
  TourScene(
    id: 'living_room',
    title: 'Living Room',
    description: 'Main living area — look around to explore',
    imageUrl:
    'https://dl.polyhaven.org/file/ph-assets/HDRIs/extra/Panorama_Photos/lebombo_1k.jpg',
    hotspots: [
      Hotspot(
        targetSceneId: 'kitchen',
        longitude: 45.0,
        latitude: -10.0,
        label: 'Kitchen',
        icon: Icons.kitchen,
      ),
      Hotspot(
        targetSceneId: 'bedroom',
        longitude: -90.0,
        latitude: -8.0,
        label: 'Bedroom',
        icon: Icons.bed,
      ),
      Hotspot(
        targetSceneId: 'bathroom',
        longitude: 160.0,
        latitude: -12.0,
        label: 'Bathroom',
        icon: Icons.bathroom,
      ),
    ],
  ),
  TourScene(
    id: 'kitchen',
    title: 'Kitchen',
    description: 'Modern kitchen with full 360° view',
    imageUrl:
    'https://dl.polyhaven.org/file/ph-assets/HDRIs/extra/Panorama_Photos/brown_photostudio_02_1k.jpg',
    hotspots: [
      Hotspot(
        targetSceneId: 'living_room',
        longitude: -135.0,
        latitude: -8.0,
        label: 'Living Room',
        icon: Icons.weekend,
      ),
      Hotspot(
        targetSceneId: 'bedroom',
        longitude: 60.0,
        latitude: -10.0,
        label: 'Bedroom',
        icon: Icons.bed,
      ),
    ],
  ),
  TourScene(
    id: 'bedroom',
    title: 'Master Bedroom',
    description: 'Cozy master bedroom with panoramic view',
    imageUrl:
    'https://dl.polyhaven.org/file/ph-assets/HDRIs/extra/Panorama_Photos/lythwood_lounge_1k.jpg',
    hotspots: [
      Hotspot(
        targetSceneId: 'living_room',
        longitude: 30.0,
        latitude: -10.0,
        label: 'Living Room',
        icon: Icons.weekend,
      ),
      Hotspot(
        targetSceneId: 'bathroom',
        longitude: -50.0,
        latitude: -8.0,
        label: 'Bathroom',
        icon: Icons.bathroom,
      ),
      Hotspot(
        targetSceneId: 'kitchen',
        longitude: 150.0,
        latitude: -12.0,
        label: 'Kitchen',
        icon: Icons.kitchen,
      ),
    ],
  ),
  TourScene(
    id: 'bathroom',
    title: 'Bathroom',
    description: 'Spacious bathroom with natural light',
    imageUrl:
    'https://dl.polyhaven.org/file/ph-assets/HDRIs/extra/Panorama_Photos/leadenhall_market_1k.jpg',
    hotspots: [
      Hotspot(
        targetSceneId: 'bedroom',
        longitude: 90.0,
        latitude: -10.0,
        label: 'Bedroom',
        icon: Icons.bed,
      ),
      Hotspot(
        targetSceneId: 'living_room',
        longitude: -120.0,
        latitude: -8.0,
        label: 'Living Room',
        icon: Icons.weekend,
      ),
    ],
  ),
];

TourScene? findScene(String id) {
  try {
    return tourScenes.firstWhere((s) => s.id == id);
  } catch (_) {
    return null;
  }
}
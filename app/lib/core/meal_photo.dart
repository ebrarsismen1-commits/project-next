// D-084 photo meal analysis: the Dart side of the native picker (ios/Runner/AppDelegate.swift, MealPhotoBridge)
// and the upload. The bridge returns a JPEG redrawn at most 1024 px with no EXIF; nothing here keeps the bytes
// after the request (no file, no cache).
import 'package:dio/dio.dart' show DioMediaType, FormData, MultipartFile;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'api.dart';

enum MealPhotoSource { camera, library }

/// The device side; tests replace it with a fake.
abstract class MealPhotoPicker {
  /// The cleaned JPEG, or null when the user cancels. Throws [PlatformException] `camera_unavailable`.
  Future<Uint8List?> pick(MealPhotoSource source);
}

class ChannelMealPhotoPicker implements MealPhotoPicker {
  const ChannelMealPhotoPicker();
  static const _channel = MethodChannel('project_next/meal_photo');

  @override
  Future<Uint8List?> pick(MealPhotoSource source) =>
      _channel.invokeMethod<Uint8List>('pick', {
        'source': source == MealPhotoSource.camera ? 'camera' : 'library',
      });
}

final mealPhotoPickerProvider = Provider<MealPhotoPicker>(
  (_) => const ChannelMealPhotoPicker(),
);

/// One editable suggestion from the server (an estimate, never a measurement).
class PhotoCandidate {
  PhotoCandidate.fromJson(Map j)
    : name = j['name'] as String,
      foodId = j['food_id'] as String?,
      estimatedGrams = (j['grams'] as num).toDouble(),
      grams = (j['grams'] as num).toDouble(),
      kcal = (j['kcal'] as num).toDouble(),
      protein = (j['protein'] as num).toDouble(),
      carb = (j['carb'] as num).toDouble(),
      fat = (j['fat'] as num).toDouble(),
      confidence = (j['confidence'] as num).toDouble().clamp(0, 1);

  String name;
  double grams;
  final String? foodId;
  final double estimatedGrams, kcal, protein, carb, fat, confidence;

  /// Nutrients follow the edited grams (the server recomputes catalogue foods from its own values).
  double get _k => estimatedGrams > 0 ? grams / estimatedGrams : 0;

  bool get valid => name.trim().isNotEmpty && grams > 0 && grams <= 3000;

  /// The `POST /fuel/logs` body for this item (source PHOTO_ESTIMATE).
  Map<String, Object?> logBody(String localDate, String meal) => {
    'local_date': localDate,
    'meal': meal,
    'source': 'PHOTO_ESTIMATE',
    'grams': grams,
    'name': name.trim(),
    if (foodId != null) 'food_id': foodId,
    if (foodId == null) ...{
      'kcal': kcal * _k,
      'protein': protein * _k,
      'carb': carb * _k,
      'fat': fat * _k,
    },
  };
}

/// Whether to show "Add from photo": the server has a provider and the account is not a minor.
Future<bool> mealPhotoAvailable(Api api) async {
  try {
    final r = await api.get('/fuel/photo-analyses/status') as Map;
    return r['available'] == true;
  } catch (_) {
    return false; // an older server, offline, or off: no entry point
  }
}

Future<List<PhotoCandidate>> analyzeMealPhoto(Api api, Uint8List jpeg) async {
  final form = FormData.fromMap({
    'image': MultipartFile.fromBytes(
      jpeg,
      filename: 'meal.jpg',
      contentType: DioMediaType('image', 'jpeg'),
    ),
  });
  final r = await api.post('/fuel/photo-analyses', form) as Map;
  return [
    for (final c in r['candidates'] as List) PhotoCandidate.fromJson(c as Map),
  ];
}

import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';

class TFLiteClassificationResult {
  const TFLiteClassificationResult({required this.label, required this.score});

  final String label;

  /// 0..1
  final double score;

  int get scorePercent => (score * 100).round().clamp(0, 100);
}

class TFLiteClassifier {
  TFLiteClassifier._();

  static final TFLiteClassifier instance = TFLiteClassifier._();

  // Confirmed order from model:
  //   sigmoid < 0.5  →  index 0  →  Open Manhole
  //   sigmoid ≥ 0.5  →  index 1  →  Pothole
  // Swap these two strings if predictions are still reversed.
  static const List<String> _labels = <String>['Open Manhole', 'Pothole'];

  Interpreter? _interpreter;
  List<int>? _inputShape;
  List<int>? _outputShape;
  String? _inputTypeName;
  String? _outputTypeName;

  Future<void> _ensureLoaded() async {
    if (_interpreter != null) return;

    final interpreter = await Interpreter.fromAsset('lib/assets/model.tflite');

    final inputTensor = interpreter.getInputTensor(0);
    final outputTensor = interpreter.getOutputTensor(0);

    _interpreter = interpreter;
    _inputShape = inputTensor.shape;
    _outputShape = outputTensor.shape;
    _inputTypeName = inputTensor.type.toString();
    _outputTypeName = outputTensor.type.toString();

    debugPrint('╔══ TFLite model loaded ══════════════════════════════════');
    debugPrint('║  Input  shape : $_inputShape');
    debugPrint('║  Input  type  : $_inputTypeName');
    debugPrint('║  Output shape : $_outputShape');
    debugPrint('║  Output type  : $_outputTypeName');
    debugPrint('╚════════════════════════════════════════════════════════');
  }

  Future<TFLiteClassificationResult> classifyImagePath(String imagePath) async {
    await _ensureLoaded();
    final interpreter = _interpreter!;

    final inputShape = _inputShape!;
    if (inputShape.length != 4) {
      throw StateError('Unexpected input tensor shape: $inputShape');
    }

    final height = inputShape[1];
    final width = inputShape[2];
    final channels = inputShape[3];
    if (channels != 3) {
      throw StateError('Expected 3-channel RGB input, got $channels channels');
    }

    // ── Decode, fix EXIF orientation, ensure RGB ───────────────────────────
    final bytes = await File(imagePath).readAsBytes();
    img.Image? decoded = img.decodeImage(bytes);
    if (decoded == null) {
      throw StateError('Could not decode image: $imagePath');
    }

    // Bake EXIF rotation so portrait phone photos are upright.
    decoded = img.bakeOrientation(decoded);

    // Strip alpha channel if present (RGBA → RGB).
    if (decoded.numChannels != 3) {
      decoded = decoded.convert(numChannels: 3);
    }

    final resized = img.copyResize(
      decoded,
      width: width,
      height: height,
      interpolation: img.Interpolation.linear,
    );

    // ── Debug: sample pixel BEFORE normalization ───────────────────────────
    final samplePixel = resized.getPixel(width ~/ 2, height ~/ 2);
    debugPrint(
      '║  Centre pixel (raw): R=${samplePixel.r.toInt()} G=${samplePixel.g.toInt()} B=${samplePixel.b.toInt()}',
    );

    // ── Run inference ──────────────────────────────────────────────────────
    final input = _buildInput(resized, height: height, width: width);
    final output = _buildOutputBuffer();

    interpreter.run(input, output);

    // ── Post-process ───────────────────────────────────────────────────────
    final raw = _flattenOutput(output);
    debugPrint('╔══ TFLite raw output ════════════════════════════════════');
    debugPrint('║  raw values : $raw');
    debugPrint('╚════════════════════════════════════════════════════════');

    if (raw.isEmpty) {
      throw StateError('Model returned empty output for: $imagePath');
    }

    return _interpretOutput(raw);
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Output interpretation
  // ─────────────────────────────────────────────────────────────────────────

  TFLiteClassificationResult _interpretOutput(List<double> raw) {
    // Binary sigmoid: single output value in [0, 1].
    if (raw.length == 1) {
      final sig = raw[0].clamp(0.0, 1.0);
      if (sig >= 0.5) {
        final label = _labels.length > 1 ? _labels[1] : _labels[0];
        debugPrint('TFLite: binary sigmoid=$sig → $label');
        return TFLiteClassificationResult(label: label, score: sig);
      } else {
        final label = _labels[0];
        final score = 1.0 - sig;
        debugPrint('TFLite: binary sigmoid=$sig → $label');
        return TFLiteClassificationResult(label: label, score: score);
      }
    }

    // Multi-class: apply softmax if not already probabilities.
    final allInRange = raw.every((v) => v >= 0.0 && v <= 1.0);
    final sum = raw.fold<double>(0, (s, v) => s + v);
    final probs =
        (allInRange && (sum - 1.0).abs() < 0.05) ? raw : _softmax(raw);

    var bestIdx = 0;
    var bestScore = probs[0];
    for (var i = 1; i < probs.length; i++) {
      if (probs[i] > bestScore) {
        bestScore = probs[i];
        bestIdx = i;
      }
    }

    final label = bestIdx < _labels.length ? _labels[bestIdx] : 'Unknown ($bestIdx)';
    debugPrint('TFLite: bestIdx=$bestIdx → $label (${(bestScore * 100).round()}%)');
    return TFLiteClassificationResult(label: label, score: bestScore);
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Input building  –  normalization options
  //
  //  Most custom Keras models are trained with ONE of these three:
  //    A)  pixel / 255.0              →  values in [0 , 1]
  //    B)  (pixel / 127.5) − 1        →  values in [−1, 1]   (MobileNet)
  //    C)  raw pixel as float          →  values in [0 ,255]
  //
  //  To test option C: change `_normalize` to `NormMode.raw`.
  //  To test option A: change `_normalize` to `NormMode.zeroOne`.
  //  Current default: zeroOne (A) — most common for custom CNNs.
  // ─────────────────────────────────────────────────────────────────────────

  // Matches Python training: tf.keras.preprocessing.image.img_to_array
  // returns raw 0–255 float values with NO rescaling.
  static const _NormMode _normalize = _NormMode.raw;

  Object _buildInput(
    img.Image image, {
    required int height,
    required int width,
  }) {
    final typeName = (_inputTypeName ?? 'float32').toLowerCase();

    if (typeName.contains('float')) {
      final input = List.generate(
        1,
        (_) => List.generate(
          height,
          (_) => List.generate(width, (_) => List.filled(3, 0.0)),
        ),
        growable: false,
      );
      for (var y = 0; y < height; y++) {
        for (var x = 0; x < width; x++) {
          final pixel = image.getPixel(x, y);
          final r = pixel.r.toDouble();
          final g = pixel.g.toDouble();
          final b = pixel.b.toDouble();

          switch (_normalize) {
            case _NormMode.zeroOne:
              input[0][y][x][0] = r / 255.0;
              input[0][y][x][1] = g / 255.0;
              input[0][y][x][2] = b / 255.0;
            case _NormMode.mobileNet:
              input[0][y][x][0] = (r / 127.5) - 1.0;
              input[0][y][x][1] = (g / 127.5) - 1.0;
              input[0][y][x][2] = (b / 127.5) - 1.0;
            case _NormMode.raw:
              input[0][y][x][0] = r;
              input[0][y][x][1] = g;
              input[0][y][x][2] = b;
          }
        }
      }
      debugPrint('║  Norm mode: $_normalize | sample pixel normalised: '
          '[${input[0][height ~/ 2][width ~/ 2][0].toStringAsFixed(3)}, '
          '${input[0][height ~/ 2][width ~/ 2][1].toStringAsFixed(3)}, '
          '${input[0][height ~/ 2][width ~/ 2][2].toStringAsFixed(3)}]');
      return input;
    }

    if (typeName.contains('uint8') || typeName.contains('uint')) {
      final input = List.generate(
        1,
        (_) => List.generate(
          height,
          (_) => List.generate(width, (_) => List.filled(3, 0)),
        ),
        growable: false,
      );
      for (var y = 0; y < height; y++) {
        for (var x = 0; x < width; x++) {
          final pixel = image.getPixel(x, y);
          input[0][y][x][0] = pixel.r.toInt();
          input[0][y][x][1] = pixel.g.toInt();
          input[0][y][x][2] = pixel.b.toInt();
        }
      }
      return input;
    }

    if (typeName.contains('int8')) {
      final input = List.generate(
        1,
        (_) => List.generate(
          height,
          (_) => List.generate(width, (_) => List.filled(3, 0)),
        ),
        growable: false,
      );
      for (var y = 0; y < height; y++) {
        for (var x = 0; x < width; x++) {
          final pixel = image.getPixel(x, y);
          input[0][y][x][0] = (pixel.r.toInt() - 128).clamp(-128, 127);
          input[0][y][x][1] = (pixel.g.toInt() - 128).clamp(-128, 127);
          input[0][y][x][2] = (pixel.b.toInt() - 128).clamp(-128, 127);
        }
      }
      return input;
    }

    throw StateError('Unsupported input tensor type: ${_inputTypeName ?? 'unknown'}');
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Output buffer construction
  // ─────────────────────────────────────────────────────────────────────────

  Object _buildOutputBuffer() {
    final shape = _outputShape;
    final typeName = (_outputTypeName ?? 'float32').toLowerCase();

    if (shape == null || shape.isEmpty) {
      return [List.filled(_labels.length, 0.0)];
    }

    final total = shape.fold<int>(1, (p, e) => p * e);

    if (typeName.contains('float')) {
      if (shape.length == 2) {
        return List.generate(shape[0], (_) => List<double>.filled(shape[1], 0.0));
      }
      if (shape.length == 1) {
        return List<double>.filled(shape[0], 0.0);
      }
      return Float32List(total);
    }

    if (shape.length == 2) {
      return List.generate(shape[0], (_) => List<int>.filled(shape[1], 0));
    }
    if (shape.length == 1) {
      return List<int>.filled(shape[0], 0);
    }
    return List<int>.filled(total, 0);
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Helpers
  // ─────────────────────────────────────────────────────────────────────────

  List<double> _flattenOutput(Object output) {
    if (output is List) {
      if (output.isNotEmpty && output.first is List) {
        final first = output.first as List;
        return first.map((e) => (e as num).toDouble()).toList(growable: false);
      }
      return output.map((e) => (e as num).toDouble()).toList(growable: false);
    }
    if (output is Float32List) {
      return output.map((e) => e.toDouble()).toList(growable: false);
    }
    debugPrint('TFLite: unknown output type ${output.runtimeType}');
    return const <double>[];
  }

  List<double> _softmax(List<double> logits) {
    final maxLogit = logits.reduce(math.max);
    final exps = logits.map((v) => math.exp(v - maxLogit)).toList();
    final sum = exps.fold<double>(0, (p, e) => p + e);
    if (sum == 0) return List<double>.filled(logits.length, 1.0 / logits.length);
    return exps.map((e) => e / sum).toList(growable: false);
  }
}

enum _NormMode { zeroOne, mobileNet, raw }

import 'dart:async';
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:verya_ai/services/gemini_vision_services.dart';

class AsistanServices {
  final GeminiVisionServices geminiService = GeminiVisionServices();

  bool _isWorking = false;
  bool _isAnalyzing = false;
  bool _sallamaBeklemede = false;

  StreamSubscription? _akselerometerSubscription;

  Future<void> analyzeFrame(CameraController camera,
      {Function(String)? onResult, Function(bool)? onLoading}) async {
    /*
    _isWorking = true;
    

    while(_isWorking) {


      if (!camera.value.isInitialized || _isAnalyzing) {
        await Future.delayed(Duration(milliseconds: 500));
        continue;
      }


      _isAnalyzing = true;
      onLoading?.call(true);


      try {
        XFile image = await camera.takePicture();
        String result = await geminiService.engelTespiti(image);


        debugPrint("<<<<<<<<<<<<<<<<<<<<< RESULT >>>>>>>>>>>>>>>>>>>");
        debugPrint(result);
        debugPrint("<<<<<<<<<<<<<<<<<<<<< RESULT >>>>>>>>>>>>>>>>>>>");

        onResult?.call(result);



        await File(image.path).delete();

      }catch(e){
        debugPrint("Error analyzing frame: $e");

      }finally{
        _isAnalyzing = false;
        onLoading?.call(false);
      }

      await Future.delayed(Duration(seconds: 4));

      
    }
    */
  }

  Future<void> manualAnalyze(CameraController camera,
      {Function(String)? onResult, Function(bool)? onLoading}) async {
    if (_isAnalyzing) return;
    _isAnalyzing = true;
    onLoading?.call(true);

    try {
      XFile image = await camera.takePicture();
      String result = await geminiService.engelTespiti(image);

      debugPrint("<<<<<<<<<<<<<<<<<<<<< Manual RESULT >>>>>>>>>>>>>>>>>>>");
      debugPrint(result);
      debugPrint("<<<<<<<<<<<<<<<<<<<<< Manual RESULT >>>>>>>>>>>>>>>>>>>");

      onResult?.call(result);
      await File(image.path).delete();
    } catch (e) {
      debugPrint("Error analyzing frame: $e");
    } finally {
      _isAnalyzing = false;
      onLoading?.call(false);
    }
  }

  void sallamaDinle(
    CameraController camera, {
    required Function(String nesne) onNesneBulundu,
    required Function() onSallamaBasladi,
    required Function(bool) onLoading,
  }) {
    double _sonX = 0, _sonY = 0, _sonZ = 0;

    _akselerometerSubscription =
        accelerometerEventStream().listen((event) async {
      final dx = (event.x - _sonX).abs();
      final dy = (event.y - _sonY).abs();
      final dz = (event.z - _sonZ).abs();

      _sonX = event.x;
      _sonY = event.y;
      _sonZ = event.z;

      if ((dx + dy + dz) > 20 && !_sallamaBeklemede && !_isAnalyzing) {
        _sallamaBeklemede = true;
        onSallamaBasladi();

        debugPrint("Sallama algılandı, nesne bekleniyor...");

        await Future.delayed(const Duration(seconds: 3));

        _isAnalyzing = true;
        onLoading(true);

        try {
          XFile image = await camera.takePicture();
          String result = await geminiService.nesneTespiti(image);

          debugPrint("<<<<<<<<<<<<<<<<<<<<< NESNE RESULT >>>>>>>>>>>>>>>>>>>");
          debugPrint(result);
          debugPrint("<<<<<<<<<<<<<<<<<<<<< NESNE RESULT >>>>>>>>>>>>>>>>>>>");

          if (result != "Yok" && !result.startsWith("Hata")) {
            onNesneBulundu(result);
          }

          await File(image.path).delete();
        } catch (e) {
          debugPrint("Nesne tespit hatası: $e");
        } finally {
          _isAnalyzing = false;
          onLoading(false);
          await Future.delayed(const Duration(seconds: 3));
          _sallamaBeklemede = false;
        }
      }
    });
  }

  void sallamayiDurdur() {
    _akselerometerSubscription?.cancel();
    _akselerometerSubscription = null;
  }

  void stop() {
    _isWorking = false;
  }
}
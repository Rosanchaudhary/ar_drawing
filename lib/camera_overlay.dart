//camera_overlay.dart
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

class CameraOverlayPage extends StatefulWidget {
  final List<CameraDescription> cameras;

  final XFile overlayImage;

  const CameraOverlayPage({
    super.key,
    required this.cameras,
    required this.overlayImage,
  });

  @override
  State<CameraOverlayPage> createState() => _CameraOverlayPageState();
}

class _CameraOverlayPageState extends State<CameraOverlayPage> {
  late CameraController _controller;
  double _opacity = 0.5;

  double _scale = 1.0;
  double _previousScale = 1.0;

  double _rotation = 0.0;
  double _previousRotation = 0.0;

  Offset _position = Offset.zero;
  Offset _previousPosition = Offset.zero;

  @override
  void initState() {
    super.initState();
    _controller = CameraController(
      widget.cameras.first,
      ResolutionPreset.medium,
    );
    _controller.initialize().then((_) {
      if (!mounted) return;
      setState(() {});
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_controller.value.isInitialized) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      body: Stack(
        children: [
          // Full screen camera preview
          SizedBox(
            width: MediaQuery.of(context).size.width,
            height: MediaQuery.of(context).size.height,
            child: FittedBox(
              fit: BoxFit.cover,
              child: SizedBox(
                width: _controller.value.previewSize!.height,
                height: _controller.value.previewSize!.width,
                child: CameraPreview(_controller),
              ),
            ),
          ),

          // Overlay image
// Overlay image (movable, scalable, rotatable)
          Positioned.fill(
            child: GestureDetector(
              onScaleStart: (details) {
                _previousScale = _scale;
                _previousRotation = _rotation;
                _previousPosition = _position;
              },
              onScaleUpdate: (details) {
                setState(() {
                  _scale = _previousScale * details.scale;
                  _rotation = _previousRotation + details.rotation;
                  _position = _previousPosition + details.focalPointDelta;
                });
              },
              child: Center(
                child: Transform.translate(
                  offset: _position,
                  child: Transform.rotate(
                    angle: _rotation,
                    child: Transform.scale(
                      scale: _scale,
                      child: Opacity(
                        opacity: _opacity,
                        child: Image.file(
                          File(widget.overlayImage.path),
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Opacity slider
          Positioned(
            bottom: 40,
            left: 20,
            right: 20,
            child: Slider(
              value: _opacity,
              min: 0.0,
              max: 1.0,
              onChanged: (value) {
                setState(() => _opacity = value);
              },
            ),
          ),
        ],
      ),
    );
  }
}

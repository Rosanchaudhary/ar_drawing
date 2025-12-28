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

  // Overlay controls
  double _opacity = 0.5;
  double _scale = 1.0;
  double _previousScale = 1.0;
  double _rotation = 0.0;
  double _previousRotation = 0.0;
  Offset _position = Offset.zero;

  Offset _lastFocalPoint = Offset.zero;

  @override
  void initState() {
    super.initState();

    _controller = CameraController(
      widget.cameras.first,
      ResolutionPreset.medium,
      enableAudio: false,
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
          // ================= CAMERA PREVIEW =================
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

          // ================= OVERLAY IMAGE =================
          Positioned.fill(
            child: GestureDetector(
              onScaleStart: (details) {
                _previousScale = _scale;
                _previousRotation = _rotation;
                _lastFocalPoint = details.focalPoint;
              },
              onScaleUpdate: (details) {
                final Offset delta = details.focalPoint - _lastFocalPoint;

                setState(() {
                  _scale = _previousScale * details.scale;
                  _rotation = _previousRotation + details.rotation;
                  _position += delta;
                  _lastFocalPoint = details.focalPoint;
                });
              },
              child: Transform(
                alignment: Alignment.center,
                transform: Matrix4.identity()
                  ..translate(_position.dx, _position.dy)
                  ..rotateZ(_rotation)
                  ..scale(_scale),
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

          // ================= OPACITY SLIDER =================
          Positioned(
            left: 20,
            right: 20,
            bottom: 40,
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

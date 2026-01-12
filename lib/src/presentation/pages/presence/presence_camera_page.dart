import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:checkin/constant/page_const.dart';
import 'package:checkin/main.dart';
import 'package:checkin/src/presentation/cubit/presence/add_presence/add_presence_cubit.dart';
import 'package:checkin/src/presentation/widget/common/appbar_widget.dart';
import 'dart:async';

class PresenceCameraPage extends StatefulWidget {
  final CameraDescription camera = cameras[1];

  PresenceCameraPage({super.key});

  @override
  State<PresenceCameraPage> createState() => _PresenceCameraPageState();
}

class _PresenceCameraPageState extends State<PresenceCameraPage> {
  late CameraController _controller;
  late Future<void> _initializeControllerFuture;
  late Future<XFile> result;

  @override
  void initState() {
    _controller = CameraController(widget.camera, ResolutionPreset.medium);
    _initializeControllerFuture = _controller.initialize();
    super.initState();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      extendBodyBehindAppBar: true,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.black.withOpacity(0.7),
                Colors.transparent,
              ],
            ),
          ),
          child: const CTitleAppBarLight(
            title: 'Foto Presensi',
          ),
        ),
      ),
      body: FutureBuilder(
        future: _initializeControllerFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.done) {
            return _cameraWidget();
          } else {
            return const Center(child: CircularProgressIndicator());
          }
        },
      ),
    );
  }

  Widget _cameraWidget() {
    return Stack(
      fit: StackFit.expand,
      children: [
        // Full screen camera preview
        _buildCameraPreview(),
        
        // Face frame overlay
        CustomPaint(
          painter: FaceFramePainter(),
          child: Container(),
        ),
        
        // Instruction text
        Positioned(
          top: MediaQuery.of(context).padding.top + kToolbarHeight + 24,
          left: 0,
          right: 0,
          child: Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                color: Colors.black54,
              ),
              child: Text(
                'Posisikan wajah di dalam frame',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                    ),
              ),
            ),
          ),
        ),
        
        // Camera button at bottom
        Positioned(
          bottom: 48,
          left: 0,
          right: 0,
          child: Center(
            child: _buildCaptureButton(),
          ),
        ),
      ],
    );
  }

  Widget _buildCameraPreview() {
    final size = MediaQuery.of(context).size;
    final deviceRatio = size.width / size.height;
    
    return FittedBox(
      fit: BoxFit.cover,
      child: SizedBox(
        width: size.width,
        height: size.width * _controller.value.aspectRatio,
        child: CameraPreview(_controller),
      ),
    );
  }

  Widget _buildCaptureButton() {
    return GestureDetector(
      onTap: () async {
        try {
          await _initializeControllerFuture;

          final cameraImage = _controller.takePicture();
          setState(() {
            result = cameraImage;
          });

          if (!mounted) return;

          BlocProvider.of<AddPresenceCubit>(context)
              .capturePresenceSnapshot(image: cameraImage);
          Navigator.pushNamed(context, PageConst.presencePreviewPage);
        } catch (e) {
          print(e);
        }
      },
      child: Container(
        width: 72,
        height: 72,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: Colors.white,
            width: 4,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
          ),
        ),
      ),
    );
  }
}

class FaceFramePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0;

    final shadowPaint = Paint()
      ..color = Colors.black.withOpacity(0.6)
      ..style = PaintingStyle.fill;

    // Calculate oval dimensions for face frame
    final double ovalWidth = size.width * 0.7;
    final double ovalHeight = size.height * 0.45;
    final double left = (size.width - ovalWidth) / 2;
    final double top = (size.height - ovalHeight) / 2 - 50;

    final ovalRect = Rect.fromLTWH(left, top, ovalWidth, ovalHeight);

    // Draw semi-transparent overlay around the frame
    final outerPath = Path()..addRect(Rect.fromLTWH(0, 0, size.width, size.height));
    final innerPath = Path()..addOval(ovalRect);
    final overlayPath = Path.combine(PathOperation.difference, outerPath, innerPath);
    canvas.drawPath(overlayPath, shadowPaint);

    // Draw the face frame oval
    canvas.drawOval(ovalRect, paint);

    // Draw corner indicators
    final cornerLength = 30.0;
    final cornerPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.0
      ..strokeCap = StrokeCap.round;

    // Top-left corner
    canvas.drawLine(
      Offset(left, top + cornerLength),
      Offset(left, top),
      cornerPaint,
    );
    canvas.drawLine(
      Offset(left, top),
      Offset(left + cornerLength, top),
      cornerPaint,
    );

    // Top-right corner
    canvas.drawLine(
      Offset(left + ovalWidth - cornerLength, top),
      Offset(left + ovalWidth, top),
      cornerPaint,
    );
    canvas.drawLine(
      Offset(left + ovalWidth, top),
      Offset(left + ovalWidth, top + cornerLength),
      cornerPaint,
    );

    // Bottom-left corner
    canvas.drawLine(
      Offset(left, top + ovalHeight - cornerLength),
      Offset(left, top + ovalHeight),
      cornerPaint,
    );
    canvas.drawLine(
      Offset(left, top + ovalHeight),
      Offset(left + cornerLength, top + ovalHeight),
      cornerPaint,
    );

    // Bottom-right corner
    canvas.drawLine(
      Offset(left + ovalWidth - cornerLength, top + ovalHeight),
      Offset(left + ovalWidth, top + ovalHeight),
      cornerPaint,
    );
    canvas.drawLine(
      Offset(left + ovalWidth, top + ovalHeight - cornerLength),
      Offset(left + ovalWidth, top + ovalHeight),
      cornerPaint,
    );
  }

  @override
  bool shouldRepaint(FaceFramePainter oldDelegate) => false;
}
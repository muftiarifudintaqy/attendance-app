import 'package:card_loading/card_loading.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:checkin/src/presentation/cubit/presence/add_presence/add_presence_state.dart';
import 'package:checkin/src/presentation/styles/color_style.dart';
import 'package:checkin/src/presentation/widget/common/appbar_widget.dart';
import 'package:checkin/utils/geo_util.dart';

import '../../../domain/entities/presence_entity.dart';
import '../../cubit/presence/add_presence/add_presence_cubit.dart';

class PresencePreviewPage extends StatelessWidget {

  const PresencePreviewPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<AddPresenceCubit, AddPresenceState>(
      listener: (context, presenceState){
        if (presenceState is AddPresenceSuccess) {
          Navigator.popUntil(context, (route) => route.isFirst);
          ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Presensi berhasil')));
        }
        if (presenceState is AddPresenceFailure) {
          Navigator.pop(context);
          final failMessage = presenceState.message;
          ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Terjadi kesalahan: $failMessage')));
        }
      },
      child: Scaffold(
          appBar: const PreferredSize(
            preferredSize: Size.fromHeight(kToolbarHeight),
            child: CTitleAppBarLight(title: 'Kirim presensi?',),
          ),
          body: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              children: [
                BlocBuilder<AddPresenceCubit, AddPresenceState>(
                  buildWhen: (prev, next) => prev is AddPresenceLoading && next is AddPresencePreview,
                  builder: (context, presenceState) {
                    if (presenceState is AddPresencePreview) {
                      return Stack(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.file(presenceState.image),
                          ),
                          Positioned.fill(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: CustomPaint(
                                painter: OverlayFramePainter(),
                              ),
                            ),
                          ),
                        ],
                      );
                    } else {
                      return const CardLoading(
                        height: 450,
                        borderRadius: BorderRadius.all(Radius.circular(12)),
                      );
                    }
                  },
                ),
                const SizedBox(height: 20,),
                BlocBuilder<AddPresenceCubit, AddPresenceState>(
                  buildWhen: (prev, next) => prev is AddPresenceLoading && next is AddPresencePreview,
                  builder: (context, presenceState) {
                    if (presenceState is AddPresencePreview) {
                      return Column(
                        children: [
                          Text(
                            presenceState.dateTimeString,
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                          const SizedBox(height: 4,),
                          FutureBuilder(
                            builder: (context, snapshot) {
                              return SizedBox(
                                width: 300,
                                child: Text(snapshot.data.toString(), textAlign: TextAlign.center,),
                              );
                            },
                            future: CGeoUtil.getAddress(presenceState.geoPoint),
                          )
                        ],
                      );
                    } else {
                      return Column(
                        children: [
                          CardLoading(
                            height: 20,
                            width: 200,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          const SizedBox(height: 8,),
                          CardLoading(
                            height: 18,
                            width: 300,
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ],
                      );
                    }
                  },
                ),
                const SizedBox(height: 16,),
                const Divider(),
                Expanded(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      SizedBox(
                        height: 56,
                        child: FittedBox(
                          child: BlocBuilder<AddPresenceCubit, AddPresenceState>(
                            builder: (context, presenceState) {
                              if (presenceState is AddPresencePreview) {
                                return FloatingActionButton.extended(
                                  heroTag: 'Accept',
                                  isExtended: true,
                                  elevation: 0,
                                  backgroundColor: ColorStyle.tealGreen,
                                  onPressed: () {
                                    BlocProvider.of<AddPresenceCubit>(context).addPresence(
                                        presence: PresenceEntity(
                                          isPresence: true,
                                          imageFile: presenceState.image,
                                          time: presenceState.timestamp,
                                          location: presenceState.geoPoint
                                        ),
                                    );
                                  },
                                  label: Row(
                                    children: const [
                                      Icon(Icons.send),
                                      SizedBox(width: 12,),
                                      Text('Kirim'),
                                    ],
                                  ),
                                );
                              } else {
                                return FloatingActionButton.extended(
                                  heroTag: 'Accept',
                                  isExtended: true,
                                  elevation: 0,
                                  backgroundColor: ColorStyle.tealGreen,
                                  onPressed: () {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(content: Text('Tunggu beberapa saat')));
                                  },
                                  label: Row(
                                    children: const [
                                      Center(
                                        child: SizedBox(
                                          height: 24,
                                          width: 24,
                                          child: CircularProgressIndicator(color: ColorStyle.white,),
                                        ),
                                      ),
                                      SizedBox(width: 12,),
                                      Text('Kirim'),
                                    ],
                                  ),
                                );
                              }
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
    );
  }
}

class OverlayFramePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final framePaint = Paint()
      ..color = Colors.white.withOpacity(0.9)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;

    final dimPaint = Paint()
      ..color = Colors.black.withOpacity(0.4)
      ..style = PaintingStyle.fill;

    // Calculate face frame dimensions
    final double frameWidth = size.width * 0.65;
    final double frameHeight = size.height * 0.50;
    final double leftPos = (size.width - frameWidth) / 2;
    final double topPos = (size.height - frameHeight) / 2 - 40;

    final faceFrame = Rect.fromLTWH(leftPos, topPos, frameWidth, frameHeight);

    // Draw darkened area outside frame
    final backgroundPath = Path()..addRect(Rect.fromLTWH(0, 0, size.width, size.height));
    final framePath = Path()..addOval(faceFrame);
    final dimmedArea = Path.combine(PathOperation.difference, backgroundPath, framePath);
    canvas.drawPath(dimmedArea, dimPaint);

    // Draw oval frame
    canvas.drawOval(faceFrame, framePaint);

    // Draw corner guides
    final guideLength = 25.0;
    final guidePaint = Paint()
      ..color = Colors.white.withOpacity(0.95)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round;

    // Top-left
    canvas.drawLine(
      Offset(leftPos, topPos + guideLength),
      Offset(leftPos, topPos),
      guidePaint,
    );
    canvas.drawLine(
      Offset(leftPos, topPos),
      Offset(leftPos + guideLength, topPos),
      guidePaint,
    );

    // Top-right
    canvas.drawLine(
      Offset(leftPos + frameWidth - guideLength, topPos),
      Offset(leftPos + frameWidth, topPos),
      guidePaint,
    );
    canvas.drawLine(
      Offset(leftPos + frameWidth, topPos),
      Offset(leftPos + frameWidth, topPos + guideLength),
      guidePaint,
    );

    // Bottom-left
    canvas.drawLine(
      Offset(leftPos, topPos + frameHeight - guideLength),
      Offset(leftPos, topPos + frameHeight),
      guidePaint,
    );
    canvas.drawLine(
      Offset(leftPos, topPos + frameHeight),
      Offset(leftPos + guideLength, topPos + frameHeight),
      guidePaint,
    );

    // Bottom-right
    canvas.drawLine(
      Offset(leftPos + frameWidth - guideLength, topPos + frameHeight),
      Offset(leftPos + frameWidth, topPos + frameHeight),
      guidePaint,
    );
    canvas.drawLine(
      Offset(leftPos + frameWidth, topPos + frameHeight - guideLength),
      Offset(leftPos + frameWidth, topPos + frameHeight),
      guidePaint,
    );
  }

  @override
  bool shouldRepaint(OverlayFramePainter oldDelegate) => false;
}
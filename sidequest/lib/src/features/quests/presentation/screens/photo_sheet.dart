import 'package:sidequest/src/shared/widgets/mode_palette.dart';
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../shared/widgets/artwork.dart'
    if (dart.library.js_interop) '../../../../shared/widgets/artwork_web.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../data/catalog.dart';
import '../../data/quest_model.dart';
import '../../data/quest_photo.dart';
import '../../logic/quest_provider.dart';
import 'quest_art.dart';
import 'impact.dart';
import 'quest_sheets.dart';

class PhotoSheet extends ConsumerStatefulWidget {
  const PhotoSheet(this.quest, {super.key, this.recovered});
  final QuestModel quest;
  final QuestPhoto? recovered;

  @override
  ConsumerState<PhotoSheet> createState() => _PhotoSheetState();
}

class _PhotoSheetState extends ConsumerState<PhotoSheet> {
  late QuestPhoto? photo = widget.recovered;
  String? error;
  bool picking = false, saving = false;
  final fields = [TextEditingController(), TextEditingController()];
  @override
  void dispose() {
    for (final field in fields) {
      field.dispose();
    }
    super.dispose();
  }

  bool get busy => picking || saving;

  Future<void> pick(ImageSource source) async {
    if (busy) return;
    setState(() {
      picking = true;
      error = null;
    });
    try {
      final next = await ref
          .read(photoPickerProvider)
          .pick(widget.quest.id, source);
      if (next != null && mounted) {
        photo = next;
        HapticFeedback.selectionClick();
      }
    } on PhotoProblem catch (e) {
      error = e.message;
    } catch (_) {
      error = 'Couldn’t read the photo. Try another one.';
    } finally {
      if (mounted) setState(() => picking = false);
    }
  }

  Future<void> submit() async {
    final proof = photo;
    if (busy || proof == null) return;
    final notes = fields.map((f) => f.text.trim()).toList();
    if (widget.quest.impact && notes.contains('')) {
      setState(() => error = 'Add the results and your reflection to finish.');
      return;
    }
    setState(() {
      saving = true;
      error = null;
    });
    try {
      final done = await ref
          .read(questProvider.notifier)
          .completeQuest(
            widget.quest,
            photo: proof,
            reflection: widget.quest.impact ? notes : const [],
          );
      if (mounted && ModalRoute.of(context)?.isCurrent == true) {
        Navigator.pop(context, done);
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          error =
              'Couldn’t save your photo. Check the free space on this device and try again.';
          saving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final q = widget.quest;
    final camera = ref.watch(photoPickerProvider).hasCamera;
    final ready = photo != null;
    final active = ref.watch(
      questProvider.select((s) => s.activeQuests.contains(q)),
    );
    final height = (MediaQuery.sizeOf(context).height * .27).clamp(
      148.0,
      246.0,
    );
    final text = q.impact
        ? "Show your work. Keep faces, names and private details out of photos and notes."
        : ready
        ? 'This photo becomes a new page in your journal, dated today.'
        : q.islamic
        ? 'Show something from the quest, like a book or a note. Keep faces and private moments out of the frame.'
        : 'Show something you did or made. Leave faces and private details out of the frame.';
    return PopScope(
      canPop: !saving,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          IgnorePointer(
            ignoring: saving,
            child: const SheetTitle('Finish quest'),
          ),
          gap(12),
          ClipRSuperellipse(
            borderRadius: BorderRadius.circular(28),
            child: SizedBox(
              height: height,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          context.colors.primaryContainer,
                          context.colors.surface,
                          context.colors.primaryContainer,
                        ],
                      ),
                    ),
                  ),
                  if (picking)
                    Semantics(
                      label: 'Opening photo',
                      liveRegion: true,
                      child: Center(
                        child: Icon(
                          CupertinoIcons.photo,
                          size: 64,
                          color: context.muted.withValues(alpha: .48),
                        ),
                      ),
                    )
                  else
                    AnimatedSwitcher(
                      duration: context.duration(240),
                      switchInCurve: Curves.easeOutCubic,
                      layoutBuilder: (child, prior) => Stack(
                        fit: StackFit.expand,
                        children: [...prior, ?child],
                      ),
                      child: ready
                          ? Image(
                              image: photoImage(photo!.bytes),
                              key: ObjectKey(photo!),
                              fit: BoxFit.contain,
                              semanticLabel: 'Photo for ${q.title}',
                            )
                          : const ExcludeSemantics(
                              child: QuestArt(
                                name: 'instant',
                                focused: true,
                                press: false,
                                hover: false,
                                palette: ModePalette.graphite,
                              ),
                            ),
                    ),
                  if (!ready && !picking)
                    Positioned.fill(
                      child: IgnorePointer(
                        child: CustomPaint(painter: _Viewfinder(context.blue)),
                      ),
                    ),
                  if (ready && !busy)
                    Positioned(
                      top: 10,
                      right: 10,
                      child: Glass(
                        opacity: .8,
                        child: IconButton(
                          tooltip: 'Remove photo',
                          icon: const Icon(CupertinoIcons.xmark, size: 18),
                          onPressed: () => setState(() {
                            photo = null;
                            error = null;
                          }),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          gap(16),
          Text(
            q.title,
            textAlign: TextAlign.center,
            style: type(
              26,
              color: context.ink,
              weight: 600,
              spacing: -.7,
            ).copyWith(fontFamily: 'Manrope'),
          ),
          gap(6),
          Text(
            !active && !saving ? 'This quest has ended.' : text,
            textAlign: TextAlign.center,
            style: type(15, weight: 400, height: 1.36, color: context.muted),
          ),
          gap(16),
          if (q.impact) ...[
            ExpansionTile(
              title: const Text('Your plan'),
              initiallyExpanded: !ready,
              children: [
                for (final note
                    in ref.watch(questProvider).notes[q.id] ?? <String>[])
                  Padding(
                    padding: const EdgeInsets.all(10),
                    child: Text(note, style: type(15, color: context.ink)),
                  ),
              ],
            ),
            gap(14),
            if (ready) ImpactFields(fields, after: true, enabled: !saving),
          ],
          if (error != null) ...[
            Semantics(
              liveRegion: true,
              child: Text(
                error!,
                textAlign: TextAlign.center,
                style: type(15, color: context.colors.error),
              ),
            ),
            gap(12),
          ],
          if (!active && !saving)
            ActionPill('Close', () => Navigator.pop(context, false))
          else if (ready) ...[
            ActionPill(
              saving ? 'Adding to journal…' : 'Complete quest',
              busy ? null : submit,
              solid: true,
              icon: CupertinoIcons.check_mark,
            ),
            gap(4),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              children: [
                if (camera)
                  _choice('Retake', CupertinoIcons.camera, ImageSource.camera),
                _choice(
                  'Change photo',
                  CupertinoIcons.photo,
                  ImageSource.gallery,
                ),
              ],
            ),
          ] else ...[
            if (camera) ...[
              ActionPill(
                'Take photo',
                busy ? null : () => pick(ImageSource.camera),
                icon: CupertinoIcons.camera_fill,
                solid: true,
              ),
              gap(8),
            ],
            ActionPill(
              'Choose photo',
              busy ? null : () => pick(ImageSource.gallery),
              icon: CupertinoIcons.photo,
              solid: !camera,
            ),
          ],
          gap(12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(CupertinoIcons.lock_fill, size: 14, color: context.muted),
              gap(6),
              Flexible(
                child: Text(
                  'Private on this device',
                  textAlign: TextAlign.center,
                  style: type(13, color: context.muted),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _choice(String label, IconData icon, ImageSource source) =>
      TextButton.icon(
        style: TextButton.styleFrom(minimumSize: const Size(44, 44)),
        onPressed: busy ? null : () => pick(source),
        icon: Icon(icon, size: 17),
        label: Text(label),
      );
}

class _Viewfinder extends CustomPainter {
  const _Viewfinder(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = color.withValues(alpha: .48)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 2.5;
    final corner = Path()
      ..moveTo(18, 40)
      ..lineTo(18, 30)
      ..quadraticBezierTo(18, 18, 30, 18)
      ..lineTo(40, 18);
    for (final x in [1.0, -1.0]) {
      for (final y in [1.0, -1.0]) {
        canvas.save();
        canvas.translate(x < 0 ? size.width : 0, y < 0 ? size.height : 0);
        canvas.scale(x, y);
        canvas.drawPath(corner, stroke);
        canvas.restore();
      }
    }
  }

  @override
  bool shouldRepaint(_Viewfinder old) => color != old.color;
}

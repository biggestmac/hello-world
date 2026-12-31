import 'package:sidequest/src/shared/widgets/mode_palette.dart';
import 'package:flutter/material.dart';
import 'package:sidequest/src/shared/widgets/glass_card.dart';

class EmptyQuests extends StatelessWidget {
  const EmptyQuests(
    this.title,
    this.body,
    this.label,
    this.action, {
    super.key,
    required this.palette,
    this.artwork = 'lantern',
  });
  final String title, body, label, artwork;
  final VoidCallback action;
  final ModePalette palette;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 20),
    child: Column(
      children: [
        art(artwork, 136, palette),
        gap(16),
        Text(
          title,
          textAlign: TextAlign.center,
          style: type(
            24,
            weight: 600,
            spacing: -.6,
          ).copyWith(fontFamily: 'Manrope'),
        ),
        gap(8),
        Text(
          body,
          textAlign: TextAlign.center,
          style: type(15, color: context.muted),
        ),
        gap(24),
        ActionPill(label, action, solid: true),
      ],
    ),
  );
}

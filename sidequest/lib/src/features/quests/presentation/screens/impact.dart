import 'package:sidequest/src/shared/widgets/mode_palette.dart';
import '../../data/catalog.dart';
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../data/quest_model.dart';
import 'quest_sheets.dart';

const _labels = [
  'Community need',
  'Action plan',
  'Action & results',
  'Reflection',
];
const _prompts = [
  'Who needs help? How did you find out?',
  'What will you do, with whom and when? How will you check if it helped?',
  'What did you do? Describe a decision, any feedback and what changed compared with your plan.',
  'What did you learn about service? Give an example of a skill you used and what you’d change.',
];

class ImpactFields extends StatelessWidget {
  const ImpactFields(
    this.controllers, {
    super.key,
    this.after = false,
    this.enabled = true,
  });
  final List<TextEditingController> controllers;
  final bool after, enabled;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (i, controller) in controllers.indexed) ...[
        Text(
          _labels[i + (after ? 2 : 0)],
          style: type(16, weight: 600, color: context.ink),
        ),
        gap(5),
        Text(
          _prompts[i + (after ? 2 : 0)],
          style: type(14, color: context.muted, height: 1.35),
        ),
        gap(8),
        TextField(
          controller: controller,
          enabled: enabled,
          minLines: 2,
          maxLines: 5,
          maxLength: 800,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            hintText: i == 0
                ? (after ? 'We noticed…' : 'I found out…')
                : (after ? 'Next time…' : 'My goal is…'),
            counterText: '',
            filled: true,
            fillColor: context.wash,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        gap(16),
      ],
    ],
  );
}

class ImpactPlan extends StatefulWidget {
  const ImpactPlan(this.quest, {super.key});
  final QuestModel quest;
  @override
  State<ImpactPlan> createState() => _ImpactPlanState();
}

class _ImpactPlanState extends State<ImpactPlan> {
  final fields = [TextEditingController(), TextEditingController()];
  bool missing = false;
  @override
  void dispose() {
    for (final field in fields) {
      field.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const SheetTitle('Plan your impact'),
      Row(
        children: [
          art(widget.quest.art, 66, ModePalette.violet),
          gap(14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.quest.service!,
                  style: type(14, color: context.blue, weight: 600),
                ),
                Text(
                  widget.quest.title,
                  style: type(
                    24,
                    color: context.ink,
                    weight: 600,
                  ).copyWith(fontFamily: 'Manrope'),
                ),
              ],
            ),
          ),
        ],
      ),
      gap(10),
      Text(
        widget.quest.description,
        style: type(15, color: context.ink, height: 1.4),
      ),
      gap(16),
      ImpactFields(fields),
      Text(
        'Ask permission first. For school, follow your approved proposal. Keep names and contact details out of your notes.',
        style: type(14, color: context.muted, height: 1.4),
      ),
      if (missing)
        Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Text(
            'Add both the need and your plan.',
            style: type(15, color: context.colors.error),
          ),
        ),
      gap(16),
      ActionPill(
        'Start quest',
        () {
          final notes = fields.map((c) => c.text.trim()).toList();
          if (notes.contains('')) {
            setState(() => missing = true);
            return;
          }
          Navigator.pop(context, notes);
        },
        solid: true,
        icon: CupertinoIcons.play_fill,
      ),
    ],
  );
}

class ImpactNotes extends StatefulWidget {
  const ImpactNotes(this.quest, this.date, this.notes, {super.key});
  final QuestModel quest;
  final DateTime date;
  final List<String> notes;
  @override
  State<ImpactNotes> createState() => _ImpactNotesState();
}

class _ImpactNotesState extends State<ImpactNotes> {
  String status = 'Copy notes';
  @override
  Widget build(BuildContext context) {
    final q = widget.quest;
    final info = '${q.service} · ${DateFormat.yMMMd().format(widget.date)}';
    final text = [
      q.title,
      info,
      for (final (i, n) in widget.notes.indexed) '${_labels[i]}\n$n',
    ].join('\n\n');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SheetTitle('Impact notes'),
        Text(
          q.title,
          style: type(
            25,
            weight: 600,
            color: context.ink,
          ).copyWith(fontFamily: 'Manrope'),
        ),
        gap(4),
        Text(info, style: type(14, color: context.blue)),
        for (final (i, n) in widget.notes.indexed) ...[
          gap(18),
          Text(_labels[i], style: type(16, weight: 600, color: context.ink)),
          gap(5),
          SelectableText(n, style: type(16, height: 1.45, color: context.ink)),
        ],
        gap(20),
        Text(
          'For school, add your notes and evidence to your official Com-Pro Journal. Only text is copied.',
          style: type(14, height: 1.4, color: context.muted),
        ),
        gap(12),
        ActionPill(
          status,
          () async {
            try {
              await Clipboard.setData(ClipboardData(text: text));
              if (mounted) setState(() => status = 'Notes copied');
            } catch (_) {
              if (mounted) setState(() => status = 'Select text to copy');
            }
          },
          solid: true,
          icon: CupertinoIcons.doc_on_doc,
        ),
      ],
    );
  }
}

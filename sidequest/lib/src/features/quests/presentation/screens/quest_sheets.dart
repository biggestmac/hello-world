import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:uuid/uuid.dart';
import 'package:sidequest/src/shared/widgets/glass_card.dart';
import '../../data/catalog.dart';
import '../../../../shared/widgets/mode_palette.dart';
import '../../data/quest_model.dart';

class SheetTitle extends StatelessWidget {
  const SheetTitle(this.title, {super.key});
  final String title;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(child: Text(title, style: type(23, weight: 600, spacing: -.75))),
      IconButton(
        tooltip: 'Close',
        onPressed: () => Navigator.pop(context),
        icon: const Icon(CupertinoIcons.xmark_circle_fill),
        color: context.muted,
      ),
    ],
  );
}

class QuestEditor extends StatefulWidget {
  const QuestEditor({super.key, this.initial, this.impact = false});
  final bool impact;
  final String? initial;
  @override
  State<QuestEditor> createState() => _QuestEditorState();
}

class _QuestEditorState extends State<QuestEditor> {
  late bool join = widget.initial != null;
  final title = TextEditingController(), details = TextEditingController();
  late final code = TextEditingController(text: widget.initial);
  String service = services.first;
  int category = 0, tier = 1;
  String? error;
  @override
  void dispose() {
    title.dispose();
    details.dispose();
    code.dispose();
    super.dispose();
  }

  Widget segments(List<String> labels, int value, ValueChanged<int> select) =>
      CupertinoSlidingSegmentedControl<int>(
        groupValue: value,
        onValueChanged: (v) {
          if (v != null) select(v);
        },
        children: {
          for (int i = 0; i < labels.length; i++)
            i: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                labels[i],
                textAlign: TextAlign.center,
                style: type(14, color: context.ink, weight: 600),
              ),
            ),
        },
      );
  Widget input(
    TextEditingController c,
    String label,
    int length, {
    int lines = 1,
    ValueChanged<String>? onChange,
  }) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(15),
      borderSide: BorderSide(color: context.muted.withValues(alpha: .24)),
    );
    return TextField(
      controller: c,
      textCapitalization: c == code
          ? TextCapitalization.none
          : TextCapitalization.sentences,
      autofillHints: c == code ? const [AutofillHints.oneTimeCode] : null,
      enableSuggestions: c != code,
      autocorrect: c != code,
      maxLength: length,
      maxLines: lines,
      onChanged: onChange,
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: context.colors.surface,
        border: border,
        enabledBorder: border,
        counterText: '',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final preview = join ? parseInvite(code.text, DateTime.now()) : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SheetTitle(join ? 'Join a quest' : 'New quest'),
        gap(12),
        segments(
          ['Create', 'Join with code'],
          join ? 1 : 0,
          (v) => setState(() {
            join = v == 1;
            error = null;
          }),
        ),
        gap(24),
        if (join) ...[
          input(
            code,
            'Invite code or link',
            2048,
            onChange: (_) => setState(() => error = null),
          ),
          gap(16),
          if (preview != null) ...[
            Center(child: art(preview.art, 72, preview.board.palette)),
            gap(12),
            Text(preview.title, style: type(21, weight: 600)),
            Text(preview.description, style: type(16, color: context.muted)),
            gap(12),
            Text(
              '${preview.group}  ·  ${preview.topic}',
              style: type(14, color: context.blue),
            ),
          ],
        ] else ...[
          input(
            title,
            'Quest name',
            60,
            onChange: (_) {
              if (error != null) setState(() => error = null);
            },
          ),
          gap(12),
          input(details, 'Details (optional)', 200, lines: 3),
          gap(16),
          segments(categories, category, (v) => setState(() => category = v)),
          gap(20),
          if (widget.impact)
            DropdownButtonFormField<String>(
              initialValue: service,
              decoration: const InputDecoration(labelText: 'Type of service'),
              items: [
                for (final name in services)
                  DropdownMenuItem(value: name, child: Text(name)),
              ],
              onChanged: (v) => setState(() => service = v!),
            )
          else ...[
            Text('Game points', style: type(15, weight: 600)),
            gap(8),
            segments(
              [for (final xp in rewards) '$xp XP'],
              tier - 1,
              (v) => setState(() => tier = v + 1),
            ),
          ],
        ],
        gap(16),
        Text(
          (join ? preview?.impact == true : widget.impact)
              ? 'Plan your action first. Finish with a private photo and reflection.'
              : 'Finish within 24 hours by adding a private photo.',
          style: type(14, color: context.muted),
        ),
        if (error != null)
          Text(error!, style: type(15, color: context.colors.error)),
        gap(16),
        ActionPill(join ? 'Join quest' : 'Create and start', () {
          if (ModalRoute.of(context)?.isCurrent != true) return;
          if (join && preview == null) {
            setState(() => error = 'Check the code and try again.');
            return;
          }
          if (!join && !validSize(title.text, details.text)) {
            setState(() => error = 'Shorten the quest so you can share it.');
            return;
          }
          if (!join && title.text.trim().isEmpty) {
            setState(() => error = 'Give your quest a name.');
            return;
          }
          Navigator.pop(
            context,
            preview ??
                QuestModel(
                  id: const Uuid().v4(),
                  title: title.text.trim(),
                  description: details.text.trim(),
                  tier: tier,
                  category: categories[category],
                  service: widget.impact ? service : null,
                  createdAt: DateTime.now(),
                ),
          );
        }, solid: true),
      ],
    );
  }
}

class InviteSheet extends StatefulWidget {
  const InviteSheet(this.quest, {super.key});
  final QuestModel quest;
  @override
  State<InviteSheet> createState() => _InviteSheetState();
}

class _InviteSheetState extends State<InviteSheet> {
  String? status;
  @override
  Widget build(BuildContext context) {
    final q = widget.quest;
    const hosted = String.fromEnvironment('SIDEQUEST_URL');
    final base = kIsWeb
        ? Uri.base
              .replace(queryParameters: {}, fragment: '')
              .toString()
              .split('?')
              .first
              .split('#')
              .first
        : hosted;
    final link = base.isEmpty ? null : '$base#join=${q.invite}';
    final message =
        'Want to try "${q.title}" with me?\n${q.description}\n${link ?? 'Open New quest in Sidequest and join with this code.'}\n${q.invite}';
    Future<void> copy(String value, String success) async {
      try {
        await Clipboard.setData(ClipboardData(text: value));
        if (mounted) setState(() => status = success);
      } catch (_) {
        if (mounted) setState(() => status = 'Select and copy the code above.');
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SheetTitle('Invite a friend'),
        gap(12),
        Center(child: art(q.art, 68, q.illustrationPalette)),
        gap(12),
        Text(
          q.title,
          textAlign: TextAlign.center,
          style: type(22, weight: 600),
        ),
        gap(8),
        if (q.description.isNotEmpty)
          Text(
            q.description,
            textAlign: TextAlign.center,
            style: type(16, color: context.muted),
          ),
        gap(24),
        Text(
          'Enter this code under New quest. You each add a photo to finish. Your photos stay private.',
          style: type(15, color: context.muted),
        ),
        gap(12),
        Glass(
          blur: false,
          radius: 16,
          padding: const EdgeInsets.fromLTRB(14, 4, 4, 4),
          child: Row(
            children: [
              Expanded(
                child: SelectableText(
                  q.invite,
                  maxLines: 1,
                  style: type(16, weight: 600),
                ),
              ),
              IconButton(
                tooltip: 'Copy code',
                onPressed: () => copy(q.invite, 'Code copied'),
                icon: const Icon(CupertinoIcons.doc_on_doc),
              ),
            ],
          ),
        ),
        gap(16),
        if (status != null)
          Semantics(
            liveRegion: true,
            child: Text(status!, style: type(14, color: context.blue)),
          ),
        gap(8),
        if (kIsWeb)
          ActionPill(
            'Copy invite link',
            () => copy(link!, 'Link copied'),
            solid: true,
            icon: CupertinoIcons.link,
          )
        else
          Builder(
            builder: (target) => ActionPill(
              'Share invitation',
              () async {
                final box = target.findRenderObject() as RenderBox;
                try {
                  await SharePlus.instance.share(
                    ShareParams(
                      text: message,
                      sharePositionOrigin:
                          box.localToGlobal(Offset.zero) & box.size,
                    ),
                  );
                } catch (_) {
                  if (mounted) {
                    setState(
                      () => status =
                          'Sharing is unavailable. Copy the code instead.',
                    );
                  }
                }
              },
              solid: true,
              icon: CupertinoIcons.share,
            ),
          ),
        if (!q.isActive) ...[
          gap(8),
          ActionPill('Start quest', () => Navigator.pop(context, true)),
        ],
      ],
    );
  }
}

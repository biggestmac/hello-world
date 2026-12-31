import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'glass_card.dart';

Future<T?> openPage<T>(BuildContext context, Widget page) {
  return Navigator.of(context).push<T>(
    context.still
        ? PageRouteBuilder<T>(
            pageBuilder: (_, _, _) => page,
            transitionDuration: Duration.zero,
            reverseTransitionDuration: Duration.zero,
          )
        : Theme.of(context).platform == TargetPlatform.android
        ? MaterialPageRoute<T>(builder: (_) => page)
        : CupertinoPageRoute<T>(builder: (_) => page),
  );
}

class LibraryPage extends StatelessWidget {
  const LibraryPage({
    super.key,
    required this.title,
    required this.body,
    this.actions = const [],
    this.landscape,
  });
  final String title;
  final Widget body;
  final List<Widget> actions;
  final String? landscape;
  @override
  Widget build(BuildContext context) {
    final bg = Theme.of(context).scaffoldBackgroundColor;
    return Scaffold(
      body: Stack(
        children: [
          if (landscape != null)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 265,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  softImage(
                    'assets/ui/$landscape.webp',
                    fit: BoxFit.cover,
                    alignment: const Alignment(.48, 0),
                  ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          bg.withValues(alpha: context.dark ? .86 : .68),
                          bg.withValues(alpha: context.dark ? .82 : .58),
                          bg,
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          SafeArea(
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 740),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
                      child: Row(
                        children: [
                          Glass(
                            child: IconButton(
                              tooltip: 'Back',
                              icon: const Icon(
                                CupertinoIcons.chevron_left,
                                size: 21,
                              ),
                              onPressed: () => Navigator.pop(context),
                              color: context.ink,
                            ),
                          ),
                          gap(12),
                          Expanded(
                            child: Semantics(
                              header: true,
                              child: Text(
                                title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: type(
                                  25,
                                  weight: 600,
                                  color: context.ink,
                                  spacing: -.8,
                                ).copyWith(fontFamily: 'Manrope'),
                              ),
                            ),
                          ),
                          ...actions,
                        ],
                      ),
                    ),
                    Expanded(child: body),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class LibrarySearch extends StatelessWidget {
  const LibrarySearch(this.hint, this.controller, this.onChanged, {super.key});
  final String hint;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
    child: TextField(
      controller: controller,
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      autocorrect: false,
      style: type(16, color: context.ink),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: type(15, weight: 400, color: context.muted),
        filled: true,
        fillColor: context.colors.surface,
        contentPadding: const EdgeInsets.symmetric(vertical: 14),
        prefixIcon: Icon(CupertinoIcons.search, color: context.muted),
        suffixIcon: controller.text.isEmpty
            ? null
            : IconButton(
                tooltip: 'Clear search',
                onPressed: () {
                  controller.clear();
                  onChanged('');
                },
                icon: const Icon(CupertinoIcons.xmark_circle_fill, size: 20),
              ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: context.blue),
        ),
      ),
    ),
  );
}

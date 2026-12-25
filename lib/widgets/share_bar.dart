import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

typedef SharePart = ({int id, int size, Color color});

/// One rounded line with a coloured piece for each part of [whole]. It is
/// completely full when the parts add up to more.
class ShareBar extends StatelessWidget {
  const ShareBar({super.key, required this.whole, required this.parts});

  final int whole;
  final List<SharePart> parts;

  @override
  Widget build(BuildContext context) {
    final used = parts.fold(0, (sum, part) => sum + part.size);
    final full = used > whole ? used : whole;
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: Container(
          height: 10,
          clipBehavior: Clip.antiAlias,
          decoration: const ShapeDecoration(
            color: AppColors.cardRaised,
            shape: StadiumBorder(),
          ),
          child: LayoutBuilder(
            // While pieces grow and shrink they may briefly need more room.
            builder: (context, constraints) => OverflowBox(
              maxWidth: double.infinity,
              alignment: Alignment.centerLeft,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final part in parts)
                    TweenAnimationBuilder<double>(
                      key: ValueKey(part.id),
                      tween: Tween(
                        begin: 0,
                        end: full == 0
                            ? 0
                            : constraints.maxWidth * part.size / full,
                      ),
                      duration: AppMotion.slow,
                      curve: AppMotion.curve,
                      builder: (_, width, _) => Container(
                        width: width,
                        height: 10,
                        // A thin gap keeps neighbours with one colour apart.
                        padding: EdgeInsets.only(right: width > 6 ? 2 : 0),
                        child: ColoredBox(color: part.color),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

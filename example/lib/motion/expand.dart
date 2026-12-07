import 'package:soft_ui_flutter/material.dart';
import 'package:soft_ui_flutter/motion.dart';

class ExpandExample extends StatelessWidget {
  const ExpandExample({super.key});
  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: SoftExpandCard(
      key: const ValueKey('after-hours'),
      category: 'Listening journal',
      title: 'After Hours',
      cover: ColoredBox(
        color: const Color(0xffeeb28d),
        child: LayoutBuilder(
          builder: (context, size) => ClipRect(
            child: Stack(
              children: [
                Positioned(
                  right: -size.maxHeight * .18,
                  top: -size.maxHeight * .23,
                  child: Icon(
                    Icons.album,
                    size: size.maxHeight * 1.48,
                    color: const Color(0xff3a302e),
                  ),
                ),
                const Positioned(
                  left: 18,
                  bottom: 12,
                  child: Text(
                    'SIDE A',
                    style: TextStyle(
                      color: Color(0xff3a302e),
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      detailBuilder: (context) => Text(
        'A late set for piano, bass and brushed drums.',
        style: Theme.of(context).textTheme.bodyLarge,
      ),
    ),
  );
}

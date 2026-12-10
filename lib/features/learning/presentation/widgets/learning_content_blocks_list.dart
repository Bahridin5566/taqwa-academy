import 'package:flutter/material.dart';
import 'package:taqwa_academy/features/learning/domain/models/learning_content.dart';
import 'package:taqwa_academy/features/learning/presentation/widgets/learning_content_block_view.dart';

/// Renders a sequence of content blocks with natural reading rhythm.
class LearningContentBlocksList extends StatelessWidget {
  const LearningContentBlocksList({
    super.key,
    required this.blocks,
    this.onAddNote,
  });

  final List<LearningContentBlock> blocks;
  final void Function(int index)? onAddNote;

  bool _isEvidenceType(ContentBlockType type) =>
      type == ContentBlockType.quranEvidence ||
      type == ContentBlockType.hadithEvidence;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < blocks.length; i++)
          LearningContentBlockView(
            key: ValueKey(blocks[i].id ?? 'block_$i'),
            block: blocks[i],
            index: i,
            compactHighlight:
                _isEvidenceType(blocks[i].type) &&
                i > 0 &&
                blocks[i - 1].type == blocks[i].type,
            onAddNote: onAddNote != null ? () => onAddNote!(i) : null,
          ),
      ],
    );
  }
}

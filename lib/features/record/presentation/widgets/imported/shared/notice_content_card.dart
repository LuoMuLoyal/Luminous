// Vendored from DevMostafaHegazy/medication-tracker (MIT License).
// Source: lib/features/onboarding/presentation/notice_content.dart
// Commit: 9e8c23d
// (https://github.com/DevMostafaHegazy/medication-tracker/commit/9e8c23d)
// Copyright (c) 2026 Mostafa Hegazy
//
// MIT License
//
// Permission is hereby granted, free of charge, to any person obtaining a copy
// of this software and associated documentation files (the "Software"), to deal
// in the Software without restriction, including without limitation the rights
// to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
// copies of the Software, and to permit persons to whom the Software is
// furnished to do so, subject to the following conditions:
//
// The above copyright notice and this permission notice shall be included in all
// copies or substantial portions of the Software.
//
// THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
// IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
// FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
// AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
// LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
// OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
// SOFTWARE.
//
// Adapted for Luminous: copy is caller-supplied for localisation, host tokens
// and Forui button replace app theme/widgets, and the action keeps the 44dp
// HitTarget used by imported editors.
import 'package:forui/forui.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/core/widgets/common/hit_target.dart';
import 'package:material_ui/material_ui.dart';

/// Read-only notice copy with a single acknowledge action.
class NoticeContentCard extends StatelessWidget {
  const NoticeContentCard({
    super.key,
    required this.title,
    required this.paragraphs,
    required this.acknowledgeLabel,
    required this.onAcknowledge,
    this.busy = false,
  });

  final String title;
  final List<String> paragraphs;
  final String acknowledgeLabel;
  final VoidCallback? onAcknowledge;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          title,
          style: theme.typography.display.sm.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: Spacing.lg),
        for (var index = 0; index < paragraphs.length; index++) ...[
          if (index > 0) const SizedBox(height: Spacing.lg),
          Text(
            paragraphs[index],
            style: theme.typography.body.md.copyWith(
              height: 1.55,
              color: theme.colors.foreground,
            ),
          ),
        ],
        const SizedBox(height: Spacing.xl),
        HitTarget(
          child: FButton(
            key: const Key('notice-acknowledge'),
            onPress: busy ? null : onAcknowledge,
            prefix: busy
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: FCircularProgress(),
                  )
                : null,
            child: Text(
              acknowledgeLabel,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ],
    );
  }
}

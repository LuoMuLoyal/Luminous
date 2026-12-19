import 'package:forui/forui.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/features/record/presentation/widgets/imported/workout/exercise_database.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Section adapter for the `workout.exercise_library` component.
///
/// Exercise entries come from the vendored My-Workouts database (MIT); the
/// adapter adds a search field and renders a scrollable host-themed card.
class ExerciseLibrarySection extends StatefulWidget {
  const ExerciseLibrarySection({super.key});

  @override
  State<ExerciseLibrarySection> createState() => _ExerciseLibrarySectionState();
}

class _ExerciseLibrarySectionState extends State<ExerciseLibrarySection> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
  }

  void _onSearchChanged() {
    if (!mounted) return;
    setState(() => _query = _searchController.text);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final typography = context.theme.typography;
    final query = _query.trim().toLowerCase();
    final matches = query.isEmpty
        ? exerciseDatabase
        : exerciseDatabase
              .where(
                (item) =>
                    item.name.toLowerCase().contains(query) ||
                    item.category.toLowerCase().contains(query) ||
                    item.muscleGroups.toLowerCase().contains(query),
              )
              .toList(growable: false);

    return FCard(
      key: const Key('exercise-library-card'),
      child: Padding(
        padding: const EdgeInsets.all(Spacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.recordExerciseLibraryTitle,
              style: typography.body.md.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: Spacing.md),
            FTextField(
              key: const Key('exercise-library-search'),
              control: FTextFieldControl.managed(controller: _searchController),
              label: Text(l10n.recordExerciseLibrarySearch),
            ),
            const SizedBox(height: Spacing.md),
            if (matches.isEmpty)
              Text(
                l10n.recordExerciseLibraryEmpty,
                style: typography.body.sm.copyWith(
                  color: SemanticColor.neutral.solid(context),
                ),
              )
            else
              SizedBox(
                height: 320,
                child: ListView.separated(
                  key: const Key('exercise-library-list'),
                  itemCount: matches.length,
                  separatorBuilder: (_, _) => Divider(
                    height: 1,
                    color: SemanticColor.neutral.border(context),
                  ),
                  itemBuilder: (context, index) {
                    final item = matches[index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: Spacing.md),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.name,
                            style: typography.body.sm.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${item.category} · ${item.muscleGroups}',
                            style: typography.body.xs.copyWith(
                              color: SemanticColor.neutral.solid(context),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

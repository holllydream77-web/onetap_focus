import 'package:material_ui/material_ui.dart';

/// Simple bar chart (no external chart package).
class WeeklyBarChart extends StatelessWidget {
  const WeeklyBarChart({
    super.key,
    required this.values,
    required this.labels,
    this.height = 200,
  }) : assert(values.length == labels.length);

  final List<int> values;
  final List<String> labels;
  final double height;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final maxValue = values.fold<int>(0, (m, v) => v > m ? v : m);
    const valueLabelSpace = 20.0;
    const dayLabelSpace = 24.0;
    final barArea = height - valueLabelSpace - dayLabelSpace;

    return SizedBox(
      height: height,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 0; i < values.length; i++)
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  SizedBox(
                    height: valueLabelSpace,
                    child: Text(
                      values[i] > 0 ? '${values[i]}' : '',
                      style: theme.textTheme.labelSmall,
                    ),
                  ),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    width: 20,
                    height: maxValue == 0
                        ? 2
                        : (barArea * values[i] / maxValue).clamp(2.0, barArea),
                    decoration: BoxDecoration(
                      color: i == values.length - 1
                          ? scheme.primary
                          : scheme.primary.withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  SizedBox(
                    height: dayLabelSpace,
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: Text(
                        labels[i],
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

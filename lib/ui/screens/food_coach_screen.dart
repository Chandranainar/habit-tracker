import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../state/lifestyle_controller.dart';
import '../widgets/app_card.dart';

class FoodCoachScreen extends StatefulWidget {
  const FoodCoachScreen({super.key});

  @override
  State<FoodCoachScreen> createState() => _FoodCoachScreenState();
}

class _FoodCoachScreenState extends State<FoodCoachScreen> {
  final _foodController = TextEditingController();

  @override
  void dispose() {
    _foodController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<LifestyleController>();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        AppCard(
          title: 'AI food assistant',
          icon: Icons.auto_awesome_outlined,
          child: Column(
            children: [
              TextField(
                key: const ValueKey('food_coach_input'),
                controller: _foodController,
                minLines: 1,
                maxLines: 3,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _saveMeal(controller),
                decoration: const InputDecoration(
                  labelText: 'What did you eat?',
                  hintText: '2 dosa for dinner',
                  prefixIcon: Icon(Icons.restaurant_menu),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  key: const ValueKey('food_coach_save'),
                  onPressed: () => _saveMeal(controller),
                  icon: const Icon(Icons.psychology_outlined),
                  label: const Text('Get suggestion'),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        AppCard(
          title: 'Pattern insights',
          icon: Icons.tips_and_updates_outlined,
          child: Column(
            children: [
              for (final insight in controller.insights)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.lightbulb_outline),
                  title: Text(insight),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        AppCard(
          title: 'Advice history',
          icon: Icons.history,
          child:
              controller.recentMeals.isEmpty
                  ? const Text(
                    'Food suggestions will appear here after logging.',
                  )
                  : Column(
                    children: [
                      for (final meal in controller.recentMeals)
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(meal.rawText),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('${meal.mealType} • ${meal.advice}'),
                              if (meal.tags.isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.only(top: 6),
                                  child: Wrap(
                                    spacing: 6,
                                    runSpacing: 6,
                                    children: [
                                      for (final tag in meal.tags)
                                        Chip(
                                          label: Text(tag),
                                          visualDensity: VisualDensity.compact,
                                        ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        ),
                    ],
                  ),
        ),
      ],
    );
  }

  Future<void> _saveMeal(LifestyleController controller) async {
    final text = _foodController.text.trim();
    if (text.isEmpty) {
      return;
    }
    final meal = await controller.addMeal(text);
    _foodController.clear();
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(meal.advice)));
    }
  }
}

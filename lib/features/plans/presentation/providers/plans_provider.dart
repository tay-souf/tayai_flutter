import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/plan_model.dart';
import '../../data/plans_repository.dart';

final plansProvider = FutureProvider<List<Plan>>((ref) async {
  final repository = ref.watch(plansRepositoryProvider);
  return repository.fetchPlans();
});

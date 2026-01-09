import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/providers/auth_providers.dart';
import '../data/models/activity_model.dart';

/// All Activities Provider
final activitiesProvider = FutureProvider<List<Activity>>((ref) async {
  final firestoreService = ref.read(firestoreServiceProvider);
  return await firestoreService.getActivities();
});

/// Featured Activities Provider
final featuredActivitiesProvider = FutureProvider<List<Activity>>((ref) async {
  final firestoreService = ref.read(firestoreServiceProvider);
  return await firestoreService.getActivities(isFeatured: true, limit: 5);
});

/// Activities by Category Provider
final activitiesByCategoryProvider = FutureProvider.family<List<Activity>, String?>((ref, category) async {
  final firestoreService = ref.read(firestoreServiceProvider);
  if (category == null || category == 'All') {
    return await firestoreService.getActivities();
  }
  return await firestoreService.getActivities(category: category.toLowerCase());
});

/// Single Activity Provider
final activityProvider = FutureProvider.family<Activity?, String>((ref, activityId) async {
  final firestoreService = ref.read(firestoreServiceProvider);
  return await firestoreService.getActivity(activityId);
});

/// Activities Stream Provider (real-time updates)
final activitiesStreamProvider = StreamProvider<List<Activity>>((ref) {
  final firestoreService = ref.read(firestoreServiceProvider);
  return firestoreService.streamActivities();
});

/// Activities Stream by Category (real-time)
final activitiesStreamByCategoryProvider = StreamProvider.family<List<Activity>, String?>((ref, category) {
  final firestoreService = ref.read(firestoreServiceProvider);
  if (category == null || category == 'All') {
    return firestoreService.streamActivities();
  }
  return firestoreService.streamActivities(category: category.toLowerCase());
});

/// Search Query Provider
final searchQueryProvider = StateProvider<String>((ref) => '');

/// Searched Activities Provider
final searchedActivitiesProvider = FutureProvider<List<Activity>>((ref) async {
  final query = ref.watch(searchQueryProvider);
  if (query.isEmpty) {
    return [];
  }

  final allActivities = await ref.read(activitiesProvider.future);
  final queryLower = query.toLowerCase();

  return allActivities.where((activity) {
    return activity.title.toLowerCase().contains(queryLower) ||
           activity.description.toLowerCase().contains(queryLower) ||
           activity.location.toLowerCase().contains(queryLower) ||
           activity.category.toLowerCase().contains(queryLower);
  }).toList();
});

/// Selected Category Provider
final selectedCategoryProvider = StateProvider<String>((ref) => 'All');

/// Filtered Activities Provider (combines category selection)
final filteredActivitiesProvider = FutureProvider<List<Activity>>((ref) async {
  final selectedCategory = ref.watch(selectedCategoryProvider);
  final firestoreService = ref.read(firestoreServiceProvider);

  if (selectedCategory == 'All') {
    return await firestoreService.getActivities();
  }
  return await firestoreService.getActivities(category: selectedCategory.toLowerCase());
});

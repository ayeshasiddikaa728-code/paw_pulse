import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/pet.dart';
import '../providers/pet_provider.dart';
import '../providers/profile_vet_provider.dart';
import '../providers/reminder_provider.dart';

class DashboardScreen extends StatelessWidget {
  final VoidCallback? onNavigateToReminders;

  const DashboardScreen({super.key, this.onNavigateToReminders});

  String _formatShortDateTime(DateTime dt) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    final hour = dt.hour > 12 ? dt.hour - 12 : (dt.hour == 0 ? 12 : dt.hour);
    final minute = dt.minute.toString().padLeft(2, '0');
    final period = dt.hour >= 12 ? 'PM' : 'AM';
    return '${dt.day} ${months[dt.month - 1]} • $hour:$minute $period';
  }

  bool _isHealthyWeight(Pet pet) {
    final status = pet.healthStatus.toLowerCase();
    return status.contains('healthy') && !status.contains('unhealthy');
  }

  @override
  Widget build(BuildContext context) {
    final petProvider = Provider.of<PetProvider>(context);
    final reminderProvider = Provider.of<ReminderProvider>(context);
    final profileVetProvider = Provider.of<ProfileVetProvider>(context);

    final pets = petProvider.pets;
    final dogCount = pets.where((p) => p.category == 'Dog').length;
    final catCount = pets.where((p) => p.category == 'Cat').length;
    final birdCount = pets.where((p) => p.category == 'Bird').length;
    final otherCount = pets.where((p) => p.category == 'Other').length;

    final healthyWeightCount = pets.where(_isHealthyWeight).length;
    final monitorWeightCount = pets.length - healthyWeightCount;
    final favoritePetsCount = pets.where((p) => p.isFavorite).length;
    final favoriteVetsCount = profileVetProvider.vets.where((v) => v.isFavorite).length;

    final upcomingReminders = reminderProvider.reminders
        .where((r) => !r.isCompleted)
        .take(3)
        .toList();

    final urgentRemindersCount = reminderProvider.reminders
        .where((r) => !r.isCompleted && (r.isOverdue || r.isDueSoon))
        .length;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'PawPulse Dashboard 🐾💖',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome & Total Pets Banner
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFFFC1CC), Color(0xFFFF8DA1)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFFF8DA1).withValues(alpha: 0.25),
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Welcome Back! 🌸',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF880E4F),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${pets.length} ${pets.length == 1 ? 'Pet' : 'Pets'} in Care',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${reminderProvider.upcomingCount} upcoming reminders',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF880E4F),
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.35),
                      shape: BoxShape.circle,
                    ),
                    child: const Text('🐾', style: TextStyle(fontSize: 34)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Category Breakdown Section
            const Text(
              'Category Breakdown 🏷️',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF880E4F),
              ),
            ),
            const SizedBox(height: 12),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.55,
              children: [
                _buildStatCard('Dogs 🐶', dogCount, const Color(0xFFFFE4E1)),
                _buildStatCard('Cats 🐱', catCount, const Color(0xFFFFF0F5)),
                _buildStatCard('Birds 🦜', birdCount, const Color(0xFFFFE4E1)),
                _buildStatCard('Others ✨', otherCount, const Color(0xFFFFF0F5)),
              ],
            ),
            const SizedBox(height: 22),

            // Smart Care Insights Section
            const Text(
              'Smart Care Insights 💡',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF880E4F),
              ),
            ),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFFF8DA1).withValues(alpha: 0.12),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _buildInsightTile(
                          emoji: '💚',
                          label: 'Healthy Weight',
                          value: '$healthyWeightCount',
                          bgColor: const Color(0xFFFFF0F5),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _buildInsightTile(
                          emoji: '⚖️',
                          label: 'Need Monitor',
                          value: '$monitorWeightCount',
                          bgColor: const Color(0xFFFFE4E1),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _buildInsightTile(
                          emoji: '⭐',
                          label: 'Fav Pets',
                          value: '$favoritePetsCount',
                          bgColor: const Color(0xFFFFE4E1),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _buildInsightTile(
                          emoji: '🩺',
                          label: 'Pinned Vets',
                          value: '$favoriteVetsCount',
                          bgColor: const Color(0xFFFFF0F5),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),

            // Urgent Reminders Alert Banner
            if (urgentRemindersCount > 0) ...[
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFE4E1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.redAccent.withValues(alpha: 0.35)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.notifications_active_rounded, color: Color(0xFFD81B60), size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        '$urgentRemindersCount ${urgentRemindersCount == 1 ? 'reminder needs' : 'reminders need'} your attention soon!',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF880E4F),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // Upcoming Reminders Card
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Upcoming Reminders 🔔',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF880E4F),
                  ),
                ),
                if (onNavigateToReminders != null)
                  TextButton(
                    onPressed: onNavigateToReminders,
                    child: const Text(
                      'See All →',
                      style: TextStyle(
                        color: Color(0xFFD81B60),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFFF8DA1).withValues(alpha: 0.12),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: upcomingReminders.isEmpty
                  ? Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Column(
                  children: [
                    const Text('🎉', style: TextStyle(fontSize: 32)),
                    const SizedBox(height: 8),
                    const Text(
                      'All caught up! No pending reminders.',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF880E4F),
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Head over to the Reminders tab to schedule care tasks.',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              )
                  : Column(
                children: upcomingReminders.map((reminder) {
                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF0F5),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: reminder.categoryColor.withValues(alpha: 0.18),
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              reminder.categoryEmoji,
                              style: const TextStyle(fontSize: 20),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      reminder.title,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF880E4F),
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                  if (reminder.statusLabel != null)
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: reminder.statusBadgeColor.withValues(alpha: 0.14),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Text(
                                        reminder.statusLabel!,
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                          color: reminder.statusBadgeColor,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '🐾 ${reminder.petName} • ${_formatShortDateTime(reminder.dateTime)}',
                                style: TextStyle(
                                  color: Colors.grey.shade700,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, int count, Color bgColor) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFFFC1CC).withValues(alpha: 0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: Color(0xFF880E4F),
            ),
          ),
          Text(
            '$count',
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: Color(0xFFD81B60),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInsightTile({
    required String emoji,
    required String label,
    required String value,
    required Color bgColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 22)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFD81B60),
                  ),
                ),
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF880E4F),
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
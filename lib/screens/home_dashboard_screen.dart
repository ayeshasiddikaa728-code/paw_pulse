import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/pet.dart';
import '../models/reminder.dart';
import '../providers/pet_provider.dart';
import '../providers/profile_vet_provider.dart';
import '../providers/reminder_provider.dart';
import 'emergency_sos_screen.dart';
import 'expenses_screen.dart';
import 'foster_stay_screen.dart';
import 'pet_detail_screen.dart';

class HomeDashboardScreen extends StatelessWidget {
  final VoidCallback onNavigateToPets;
  final VoidCallback onNavigateToReminders;

  const HomeDashboardScreen({
    super.key,
    required this.onNavigateToPets,
    required this.onNavigateToReminders,
  });

  static const List<String> _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
  ];

  String _formatShortDate(DateTime dt) {
    final hour = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final minute = dt.minute.toString().padLeft(2, '0');
    final period = dt.hour >= 12 ? 'PM' : 'AM';
    return '${dt.day} ${_months[dt.month - 1]} • $hour:$minute $period';
  }

  String _categoryEmoji(String category) {
    switch (category) {
      case 'Cat':
        return '🐱';
      case 'Bird':
        return '🦜';
      case 'Other':
        return '✨';
      case 'Dog':
      default:
        return '🐶';
    }
  }

  String _reminderEmoji(String category) {
    switch (category) {
      case 'Food':
        return '🥣';
      case 'Vet':
        return '🩺';
      case 'Grooming':
        return '🛁';
      case 'Vaccine':
      default:
        return '💉';
    }
  }

  String _buildCareInsight(List<Pet> pets, List<Reminder> reminders) {
    final activeReminders = reminders.where((r) => !r.isCompleted).toList();
    final overdueCount = activeReminders.where((r) => r.isOverdue).length;
    final dueSoonCount = activeReminders.where((r) => r.isDueSoon).length;

    if (pets.isEmpty) {
      return 'Add your first pet in the Pets tab to start tracking health, weight, and care routines.';
    }
    if (overdueCount > 0) {
      return 'You have $overdueCount overdue care ${overdueCount == 1 ? 'task' : 'tasks'}. Tap Upcoming Care to handle it right away.';
    }
    if (dueSoonCount > 0) {
      return '$dueSoonCount ${dueSoonCount == 1 ? 'reminder is' : 'reminders are'} coming up within 24 hours.';
    }
    return 'All active care tasks are on track for your ${pets.length} ${pets.length == 1 ? 'pet' : 'pets'}.';
  }

  @override
  Widget build(BuildContext context) {
    final petProvider = Provider.of<PetProvider>(context);
    final reminderProvider = Provider.of<ReminderProvider>(context);
    final profileVetProvider = Provider.of<ProfileVetProvider>(context);

    final pets = petProvider.pets;
    final ownerName = profileVetProvider.ownerProfile.name.trim();
    final greetingName = ownerName.isNotEmpty ? ownerName : 'Pet Lover';

    final List<Pet> sortedPets = [...pets]
      ..sort((a, b) {
        if (a.isFavorite == b.isFavorite) return 0;
        return a.isFavorite ? -1 : 1;
      });

    final List<Reminder> upcomingReminders = reminderProvider.reminders
        .where((r) => !r.isCompleted)
        .toList()
      ..sort((a, b) => a.dateTime.compareTo(b.dateTime));

    final int urgentCareCount =
        upcomingReminders.where((r) => r.isOverdue || r.isDueSoon).length;
    final String insightText =
    _buildCareInsight(pets, reminderProvider.reminders);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'PawPulse 💕',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFD81B60),
                foregroundColor: Colors.white,
                padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              icon: const Icon(Icons.sos_rounded, size: 18),
              label: const Text(
                'SOS',
                style: TextStyle(fontWeight: FontWeight.w900, fontSize: 12.5),
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const EmergencySosScreen()),
                );
              },
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Soft Baby Pink Hero Banner
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFFFC1CC), Color(0xFFFF9EB5)],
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Hi $greetingName! 👋🐾',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Keep your furry besties happy, healthy, and right on schedule.',
                    style: TextStyle(
                      fontSize: 13.5,
                      color: Color(0xFF880E4F),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Urgent Care Alert Banner
            if (urgentCareCount > 0) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFE5EC),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFFFF8DA1)),
                ),
                child: Row(
                  children: [
                    const Text('🚨', style: TextStyle(fontSize: 20)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        '$urgentCareCount urgent care ${urgentCareCount == 1 ? 'item needs' : 'items need'} attention (Overdue / Due Soon)',
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF880E4F),
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: onNavigateToReminders,
                      child: const Text(
                        'View',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFD81B60),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
            ],

            // Quick Stats Row
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    title: 'Total Pets',
                    value: '${pets.length}',
                    emoji: '🐾',
                    onTap: onNavigateToPets,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    title: 'Upcoming Care',
                    value: '${upcomingReminders.length}',
                    emoji: '⏰',
                    onTap: onNavigateToReminders,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Smart Care Insights Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: const Color(0xFFFFC1CC).withValues(alpha: 0.7),
                ),
              ),
              child: Row(
                children: [
                  const Text('💡', style: TextStyle(fontSize: 20)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Smart Care Insight',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFD81B60),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          insightText,
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: Color(0xFF880E4F),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Expense & Budget Button
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(top: 12),
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: const Color(0xFF880E4F),
                  side: const BorderSide(color: Color(0xFFFFC1CC)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                  padding: const EdgeInsets.symmetric(
                    vertical: 14,
                    horizontal: 16,
                  ),
                ),
                icon: const Icon(
                  Icons.account_balance_wallet_rounded,
                  color: Color(0xFFD81B60),
                ),
                label: const Text(
                  'Pet Expense & Budget Tracker 💰',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ExpensesScreen()),
                  );
                },
              ),
            ),

            // Foster Stay & Packing Checklist Button
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(top: 10),
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: const Color(0xFF880E4F),
                  side: const BorderSide(color: Color(0xFFFFC1CC)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                  padding: const EdgeInsets.symmetric(
                    vertical: 14,
                    horizontal: 16,
                  ),
                ),
                icon: const Icon(
                  Icons.luggage_rounded,
                  color: Color(0xFFD81B60),
                ),
                label: const Text(
                  'Foster Stay & Packing Checklist 🏡🎒',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const FosterStayScreen()),
                  );
                },
              ),
            ),
            const SizedBox(height: 22),

            // My Pets Quick Preview
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'My Pets 💖',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF880E4F),
                  ),
                ),
                TextButton(
                  onPressed: onNavigateToPets,
                  child: const Text(
                    'See All',
                    style: TextStyle(
                      color: Color(0xFFD81B60),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            if (sortedPets.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'No pets added yet! Go to Pets tab and tap "+ Add Pet" to create a profile.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey),
                ),
              )
            else
              SizedBox(
                height: 112,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: sortedPets.length,
                  itemBuilder: (context, index) {
                    final pet = sortedPets[index];
                    return GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => PetDetailScreen(pet: pet),
                          ),
                        );
                      },
                      child: Container(
                        width: 152,
                        margin: const EdgeInsets.only(right: 12),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: pet.isFavorite
                                ? const Color(0xFFFF8DA1)
                                : const Color(0xFFFFC1CC).withValues(alpha: 0.6),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFFFF8DA1)
                                  .withValues(alpha: 0.12),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  _categoryEmoji(pet.category),
                                  style: const TextStyle(fontSize: 26),
                                ),
                                if (pet.isFavorite)
                                  const Icon(
                                    Icons.star_rounded,
                                    color: Colors.amber,
                                    size: 18,
                                  ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              pet.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                                color: Color(0xFF880E4F),
                              ),
                            ),
                            Text(
                              '${pet.weight} kg • ${pet.healthStatus}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11.5,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            const SizedBox(height: 22),

            // Upcoming Reminders Preview
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Upcoming Care 🗓️',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF880E4F),
                  ),
                ),
                TextButton(
                  onPressed: onNavigateToReminders,
                  child: const Text(
                    'All Reminders',
                    style: TextStyle(
                      color: Color(0xFFD81B60),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            if (upcomingReminders.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'All caught up! No pending care reminders right now. 🌸',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey),
                ),
              )
            else
              ...upcomingReminders.take(3).map((rem) {
                final badgeColor =
                rem.isOverdue ? Colors.redAccent : rem.categoryColor;
                final badgeText = rem.isOverdue ? 'Overdue' : 'Due Soon';
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFFF8DA1).withValues(alpha: 0.1),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: rem.categoryColor.withValues(alpha: 0.14),
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            _reminderEmoji(rem.category),
                            style: const TextStyle(fontSize: 20),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              rem.title,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                                color: Color(0xFF880E4F),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '🐾 ${rem.petName} • ${_formatShortDate(rem.dateTime)}',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (rem.isOverdue || rem.isDueSoon)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: badgeColor.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            badgeText,
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.bold,
                              color: badgeColor,
                            ),
                          ),
                        ),
                    ],
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required String emoji,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: const Color(0xFFFFC1CC).withValues(alpha: 0.6),
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFFF8DA1).withValues(alpha: 0.12),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 28)),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFD81B60),
                  ),
                ),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF880E4F),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_colors.dart';
import '../../providers/forest_provider.dart';
import '../../widgets/glass_card.dart';

class LeaderboardEntry {
  final String name;
  final int trees;
  final String department;
  final int rank;

  LeaderboardEntry({
    required this.name,
    required this.trees,
    required this.department,
    required this.rank,
  });
}

class LeaderboardScreen extends StatelessWidget {
  const LeaderboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Access real data from ForestProvider
    final forestProvider = Provider.of<ForestProvider>(context);
    final myTreeCount = forestProvider.totalTrees;

    // Create a single entry for the current user
    // Since there's no backend, the user is always #1 locally
    final myEntry = LeaderboardEntry(
      name: "You",
      trees: myTreeCount,
      department: "Forest Keeper",
      rank: 1,
    );

    // If you wanted to keep a 'ghost' or 'average' to beat, we could add one,
    // but the user asked to "remove mock data". So we show just the user.
    final List<LeaderboardEntry> leaderboard = [myEntry];

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text("Leaderboard"),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.share, color: AppColors.textHeading),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          // Summary Card
          GlassCard(
            borderRadius: 24,
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(24),
            opacity: 0.15,
            child: Column(
              children: [
                Text(
                  "Your Standing",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textHeading.withOpacity(0.8),
                  ),
                ),
                const SizedBox(height: 16),
                _buildPodium(context, myEntry, 160, AppColors.secondary),
              ],
            ),
          ),

          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Ranking",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textHeading,
                ),
              ),
            ),
          ),

          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: leaderboard.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                return _buildListEntry(leaderboard[index]);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPodium(
    BuildContext context,
    LeaderboardEntry entry,
    double height,
    Color color,
  ) {
    return Column(
      children: [
        CircleAvatar(
          backgroundColor: AppColors.primaryContainer,
          radius: 30,
          child: Text(
            entry.name[0],
            style: const TextStyle(fontSize: 24, color: AppColors.textHeading),
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(30),
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.4),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Text(
            "#${entry.rank}",
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          "${entry.trees} Trees",
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: AppColors.textHeading,
          ),
        ),
      ],
    );
  }

  Widget _buildListEntry(LeaderboardEntry entry) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primary.withOpacity(0.1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          SizedBox(
            width: 40,
            child: Text(
              "#${entry.rank}",
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textLight,
              ),
            ),
          ),
          CircleAvatar(
            radius: 20,
            backgroundColor: AppColors.primaryContainer,
            child: Text(
              entry.name[0],
              style: const TextStyle(
                color: AppColors.textHeading,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textHeading,
                  ),
                ),
                Text(
                  entry.department,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textLight,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.primaryContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(Icons.park, size: 16, color: AppColors.primary),
                const SizedBox(width: 4),
                Text(
                  "${entry.trees}",
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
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

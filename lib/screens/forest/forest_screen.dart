import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_colors.dart';
import '../../providers/forest_provider.dart';

class ForestScreen extends StatelessWidget {
  const ForestScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Trigger load once
    Future.microtask(
      () => Provider.of<ForestProvider>(context, listen: false).loadForest(),
    );

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text("My Study Forest"),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Consumer<ForestProvider>(
        builder: (context, forest, child) {
          return Column(
            children: [
              _buildStats(context, forest),
              Expanded(
                child: forest.forest.isEmpty
                    ? _buildEmptyState()
                    : _buildForestGrid(forest),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildStats(BuildContext context, ForestProvider forest) {
    return Container(
      padding: const EdgeInsets.all(20),
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primaryContainer.withOpacity(0.3),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem(
            "Healthy Trees",
            "${forest.totalTrees}",
            AppColors.treeHealthy,
          ),
          _buildStatItem(
            "Withered",
            "${forest.totalWithered}",
            AppColors.treeWithered,
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(color: Colors.white70)),
      ],
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.nature_people_outlined, size: 64, color: Colors.white24),
          SizedBox(height: 16),
          Text("Your forest is empty", style: TextStyle(color: Colors.white54)),
          Text(
            "Complete a sprint to plant a tree!",
            style: TextStyle(color: Colors.white30, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildForestGrid(ForestProvider forest) {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: forest.forest.length,
      itemBuilder: (context, index) {
        final tree = forest.forest[index];
        return Tooltip(
          message:
              "${tree.durationMinutes} min session\n${tree.date.toString().split(' ')[0]}",
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.park,
              color: tree.status == TreeStatus.healthy
                  ? AppColors.treeHealthy
                  : AppColors.treeWithered,
              size: 32,
            ),
          ),
        );
      },
    );
  }
}

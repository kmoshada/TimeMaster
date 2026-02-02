import 'package:flutter/foundation.dart';
import '../services/database_service.dart';

enum TreeStatus { healthy, withered }

class Tree {
  final String id;
  final DateTime date;
  final TreeStatus status;
  final int durationMinutes;

  Tree({
    required this.id,
    required this.date,
    required this.status,
    required this.durationMinutes,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'status': status.index,
      'durationMinutes': durationMinutes,
    };
  }

  factory Tree.fromMap(Map<String, dynamic> map) {
    return Tree(
      id: map['id'],
      date: DateTime.parse(map['date']),
      status: TreeStatus.values[map['status']],
      durationMinutes: map['durationMinutes'],
    );
  }
}

class ForestProvider with ChangeNotifier {
  List<Tree> _forest = [];
  final DatabaseService _dbService = DatabaseService();

  List<Tree> get forest => _forest;

  // Stats
  int get totalTrees =>
      _forest.where((t) => t.status == TreeStatus.healthy).length;
  int get totalWithered =>
      _forest.where((t) => t.status == TreeStatus.withered).length;

  bool _loaded = false;

  Future<void> loadForest() async {
    if (_loaded) return;
    try {
      _forest = await _dbService.getTrees();
      _loaded = true;
      notifyListeners();
    } catch (_) {
      // Handle error
    }
  }

  Future<void> addTree(Tree tree) async {
    await _dbService.insertTree(tree);
    _forest.insert(0, tree);
    notifyListeners();
  }
}

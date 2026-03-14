class AzkarCategory {
  final int? id;
  final String name;
  final String? icon;

  AzkarCategory({this.id, required this.name, this.icon});

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'icon': icon,
    };
  }

  factory AzkarCategory.fromMap(Map<String, dynamic> map) {
    return AzkarCategory(
      id: map['id'],
      name: map['name'],
      icon: map['icon'],
    );
  }
}

class ZikrItem {
  final int? id;
  final int categoryId;
  final String title;
  final String text;
  final String? reference;
  final int targetCount;
  final int orderIndex;
  final String? notes;

  ZikrItem({
    this.id,
    required this.categoryId,
    required this.title,
    required this.text,
    this.reference,
    required this.targetCount,
    required this.orderIndex,
    this.notes,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'category_id': categoryId,
      'title': title,
      'text': text,
      'reference': reference,
      'target_count': targetCount,
      'order_index': orderIndex,
      'notes': notes,
    };
  }

  factory ZikrItem.fromMap(Map<String, dynamic> map) {
    return ZikrItem(
      id: map['id'],
      categoryId: map['category_id'],
      title: map['title'],
      text: map['text'],
      reference: map['reference'],
      targetCount: map['target_count'],
      orderIndex: map['order_index'],
      notes: map['notes'],
    );
  }
}

class CustomZikr {
  final int? id;
  final String title;
  final String text;
  final int targetCount;
  final String? notes;

  CustomZikr({
    this.id,
    required this.title,
    required this.text,
    required this.targetCount,
    this.notes,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'text': text,
      'target_count': targetCount,
      'notes': notes,
    };
  }

  factory CustomZikr.fromMap(Map<String, dynamic> map) {
    return CustomZikr(
      id: map['id'],
      title: map['title'],
      text: map['text'],
      targetCount: map['target_count'],
      notes: map['notes'],
    );
  }
}

class DailyStats {
  final String date; // YYYY-MM-DD
  final int totalRepetitions;
  final int completedSessions;

  DailyStats({
    required this.date,
    required this.totalRepetitions,
    required this.completedSessions,
  });

  Map<String, dynamic> toMap() {
    return {
      'date': date,
      'total_repetitions': totalRepetitions,
      'completed_sessions': completedSessions,
    };
  }

  factory DailyStats.fromMap(Map<String, dynamic> map) {
    return DailyStats(
      date: map['date'],
      totalRepetitions: map['total_repetitions'],
      completedSessions: map['completed_sessions'],
    );
  }
}

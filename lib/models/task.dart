import 'package:cloud_firestore/cloud_firestore.dart';

class AppTask {
  final String id;
  final String title;
  final String type; // 'diaria', 'extra', 'bonus'
  final int value;
  final String status; // 'pendente_crianca', 'pendente_validacao', 'validada', 'rejeitada', 'expirada'
  final bool wasRejected;
  final DateTime dateCreated;

  AppTask({
    required this.id,
    required this.title,
    required this.type,
    required this.value,
    required this.status,
    required this.wasRejected,
    required this.dateCreated,
  });

  factory AppTask.fromMap(Map<String, dynamic> data, String documentId) {
    return AppTask(
      id: documentId,
      title: data['title'] ?? '',
      type: data['type'] ?? 'diaria',
      value: data['value'] ?? 0,
      status: data['status'] ?? 'pendente_crianca',
      wasRejected: data['wasRejected'] ?? false,
      dateCreated: (data['dateCreated'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'type': type,
      'value': value,
      'status': status,
      'wasRejected': wasRejected,
      'dateCreated': Timestamp.fromDate(dateCreated),
    };
  }

  AppTask copyWith({
    String? id,
    String? title,
    String? type,
    int? value,
    String? status,
    bool? wasRejected,
    DateTime? dateCreated,
  }) {
    return AppTask(
      id: id ?? this.id,
      title: title ?? this.title,
      type: type ?? this.type,
      value: value ?? this.value,
      status: status ?? this.status,
      wasRejected: wasRejected ?? this.wasRejected,
      dateCreated: dateCreated ?? this.dateCreated,
    );
  }
}

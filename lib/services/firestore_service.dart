import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user.dart';
import '../models/task.dart';
import '../models/wallet.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Coleções
  CollectionReference get _usersRef => _db.collection('users');
  CollectionReference get _tasksRef => _db.collection('tasks');
  DocumentReference get _walletRef => _db.collection('wallet').doc('main');

  // Inicialização (Seeding)
  Future<void> initializeDatabase() async {
    // 1. Criar Carteira se não existir
    final walletDoc = await _walletRef.get();
    if (!walletDoc.exists) {
      await _walletRef.set({'balance': 0, 'lastPenaltyRun': FieldValue.serverTimestamp()});
    }

    // 2. Criar Usuários Padrão se a coleção estiver vazia
    final usersSnapshot = await _usersRef.limit(1).get();
    if (usersSnapshot.docs.isEmpty) {
      final initialUsers = [
        {'id': 'mae_taise', 'name': 'Mãe Taíse', 'role': 'admin', 'pin': '2115'},
        {'id': 'tia_de', 'name': 'Tia Dê', 'role': 'admin', 'pin': '1970'},
        {'id': 'tio_dan_tia_gui', 'name': 'Tio Dan e Tia Gui', 'role': 'bonus_user', 'pin': '3110'},
        {'id': 'lukinhas', 'name': 'Lukinhas', 'role': 'child', 'pin': '0100'},
      ];

      final batch = _db.batch();
      for (var user in initialUsers) {
        final docRef = _usersRef.doc(user['id']);
        batch.set(docRef, {
          'name': user['name'],
          'role': user['role'],
          'pin': user['pin'],
        });
      }
      await batch.commit();
    }
  }

  // --- USERS ---
  Future<List<AppUser>> getUsers() async {
    final snapshot = await _usersRef.get();
    return snapshot.docs
        .map((doc) => AppUser.fromMap(doc.data() as Map<String, dynamic>, doc.id))
        .toList();
  }

  // --- TASKS ---
  Stream<List<AppTask>> getTasksStream() {
    return _tasksRef.orderBy('dateCreated', descending: true).snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => AppTask.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();
    });
  }

  Future<void> addTask(String title, String type, int value) async {
    await _tasksRef.add({
      'title': title,
      'type': type,
      'value': value,
      'status': 'pendente_crianca',
      'wasRejected': false,
      'dateCreated': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateTaskStatus(String taskId, String newStatus, {bool wasRejected = false}) async {
    await _tasksRef.doc(taskId).update({
      'status': newStatus,
      'wasRejected': wasRejected,
    });
  }

  Future<void> deleteTask(String taskId) async {
    await _tasksRef.doc(taskId).delete();
  }

  // --- WALLET ---
  Stream<Wallet> getWalletStream() {
    return _walletRef.snapshots().map((doc) {
      if (!doc.exists) return Wallet(balance: 0);
      return Wallet.fromMap(doc.data() as Map<String, dynamic>);
    });
  }

  Future<void> updateWalletBalance(int amountToAdd) async {
    await _walletRef.update({
      'balance': FieldValue.increment(amountToAdd),
    });
  }

  Future<void> resetDatabase() async {
    // Apaga todas as tarefas
    final tasksSnapshot = await _tasksRef.get();
    final batch = _db.batch();
    for (var doc in tasksSnapshot.docs) {
      batch.delete(doc.reference);
    }
    
    // Zera a carteira
    batch.update(_walletRef, {'balance': 0});
    
    await batch.commit();
  }
}

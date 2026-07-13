import 'package:flutter/material.dart';
import '../models/task.dart';
import '../models/wallet.dart';
import '../services/firestore_service.dart';

class AppProvider with ChangeNotifier {
  final FirestoreService _firestoreService;
  
  List<AppTask> _tasks = [];
  Wallet _wallet = Wallet(balance: 0);

  AppProvider(this._firestoreService) {
    _initStreams();
  }

  List<AppTask> get tasks => _tasks;
  Wallet get wallet => _wallet;

  void _initStreams() {
    _firestoreService.getTasksStream().listen((taskList) {
      _tasks = taskList;
      notifyListeners();
    });

    _firestoreService.getWalletStream().listen((walletData) {
      _wallet = walletData;
      notifyListeners();
    });
  }

  // --- REGRAS DE NEGÓCIO ---

  // Cálculo Dinâmico de Tarefas Diárias (Teto 30 divido pelo total ativas no dia)
  int get dailyTaskValue {
    final dailyTasks = _tasks.where((t) => t.type == 'diaria').toList();
    if (dailyTasks.isEmpty) return 0;
    return (30 / dailyTasks.length).floor();
  }

  // Ações da Criança
  Future<void> markTaskAsDone(AppTask task) async {
    await _firestoreService.updateTaskStatus(task.id, 'pendente_validacao');
  }

  Future<void> suggestExtraTask(String title) async {
    // Extras valem sempre 1 moeda
    await _firestoreService.addTask(title, 'extra', 1);
  }

  // Ações de Adultos
  Future<void> approveTask(AppTask task) async {
    int valueToAdd = 0;

    if (task.type == 'diaria') {
      valueToAdd = dailyTaskValue;
    } else {
      valueToAdd = task.value;
    }

    // Se a tarefa foi rejeitada antes, a multa já foi aplicada.
    // Agora que ele refez corretamente, ganha apenas o valor normal.
    await _firestoreService.updateTaskStatus(task.id, 'validada', wasRejected: false);
    await _firestoreService.updateWalletBalance(valueToAdd);
  }

  Future<void> rejectTask(AppTask task) async {
    int penalty = 0;
    if (task.type == 'diaria') {
      penalty = dailyTaskValue;
    } else {
      penalty = task.value;
    }

    // Se já foi rejeitada antes, não multa de novo. 
    // Só multa se for a primeira rejeição.
    if (!task.wasRejected) {
       await _firestoreService.updateWalletBalance(-penalty);
    }
    
    // Fica vermelha para refazer
    await _firestoreService.updateTaskStatus(task.id, 'rejeitada', wasRejected: true);
  }

  // Admin
  Future<void> addDailyTask(String title) async {
    await _firestoreService.addTask(title, 'diaria', 0); // O valor é calculado dinamicamente
  }

  Future<void> addBonusTask(String title) async {
    // Contratos Especiais valem 3 moedas fixas
    await _firestoreService.addTask(title, 'bonus', 3);
  }

  Future<void> resetBank() async {
    await _firestoreService.resetDatabase();
  }
}

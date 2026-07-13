import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../services/auth_service.dart';
import '../widgets/task_card.dart';
import '../theme/app_theme.dart';
import 'login_screen.dart';

class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key});

  void _showAddTaskDialog(BuildContext context, AppProvider appProvider, bool isBonus) {
    String title = '';
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppTheme.black,
          title: Text(isBonus ? 'Novo Contrato Especial' : 'Nova Tarefa Diária', style: const TextStyle(color: AppTheme.electricBlue)),
          content: TextField(
            autofocus: true,
            style: const TextStyle(color: AppTheme.white),
            decoration: const InputDecoration(
              hintText: 'Título da tarefa',
              hintStyle: TextStyle(color: Colors.grey),
              enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: AppTheme.electricBlue)),
              focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: AppTheme.electricBlue, width: 2)),
            ),
            onChanged: (val) => title = val,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('CANCELAR', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              onPressed: () {
                if (title.isNotEmpty) {
                  if (isBonus) {
                    appProvider.addBonusTask(title);
                  } else {
                    appProvider.addDailyTask(title);
                  }
                  Navigator.pop(context);
                }
              },
              child: const Text('CRIAR'),
            ),
          ],
        );
      },
    );
  }

  void _showResetBankDialog(BuildContext context, AppProvider appProvider) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppTheme.black,
          title: const Text('Atenção!', style: TextStyle(color: AppTheme.redDanger)),
          content: const Text('Tem certeza que deseja zerar o banco e excluir todas as tarefas?', style: TextStyle(color: AppTheme.white)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('CANCELAR', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.redDanger),
              onPressed: () {
                appProvider.resetBank();
                Navigator.pop(context);
              },
              child: const Text('ZERAR BANCO', style: TextStyle(color: AppTheme.white)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context, listen: false);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('PAINEL ADMIN'),
        actions: [
          IconButton(
            icon: const Icon(Icons.warning, color: AppTheme.redDanger),
            onPressed: () => _showResetBankDialog(context, Provider.of<AppProvider>(context, listen: false)),
            tooltip: 'Zerar Banco',
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await authService.logout();
              if (context.mounted) {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                );
              }
            },
          )
        ],
      ),
      body: Consumer<AppProvider>(
        builder: (context, appProvider, child) {
          final tasks = appProvider.tasks;
          final balance = appProvider.wallet.balance;

          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'SALDO LUKINHAS: $balance',
                      style: Theme.of(context).textTheme.displayMedium?.copyWith(
                        color: AppTheme.electricBlue,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.add_task),
                        label: const Text('DIÁRIA'),
                        onPressed: () => _showAddTaskDialog(context, appProvider, false),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.star),
                        label: const Text('ESPECIAL'),
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.purpleAccent),
                        onPressed: () => _showAddTaskDialog(context, appProvider, true),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Text('GERENCIAMENTO DE CONTRATOS', style: Theme.of(context).textTheme.labelLarge?.copyWith(color: Colors.grey[400])),
                const SizedBox(height: 8),
                Expanded(
                  child: tasks.isEmpty
                      ? const Center(child: Text('Nenhum contrato ativo.'))
                      : ListView.builder(
                          itemCount: tasks.length,
                          itemBuilder: (context, index) {
                            return TaskCard(
                              task: tasks[index],
                              isAdminOrBonus: true,
                            );
                          },
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

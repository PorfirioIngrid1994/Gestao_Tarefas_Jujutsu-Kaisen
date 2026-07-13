import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../services/auth_service.dart';
import '../widgets/progress_bar.dart';
import '../widgets/task_card.dart';
import '../theme/app_theme.dart';
import 'login_screen.dart';

class ChildDashboard extends StatelessWidget {
  const ChildDashboard({super.key});

  void _showAddExtraTaskDialog(BuildContext context, AppProvider appProvider) {
    String title = '';
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppTheme.black,
          title: const Text('Sugerir Tarefa Extra', style: TextStyle(color: AppTheme.electricBlue)),
          content: TextField(
            autofocus: true,
            style: const TextStyle(color: AppTheme.white),
            decoration: const InputDecoration(
              hintText: 'O que você fez?',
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
                  appProvider.suggestExtraTask(title);
                  Navigator.pop(context);
                }
              },
              child: const Text('ENVIAR'),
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
        title: const Text('CONTRATO DO TOJI'),
        actions: [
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
                // Saldo
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2A2A2A),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.electricBlue, width: 2),
                  ),
                  child: Column(
                    children: [
                      Text(
                        'MOEDAS CELESTIAIS',
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: Colors.grey[400],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        balance.toString(),
                        style: Theme.of(context).textTheme.displayLarge?.copyWith(
                          fontSize: 48,
                          color: AppTheme.electricBlue,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                
                // Barra de Progresso
                TojiProgressBar(balance: balance),
                const SizedBox(height: 32),
                
                // Tarefas
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'SEUS CONTRATOS',
                      style: Theme.of(context).textTheme.displayMedium,
                    ),
                    IconButton(
                      icon: const Icon(Icons.add_circle, color: AppTheme.electricBlue, size: 32),
                      onPressed: () => _showAddExtraTaskDialog(context, appProvider),
                      tooltip: 'Sugerir Tarefa Extra',
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                
                Expanded(
                  child: tasks.isEmpty
                      ? const Center(child: Text('Nenhum contrato disponível.'))
                      : ListView.builder(
                          itemCount: tasks.length,
                          itemBuilder: (context, index) {
                            return TaskCard(
                              task: tasks[index],
                              isAdminOrBonus: false,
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

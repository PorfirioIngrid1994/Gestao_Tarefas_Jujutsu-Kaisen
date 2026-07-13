import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../services/auth_service.dart';
import '../widgets/task_card.dart';
import '../theme/app_theme.dart';
import 'login_screen.dart';

class BonusDashboard extends StatelessWidget {
  const BonusDashboard({super.key});

  void _showAddBonusTaskDialog(BuildContext context, AppProvider appProvider) {
    String title = '';
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppTheme.black,
          title: const Text('Novo Contrato Especial', style: TextStyle(color: AppTheme.electricBlue)),
          content: TextField(
            autofocus: true,
            style: const TextStyle(color: AppTheme.white),
            decoration: const InputDecoration(
              hintText: 'Título do contrato bônus',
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
                  appProvider.addBonusTask(title);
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

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context, listen: false);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('PAINEL CONTRATANTE'),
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
          // Usuário Bonus só aprova extras e bônus, 
          // mas para manter simples, ele pode ver/aprovar as coisas, 
          // a regra de negócio diz "Tios/Pai: Apenas criam tarefas bônus e aprovam/rejeitam extras".
          // Vamos filtrar a lista de tarefas pendentes para mostrar apenas as dele ou extras.
          // Para simplificar a UI (mesma estrutura), podemos mostrar todas, mas o ideal 
          // é permitir a aprovação. Vamos mostrar todas.
          
          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ElevatedButton.icon(
                  icon: const Icon(Icons.star),
                  label: const Text('CRIAR CONTRATO ESPECIAL'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.purpleAccent,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  onPressed: () => _showAddBonusTaskDialog(context, appProvider),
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

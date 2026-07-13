import 'package:flutter/material.dart';
import '../models/task.dart';
import '../theme/app_theme.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/user.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
class TaskCard extends StatelessWidget {
  final AppTask task;
  final bool isAdminOrBonus;

  const TaskCard({
    super.key,
    required this.task,
    required this.isAdminOrBonus,
  });

  @override
  Widget build(BuildContext context) {
    final appProvider = Provider.of<AppProvider>(context, listen: false);
    
    // Calcula o valor dinâmico se for diária
    int displayValue = task.type == 'diaria' ? appProvider.dailyTaskValue : task.value;
    
    Color statusColor = Colors.grey;
    String statusText = '';
    
    switch (task.status) {
      case 'pendente_crianca':
        statusColor = AppTheme.electricBlue;
        statusText = 'PENDENTE';
        break;
      case 'pendente_validacao':
        statusColor = Colors.orange;
        statusText = 'AGUARDANDO VALIDAÇÃO';
        break;
      case 'validada':
        statusColor = Colors.green;
        statusText = 'CONCLUÍDA';
        break;
      case 'rejeitada':
        statusColor = AppTheme.redDanger;
        statusText = 'QUEBRA DE CONTRATO (REFAZER)';
        break;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        task.title,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: task.wasRejected ? AppTheme.redDanger : AppTheme.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: statusColor.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: statusColor),
                        ),
                        child: Text(
                          statusText,
                          style: TextStyle(color: statusColor, fontSize: 10, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppTheme.electricBlue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppTheme.electricBlue),
                  ),
                  child: Text(
                    '+$displayValue',
                    style: const TextStyle(
                      color: AppTheme.electricBlue,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            // Botões de Ação
            if (!isAdminOrBonus && (task.status == 'pendente_crianca' || task.status == 'rejeitada'))
              ElevatedButton(
                onPressed: () => appProvider.markTaskAsDone(task),
                child: const Text('MARCAR COMO FEITO'),
              ),
              
            if (isAdminOrBonus && task.status == 'pendente_validacao')
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                      onPressed: () => appProvider.approveTask(task),
                      child: const Text('APROVAR', style: TextStyle(color: Colors.white)),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: AppTheme.redDanger),
                      onPressed: () => appProvider.rejectTask(task),
                      child: const Text('REJEITAR', style: TextStyle(color: Colors.white)),
                    ),
                  ),
                ],
              ),
              
             if (isAdminOrBonus && (task.status == 'pendente_crianca' || task.status == 'rejeitada' || task.status == 'validada'))
              Align(
                alignment: Alignment.centerRight,
                child: IconButton(
                  icon: const Icon(Icons.delete, color: AppTheme.redDanger),
                  onPressed: () => Provider.of<FirestoreService>(context, listen: false).deleteTask(task.id),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

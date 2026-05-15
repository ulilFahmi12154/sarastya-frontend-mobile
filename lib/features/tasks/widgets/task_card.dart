import 'package:flutter/material.dart';

import '../../../core/utils/date_formatter.dart';
import '../models/task_model.dart';
import 'task_status_badge.dart';

class TaskCard extends StatelessWidget {
  const TaskCard({
    required this.task,
    required this.onEdit,
    required this.onDelete,
    required this.onStatusChanged,
    super.key,
  });

  final TaskModel task;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final ValueChanged<String> onStatusChanged;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    task.title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                PopupMenuButton<_TaskAction>(
                  tooltip: 'Task actions',
                  onSelected: (value) {
                    switch (value) {
                      case _TaskAction.todo:
                        onStatusChanged('Todo');
                        break;
                      case _TaskAction.doing:
                        onStatusChanged('Doing');
                        break;
                      case _TaskAction.done:
                        onStatusChanged('Done');
                        break;
                      case _TaskAction.edit:
                        onEdit();
                        break;
                      case _TaskAction.delete:
                        onDelete();
                        break;
                    }
                  },
                  itemBuilder: (context) => const [
                    PopupMenuItem(
                      value: _TaskAction.todo,
                      child: Text('Set Todo'),
                    ),
                    PopupMenuItem(
                      value: _TaskAction.doing,
                      child: Text('Set Doing'),
                    ),
                    PopupMenuItem(
                      value: _TaskAction.done,
                      child: Text('Set Done'),
                    ),
                    PopupMenuDivider(),
                    PopupMenuItem(
                      value: _TaskAction.edit,
                      child: ListTile(
                        leading: Icon(Icons.edit_outlined),
                        title: Text('Edit'),
                      ),
                    ),
                    PopupMenuItem(
                      value: _TaskAction.delete,
                      child: ListTile(
                        leading: Icon(Icons.delete_outline),
                        title: Text('Delete'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            if (task.content.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                task.content,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                TaskStatusBadge(status: task.status),
                _MetaChip(
                  icon: Icons.priority_high,
                  label: 'Priority ${task.priority}',
                ),
                _MetaChip(
                  icon: Icons.event_outlined,
                  label: DateFormatter.formatDate(task.dueDate),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: colorScheme.onSurfaceVariant),
          const SizedBox(width: 6),
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

enum _TaskAction { todo, doing, done, edit, delete }

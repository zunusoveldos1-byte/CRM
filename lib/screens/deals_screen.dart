import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:crm_app/providers/deal_provider.dart';
import 'package:crm_app/models/deal.dart';

class DealsScreen extends StatefulWidget {
  const DealsScreen({Key? key}) : super(key: key);

  @override
  _DealsScreenState createState() => _DealsScreenState();
}

class _DealsScreenState extends State<DealsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<DealProvider>(context, listen: false).loadDeals();
    });
  }

  @override
  Widget build(BuildContext context) {
    final dealProvider = Provider.of<DealProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Сделки'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showAddDealDialog(context),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildStageFilter(dealProvider),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => dealProvider.loadDeals(),
              child: _buildContent(dealProvider),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStageFilter(DealProvider provider) {
    final List<Map<String, dynamic>> stages = [
      {'value': 'all', 'label': 'Все', 'color': Colors.grey},
      {'value': 'lead', 'label': 'Лид', 'color': Colors.blue},
      {'value': 'contacted', 'label': 'Связались', 'color': Colors.lightBlue},
      {'value': 'negotiation', 'label': 'Переговоры', 'color': Colors.orange},
      {'value': 'contract', 'label': 'Договор', 'color': Colors.green},
      {'value': 'closed_won', 'label': 'Успешные', 'color': Colors.green},
      {'value': 'closed_lost', 'label': 'Неуспешные', 'color': Colors.red},
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: stages.map((stage) {
          final isSelected = provider.filterStage == stage['value'];
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              label: Text(stage['label'] as String),
              selected: isSelected,
              onSelected: (_) {
                provider.setFilterStage(stage['value'] as String);
              },
              backgroundColor: isSelected
                  ? stage['color'] as Color
                  : Colors.grey[200],
              selectedColor: stage['color'] as Color,
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : Colors.black,
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildContent(DealProvider provider) {
    if (provider.isLoading && provider.deals.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.error != null && provider.deals.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(provider.error!),
            ElevatedButton(
              onPressed: () => provider.loadDeals(),
              child: const Text('Повторить'),
            ),
          ],
        ),
      );
    }

    if (provider.deals.isEmpty) {
      return const Center(
        child: Text('Нет сделок'),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: provider.deals.length,
      itemBuilder: (context, index) {
        final deal = provider.deals[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            contentPadding: const EdgeInsets.all(16),
            leading: Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: deal.stageColor.withOpacity(0.2),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Center(
                child: Text(
                  '${deal.probability}%',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: deal.stageColor,
                  ),
                ),
              ),
            ),
            title: Text(
              deal.title,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Text('Клиент: ${deal.clientName ?? "Не указан"}'),
                Text('Сумма: ${deal.formattedValue}'),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: deal.stageColor.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        deal.stageText,
                        style: TextStyle(
                          color: deal.stageColor,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    const Spacer(),
                    if (deal.expectedCloseDate != null)
                      Text(
                        DateFormat('dd.MM.yyyy').format(deal.expectedCloseDate!),
                        style: const TextStyle(fontSize: 12),
                      ),
                  ],
                ),
              ],
            ),
            trailing: IconButton(
              icon: const Icon(Icons.more_vert),
              onPressed: () {
                _showDealActions(context, deal, provider);
              },
            ),
            onTap: () {
              _showDealDetails(context, deal);
            },
          ),
        );
      },
    );
  }

  void _showAddDealDialog(BuildContext context) {
    final _formKey = GlobalKey<FormState>();
    final _titleController = TextEditingController();
    final _descriptionController = TextEditingController();
    final _valueController = TextEditingController();
    final _probabilityController = TextEditingController(text: '50');
    String _stage = 'lead';
    DateTime? _expectedCloseDate;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Добавить сделку'),
          content: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: _titleController,
                    decoration: const InputDecoration(
                      labelText: 'Название сделки',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Введите название';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _descriptionController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Описание',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _valueController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Сумма',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Введите сумму';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _probabilityController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Вероятность (%)',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Введите вероятность';
                      }
                      final prob = int.tryParse(value);
                      if (prob == null || prob < 0 || prob > 100) {
                        return 'Введите число от 0 до 100';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: _stage,
                    decoration: const InputDecoration(
                      labelText: 'Стадия',
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'lead',
                        child: Text('Лид'),
                      ),
                      DropdownMenuItem(
                        value: 'contacted',
                        child: Text('Связались'),
                      ),
                      DropdownMenuItem(
                        value: 'negotiation',
                        child: Text('Переговоры'),
                      ),
                      DropdownMenuItem(
                        value: 'contract',
                        child: Text('Договор'),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        _stage = value;
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  ListTile(
                    leading: const Icon(Icons.calendar_today),
                    title: const Text('Дата закрытия'),
                    subtitle: Text(
                      _expectedCloseDate != null
                          ? DateFormat('dd.MM.yyyy').format(_expectedCloseDate!)
                          : 'Не указана',
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.calendar_month),
                      onPressed: () async {
                        final date = await showDatePicker(
                          context: context,
                          initialDate: DateTime.now(),
                          firstDate: DateTime.now(),
                          lastDate: DateTime.now().add(const Duration(days: 365)),
                        );
                        if (date != null) {
                          setState(() {
                            _expectedCloseDate = date;
                          });
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Отмена'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (_formKey.currentState!.validate()) {
                  final deal = Deal(
                    id: 0,
                    title: _titleController.text,
                    description: _descriptionController.text,
                    client: 1, // TODO: Добавить выбор клиента
                    value: double.parse(_valueController.text),
                    stage: _stage,
                    probability: int.parse(_probabilityController.text),
                    expectedCloseDate: _expectedCloseDate,
                    createdAt: DateTime.now(),
                    updatedAt: DateTime.now(),
                    owner: 1,
                  );

                  try {
                    await Provider.of<DealProvider>(context, listen: false)
                        .createDeal(deal);
                    Navigator.pop(context);
                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Ошибка: $e')),
                    );
                  }
                }
              },
              child: const Text('Сохранить'),
            ),
          ],
        );
      },
    );
  }

  void _showDealActions(
    BuildContext context,
    Deal deal,
    DealProvider provider,
  ) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.edit),
                title: const Text('Редактировать'),
                onTap: () {
                  Navigator.pop(context);
                  // TODO: реализовать редактирование
                },
              ),
              ListTile(
                leading: const Icon(Icons.change_circle),
                title: const Text('Изменить стадию'),
                onTap: () {
                  Navigator.pop(context);
                  _showChangeStageDialog(context, deal, provider);
                },
              ),
              ListTile(
                leading: const Icon(Icons.delete, color: Colors.red),
                title: const Text('Удалить', style: TextStyle(color: Colors.red)),
                onTap: () {
                  Navigator.pop(context);
                  _showDeleteDialog(context, deal, provider);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showDealDetails(BuildContext context, Deal deal) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(deal.title),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Клиент: ${deal.clientName ?? "Не указан"}'),
                const SizedBox(height: 8),
                Text('Сумма: ${deal.formattedValue}'),
                const SizedBox(height: 8),
                Text('Стадия: ${deal.stageText}'),
                const SizedBox(height: 8),
                Text('Вероятность: ${deal.probability}%'),
                const SizedBox(height: 8),
                if (deal.expectedCloseDate != null)
                  Text('Дата закрытия: ${DateFormat('dd.MM.yyyy').format(deal.expectedCloseDate!)}'),
                const SizedBox(height: 8),
                if (deal.description.isNotEmpty)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Описание:'),
                      Text(deal.description),
                    ],
                  ),
                const SizedBox(height: 8),
                Text('Создана: ${DateFormat('dd.MM.yyyy HH:mm').format(deal.createdAt)}'),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Закрыть'),
            ),
          ],
        );
      },
    );
  }

  void _showChangeStageDialog(
    BuildContext context,
    Deal deal,
    DealProvider provider,
  ) {
    String? newStage;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Изменить стадию сделки'),
          content: DropdownButtonFormField<String>(
            value: deal.stage,
            decoration: const InputDecoration(
              labelText: 'Новая стадия',
              border: OutlineInputBorder(),
            ),
            items: const [
              DropdownMenuItem(
                value: 'lead',
                child: Text('Лид'),
              ),
              DropdownMenuItem(
                value: 'contacted',
                child: Text('Связались'),
              ),
              DropdownMenuItem(
                value: 'negotiation',
                child: Text('Переговоры'),
              ),
              DropdownMenuItem(
                value: 'contract',
                child: Text('Договор'),
              ),
              DropdownMenuItem(
                value: 'closed_won',
                child: Text('Закрыта успешно'),
              ),
              DropdownMenuItem(
                value: 'closed_lost',
                child: Text('Закрыта неуспешно'),
              ),
            ],
            onChanged: (value) {
              newStage = value;
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Отмена'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (newStage != null && newStage != deal.stage) {
                  try {
                    await provider.updateDealStage(deal.id, newStage!);
                    Navigator.pop(context);
                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Ошибка: $e')),
                    );
                  }
                }
              },
              child: const Text('Сохранить'),
            ),
          ],
        );
      },
    );
  }

  void _showDeleteDialog(
    BuildContext context,
    Deal deal,
    DealProvider provider,
  ) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Удалить сделку?'),
          content: Text('Вы уверены, что хотите удалить сделку "${deal.title}"?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Отмена'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () async {
                try {
                  await provider.deleteDeal(deal.id);
                  Navigator.pop(context);
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Ошибка: $e')),
                  );
                }
              },
              child: const Text('Удалить', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }
}
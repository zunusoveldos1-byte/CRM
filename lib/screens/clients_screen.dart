import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:crm_app/providers/client_provider.dart';
import 'package:crm_app/models/client.dart';

class ClientsScreen extends StatefulWidget {
  const ClientsScreen({Key? key}) : super(key: key);

  @override
  _ClientsScreenState createState() => _ClientsScreenState();
}

class _ClientsScreenState extends State<ClientsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ClientProvider>(context, listen: false).loadClients();
    });
  }

  @override
  Widget build(BuildContext context) {
    final clientProvider = Provider.of<ClientProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Клиенты'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              _showAddClientDialog(context);
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => clientProvider.loadClients(),
        child: _buildContent(clientProvider),
      ),
    );
  }

  Widget _buildContent(ClientProvider provider) {
    if (provider.isLoading && provider.clients.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.error != null && provider.clients.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(provider.error!),
            ElevatedButton(
              onPressed: () => provider.loadClients(),
              child: const Text('Повторить'),
            ),
          ],
        ),
      );
    }

    if (provider.clients.isEmpty) {
      return const Center(
        child: Text('Нет клиентов'),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: provider.clients.length,
      itemBuilder: (context, index) {
        final client = provider.clients[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            contentPadding: const EdgeInsets.all(16),
            leading: CircleAvatar(
              backgroundColor: _getStatusColor(client.status),
              child: Text(
                client.name[0].toUpperCase(),
                style: const TextStyle(color: Colors.white),
              ),
            ),
            title: Text(
              client.name,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Text(client.email),
                Text(client.company),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: _getStatusColor(client.status).withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        client.statusText,
                        style: TextStyle(
                          color: _getStatusColor(client.status),
                          fontSize: 12,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      'Сделок: ${client.dealsCount ?? 0}',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              ],
            ),
            trailing: IconButton(
              icon: const Icon(Icons.more_vert),
              onPressed: () {
                _showClientActions(context, client, provider);
              },
            ),
            onTap: () {
              _showClientDetails(context, client);
            },
          ),
        );
      },
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'lead':
        return Colors.blue;
      case 'active':
        return Colors.green;
      case 'inactive':
        return Colors.orange;
      case 'former':
        return Colors.grey;
      default:
        return Colors.grey;
    }
  }

  void _showAddClientDialog(BuildContext context) {
    final _formKey = GlobalKey<FormState>();
    final _nameController = TextEditingController();
    final _emailController = TextEditingController();
    final _phoneController = TextEditingController();
    final _companyController = TextEditingController();
    String _status = 'lead';

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Добавить клиента'),
          content: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Имя',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Введите имя';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _emailController,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Введите email';
                      }
                      if (!value.contains('@')) {
                        return 'Введите корректный email';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _phoneController,
                    decoration: const InputDecoration(
                      labelText: 'Телефон',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _companyController,
                    decoration: const InputDecoration(
                      labelText: 'Компания',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: _status,
                    decoration: const InputDecoration(
                      labelText: 'Статус',
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'lead',
                        child: Text('Лид'),
                      ),
                      DropdownMenuItem(
                        value: 'active',
                        child: Text('Активный'),
                      ),
                      DropdownMenuItem(
                        value: 'inactive',
                        child: Text('Неактивный'),
                      ),
                      DropdownMenuItem(
                        value: 'former',
                        child: Text('Бывший клиент'),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        _status = value;
                      }
                    },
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
                  final client = Client(
                    id: 0,
                    name: _nameController.text,
                    email: _emailController.text,
                    phone: _phoneController.text,
                    company: _companyController.text,
                    status: _status,
                    createdAt: DateTime.now(),
                    updatedAt: DateTime.now(),
                    owner: 1, // TODO: Получить из токена
                  );

                  try {
                    await Provider.of<ClientProvider>(context, listen: false)
                        .createClient(client);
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

  void _showClientActions(
      BuildContext context,
      Client client,
      ClientProvider provider,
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
                  _showEditClientDialog(context, client, provider);
                },
              ),
              ListTile(
                leading: const Icon(Icons.delete, color: Colors.red),
                title: const Text('Удалить', style: TextStyle(color: Colors.red)),
                onTap: () {
                  Navigator.pop(context);
                  _showDeleteDialog(context, client, provider);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showClientDetails(BuildContext context, Client client) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(client.name),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Email: ${client.email}'),
                const SizedBox(height: 8),
                Text('Телефон: ${client.phone}'),
                const SizedBox(height: 8),
                Text('Компания: ${client.company}'),
                const SizedBox(height: 8),
                Text('Статус: ${client.statusText}'),
                const SizedBox(height: 8),
                Text('Создан: ${client.formattedCreatedAt}'),
                const SizedBox(height: 8),
                Text('Сделок: ${client.dealsCount ?? 0}'),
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

  void _showEditClientDialog(
      BuildContext context,
      Client client,
      ClientProvider provider,
      ) {
    final _formKey = GlobalKey<FormState>();
    final _nameController = TextEditingController(text: client.name);
    final _emailController = TextEditingController(text: client.email);
    final _phoneController = TextEditingController(text: client.phone);
    final _companyController = TextEditingController(text: client.company);
    String _status = client.status;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Редактировать клиента'),
          content: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Имя',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Введите имя';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _emailController,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Введите email';
                      }
                      if (!value.contains('@')) {
                        return 'Введите корректный email';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _phoneController,
                    decoration: const InputDecoration(
                      labelText: 'Телефон',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _companyController,
                    decoration: const InputDecoration(
                      labelText: 'Компания',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: _status,
                    decoration: const InputDecoration(
                      labelText: 'Статус',
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'lead',
                        child: Text('Лид'),
                      ),
                      DropdownMenuItem(
                        value: 'active',
                        child: Text('Активный'),
                      ),
                      DropdownMenuItem(
                        value: 'inactive',
                        child: Text('Неактивный'),
                      ),
                      DropdownMenuItem(
                        value: 'former',
                        child: Text('Бывший клиент'),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        _status = value;
                      }
                    },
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
                  final updatedClient = Client(
                    id: client.id,
                    name: _nameController.text,
                    email: _emailController.text,
                    phone: _phoneController.text,
                    company: _companyController.text,
                    status: _status,
                    createdAt: client.createdAt,
                    updatedAt: DateTime.now(),
                    owner: client.owner,
                  );

                  try {
                    await provider.updateClient(updatedClient);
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
      Client client,
      ClientProvider provider,
      ) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Удалить клиента?'),
          content: Text('Вы уверены, что хотите удалить клиента "${client.name}"?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Отмена'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () async {
                try {
                  await provider.deleteClient(client.id);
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
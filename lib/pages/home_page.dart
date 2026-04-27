import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/counter_provider.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {

  final ApiService api = ApiService();
  final StorageService storage = StorageService();

  String dataTersimpan = "Belum ada data";
  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _emailCtrl = TextEditingController();
  Map<String, dynamic>? savedUser;

  @override
  void initState() {
    super.initState();
    _loadSavedUser();
  }

  Future<void> _loadSavedUser() async {
    final u = await storage.loadUser();
    if (u != null) {
      setState(() {
        savedUser = u;
      });
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Praktikum Flutter")),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [

              //  HTTP
              FutureBuilder(
              future: api.fetchData(),
              builder: (context, snapshot) {
                if (snapshot.hasData) {
                  final data = snapshot.data!;
                  return Card(
                    color: Colors.white,
                    elevation: 2,
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.article, color: Colors.deepPurple),
                              SizedBox(width: 8),
                              Text('Post', style: TextStyle(fontWeight: FontWeight.bold)),
                            ],
                          ),
                          SizedBox(height: 8),
                          Text("Title: ${data['title']}", style: TextStyle(fontSize: 16)),
                          SizedBox(height: 6),
                          Text("Body: ${data['body']}", style: TextStyle(color: Colors.black54)),
                        ],
                      ),
                    ),
                  );
                } else if (snapshot.hasError) {
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Text("Error loading post"),
                    ),
                  );
                }
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16.0),
                  child: Center(child: CircularProgressIndicator()),
                );
              },
            ),
              Divider(),

              // USERS
              Card(
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.people, color: Colors.teal),
                          SizedBox(width: 8),
                          Text('Users', style: TextStyle(fontWeight: FontWeight.bold)),
                        ],
                      ),
                      SizedBox(height: 8),
                      FutureBuilder<List<dynamic>>(
                        future: api.fetchUsers(),
                        builder: (context, snapshot) {
                          if (snapshot.hasData) {
                            final users = snapshot.data!;
                            return SizedBox(
                              height: 200,
                              child: ListView.builder(
                                itemCount: users.length,
                                itemBuilder: (context, index) {
                                  final u = users[index] as Map<String, dynamic>;
                                  return ListTile(
                                    leading: CircleAvatar(
                                      backgroundColor: Colors.teal.shade100,
                                      child: Text((u['name'] ?? '').toString().substring(0,1)),
                                    ),
                                    title: Text(u['name'] ?? ''),
                                    subtitle: Text(u['email'] ?? ''),
                                  );
                                },
                              ),
                            );
                          } else if (snapshot.hasError) {
                            return Text('Error loading users');
                          }
                          return Center(child: CircularProgressIndicator());
                        },
                      ),
                    ],
                  ),
                ),
              ),

              SizedBox(height: 12),

              // FORM: buat user baru
              Card(
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.person_add, color: Colors.deepPurple),
                          SizedBox(width: 8),
                          Text('Buat User', style: TextStyle(fontWeight: FontWeight.bold)),
                        ],
                      ),
                      SizedBox(height: 8),
                      TextField(
                        controller: _nameCtrl,
                        decoration: InputDecoration(labelText: 'Name'),
                      ),
                      TextField(
                        controller: _emailCtrl,
                        decoration: InputDecoration(labelText: 'Email'),
                      ),
                      SizedBox(height: 8),
                      ElevatedButton.icon(
                        icon: Icon(Icons.save),
                        label: Text('Simpan User'),
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurple),
                        onPressed: () async {
                          final name = _nameCtrl.text.trim();
                          final email = _emailCtrl.text.trim();
                          if (name.isEmpty || email.isEmpty) {
                            // ignore: use_build_context_synchronously
                            ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Isi name dan email')));
                            return;
                          }

                          final user = {'name': name, 'email': email};
                          try {
                            final created = await api.createUser(user);
                            await storage.saveUser(created);
                            if (!mounted) return;
                            setState(() {
                              savedUser = created;
                            });
                            // ignore: use_build_context_synchronously
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                                content: Text('User disimpan (lokal + API)')));
                          } catch (e) {
                            if (!mounted) return;
                            // ignore: use_build_context_synchronously
                            ScaffoldMessenger.of(context)
                                .showSnackBar(SnackBar(content: Text('Gagal: $e')));
                          }
                        },
                      ),
                      if (savedUser != null) ...[
                        SizedBox(height: 8),
                        Text('Saved user:'),
                        Text('${savedUser!['name']} - ${savedUser!['email']}'),
                      ]
                    ],
                  ),
                ),
              ),

              SizedBox(height: 12),

              // PROVIDER
              Card(
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Consumer<CounterProvider>(
                    builder: (context, provider, child) {
                      return Column(
                        children: [
                          Row(
                            children: [
                              Icon(Icons.countertops, color: Colors.orange),
                              SizedBox(width: 8),
                              Text('Counter', style: TextStyle(fontWeight: FontWeight.bold)),
                            ],
                          ),
                          SizedBox(height: 8),
                          Text("${provider.count}", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              IconButton(
                                onPressed: provider.decrement,
                                icon: Icon(Icons.remove_circle, color: Colors.red),
                                tooltip: 'Decrement',
                              ),
                              SizedBox(width: 12),
                              IconButton(
                                onPressed: provider.increment,
                                icon: Icon(Icons.add_circle, color: Colors.green),
                                tooltip: 'Increment',
                              ),
                            ],
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),

              SizedBox(height: 12),

              // SHARED PREFERENCES
              Card(
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.storage, color: Colors.blue),
                          SizedBox(width: 8),
                          Text('Storage', style: TextStyle(fontWeight: FontWeight.bold)),
                        ],
                      ),
                      SizedBox(height: 8),
                      Text("Data: $dataTersimpan"),
                      Row(
                        children: [
                          ElevatedButton(
                            onPressed: () async {
                              await storage.saveData("Mahasiswa");
                              setState(() {
                                dataTersimpan = "Data berhasil disimpan";
                              });
                            },
                            child: Text("Simpan Data"),
                          ),
                          SizedBox(width: 8),
                          ElevatedButton(
                            onPressed: () async {
                              String? data = await storage.loadData();
                              setState(() {
                                dataTersimpan = data ?? "Tidak ada data";
                              });
                            },
                            child: Text("Ambil Data"),
                          ),
                        ],
                      )
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => CounterProvider(),
      child: const MaterialApp(
        home: HomePage(),
      ),
    ),
  );
}

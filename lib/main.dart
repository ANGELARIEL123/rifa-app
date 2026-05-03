import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Rifa Digital',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.deepPurple,
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}

// ==================== MODEL ====================
class RaffleNumber {
  final int id;
  final String number;
  bool isReserved;

  RaffleNumber({
    required this.id,
    required this.number,
    this.isReserved = false,
  });
}

// ==================== HOME SCREEN ====================
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('🎟️ Rifa Digital'),
        centerTitle: true,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.confirmation_number, size: 120, color: Colors.deepPurple),
            const SizedBox(height: 30),
            const Text('Bienvenido a la Rifa', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            const Text('20 números disponibles', style: TextStyle(fontSize: 18, color: Colors.grey)),
            const SizedBox(height: 50),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const NumbersListScreen()),
                );
              },
              icon: const Icon(Icons.list),
              label: const Text('Ver Números', style: TextStyle(fontSize: 18)),
              style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16)),
            ),
          ],
        ),
      ),
    );
  }
}

// ==================== NUMBERS LIST SCREEN (CORREGIDO) ====================
class NumbersListScreen extends StatefulWidget {
  const NumbersListScreen({super.key});

  @override
  State<NumbersListScreen> createState() => _NumbersListScreenState();
}

class _NumbersListScreenState extends State<NumbersListScreen> {
  final List<RaffleNumber> numbers = List.generate(
    20,
    (index) => RaffleNumber(
      id: index + 1,
      number: (index + 1).toString().padLeft(2, '0'),
    ),
  );

  void _reserveNumber(int index) {
    setState(() {
      numbers[index].isReserved = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Números de la Rifa')),
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        itemCount: numbers.length,
        itemBuilder: (context, index) {
          final number = numbers[index];
          return GestureDetector(
            onTap: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => NumberDetailScreen(number: number),
                ),
              );

              if (result == true) {
                _reserveNumber(index);   // ← Esta es la corrección principal
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Número ${number.number} reservado ✅'),
                    backgroundColor: Colors.green,
                  ),
                );
              }
            },
            child: Card(
              elevation: 4,
              color: number.isReserved ? Colors.grey[300] : Colors.white,
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(
                    color: number.isReserved ? Colors.grey : Colors.deepPurple,
                    width: 3,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        number.number,
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: number.isReserved ? Colors.grey : Colors.deepPurple,
                        ),
                      ),
                      Text(
                        number.isReserved ? 'RESERVADO' : 'Disponible',
                        style: TextStyle(
                          fontSize: 12,
                          color: number.isReserved ? Colors.red : Colors.green,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

// ==================== NUMBER DETAIL ====================
class NumberDetailScreen extends StatelessWidget {
  final RaffleNumber number;

  const NumberDetailScreen({super.key, required this.number});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Número ${number.number}')),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            const SizedBox(height: 40),
            Icon(
              number.isReserved ? Icons.lock : Icons.confirmation_number,
              size: 120,
              color: number.isReserved ? Colors.grey : Colors.deepPurple,
            ),
            const SizedBox(height: 30),
            Text('Número ${number.number}', style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            Text(
              number.isReserved ? 'Este número ya está reservado' : '¡Número disponible!',
              style: TextStyle(
                fontSize: 20,
                color: number.isReserved ? Colors.red : Colors.green,
                fontWeight: FontWeight.w500,
              ),
            ),
            const Spacer(),
            if (!number.isReserved)
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context, true); // Regresa confirmando la reserva
                  },
                  child: const Text('Reservar este número', style: TextStyle(fontSize: 18)),
                ),
              ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}
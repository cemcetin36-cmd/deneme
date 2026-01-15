import 'package:flutter/material.dart';
import 'dart:math';

void main() {
  runApp(const GelecekFonuApp());
}

class GelecekFonuApp extends StatelessWidget {
  const GelecekFonuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gelecek Fonu',
      theme: ThemeData(
        primarySwatch: Colors.green,
        scaffoldBackgroundColor: Colors.grey[100],
      ),
      home: const InvestmentHomePage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

// Yatırım Veri Modeli
class InvestmentMonth {
  final DateTime date;
  final double targetAmount;
  double actualAmount;
  String fundName;
  bool isPaid;

  InvestmentMonth({
    required this.date,
    required this.targetAmount,
    this.actualAmount = 0,
    this.fundName = '',
    this.isPaid = false,
  });
}

class InvestmentHomePage extends StatefulWidget {
  const InvestmentHomePage({super.key});

  @override
  State<InvestmentHomePage> createState() => _InvestmentHomePageState();
}

class _InvestmentHomePageState extends State<InvestmentHomePage> {
  List<InvestmentMonth> investments = [];
  
  // Başlangıç Ayarları
  final DateTime startDate = DateTime(2026, 2, 1); // Şubat 2026
  final double startAmount = 1000.0;
  final int durationYears = 18;

  @override
  void initState() {
    super.initState();
    _generatePlan();
  }

  // 18 Yıllık Planı Otomatik Oluşturan Fonksiyon
  void _generatePlan() {
    investments.clear();
    int totalMonths = durationYears * 12;

    for (int i = 0; i < totalMonths; i++) {
      // Yıl hesapla (0. yıl, 1. yıl...)
      int yearIndex = (i / 12).floor();
      
      // Her yıl %25 artış formülü: 1000 * (1.25 ^ Yıl)
      double amount = startAmount * pow(1.25, yearIndex);
      
      // Tarihi hesapla
      DateTime currentDate = DateTime(startDate.year, startDate.month + i);

      investments.add(InvestmentMonth(
        date: currentDate, 
        targetAmount: amount
      ));
    }
  }

  // Rakamları TL formatına çevirme
  String formatCurrency(double amount) {
    return "${amount.toStringAsFixed(0)} TL";
  }

  // Ay İsimleri
  String getMonthName(int month) {
    const months = [
      "Ocak", "Şubat", "Mart", "Nisan", "Mayıs", "Haziran",
      "Temmuz", "Ağustos", "Eylül", "Ekim", "Kasım", "Aralık"
    ];
    return months[month - 1];
  }

  // Veri Giriş Penceresi
  void _showEditDialog(int index) {
    final investment = investments[index];
    TextEditingController amountController = TextEditingController(text: investment.actualAmount > 0 ? investment.actualAmount.toString() : investment.targetAmount.toString());
    TextEditingController fundController = TextEditingController(text: investment.fundName);

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('${getMonthName(investment.date.month)} ${investment.date.year} Girişi'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: amountController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Yatırılan Tutar (TL)'),
              ),
              TextField(
                controller: fundController,
                decoration: const InputDecoration(labelText: 'Alınan Fon/Araç (Örn: AFT, Altın)'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('İptal'),
            ),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  investments[index].actualAmount = double.tryParse(amountController.text) ?? 0;
                  investments[index].fundName = fundController.text;
                  investments[index].isPaid = true;
                });
                Navigator.pop(context);
              },
              child: const Text('Kaydet'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // Toplam Birikim Hesabı
    double totalSaved = investments.fold(0, (sum, item) => sum + item.actualAmount);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Çocuklar İçin Gelecek Fonu'),
        elevation: 0,
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 16.0),
              child: Text(
                "Top: ${formatCurrency(totalSaved)}",
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ),
          )
        ],
      ),
      body: ListView.builder(
        itemCount: investments.length,
        itemBuilder: (context, index) {
          final item = investments[index];
          
          // Kart Rengi Belirleme
          Color cardColor = Colors.white;
          IconData statusIcon = Icons.circle_outlined;
          Color iconColor = Colors.grey;

          if (item.isPaid) {
            cardColor = Colors.green.shade50;
            statusIcon = Icons.check_circle;
            iconColor = Colors.green;
          } else if (item.date.year == DateTime.now().year && item.date.month == DateTime.now().month) {
             // İçinde bulunduğumuz ay (Eğer 2026'ya geldiysek çalışır)
             cardColor = Colors.blue.shade50;
             statusIcon = Icons.access_time_filled;
             iconColor = Colors.blue;
          }

          return Card(
            color: cardColor,
            margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            child: ListTile(
              leading: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(statusIcon, color: iconColor),
                ],
              ),
              title: Text(
                "${getMonthName(item.date.month)} ${item.date.year}",
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Hedef: ${formatCurrency(item.targetAmount)}"),
                  if (item.isPaid) ...[
                    Text("Gerçekleşen: ${formatCurrency(item.actualAmount)}", style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                    Text("Araç: ${item.fundName}", style: const TextStyle(fontStyle: FontStyle.italic)),
                  ] else ...[
                    const Text("Henüz yatırım yapılmadı", style: TextStyle(fontSize: 12, color: Colors.grey)),
                  ]
                ],
              ),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () => _showEditDialog(index),
            ),
          );
        },
      ),
    );
  }
}

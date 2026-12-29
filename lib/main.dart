import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

void main() => runApp(const LGPApp());

class LGPApp extends StatefulWidget {
  const LGPApp({super.key});
  @override
  State<LGPApp> createState() => _LGPAppState();
}

class _LGPAppState extends State<LGPApp> {
  Locale _locale = const Locale('fr');
  String _role = 'ADMIN';

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      locale: _locale,
      supportedLocales: const [Locale('fr'), Locale('ar')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0F4C3A)), useMaterial3: true),
      home: MainScreen(
        ar: _locale.languageCode == 'ar',
        role: _role,
        onLang: () => setState(() => _locale = _locale.languageCode == 'fr' ? const Locale('ar') : const Locale('fr')),
        onRole: (r) => setState(() => _role = r),
      ),
    );
  }
}

class MainScreen extends StatefulWidget {
  final bool ar;
  final String role;
  final VoidCallback onLang;
  final Function(String) onRole;
  const MainScreen({super.key, required this.ar, required this.role, required this.onLang, required this.onRole});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _idx = 0;

  final _chems = [
    {'nom': 'Éthanol Absolu', 'cas': '64-17-5', 'arm': 'Armoire Anti-Feu EN 14470-1', 'qte': '5 L'},
    {'nom': 'Acide Sulfurique', 'cas': '7664-93-9', 'arm': 'Armoire Ventilée ACIDES', 'qte': '2.5 L'},
    {'nom': 'Solvants Récupérés', 'cas': 'Déchet/Récup', 'arm': 'Bidon Récupération (85%)', 'qte': '17 L'},
  ];

  final _docs = [
    {'t': '01. Demande d’accès au laboratoire', 'ok': true},
    {'t': '02. Charte de sécurité', 'ok': true},
    {'t': 'Décharge Externe (سند خروج)', 'ok': false},
    {'t': 'Fiche de vie Équipement / Labo', 'ok': true},
    {'t': 'Registre des accidents et soins', 'ok': false},
  ];

  Future<void> _printPDF(String title) async {
    final pdf = pw.Document();
    final logoBytes = await rootBundle.load('logo.jpg');
    final logoImage = pw.MemoryImage(logoBytes.buffer.asUint8List());

    pdf.addPage(pw.Page(build: (ctx) => pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
      pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Image(logoImage, width: 55, height: 55),
          pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.end, children: [
            pw.Text('UNIVERSITÉ AMAR TELIDJI DE LAGHOUAT', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 12)),
            pw.Text('Laboratoire de Génie des Procédés (LGP)', style: const pw.TextStyle(fontSize: 11)),
          ]),
        ],
      ),
      pw.Divider(),
      pw.SizedBox(height: 20),
      pw.Text(title, style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
      pw.SizedBox(height: 30),
      pw.Text('Nom & Prénom : ....................................................'),
      pw.SizedBox(height: 15),
      pw.Text('Laboratoire : .......................................................'),
      pw.SizedBox(height: 60),
      pw.Text('Signature Demandeur                    Visa Directeur (Admin)'),
    ])));
    await Printing.layoutPdf(onLayout: (f) async => pdf.save());
  }

  void _qr(String title, String data) {
    showDialog(context: context, builder: (ctx) => AlertDialog(
      title: Text(title),
      content: SizedBox(width: 200, height: 200, child: Center(child: QrImageView(data: data, size: 180))),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('OK'))],
    ));
  }

  @override
  Widget build(BuildContext context) {
    final ar = widget.ar;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F4C3A),
        foregroundColor: Colors.white,
        title: Row(
          children: [
            ClipRRect(borderRadius: BorderRadius.circular(6), child: Image.asset('logo.jpg', height: 36)),
            const SizedBox(width: 10),
            Expanded(child: Text(ar ? 'مخابر هندسة الطرائق' : 'LGP Laghouat', overflow: TextOverflow.ellipsis)),
          ],
        ),
        actions: [
          DropdownButton<String>(
            value: widget.role,
            dropdownColor: const Color(0xFF0F4C3A),
            style: const TextStyle(color: Colors.white),
            underline: const SizedBox(),
            items: const [
              DropdownMenuItem(value: 'ADMIN', child: Text('Admin')),
              DropdownMenuItem(value: 'USER', child: Text('Enseignant/Ing')),
            ],
            onChanged: (v) => widget.onRole(v!),
          ),
          IconButton(icon: const Icon(Icons.language), onPressed: widget.onLang),
        ],
      ),
      body: [
        // 1. Plan
        ListView(padding: const EdgeInsets.all(12), children: [
          Text(ar ? '➡️ يمين المدخل' : '➡️ Côté Droit', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          ...['Bureaux ITL', 'Magasin', 'Labo 01', 'Labo 02', 'Labo 03', 'Labo PFE'].map((r) => ListTile(
            title: Text(r), trailing: IconButton(icon: const Icon(Icons.qr_code), onPressed: () => _qr(r, 'LGP-$r')),
          )),
          const Divider(),
          Text(ar ? '⬅️ يسار المدخل' : '⬅️ Côté Gauche', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          ...['Sortie', 'Labo 04', 'Labo 05', 'Labo 06', 'Labo 07', 'Labo Hors Service', 'WC'].map((r) => ListTile(
            title: Text(r), trailing: IconButton(icon: const Icon(Icons.qr_code), onPressed: () => _qr(r, 'LGP-$r')),
          )),
        ]),
        // 2. Magasin SGH
        ListView(padding: const EdgeInsets.all(12), children: _chems.map((c) => Card(child: ListTile(
          title: Text('${c['nom']} (${c['cas']})'),
          subtitle: Text('${c['arm']} • ${c['qte']}'),
          trailing: IconButton(icon: const Icon(Icons.qr_code), onPressed: () => _qr(c['nom']!, c['cas']!)),
        ))).toList()),
        // 3. Documents
        ListView(padding: const EdgeInsets.all(12), children: _docs.map((d) {
          final ok = (d['ok'] as bool) || widget.role == 'ADMIN';
          return Card(child: ListTile(
            title: Text(d['t'] as String),
            trailing: ElevatedButton(
              onPressed: ok ? () => _printPDF(d['t'] as String) : null,
              child: Text(ok ? 'PDF' : (ar ? 'مقفل' : 'Verrouillé')),
            ),
          ));
        }).toList()),
        // 4. Admin
        widget.role != 'ADMIN'
            ? Center(child: Text(ar ? 'مخصص للمدير فقط' : 'Réservé à l’Administrateur'))
            : ListView(padding: const EdgeInsets.all(12), children: _docs.where((d) => !(d['ok'] as bool)).map((d) => ListTile(
                title: Text(d['t'] as String),
                trailing: ElevatedButton(onPressed: () => setState(() => d['ok'] = true), child: Text(ar ? 'موافقة' : 'Approuver')),
              )).toList()),
      ][_idx],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _idx,
        onDestinationSelected: (i) => setState(() => _idx = i),
        destinations: [
          NavigationDestination(icon: const Icon(Icons.map), label: ar ? 'المخابر' : 'Plan'),
          NavigationDestination(icon: const Icon(Icons.science), label: ar ? 'المخزن' : 'Magasin'),
          NavigationDestination(icon: const Icon(Icons.folder), label: ar ? 'الوثائق' : 'Docs'),
          NavigationDestination(icon: const Icon(Icons.admin_panel_settings), label: ar ? 'الإدارة' : 'Admin'),
        ],
      ),
    );
  }
}


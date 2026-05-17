import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../models/score.dart';
import '../services/auth_service.dart';
import '../services/base_donnees.dart';
import '../utils/styles.dart';
import '../widgets/etat_vide.dart';

class PageStatistiques extends StatefulWidget {
  const PageStatistiques({super.key});

  @override
  State<PageStatistiques> createState() => _EtatPageStatistiques();
}

class _EtatPageStatistiques extends State<PageStatistiques> {
  late Future<List<Score>> _future;

  @override
  void initState() {
    super.initState();
    final u = AuthService.instance.utilisateurCourant;
    _future = u == null
        ? Future.value([])
        : BaseDonnees.instance.scoresUtilisateur(u.id!);
  }

  Color _couleurNiveau(String niveau) {
    switch (niveau) {
      case 'facile':
        return const Color(0xFF00B894);
      case 'moyen':
        return const Color(0xFFFDCB6E);
      case 'difficile':
        return const Color(0xFFE17055);
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppCouleurs.fond,
      appBar: AppBar(
        title: const Text('Statistiques',
            style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: AppCouleurs.principal,
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder<List<Score>>(
        future: _future,
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final scores = snap.data!;
          if (scores.isEmpty) {
            return const EtatVide(
              icone: Icons.bar_chart,
              titre: 'Pas de statistiques',
              sousTitre: 'Joue quelques parties pour voir tes stats apparaître',
            );
          }
          // Ordre chrono pour le graphique
          final chrono = List<Score>.from(scores.reversed);
          final meilleur =
              scores.map((s) => s.points).reduce((a, b) => a > b ? a : b);
          final moyenne =
              scores.map((s) => s.points).reduce((a, b) => a + b) ~/
                  scores.length;
          final parNiveau = <String, int>{};
          for (final s in scores) {
            parNiveau[s.niveauAtteint] = (parNiveau[s.niveauAtteint] ?? 0) + 1;
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: _carteResume('Parties', '${scores.length}', Icons.gamepad)),
                    const SizedBox(width: 10),
                    Expanded(child: _carteResume('Meilleur', '$meilleur', Icons.emoji_events)),
                    const SizedBox(width: 10),
                    Expanded(child: _carteResume('Moyenne', '$moyenne', Icons.trending_up)),
                  ],
                ),
                const SizedBox(height: 20),
                const Text('Évolution du score',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.fromLTRB(8, 24, 16, 8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  height: 250,
                  child: LineChart(
                    LineChartData(
                      gridData: const FlGridData(show: true),
                      titlesData: FlTitlesData(
                        leftTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: true, reservedSize: 36),
                        ),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 26,
                            getTitlesWidget: (value, _) {
                              final i = value.toInt();
                              if (i < 0 || i >= chrono.length) {
                                return const SizedBox.shrink();
                              }
                              return Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Text('${i + 1}',
                                    style: const TextStyle(fontSize: 10)),
                              );
                            },
                          ),
                        ),
                        rightTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        topTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                      ),
                      borderData: FlBorderData(show: false),
                      lineBarsData: [
                        LineChartBarData(
                          spots: [
                            for (var i = 0; i < chrono.length; i++)
                              FlSpot(i.toDouble(),
                                  chrono[i].points.toDouble()),
                          ],
                          isCurved: true,
                          color: AppCouleurs.principal,
                          barWidth: 3,
                          dotData: const FlDotData(show: true),
                          belowBarData: BarAreaData(
                            show: true,
                            color: AppCouleurs.principal
                                .withValues(alpha: 0.15),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const Text('Parties par niveau atteint',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      for (final entry in parNiveau.entries)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Row(
                            children: [
                              Container(
                                width: 12,
                                height: 12,
                                decoration: BoxDecoration(
                                  color: _couleurNiveau(entry.key),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(entry.key,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w600)),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color:
                                      _couleurNiveau(entry.key).withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  '${entry.value} partie${entry.value > 1 ? 's' : ''}',
                                  style: TextStyle(
                                    color: _couleurNiveau(entry.key),
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _carteResume(String label, String valeur, IconData icone) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Icon(icone, color: AppCouleurs.principal, size: 24),
          const SizedBox(height: 6),
          Text(valeur,
              style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppCouleurs.principal)),
          Text(label,
              style: const TextStyle(fontSize: 11, color: Colors.grey)),
        ],
      ),
    );
  }
}

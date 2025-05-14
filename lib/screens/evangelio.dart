import 'package:flutter/material.dart';
import 'package:mi_app_oraciones/viewModel/evengelioViewModel.dart';

class Evangelio extends StatefulWidget {
  const Evangelio({super.key});

  @override
  State<Evangelio> createState() => _EvangelioState();
}

class _EvangelioState extends State<Evangelio> {
  final viewModel = EvengalioviewModel();
  late Future<void> _future;

  @override
  void initState() {
    super.initState();
    _future = viewModel.fetchEvangelioDelDia();
  }

  Future<void> _recargar() async {
    setState(() {
      _future = viewModel.fetchEvangelioDelDia();
    });
  }

  @override
  Widget build(BuildContext context) {
    double fontSizes = 18; // en tu StatefulWidget

    String cleanHtml(String htmlText) {
      return htmlText
          .replaceAll(RegExp(r'<br ?/?>'), '\n')
          .replaceAll(RegExp(r'</p>'), '\n\n')
          .replaceAll(RegExp(r'<[^>]*>'), '')
          .replaceAll('&ntilde;', 'ñ')
          .replaceAll('&aacute;', 'á')
          .replaceAll('&eacute;', 'é')
          .replaceAll('&iacute;', 'í')
          .replaceAll('&oacute;', 'ó')
          .replaceAll('&uacute;', 'ú')
          .replaceAll('&quot;', '"')
          .replaceAll('&ldquo;', '“')
          .replaceAll('&rdquo;', '”')
          .replaceAll('&rsquo;', '’')
          .replaceAll('&hellip;', '…')
          .replaceAll('&amp;', '&')
          .replaceAll('&nbsp;', ' ')
          .trim();
    }

    return FutureBuilder(
      future: _future,
      builder: (context, snapshot) {
        if (viewModel.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (viewModel.error != null) {
          return Center(child: Text('Error: ${viewModel.error}'));
        }

        final data = viewModel.evangelio!;
        final fecha = DateTime.now();

        return RefreshIndicator(
          onRefresh: _recargar,
          child: Column(
            children: [
              const SizedBox(height: 25),
              Center(
                child: Column(
                  children: [
                    const Text(
                      'Lectura del Día',
                      style:
                          TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 15),
                    Text(
                      fecha.toUtc().toString(),
                      style: const TextStyle(
                          fontSize: 20, fontWeight: FontWeight.bold),
                    )
                  ],
                ),
              ),
              FloatingActionButton(
                onPressed: () {
                  setState(() {
                    fontSizes += 2;
                  });
                },
                child: const Icon(Icons.zoom_in),
              ),
              Expanded(
                child: InteractiveViewer(
                  boundaryMargin: const EdgeInsets.all(20),
                  minScale: 1.0,
                  maxScale: 3.0,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          cleanHtml(data.lecturaDelDia),
                          style: TextStyle(fontSize: fontSizes),
                        ),
                        const SizedBox(height: 20),
                        const Text(
                          'EVANGELIO DEL DÍA',
                          style: TextStyle(
                              fontSize: 20, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          cleanHtml(data.santoEvangelio),
                          style: TextStyle(fontSize: fontSizes),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

import 'package:flutter/material.dart';

// UNIT DATA
const Map<String, double> lengthUnits = {
  'Meter (m)': 1,
  'Kilometer (km)': 1000,
  'Centimeter (cm)': 0.01,
  'Mile': 1609.344,
};

const Map<String, double> weightUnits = {
  'Kilogram (kg)': 1,
  'Gram (g)': 0.001,
  'Pound (lb)': 0.45359237,
};

// CONVERSION FUNCTIONS
double convert(
  double value,
  String from,
  String to,
  Map<String, double> units,
) {
  double base = value * units[from]!;
  return base / units[to]!;
}

double convertTemperature(double value, String from, String to) {
  double celsius = from == 'Celsius (°C)' ? value : (value - 32) * 5 / 9;

  return to == 'Celsius (°C)' ? celsius : celsius * 9 / 5 + 32;
}

// HOME SCREEN
void main() {
  assert(
    (convert(1, 'Kilometer (km)', 'Meter (m)', lengthUnits) - 1000).abs() <
        0.0001,
  );

  assert(
    (convert(1, 'Kilogram (kg)', 'Gram (g)', weightUnits) - 1000).abs() <
        0.0001,
  );

  assert(
    (convertTemperature(100, 'Celsius (°C)', 'Fahrenheit (°F)') - 212).abs() <
        0.0001,
  );

  runApp(const ConverterApp());
}

class ConverterApp extends StatelessWidget {
  const ConverterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Unit Converter',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final categories = [
      {
        'title': 'Length Converter',
        'subtitle': 'Convert distance and length',
        'icon': Icons.straighten,
        'color': Colors.blue,
        'units': lengthUnits,
        'type': 'normal',
      },
      {
        'title': 'Weight Converter',
        'subtitle': 'Convert weight and mass',
        'icon': Icons.scale,
        'color': Colors.orange,
        'units': weightUnits,
        'type': 'normal',
      },
      {
        'title': 'Temperature Converter',
        'subtitle': 'Convert Celsius and Fahrenheit',
        'icon': Icons.thermostat,
        'color': Colors.red,
        'units': {'Celsius (°C)': 1.0, 'Fahrenheit (°F)': 1.0},
        'type': 'temperature',
      },
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF5F3FF),
      appBar: AppBar(
        title: const Text(
          'Unit Converter',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),
            const Text(
              'Convert Anything!',
              style: TextStyle(fontSize: 27, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Choose a category to get started.',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 25),
            Expanded(
              child: ListView.builder(
                itemCount: categories.length,
                itemBuilder: (context, index) {
                  final item = categories[index];

                  return Card(
                    elevation: 3,
                    margin: const EdgeInsets.only(bottom: 18),
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(18),
                      leading: CircleAvatar(
                        radius: 27,
                        backgroundColor: (item['color'] as Color).withOpacity(
                          0.15,
                        ),
                        child: Icon(
                          item['icon'] as IconData,
                          color: item['color'] as Color,
                          size: 28,
                        ),
                      ),
                      title: Text(
                        item['title'] as String,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(item['subtitle'] as String),
                      trailing: const Icon(Icons.arrow_forward_ios),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ConverterPage(
                              title: item['title'] as String,
                              units: item['units'] as Map<String, double>,
                              isTemperature: item['type'] == 'temperature',
                            ),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
            const Center(
              child: Text(
                'Simple • Fast • Accurate',
                style: TextStyle(color: Colors.grey),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// REUSABLE CONVERTER SCREEN
class ConverterPage extends StatefulWidget {
  final String title;
  final Map<String, double> units;
  final bool isTemperature;

  const ConverterPage({
    super.key,
    required this.title,
    required this.units,
    required this.isTemperature,
  });

  @override
  State<ConverterPage> createState() => _ConverterPageState();
}

class _ConverterPageState extends State<ConverterPage> {
  final TextEditingController controller = TextEditingController();

  late String fromUnit;
  late String toUnit;

  String result = 'Your result will appear here';
  String? error;

  @override
  void initState() {
    super.initState();
    fromUnit = widget.units.keys.first;
    toUnit = widget.units.keys.elementAt(1);
  }

  void performConversion() {
    final value = double.tryParse(controller.text.trim());

    if (value == null || !value.isFinite) {
      setState(() {
        error = 'Please enter a valid number';
        result = 'Your result will appear here';
      });
      return;
    }

    double converted;

    if (widget.isTemperature) {
      converted = convertTemperature(value, fromUnit, toUnit);
    } else {
      converted = convert(value, fromUnit, toUnit, widget.units);
    }

    setState(() {
      error = null;
      result = '${converted.toStringAsFixed(4)} $toUnit';
    });
  }

  void swapUnits() {
    setState(() {
      final temp = fromUnit;
      fromUnit = toUnit;
      toUnit = temp;
    });
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F3FF),
      appBar: AppBar(
        title: Text(widget.title),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 20),
            const Icon(Icons.swap_horiz, size: 65, color: Colors.deepPurple),
            const SizedBox(height: 15),
            const Text(
              'Enter Value',
              style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
                signed: true,
              ),
              decoration: InputDecoration(
                hintText: 'Enter a number',
                prefixIcon: const Icon(Icons.edit),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                filled: true,
                fillColor: Colors.white,
              ),
              onChanged: (_) {
                setState(() {
                  error = null;
                  result = 'Your result will appear here';
                });
              },
            ),
            if (error != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(error!, style: const TextStyle(color: Colors.red)),
              ),
            const SizedBox(height: 25),
            const Text('From', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: fromUnit,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                filled: true,
                fillColor: Colors.white,
              ),
              items: widget.units.keys.map((unit) {
                return DropdownMenuItem(value: unit, child: Text(unit));
              }).toList(),
              onChanged: (value) {
                setState(() {
                  fromUnit = value!;
                });
              },
            ),
            const SizedBox(height: 15),
            Center(
              child: IconButton.filled(
                onPressed: swapUnits,
                icon: const Icon(Icons.swap_vert),
                iconSize: 28,
              ),
            ),
            const SizedBox(height: 15),
            const Text('To', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: toUnit,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                filled: true,
                fillColor: Colors.white,
              ),
              items: widget.units.keys.map((unit) {
                return DropdownMenuItem(value: unit, child: Text(unit));
              }).toList(),
              onChanged: (value) {
                setState(() {
                  toUnit = value!;
                });
              },
            ),
            const SizedBox(height: 25),
            ElevatedButton.icon(
              onPressed: performConversion,
              icon: const Icon(Icons.calculate),
              label: const Text('Convert Now'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurple,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.all(17),
                textStyle: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 25),
            Card(
              color: Colors.deepPurple.shade50,
              child: Padding(
                padding: const EdgeInsets.all(22),
                child: Column(
                  children: [
                    const Text(
                      'Conversion Result',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 15),
                    Text(
                      result,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                        color: Colors.deepPurple,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

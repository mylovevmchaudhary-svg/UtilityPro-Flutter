import '../models/tool_model.dart';

// Curated high-utility universal converters (no bloated pair spam)
ToolDefinition _uc(String id, String name, String desc, Map<String, double> units) {
  final keys = units.keys.toList();
  return ToolDefinition(
    id: id,
    name: name,
    category: 'unit',
    description: desc,
    inputs: [
      const ToolInput(id: 'v', label: 'Value', type: ToolInputType.number, defaultValue: '1', required: true),
      ToolInput(id: 'from', label: 'From', type: ToolInputType.dropdown, options: keys, defaultValue: keys.first),
      ToolInput(id: 'to', label: 'To', type: ToolInputType.dropdown, options: keys, defaultValue: keys.length > 1 ? keys[1] : keys.first),
    ],
    run: (i) {
      final v = (i['v'] as num).toDouble();
      final f = i['from'] as String, t = i['to'] as String;
      final res = (v * units[f]!) / units[t]!;
      return ToolResult(output: '$v $f = ${res.toStringAsPrecision(8)} $t');
    },
  );
}

final List<ToolDefinition> unitTools = [
  _uc('u-len', 'Length Converter', 'Convert mm, cm, m, km, inch, foot, yard, mile.', {'mm':0.001,'cm':0.01,'m':1,'km':1000,'inch':0.0254,'foot':0.3048,'yard':0.9144,'mile':1609.344}),
  _uc('u-mass', 'Weight & Mass Converter', 'Convert mg, g, kg, tonne, oz, lb.', {'mg':1e-6,'g':0.001,'kg':1,'tonne':1000,'oz':0.0283495,'lb':0.45359237}),
  ToolDefinition(
    id: 'u-temp', name: 'Temperature Converter', category: 'unit',
    description: 'Convert between Celsius (°C), Fahrenheit (°F), and Kelvin (K).',
    inputs: const [
      ToolInput(id: 'v', label: 'Temperature', type: ToolInputType.number, defaultValue: '37', required: true),
      ToolInput(id: 'f', label: 'From', type: ToolInputType.dropdown, options: ['Celsius', 'Fahrenheit', 'Kelvin'], defaultValue: 'Celsius'),
      ToolInput(id: 't', label: 'To', type: ToolInputType.dropdown, options: ['Celsius', 'Fahrenheit', 'Kelvin'], defaultValue: 'Fahrenheit'),
    ],
    run: (i) {
      final v = (i['v'] as num).toDouble();
      double c = v;
      if (i['f'] == 'Fahrenheit') c = (v - 32) * 5 / 9;
      if (i['f'] == 'Kelvin') c = v - 273.15;
      double r = c;
      if (i['t'] == 'Fahrenheit') r = c * 9 / 5 + 32;
      if (i['t'] == 'Kelvin') r = c + 273.15;
      return ToolResult(output: '$v ${i['f']} = ${r.toStringAsFixed(2)} ${i['t']}');
    },
  ),
  _uc('u-area', 'Area Converter', 'Convert sq m, sq km, sq ft, acre, hectare.', {'sq m':1,'sq km':1e6,'sq ft':0.092903,'sq yd':0.836127,'acre':4046.856,'hectare':10000}),
  _uc('u-vol', 'Volume & Cooking Converter', 'Convert ml, liter, tsp, tbsp, cup, gallon.', {'ml':0.001,'liter':1,'tsp':0.0049289,'tbsp':0.0147868,'cup':0.236588,'gallon(US)':3.78541}),
  _uc('u-spd', 'Speed Converter', 'Convert km/h, mph, m/s, knot.', {'km/h':1/3.6,'mph':0.44704,'m/s':1,'knot':0.514444}),
  _uc('u-time', 'Time Unit Converter', 'Convert seconds, minutes, hours, days, weeks, years.', {'sec':1,'min':60,'hour':3600,'day':86400,'week':604800,'year':31536000}),
  _uc('u-data', 'Digital Storage Converter', 'Convert Byte, KB, MB, GB, TB, PB.', {'Byte':1,'KB':1024,'MB':1048576,'GB':1073741824,'TB':1099511627776}),
  _uc('u-press', 'Pressure Converter', 'Convert Pa, kPa, bar, psi, atm.', {'Pa':1,'kPa':1000,'bar':1e5,'psi':6894.757,'atm':101325}),
  _uc('u-energy', 'Energy & Calories Converter', 'Convert Joule, kJ, cal, kcal, Wh, kWh.', {'Joule':1,'kJ':1000,'cal':4.184,'kcal':4184,'Wh':3600,'kWh':3.6e6}),
  _uc('u-power', 'Power Converter', 'Convert Watt, kW, MW, Horsepower.', {'Watt':1,'kW':1000,'MW':1e6,'hp':745.7}),
  _uc('u-ind', 'Indian ↔ International Units', 'Convert Lakh, Crore, Million, Billion.', {'Unit':1,'Thousand':1e3,'Lakh':1e5,'Million':1e6,'Crore':1e7,'Billion':1e9}),
  _uc('u-fx', 'Currency Converter (Ref Rates)', 'Convert USD, INR, EUR, GBP, JPY, AED, CAD, AUD.', {'USD':1,'INR':1/84.5,'EUR':1/0.92,'GBP':1/0.79,'JPY':1/154,'AED':1/3.67,'CAD':1/1.40,'AUD':1/1.54}),
];

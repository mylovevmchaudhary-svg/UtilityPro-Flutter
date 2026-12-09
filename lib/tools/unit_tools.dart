import '../models/tool_model.dart';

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

List<ToolDefinition> _pairConverters(String prefix, String cat, Map<String, double> units) {
  final list = <ToolDefinition>[];
  final keys = units.keys.toList();
  for (int i = 0; i < keys.length; i++) {
    for (int j = 0; j < keys.length; j++) {
      if (i == j) continue;
      final f = keys[i], t = keys[j];
      list.add(ToolDefinition(
        id: '$prefix-$i-$j',
        name: '$f to $t',
        category: cat,
        description: 'Direct converter from $f to $t.',
        inputs: [ToolInput(id: 'v', label: f, type: ToolInputType.number, defaultValue: '1', required: true)],
        run: (inp) {
          final v = (inp['v'] as num).toDouble();
          final res = (v * units[f]!) / units[t]!;
          return ToolResult(output: '$v $f = ${res.toStringAsPrecision(8)} $t');
        },
      ));
    }
  }
  return list;
}

final List<ToolDefinition> unitTools = [
  _uc('u-len', 'Length Universal Converter', 'Convert mm, cm, m, km, in, ft, yd, mi.', {'mm':0.001,'cm':0.01,'m':1,'km':1000,'in':0.0254,'ft':0.3048,'yd':0.9144,'mi':1609.344}),
  _uc('u-mass', 'Weight & Mass Converter', 'Convert mg, g, kg, t, oz, lb.', {'mg':1e-6,'g':0.001,'kg':1,'t':1000,'oz':0.0283495,'lb':0.45359237}),
  _uc('u-area', 'Area Universal Converter', 'Convert mm², cm², m², km², ft², acre, hectare.', {'mm²':1e-6,'cm²':1e-4,'m²':1,'km²':1e6,'ft²':0.092903,'acre':4046.856,'hectare':10000}),
  _uc('u-vol', 'Volume Universal Converter', 'Convert ml, l, m³, tsp, tbsp, cup, gal(US).', {'ml':0.001,'l':1,'m³':1000,'tsp':0.0049289,'tbsp':0.0147868,'cup':0.236588,'gal(US)':3.78541}),
  _uc('u-spd', 'Speed Universal Converter', 'Convert m/s, km/h, mph, knot, Mach.', {'m/s':1,'km/h':1/3.6,'mph':0.44704,'knot':0.514444,'Mach':343}),
  _uc('u-time', 'Time Universal Converter', 'Convert ms, s, min, h, day, week, year.', {'ms':0.001,'s':1,'min':60,'h':3600,'day':86400,'week':604800,'year':31536000}),
  _uc('u-data', 'Digital Storage Converter', 'Convert bit, Byte, KB, MB, GB, TB, PB.', {'bit':0.125,'Byte':1,'KB':1024,'MB':1048576,'GB':1073741824,'TB':1099511627776,'PB':1125899906842624}),
  _uc('u-press', 'Pressure Universal Converter', 'Convert Pa, kPa, bar, psi, atm, mmHg.', {'Pa':1,'kPa':1000,'bar':1e5,'psi':6894.757,'atm':101325,'mmHg':133.322}),
  _uc('u-energy', 'Energy Universal Converter', 'Convert J, kJ, cal, kcal, Wh, kWh, BTU.', {'J':1,'kJ':1000,'cal':4.184,'kcal':4184,'Wh':3600,'kWh':3.6e6,'BTU':1055.056}),
  _uc('u-power', 'Power Universal Converter', 'Convert W, kW, MW, hp.', {'W':1,'kW':1000,'MW':1e6,'hp':745.7}),
  _uc('u-freq', 'Frequency Converter', 'Convert Hz, kHz, MHz, GHz, rpm.', {'Hz':1,'kHz':1000,'MHz':1e6,'GHz':1e9,'rpm':1/60}),
  _uc('u-angle', 'Angle Converter', 'Convert deg, rad, grad, turn.', {'deg':1,'rad':57.2957795,'grad':0.9,'turn':360}),
  ToolDefinition(
    id: 'u-temp', name: 'Temperature Converter (C/F/K)', category: 'unit',
    description: 'Convert between Celsius, Fahrenheit, and Kelvin.',
    inputs: const [
      ToolInput(id: 'v', label: 'Temperature', type: ToolInputType.number, defaultValue: '100', required: true),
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
      return ToolResult(output: '$v ${i['f']} = ${r.toStringAsFixed(4)} ${i['t']}');
    },
  ),
  ..._pairConverters('up-len', 'unit', {'Meter':1,'Kilometer':1000,'Centimeter':0.01,'Millimeter':0.001,'Inch':0.0254,'Foot':0.3048,'Yard':0.9144,'Mile':1609.344,'Nautical Mile':1852}),
  ..._pairConverters('up-mass', 'unit', {'Kilogram':1,'Gram':0.001,'Milligram':1e-6,'Tonne':1000,'Pound':0.45359237,'Ounce':0.02834952,'Stone':6.350293}),
  ..._pairConverters('up-data', 'unit', {'Byte':1,'KB':1024,'MB':1048576,'GB':1073741824,'TB':1099511627776,'PB':1125899906842624}),
  ..._pairConverters('up-spd', 'unit', {'m/s':1,'km/h':1/3.6,'mph':0.44704,'Knot':0.514444,'ft/s':0.3048}),
  ..._pairConverters('up-area', 'unit', {'sq m':1,'sq km':1e6,'sq ft':0.092903,'Acre':4046.856,'Hectare':10000,'sq mi':2.58999e6}),
  ..._pairConverters('up-vol', 'unit', {'Liter':1,'Milliliter':0.001,'Cubic Meter':1000,'Gallon (US)':3.78541,'Cup':0.236588,'Pint':0.473176}),
  ..._pairConverters('up-press', 'unit', {'Pa':1,'kPa':1000,'bar':1e5,'psi':6894.757,'atm':101325}),
  ..._pairConverters('up-eng', 'unit', {'Joule':1,'Kilojoule':1000,'Calorie':4.184,'Kilocalorie':4184,'kWh':3.6e6}),
  ..._pairConverters('up-ind', 'unit', {'Unit':1,'Thousand':1e3,'Lakh':1e5,'Million':1e6,'Crore':1e7,'Billion':1e9}),
];

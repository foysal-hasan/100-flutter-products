import 'package:calcify/core/core.dart';

import '../domain/calculation.dart';
import '../domain/formula.dart';
import '../domain/graph.dart';
import '../domain/sheet.dart';

RestRepository<Calculation> calculationRepository(ApiClient api) =>
    RestRepository(
      api: api,
      path: '/calculations',
      fromJson: (j) => Calculation(
        id: j['id'] as String,
        expression: j['expression'] as String,
        result: j['result'] as String,
        createdAt: DateTime.parse(j['createdAt'] as String),
        note: j['note'] as String? ?? '',
        isPinned: j['isPinned'] as bool? ?? false,
      ),
      toJson: (c) => {
        'id': c.id,
        'expression': c.expression,
        'result': c.result,
        'createdAt': c.createdAt.toIso8601String(),
        'note': c.note,
        'isPinned': c.isPinned,
      },
    );

RestRepository<Variable> variableRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/variables',
  fromJson: (j) => Variable(
    id: j['id'] as String,
    name: j['name'] as String,
    value: (j['value'] as num).toDouble(),
    note: j['note'] as String,
  ),
  toJson: (v) => {'id': v.id, 'name': v.name, 'value': v.value, 'note': v.note},
);

RestRepository<Sheet> sheetRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/sheets',
  fromJson: (j) => Sheet(
    id: j['id'] as String,
    title: j['title'] as String,
    text: j['text'] as String,
    updatedAt: DateTime.parse(j['updatedAt'] as String),
  ),
  toJson: (s) => {
    'id': s.id,
    'title': s.title,
    'text': s.text,
    'updatedAt': s.updatedAt.toIso8601String(),
  },
);

RestRepository<Formula> formulaRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/formulas',
  fromJson: (j) => Formula(
    id: j['id'] as String,
    name: j['name'] as String,
    category: FormulaCategory.values.byName(j['category'] as String),
    expression: j['expression'] as String,
    inputs: [
      for (final i in (j['inputs'] as List<dynamic>).cast<Json>())
        FormulaInput(
          i['name'] as String,
          i['label'] as String,
          i['unit'] as String,
        ),
    ],
    unit: j['unit'] as String,
    isFavourite: j['isFavourite'] as bool,
  ),
  toJson: (f) => {
    'id': f.id,
    'name': f.name,
    'category': f.category.name,
    'expression': f.expression,
    'inputs': [
      for (final i in f.inputs)
        {'name': i.name, 'label': i.label, 'unit': i.unit},
    ],
    'unit': f.unit,
    'isFavourite': f.isFavourite,
  },
);

RestRepository<Plot> plotRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/plots',
  fromJson: (j) => Plot(
    id: j['id'] as String,
    expression: j['expression'] as String,
    color: (j['color'] as num).toInt(),
    isVisible: j['isVisible'] as bool,
  ),
  toJson: (p) => {
    'id': p.id,
    'expression': p.expression,
    'color': p.color,
    'isVisible': p.isVisible,
  },
);

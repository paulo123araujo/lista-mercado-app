const _dias = ['dom.', 'seg.', 'ter.', 'qua.', 'qui.', 'sex.', 'sáb.'];
const _meses = [
  'janeiro',
  'fevereiro',
  'março',
  'abril',
  'maio',
  'junho',
  'julho',
  'agosto',
  'setembro',
  'outubro',
  'novembro',
  'dezembro',
];

/// Data no formato curto do app, em português: `qua., 30 de dezembro`.
/// A hora é ignorada.
String dataCurta(DateTime data) =>
    '${_dias[data.weekday % 7]}, ${data.day} de ${_meses[data.month - 1]}';

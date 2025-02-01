import 'package:expressions/expressions.dart';
import 'package:flutter/material.dart';
import 'dart:math';

class Calculadora extends StatefulWidget {
  const Calculadora({super.key});

  @override
  State<Calculadora> createState() => _CalculadoraState();
}

class _CalculadoraState extends State<Calculadora> {
  String _expressao = '';
  String _resultado = '';

  final List<String> _botoes = [
    '7', '8', '9', '÷', 'sin',
    '4', '5', '6', 'x', 'cos',
    '1', '2', '3', '-', 'tan',
    '0', '.', '=', '+', 'log',
    '(', ')', '√', '^', 'C'
  ];

  void _pressionarBotao(String valor) {
    setState(() {
      if (valor == 'C') {
        _expressao = '';
        _resultado = '';
      } else if (valor == '=') {
        _calcularResultado();
      } else {
        _expressao += valor;
      }
    });
  }

  void _calcularResultado() {
    try {
      String expressaoModificada = _expressao
          .replaceAll('x', '*')
          .replaceAll('÷', '/')
          .replaceAll('^', '**')
          .replaceAllMapped(RegExp(r'√(\d+\.?\d*)'), (match) => 'sqrt(${match.group(1)})')
          .replaceAllMapped(RegExp(r'sin\((.*?)\)'), (match) => "sin(${match.group(1)})")
          .replaceAllMapped(RegExp(r'cos\((.*?)\)'), (match) => "cos(${match.group(1)})")
          .replaceAllMapped(RegExp(r'tan\((.*?)\)'), (match) => "tan(${match.group(1)})")
          .replaceAllMapped(RegExp(r'log\((.*?)\)'), (match) => "log(${match.group(1)})");

      final context = {
        'sqrt': (num x) => sqrt(x),
        'sin': (num x) => sin(x * pi / 180),
        'cos': (num x) => cos(x * pi / 180),
        'tan': (num x) => tan(x * pi / 180),
        'log': (num x) => log(x)
      };

      ExpressionEvaluator avaliador = const ExpressionEvaluator();
      double resultado = avaliador.eval(Expression.parse(expressaoModificada), context);
      setState(() {
        _resultado = resultado.toString();
      });
    } catch (e) {
      setState(() {
        _resultado = 'Erro!';
      });
    }
  }

  Widget _botao(String valor) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.all(15),
        textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
      onPressed: () => _pressionarBotao(valor),
      child: Text(valor),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.all(10),
            child: Text(
              _expressao,
              style: const TextStyle(fontSize: 24),
            ),
          ),
        ),
        Expanded(
          child: Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.all(10),
            child: Text(
              _resultado,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
          ),
        ),
        Expanded(
          flex: 3,
          child: GridView.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 5,
              childAspectRatio: 1.5,
            ),
            itemCount: _botoes.length,
            itemBuilder: (context, index) {
              return _botao(_botoes[index]);
            },
          ),
        ),
      ],
    );
  }
}

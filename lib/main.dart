import 'package:flutter/material.dart';
import 'package:math_expressions/math_expressions.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: CalculatorPage(),
    );
  }
}

class CalculatorPage extends StatefulWidget {
  const CalculatorPage({super.key});

  @override
  State<CalculatorPage> createState() => _CalculatorPageState();
}

class _CalculatorPageState extends State<CalculatorPage> {
  String expression = "";
  String display = "0";

  void onPress(String value) {
    setState(() {
      if (value == "C") {
        expression = "";
        display = "0";
        return;
      }

      if (value == "⌫") {
        if (expression.isNotEmpty) {
          expression = expression.substring(0, expression.length - 1);
          display = expression.isEmpty ? "0" : expression;
        }
        return;
      }

      if (value == "=") {
        calculate();
        return;
      }

      if (isOperator(value)) {
        if (expression.isEmpty ||
            isOperator(expression.characters.last)) {
          return;
        }
      }

      expression += value;
      display = expression;
    });
  }

  bool isOperator(String v) =>
      v == "+" || v == "-" || v == "×" || v == "÷";

  void calculate() {
    try {
      final expText =
      expression.replaceAll("×", "*").replaceAll("÷", "/");

      final parser = Parser();
      final exp = parser.parse(expText);
      final result =
      exp.evaluate(EvaluationType.REAL, ContextModel());

      if (result.isNaN || result.isInfinite) {
        throw Exception();
      }

      display = result
          .toStringAsFixed(6)
          .replaceAll(RegExp(r'\.?0+$'), '');
      expression = display;
    } catch (_) {
      display = "Error";
      expression = "";
    }
  }

  Widget calcButton(
      String text, {
        Color bgColor = const Color(0xFF333333),
        Color textColor = Colors.white,
        int flex = 1,
      }) {
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: bgColor,
            shape: const CircleBorder(),
            padding: const EdgeInsets.all(24),
          ),
          onPressed: () => onPress(text),
          child: Text(
            text,
            style: TextStyle(fontSize: 28, color: textColor),
          ),
        ),
      ),
    );
  }

  /// BOTÓN DE PARÉNTESIS CON TAP / LONG PRESS
  Widget parenthesesButton() {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: GestureDetector(
          onTap: () => onPress("("),
          onLongPress: () async {
            final value = await showMenu<String>(
              context: context,
              position:
              const RelativeRect.fromLTRB(100, 500, 100, 100),
              items: const [
                PopupMenuItem(value: "(", child: Text("(")),
                PopupMenuItem(value: ")", child: Text(")")),
              ],
            );
            if (value != null) onPress(value);
          },
          child: Container(
            decoration: const BoxDecoration(
              color: Colors.grey,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            padding: const EdgeInsets.all(24),
            child: const Text(
              "( )",
              style: TextStyle(fontSize: 26, color: Colors.black),
            ),
          ),
        ),
      ),
    );
  }

  Widget portraitLayout() {
    return Column(
      children: [
        Expanded(
          child: Container(
            alignment: Alignment.bottomRight,
            padding: const EdgeInsets.all(20),
            child: Text(
              display,
              style: const TextStyle(
                fontSize: 60,
                color: Colors.white,
                fontWeight: FontWeight.w300,
              ),
            ),
          ),
        ),

        /// FILA SUPERIOR CORRECTA
        Row(children: [
          calcButton("C", bgColor: Colors.grey, textColor: Colors.black),
          calcButton("⌫", bgColor: Colors.grey, textColor: Colors.black),
          parenthesesButton(),
          calcButton("÷", bgColor: Colors.orange),
        ]),

        Row(children: [
          calcButton("7"),
          calcButton("8"),
          calcButton("9"),
          calcButton("×", bgColor: Colors.orange),
        ]),
        Row(children: [
          calcButton("4"),
          calcButton("5"),
          calcButton("6"),
          calcButton("-", bgColor: Colors.orange),
        ]),
        Row(children: [
          calcButton("1"),
          calcButton("2"),
          calcButton("3"),
          calcButton("+", bgColor: Colors.orange),
        ]),
        Row(children: [
          Expanded(
            flex: 2,
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF333333),
                  shape: const StadiumBorder(),
                  padding: const EdgeInsets.all(24),
                ),
                onPressed: () => onPress("0"),
                child: const Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: EdgeInsets.only(left: 24),
                    child: Text(
                      "0",
                      style:
                      TextStyle(fontSize: 28, color: Colors.white),
                    ),
                  ),
                ),
              ),
            ),
          ),
          calcButton("."),
          calcButton("=", bgColor: Colors.orange),
        ]),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: OrientationBuilder(
          builder: (_, orientation) =>
          orientation == Orientation.portrait
              ? portraitLayout()
              : Row(
            children: [
              Expanded(child: portraitLayout()),
            ],
          ),
        ),
      ),
    );
  }
}

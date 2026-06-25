import 'package:flutter/material.dart';
import 'package:ricki_coins_market_asel/app_navigation.dart';

class OffertaPage extends StatefulWidget {
  const OffertaPage({super.key});

  @override
  State<OffertaPage> createState() => _OffertaPageState();
}

class _OffertaPageState extends State<OffertaPage> {
  bool _isConfirmed = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF0F5),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF880E4F)),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Column(
            children: [
              // Круглый контейнер для иконки документа
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFFFCE4EC),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFF48FB1).withOpacity(0.2),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    )
                  ],
                ),
                child: const Icon(
                  Icons.description_rounded,
                  size: 40,
                  color: Color(0xFFE91E8C),
                ),
              ),
              const SizedBox(height: 20),

              // Заголовки на русском языке
              const Text(
                "Пользовательское соглашение",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF880E4F),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                "Пожалуйста, внимательно ознакомьтесь перед продолжением",
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),

              // Блок с текстом оферты
              Container(
                height: 300,
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFF48FB1).withOpacity(0.15),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: RawScrollbar(
                  thumbColor: const Color(0xFFE91E8C).withOpacity(0.3), // Кастомный розовый скроллбар
                  radius: const Radius.circular(10),
                  thickness: 4,
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Text(
                      """1. Общие положения
Настоящее Пользовательское соглашение регулирует отношения между пользователем и платформой Rickcoins Market. Используя наше приложение, вы соглашаетесь с данными условиями в полном объеме.

2. Условия использования
Пользователи обязуются предоставлять достоверную информацию при регистрации и не использовать платформу для мошеннических действий, распространения спама или нарушения прав третьих лиц.

3. Виртуальная валюта (Rick-Coins)
Внутренние монеты Rick-Coins не являются реальным платежным средством и используются исключительно внутри экосистемы приложения для поощрения активности и открытия кастомных функций.

4. Изменение условий
Администрация оставляет за собой право изменять текущее соглашение в любое время. Продолжение использования приложения после внесения изменений означает ваше автоматическое согласие с новой редакцией.""",
                      style: TextStyle(
                        color: Colors.grey[700],
                        height: 1.6,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Чекбокс согласия
              GestureDetector(
                onTap: () {
                  setState(() {
                    _isConfirmed = !_isConfirmed;
                  });
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: _isConfirmed ? const Color(0xFFE91E8C) : Colors.transparent,
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFF48FB1).withOpacity(0.1),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: _isConfirmed ? const Color(0xFFE91E8C) : const Color(0xFFFCE4EC),
                          shape: BoxShape.circle,
                        ),
                        child: _isConfirmed
                            ? const Icon(Icons.check, color: Colors.white, size: 18)
                            : null,
                      ),
                      const SizedBox(width: 16),
                      const Expanded(
                        child: Text(
                          "Я прочитал(а) и принимаю условия соглашения",
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF880E4F),
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 30),

              // Кнопка продолжения (Регистрация)
              GestureDetector(
                onTap: _isConfirmed
                    ? () {
                  Navigator.pushNamed(context, AppNavigation.registration);
                }
                    : null,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  decoration: BoxDecoration(
                    gradient: _isConfirmed
                        ? const LinearGradient(
                      colors: [Color(0xFFF8BBD9), Color(0xFFE91E8C)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    )
                        : null,
                    color: _isConfirmed ? null : const Color(0xFFFCE4EC),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      if (_isConfirmed)
                        BoxShadow(
                          color: const Color(0xFFE91E8C).withOpacity(0.4),
                          blurRadius: 15,
                          offset: const Offset(0, 6),
                        )
                    ],
                  ),
                  child: Center(
                    child: Text(
                      "Зарегистрироваться",
                      style: TextStyle(
                        color: _isConfirmed ? Colors.white : const Color(0xFF880E4F).withOpacity(0.4),
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }
}
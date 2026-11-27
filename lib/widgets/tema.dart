import 'package:flutter/material.dart';

const azul = Color(0xFF07549A);
const tinta = Color(0xFF182230);
const gris = Color(0xFF778292);
const borde = Color(0xFFE4E8EE);
const fondo = Color(0xFFF6F8FB);
const pan = Color(0xFFE9D5B5);
const panOscuro = Color(0xFF7A6045);

ThemeData construirTema() => ThemeData(
  useMaterial3: true,
  scaffoldBackgroundColor: fondo,
  colorScheme: ColorScheme.fromSeed(seedColor: azul),
  appBarTheme: const AppBarTheme(
    backgroundColor: fondo,
    foregroundColor: tinta,
    elevation: 0,
    scrolledUnderElevation: 0,
  ),
  cardTheme: CardThemeData(
    color: Colors.white,
    elevation: 0,
    margin: const EdgeInsets.only(bottom: 10),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
      side: const BorderSide(color: borde),
    ),
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: Colors.white,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: borde),
    ),
  ),
);

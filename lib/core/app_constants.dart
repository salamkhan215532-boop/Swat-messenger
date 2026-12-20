import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

const dark = Color(0xFF101216);
const panel = Color(0xFF1B1F25);
const cardColor = Color(0xFF222831);
const gold = Color(0xFFFFC857);
const white = Color(0xFFF2F3F5);
const muted = Color(0xFF9CA3AF);
const border = Color(0xFF343B45);

final db = FirebaseFirestore.instance;
final auth = FirebaseAuth.instance;

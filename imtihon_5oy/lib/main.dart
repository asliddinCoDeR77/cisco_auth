import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:imtihon_5oy/auth/auth_bloc.dart';
import 'package:imtihon_5oy/auth/auth_service.dart';
import 'package:imtihon_5oy/repo/auth_repo.dart';
import 'package:imtihon_5oy/ui/screens/app.dart';

void main() {
  final authRepository = AuthRepository(authService: AuthService());

  runApp(
    BlocProvider(
      create: (context) => AuthBloc(authRepository: authRepository),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        home: App(),
      ),
    ),
  );
}

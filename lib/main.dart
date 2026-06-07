import 'package:canvas_studio/presentation/screens/editor_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'data/datasources/layout_local_data_source.dart';
import 'data/repositories/layout_repository_impl.dart';

import 'domain/usecases/layout_usecases.dart';
import 'presentation/bloc/editor_bloc.dart';
import 'presentation/bloc/editor_event.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  final prefs = await SharedPreferences.getInstance();
  
  final localDataSource = LayoutLocalDataSourceImpl(prefs);
  final repository = LayoutRepositoryImpl(localDataSource);
  
  final saveLayoutUseCase = SaveLayoutUseCase(repository);
  final loadLayoutUseCase = LoadLayoutUseCase(repository);

  runApp(CanvasStudioApp(
    saveLayoutUseCase: saveLayoutUseCase,
    loadLayoutUseCase: loadLayoutUseCase,
  ));
}

class CanvasStudioApp extends StatelessWidget {
  final SaveLayoutUseCase saveLayoutUseCase;
  final LoadLayoutUseCase loadLayoutUseCase;

  const CanvasStudioApp({
    super.key, 
    required this.saveLayoutUseCase, 
    required this.loadLayoutUseCase
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => EditorBloc(
        saveLayoutUseCase: saveLayoutUseCase,
        loadLayoutUseCase: loadLayoutUseCase,
      )..add(LoadCanvasEvent()), 
      
      child: MaterialApp(
        title: 'Canvas Studio',
        theme: ThemeData(primarySwatch: Colors.blue),
        home: const EditorScreen(),
      ),
    );
  }
}
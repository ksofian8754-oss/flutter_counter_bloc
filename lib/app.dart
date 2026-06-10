import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_counter_bloc/auth/cubit/auth_cubit.dart';
import 'package:flutter_counter_bloc/core/theme/theme_cubit.dart';
import 'package:flutter_counter_bloc/counter/cubit/counter_cubit.dart';
import 'package:flutter_counter_bloc/counter/view/counter_page.dart';
import 'package:flutter_counter_bloc/delete_account/bloc/delete_account_bloc.dart';
import 'package:flutter_counter_bloc/delete_account/repository/delete_account_repository.dart';
import 'package:flutter_counter_bloc/delete_account/view/delete_account_view.dart';
import 'package:flutter_counter_bloc/home/view/home_page.dart';
import 'package:flutter_counter_bloc/login/bloc/login_bloc.dart';
import 'package:flutter_counter_bloc/login/repository/login_repository.dart';
import 'package:flutter_counter_bloc/login/view/login_page.dart';
import 'package:flutter_counter_bloc/posts/bloc/post_bloc.dart';
import 'package:flutter_counter_bloc/posts/bloc/post_event.dart';
import 'package:flutter_counter_bloc/posts/view/posts_page.dart';
import 'package:flutter_counter_bloc/profile/bloc/profile_bloc.dart';
import 'package:flutter_counter_bloc/profile/repository/profile_repository.dart';
import 'package:flutter_counter_bloc/profile/view/profile_edit.dart';
import 'package:flutter_counter_bloc/profile/view/profile_page.dart';
import 'package:flutter_counter_bloc/register/bloc/register_bloc.dart';
import 'package:flutter_counter_bloc/register/repository/register_repository.dart';
import 'package:flutter_counter_bloc/register/view/register_page.dart';
import 'package:flutter_counter_bloc/category/view/category_page.dart';
import 'package:flutter_counter_bloc/product/view/product_page.dart';

import 'package:http/http.dart' as http;

class CounterApp extends StatelessWidget {
  const CounterApp({super.key});

  ThemeData _lightTheme() {
    const seed = Color(0xFF5F6368);
    final colorScheme = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: Brightness.light,
      primary: const Color(0xFF4B5563),
      secondary: const Color(0xFF6B7280),
      surface: const Color(0xFFF8FAFC),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: const Color(0xFFF1F5F9),
      appBarTheme: const AppBarTheme(
        centerTitle: true,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: Color(0xFFF1F5F9),
        foregroundColor: Color(0xFF111827),
        titleTextStyle: TextStyle(
          color: Color(0xFF111827),
          fontSize: 20,
          fontWeight: FontWeight.w800,
        ),
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        margin: EdgeInsets.zero,
        shadowColor: Colors.black.withOpacity(.06),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: Color(0xFF4B5563),
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(18)),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF4B5563),
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFFF8FAFC),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFF6B7280), width: 1.5),
        ),
      ),
    );
  }

  ThemeData _darkTheme() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF9CA3AF),
      brightness: Brightness.dark,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: const Color(0xFF111827),
      appBarTheme: const AppBarTheme(
        centerTitle: true,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: Color(0xFF111827),
        foregroundColor: Color(0xFFF9FAFB),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: const Color(0xFF1F2937),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider(
          create: (_) => LoginRepository(httpClient: http.Client()),
        ),
        RepositoryProvider(
          create: (_) => RegisterRepository(httpClient: http.Client()),
        ),
        RepositoryProvider(
          create: (_) => ProfileRepository(httpClient: http.Client()),
        ),
        RepositoryProvider(
          create: (_) => DeleteAccountRepository(httpClient: http.Client()),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<AuthCubit>(create: (_) => AuthCubit()),
          BlocProvider(create: (_) => CounterCubit()),
          BlocProvider(
            create: (_) =>
                PostBloc(httpClient: http.Client())..add(PostFetched()),
          ),
          BlocProvider(create: (_) => ThemeCubit()),
          BlocProvider(
            create: (context) =>
                LoginBloc(loginRepository: context.read<LoginRepository>()),
          ),
          BlocProvider(
            create: (context) => RegisterBloc(
              registerRepository: context.read<RegisterRepository>(),
            ),
          ),
          BlocProvider(
            create: (context) => ProfileBloc(
              profileRepository: context.read<ProfileRepository>(),
            ),
          ),
          BlocProvider(
            create: (context) => DeleteAccountBloc(
              deleteAccountRepository: context.read<DeleteAccountRepository>(),
            ),
          ),
        ],
        child: BlocBuilder<ThemeCubit, ThemeMode>(
          builder: (context, state) {
            return MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: _lightTheme(),
              darkTheme: _darkTheme(),
              themeMode: context.watch<ThemeCubit>().state,
              initialRoute: '/login',
              routes: {
                '/home': (_) => const HomePage(),
                '/counter': (_) => const CounterPage(),
                '/posts': (_) => const PostsPage(),
                '/login': (_) => const LoginPage(),
                '/register': (_) => const RegisterPage(),
                '/profile': (_) => const ProfilePage(),
                '/update-profile': (_) => const ProfileEdit(),
                '/delete-account': (_) => const DeleteAccountView(),
                '/category': (_) => const CategoryPage(),
                '/product': (_) => const ProductPage(),
              },
            );
          },
        ),
      ),
    );
  }
}

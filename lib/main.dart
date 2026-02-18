import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:labamuapp/app/presentation/bloc/list_product/list_product_bloc.dart';
import 'package:labamuapp/app/presentation/bloc/product_detail/product_detail_bloc.dart';
import 'package:labamuapp/app/presentation/bloc/product_form/product_form_bloc.dart';
import 'package:labamuapp/app/presentation/bloc/sync_product/sync_product_bloc.dart';
import 'package:labamuapp/app/presentation/pages/product_list_page.dart';
import 'package:labamuapp/di/injection.dart';
import 'package:labamuapp/di/main/configure.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await configure();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => getIt<ListProductBloc>()),
        BlocProvider(create: (_) => getIt<ProductDetailBloc>()),
        BlocProvider(create: (_) => getIt<ProductFormBloc>()),
        BlocProvider(create: (_) => getIt<SyncProductBloc>()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Merchant Products',
        theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.indigo),
        home: const ProductListPage(),
      ),
    );
  }
}

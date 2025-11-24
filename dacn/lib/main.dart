import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'core/themes/app_theme.dart';
import 'core/services/api_service.dart';
import 'core/constants/api_constants.dart';
import 'viewmodels/auth_viewmodel.dart';
import 'viewmodels/child_viewmodel.dart';
import 'viewmodels/task_viewmodel.dart';
import 'viewmodels/schedule_viewmodel.dart';
import 'viewmodels/emotion_viewmodel.dart';
import 'viewmodels/points_viewmodel.dart';
import 'views/auth/login_screen.dart';
import 'views/parent/parent_home_screen.dart';
import 'core/services/storage_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Ẩn thanh trạng thái (status bar) hoàn toàn
  // Sử dụng SystemUiMode.edgeToEdge để app chiếm toàn bộ màn hình
  SystemChrome.setEnabledSystemUIMode(
    SystemUiMode.edgeToEdge,
  );
  
  // Đặt màu status bar thành transparent
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Colors.white,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );
  
  // Initialize date formatting for Vietnamese locale
  await initializeDateFormatting('vi', null);
  
  // Initialize API service (async - loads custom URL if set)
  await ApiService().init();
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthViewModel()),
        ChangeNotifierProvider(create: (_) => ChildViewModel()),
        ChangeNotifierProvider(create: (_) => TaskViewModel()),
        ChangeNotifierProvider(create: (_) => ScheduleViewModel()),
        ChangeNotifierProvider(create: (_) => EmotionViewModel()),
        ChangeNotifierProvider(create: (_) => PointsViewModel()),
      ],
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
          systemNavigationBarColor: Colors.white,
          systemNavigationBarIconBrightness: Brightness.dark,
        ),
        child: MaterialApp(
          title: 'KidTime',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          home: const AuthWrapper(),
        ),
      ),
    );
  }
}

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  final StorageService _storageService = StorageService();
  bool _isLoading = true;
  bool _isAuthenticated = false;

  @override
  void initState() {
    super.initState();
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    final apiService = ApiService();
    final token = apiService.getToken();
    
    if (token != null && token.isNotEmpty) {
      try {
        // Verify token with server
        final response = await apiService.get(ApiConstants.getMe);
        
        if (response.statusCode == 200 && response.data['success'] == true) {
          // Token is valid, get user data from response
          final parentData = response.data['data']['parent'];
          
          // Update stored user data
          await _storageService.saveUserData(
            parentData['id'] as int,
            parentData['name'] as String,
            parentData['email'] as String,
          );
          
          if (mounted) {
            setState(() {
              _isAuthenticated = true;
              _isLoading = false;
            });
          }
          return;
        }
      } catch (e) {
        // Token is invalid or expired, clear it
        await apiService.clearToken();
        await _storageService.clearAll();
      }
    }
    
    if (mounted) {
      setState(() {
        _isAuthenticated = false;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Đảm bảo status bar bị ẩn khi build lại
    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.edgeToEdge,
    );
    
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
    );
    
    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return _isAuthenticated
        ? const ParentHomeScreen()
        : const LoginScreen();
  }
}

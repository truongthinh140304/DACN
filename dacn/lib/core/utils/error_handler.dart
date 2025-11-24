import 'package:dio/dio.dart';

/// Utility class to handle and format error messages for user-friendly display
class ErrorHandler {
  /// Get user-friendly error message from various error types
  static String getErrorMessage(dynamic error) {
    // Handle DioException (network/API errors)
    if (error is DioException) {
      return _handleDioException(error);
    }

    // Handle String errors
    if (error is String) {
      return _translateErrorMessage(error);
    }

    // Handle generic errors
    if (error is Exception) {
      return _handleGenericException(error);
    }

    // Default fallback
    return 'Đã xảy ra lỗi. Vui lòng thử lại.';
  }

  /// Handle DioException with specific error types
  static String _handleDioException(DioException error) {
    // Connection timeout
    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.sendTimeout) {
      return 'Kết nối quá lâu. Vui lòng kiểm tra mạng và thử lại.';
    }

    // No internet connection
    if (error.type == DioExceptionType.connectionError) {
      return 'Không có kết nối mạng. Vui lòng kiểm tra internet và thử lại.';
    }

    // Server errors (5xx)
    if (error.response?.statusCode != null) {
      final statusCode = error.response!.statusCode!;
      
      // Try to get message from response first
      if (error.response?.data != null) {
        final data = error.response!.data;
        if (data is Map && data['message'] != null) {
          final message = data['message'].toString();
          final translatedMessage = _translateErrorMessage(message);
          
          // For 401, check if it's a login error (invalid credentials) or token expired
          if (statusCode == 401) {
            final lowerMessage = message.toLowerCase();
            if (lowerMessage.contains('invalid email')) {
              return 'Tài khoản không đúng. Vui lòng thử lại.';
            }
            if (lowerMessage.contains('invalid password')) {
              return 'Mật khẩu không đúng. Vui lòng thử lại.';
            }
            // Fallback for old messages that might still say "email or password"
            if (lowerMessage.contains('email or password')) {
              return 'Tài khoản hoặc mật khẩu không đúng. Vui lòng thử lại.';
            }
            // If it's not a login error, it's likely token expired
            return 'Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.';
          }
          
          return translatedMessage;
        }
      }
      
      // If no message in response, use default messages
      if (statusCode == 401) {
        return 'Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.';
      }
      
      if (statusCode == 403) {
        return 'Bạn không có quyền thực hiện thao tác này.';
      }
      
      if (statusCode == 404) {
        return 'Không tìm thấy dữ liệu.';
      }
      
      if (statusCode == 409) {
        return 'Dữ liệu đã tồn tại. Vui lòng kiểm tra lại.';
      }
      
      if (statusCode >= 500) {
        return 'Lỗi máy chủ. Vui lòng thử lại sau.';
      }
    }

    // Cancel request
    if (error.type == DioExceptionType.cancel) {
      return 'Yêu cầu đã bị hủy.';
    }

    // Default DioException message
    return 'Lỗi kết nối. Vui lòng thử lại.';
  }

  /// Handle generic exceptions
  static String _handleGenericException(Exception error) {
    final errorString = error.toString().toLowerCase();
    
    if (errorString.contains('socket') || errorString.contains('network')) {
      return 'Lỗi kết nối mạng. Vui lòng kiểm tra internet.';
    }
    
    if (errorString.contains('timeout')) {
      return 'Kết nối quá lâu. Vui lòng thử lại.';
    }
    
    return 'Đã xảy ra lỗi. Vui lòng thử lại.';
  }

  /// Translate common English error messages to Vietnamese
  static String _translateErrorMessage(String message) {
    final lowerMessage = message.toLowerCase();
    
    // Authentication errors
    if (lowerMessage.contains('invalid email')) {
      return 'Tài khoản không đúng.';
    }
    if (lowerMessage.contains('invalid password')) {
      return 'Mật khẩu không đúng.';
    }
    if (lowerMessage.contains('email or password')) {
      return 'Tài khoản hoặc mật khẩu không đúng.';
    }
    
    if (lowerMessage.contains('token expired') || 
        lowerMessage.contains('token invalid')) {
      return 'Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.';
    }
    
    if (lowerMessage.contains('email already registered') ||
        lowerMessage.contains('email already exists')) {
      return 'Email này đã được đăng ký. Vui lòng sử dụng email khác.';
    }
    
    if (lowerMessage.contains('password is required')) {
      return 'Vui lòng nhập mật khẩu.';
    }
    
    if (lowerMessage.contains('password') && lowerMessage.contains('incorrect')) {
      return 'Mật khẩu không đúng. Vui lòng thử lại.';
    }
    
    // Registration errors
    if (lowerMessage.contains('registration failed')) {
      return 'Đăng ký thất bại. Vui lòng thử lại.';
    }
    
    if (lowerMessage.contains('login failed')) {
      return 'Đăng nhập thất bại. Vui lòng kiểm tra lại thông tin.';
    }
    
    // Generic errors
    if (lowerMessage.contains('not found')) {
      return 'Không tìm thấy dữ liệu.';
    }
    
    if (lowerMessage.contains('failed to') || lowerMessage.contains('error')) {
      // Try to extract the action from the message
      if (lowerMessage.contains('create') || lowerMessage.contains('add')) {
        return 'Thêm dữ liệu thất bại. Vui lòng thử lại.';
      }
      if (lowerMessage.contains('update') || lowerMessage.contains('edit')) {
        return 'Cập nhật dữ liệu thất bại. Vui lòng thử lại.';
      }
      if (lowerMessage.contains('delete') || lowerMessage.contains('remove')) {
        return 'Xóa dữ liệu thất bại. Vui lòng thử lại.';
      }
      if (lowerMessage.contains('load') || lowerMessage.contains('fetch')) {
        return 'Tải dữ liệu thất bại. Vui lòng thử lại.';
      }
    }
    
    // If message is already in Vietnamese or doesn't match patterns, return as is
    // But limit length to avoid showing technical details
    if (message.length > 100) {
      return 'Đã xảy ra lỗi. Vui lòng thử lại.';
    }
    
    return message;
  }
}


import 'dart:convert';
import 'dart:typed_data';

/// Utility class for safe image operations
class ImageUtils {
  /// Safely decode base64 string to bytes
  /// Returns null if decoding fails
  static Uint8List? safeBase64Decode(String base64String) {
    try {
      // Remove any whitespace
      final cleaned = base64String.trim();
      
      // Check if string is empty
      if (cleaned.isEmpty) {
        return null;
      }
      
      // Base64 strings must be multiple of 4
      // Add padding if needed
      String padded = cleaned;
      final remainder = padded.length % 4;
      if (remainder != 0) {
        padded += '=' * (4 - remainder);
      }
      
      // Try to decode
      return base64Decode(padded);
    } catch (e) {
      // If decoding fails, return null
      return null;
    }
  }
  
  /// Safely decode base64 from data URL format (data:image/...;base64,...)
  /// Returns null if decoding fails
  static Uint8List? safeDecodeDataUrl(String dataUrl) {
    try {
      if (!dataUrl.startsWith('data:')) {
        return null;
      }
      
      // Split by comma to get the base64 part
      final parts = dataUrl.split(',');
      if (parts.length < 2) {
        return null;
      }
      
      final base64Part = parts[1];
      return safeBase64Decode(base64Part);
    } catch (e) {
      return null;
    }
  }
}


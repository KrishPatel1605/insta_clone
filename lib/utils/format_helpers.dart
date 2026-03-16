// lib/utils/format_helpers.dart

/// Converts a raw integer count to a human-readable string.
/// 1500 → "1.5K",  2_400_000 → "2.4M",  900 → "900"
String formatCount(int count) {
  if (count >= 1_000_000) {
    return '${(count / 1_000_000).toStringAsFixed(1)}M';
  } else if (count >= 1_000) {
    return '${(count / 1_000).toStringAsFixed(1)}K';
  }
  return count.toString();
}

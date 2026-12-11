import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/taskflow_models.dart';

class HolidayFetchResult {
  final List<HolidayItem> holidays;
  final bool fromApi;
  final String sourceName;

  const HolidayFetchResult({
    required this.holidays,
    required this.fromApi,
    required this.sourceName,
  });
}

/// Service REST API untuk mengambil daftar hari libur nasional Indonesia.
class HolidayService {
  final http.Client client;

  HolidayService({http.Client? client}) : client = client ?? http.Client();

  Future<HolidayFetchResult> fetchHolidays(int year) async {
    // 1. Coba REST API Hari Libur Indonesia (api-harilibur)
    try {
      final res = await client
          .get(Uri.parse('https://api-harilibur.vercel.app/api?year=$year'))
          .timeout(const Duration(seconds: 6));
      if (res.statusCode == 200) {
        final list = jsonDecode(res.body);
        if (list is List && list.isNotEmpty) {
          final parsed = <HolidayItem>[];
          for (final item in list) {
            if (item is Map) {
              final dateStr = item['holiday_date']?.toString();
              final name = item['holiday_name']?.toString() ?? 'Hari Libur';
              final isNat = item['is_national_holiday'] != false;
              final dt = dateStr != null ? DateTime.tryParse(dateStr) : null;
              if (dt != null && isNat) {
                parsed.add(HolidayItem(date: dt, name: name, isNational: true));
              }
            }
          }
          if (parsed.isNotEmpty) {
            return HolidayFetchResult(
              holidays: parsed,
              fromApi: true,
              sourceName: 'REST API api-harilibur.vercel.app',
            );
          }
        }
      }
    } catch (_) {
      // Lanjut ke fallback API berikutnya.
    }

    // 2. Fallback ke Nager.Date Public Holidays API
    try {
      final res = await client
          .get(Uri.parse('https://date.nager.at/api/v3/PublicHolidays/$year/ID'))
          .timeout(const Duration(seconds: 6));
      if (res.statusCode == 200) {
        final list = jsonDecode(res.body);
        if (list is List && list.isNotEmpty) {
          final parsed = <HolidayItem>[];
          for (final item in list) {
            if (item is Map) {
              final dt = DateTime.tryParse(item['date']?.toString() ?? '');
              final name =
                  item['localName']?.toString() ?? item['name']?.toString() ?? '';
              if (dt != null && name.isNotEmpty) {
                parsed.add(HolidayItem(date: dt, name: name, isNational: true));
              }
            }
          }
          if (parsed.isNotEmpty) {
            return HolidayFetchResult(
              holidays: parsed,
              fromApi: true,
              sourceName: 'REST API date.nager.at',
            );
          }
        }
      }
    } catch (_) {
      // Gunakan cache libur nasional bawaan jika offline / diblokir CORS.
    }

    return HolidayFetchResult(
      holidays: _fallbackIndonesiaHolidays(year),
      fromApi: false,
      sourceName: 'Cache Hari Libur Lokal ($year)',
    );
  }

  List<HolidayItem> _fallbackIndonesiaHolidays(int year) {
    return [
      HolidayItem(date: DateTime(year, 1, 1), name: 'Tahun Baru Masehi'),
      HolidayItem(date: DateTime(year, 3, 21), name: 'Hari Raya Nyepi / Libur Nasional'),
      HolidayItem(date: DateTime(year, 5, 1), name: 'Hari Buruh Internasional'),
      HolidayItem(date: DateTime(year, 5, 29), name: 'Kenaikan Yesus Kristus'),
      HolidayItem(date: DateTime(year, 6, 1), name: 'Hari Lahir Pancasila'),
      HolidayItem(date: DateTime(year, 8, 17), name: 'Hari Kemerdekaan RI'),
      HolidayItem(date: DateTime(year, 12, 25), name: 'Hari Raya Natal'),
    ];
  }
}

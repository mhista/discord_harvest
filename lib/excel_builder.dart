import 'dart:convert';
import 'dart:typed_data';

// ─── Minimal xlsx writer ──────────────────────────────────────────────────────
// Builds a valid .xlsx file (Open XML) in pure Dart with no dependencies.
// Excel XLSX is a ZIP archive containing XML files. We build the ZIP manually.
//
// Structure:
//   [Content_Types].xml
//   _rels/.rels
//   xl/workbook.xml
//   xl/_rels/workbook.xml.rels
//   xl/worksheets/sheet1.xml
//   xl/sharedStrings.xml
//   xl/styles.xml

class ExcelBuilder {
  final List<List<String>> rows;
  final String sheetName;

  ExcelBuilder({required this.rows, this.sheetName = 'Results'});

  Uint8List build() {
    // Collect all unique strings for the shared string table
    final strings = <String>[];
    final strIndex = <String, int>{};

    int si(String s) {
      if (strIndex.containsKey(s)) return strIndex[s]!;
      strIndex[s] = strings.length;
      strings.add(s);
      return strings.length - 1;
    }

    // Build sheet XML (reference shared strings)
    final sheetRows = StringBuffer();
    for (int r = 0; r < rows.length; r++) {
      sheetRows.write('<row r="${r + 1}">');
      for (int c = 0; c < rows[r].length; c++) {
        final col = _colName(c);
        final cell = rows[r][c];
        final idx = si(cell);
        sheetRows.write('<c r="$col${r + 1}" t="s"><v>$idx</v></c>');
      }
      sheetRows.write('</row>');
    }

    // Build shared strings XML
    final ssXml =
        '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        '<sst xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" '
        'count="${strings.length}" uniqueCount="${strings.length}">'
        '${strings.map((s) => '<si><t>${_xmlEsc(s)}</t></si>').join()}'
        '</sst>';

    // Sheet XML
    final sheetXml =
        '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        '<worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">'
        '<sheetData>$sheetRows</sheetData>'
        '</worksheet>';

    // Workbook XML
    const wbXml =
        '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        '<workbook xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" '
        'xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships">'
        '<sheets><sheet name="Results" sheetId="1" r:id="rId1"/></sheets>'
        '</workbook>';

    const wbRelsXml =
        '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
        '<Relationship Id="rId1" '
        'Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" '
        'Target="worksheets/sheet1.xml"/>'
        '<Relationship Id="rId2" '
        'Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/sharedStrings" '
        'Target="sharedStrings.xml"/>'
        '</Relationships>';

    const rootRelsXml =
        '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
        '<Relationship Id="rId1" '
        'Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" '
        'Target="xl/workbook.xml"/>'
        '</Relationships>';

    const contentTypesXml =
        '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        '<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">'
        '<Default Extension="rels" '
        'ContentType="application/vnd.openxmlformats-package.relationships+xml"/>'
        '<Default Extension="xml" ContentType="application/xml"/>'
        '<Override PartName="/xl/workbook.xml" '
        'ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/>'
        '<Override PartName="/xl/worksheets/sheet1.xml" '
        'ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/>'
        '<Override PartName="/xl/sharedStrings.xml" '
        'ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sharedStrings+xml"/>'
        '</Types>';

    // Build ZIP
    final zip = _ZipBuilder();
    zip.addFile('[Content_Types].xml', utf8.encode(contentTypesXml));
    zip.addFile('_rels/.rels', utf8.encode(rootRelsXml));
    zip.addFile('xl/workbook.xml', utf8.encode(wbXml));
    zip.addFile('xl/_rels/workbook.xml.rels', utf8.encode(wbRelsXml));
    zip.addFile('xl/worksheets/sheet1.xml', utf8.encode(sheetXml));
    zip.addFile('xl/sharedStrings.xml', utf8.encode(ssXml));

    return zip.build();
  }

  String _colName(int index) {
    var name = '';
    var i = index;
    while (i >= 0) {
      name = String.fromCharCode(65 + (i % 26)) + name;
      i = (i ~/ 26) - 1;
    }
    return name;
  }

  String _xmlEsc(String s) => s
      .replaceAll('&', '&amp;')
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;')
      .replaceAll('"', '&quot;')
      .replaceAll("'", '&apos;');
}

// ─── Factory functions ────────────────────────────────────────────────────────

/// Build Excel for Disboard results
Uint8List buildDisboardExcel(List<Map<String, dynamic>> servers) {
  final headers = [
    'Server Name', 'Description', 'Join URL', 'Source Tag', 'Member Count', 'Tags'
  ];
  final rows = <List<String>>[headers];
  for (final s in servers) {
    rows.add([
      s['name'] as String? ?? '',
      s['description'] as String? ?? '',
      s['joinUrl'] as String? ?? '',
      s['sourceTag'] as String? ?? '',
      s['memberCount'] as String? ?? '',
      (s['tags'] as List?)?.join(', ') ?? '',
    ]);
  }
  return ExcelBuilder(rows: rows, sheetName: 'Disboard Results').build();
}

/// Build Excel for note.com results
Uint8List buildNoteExcel(List<Map<String, dynamic>> results) {
  final headers = [
    'Discord URL', 'Invite Code', 'Article Title', 'Article URL',
    'Published Date', 'Days Ago', 'Context'
  ];
  final rows = <List<String>>[headers];
  for (final r in results) {
    rows.add([
      r['discordUrl'] as String? ?? '',
      r['inviteCode'] as String? ?? '',
      r['articleTitle'] as String? ?? '',
      r['articleUrl'] as String? ?? '',
      r['publishedDate'] as String? ?? '',
      r['daysAgo']?.toString() ?? '',
      r['context'] as String? ?? '',
    ]);
  }
  return ExcelBuilder(rows: rows, sheetName: 'note.com Results').build();
}

// ─── Minimal ZIP builder ──────────────────────────────────────────────────────
// Implements ZIP format (PKZIP, no compression — store method)
// Enough for Excel which compresses its own XML content.

class _ZipBuilder {
  final _entries = <_ZipEntry>[];

  void addFile(String name, List<int> data) {
    _entries.add(_ZipEntry(name, Uint8List.fromList(data)));
  }

  Uint8List build() {
    final out = _ByteOut();
    final offsets = <int>[];

    for (final entry in _entries) {
      offsets.add(out.length);
      _writeLocalHeader(out, entry);
      out.add(entry.data);
    }

    final cdOffset = out.length;
    for (int i = 0; i < _entries.length; i++) {
      _writeCentralHeader(out, _entries[i], offsets[i]);
    }
    final cdSize = out.length - cdOffset;

    _writeEndRecord(out, _entries.length, cdSize, cdOffset);
    return out.toBytes();
  }

  void _writeLocalHeader(_ByteOut out, _ZipEntry e) {
    out.u32(0x04034b50); // local file header signature
    out.u16(20);         // version needed
    out.u16(0);          // general purpose bit flag
    out.u16(0);          // compression method: store
    out.u16(0);          // last mod time
    out.u16(0);          // last mod date
    out.u32(e.crc32);    // CRC-32
    out.u32(e.data.length); // compressed size
    out.u32(e.data.length); // uncompressed size
    final nameBytes = utf8.encode(e.name);
    out.u16(nameBytes.length); // file name length
    out.u16(0);                // extra field length
    out.raw(nameBytes);
  }

  void _writeCentralHeader(_ByteOut out, _ZipEntry e, int localOffset) {
    out.u32(0x02014b50); // central file header signature
    out.u16(20);         // version made by
    out.u16(20);         // version needed
    out.u16(0);          // general purpose bit flag
    out.u16(0);          // compression method: store
    out.u16(0);          // last mod time
    out.u16(0);          // last mod date
    out.u32(e.crc32);    // CRC-32
    out.u32(e.data.length); // compressed size
    out.u32(e.data.length); // uncompressed size
    final nameBytes = utf8.encode(e.name);
    out.u16(nameBytes.length); // file name length
    out.u16(0);                // extra field length
    out.u16(0);                // file comment length
    out.u16(0);                // disk number start
    out.u16(0);                // internal file attributes
    out.u32(0);                // external file attributes
    out.u32(localOffset);      // relative offset of local header
    out.raw(nameBytes);
  }

  void _writeEndRecord(_ByteOut out, int count, int cdSize, int cdOffset) {
    out.u32(0x06054b50); // end of central directory signature
    out.u16(0);          // disk number
    out.u16(0);          // disk with start of central directory
    out.u16(count);      // entries on this disk
    out.u16(count);      // total entries
    out.u32(cdSize);     // central directory size
    out.u32(cdOffset);   // central directory offset
    out.u16(0);          // comment length
  }
}

class _ZipEntry {
  final String name;
  final Uint8List data;
  final int crc32;

  _ZipEntry(this.name, this.data) : crc32 = _crc32(data);

  static int _crc32(Uint8List data) {
    // Standard CRC-32 implementation
    const poly = 0xEDB88320;
    var crc = 0xFFFFFFFF;
    for (final byte in data) {
      crc ^= byte;
      for (int j = 0; j < 8; j++) {
        if (crc & 1 != 0) {
          crc = (crc >> 1) ^ poly;
        } else {
          crc >>= 1;
        }
      }
    }
    return crc ^ 0xFFFFFFFF;
  }
}

// ignore: camel_case_types
class _ByteOut {
  final _buf = BytesBuilder();

  void u16(int v) => _buf.add([v & 0xFF, (v >> 8) & 0xFF]);
  void u32(int v) => _buf.add([
        v & 0xFF,
        (v >> 8) & 0xFF,
        (v >> 16) & 0xFF,
        (v >> 24) & 0xFF,
      ]);
  void raw(List<int> bytes) => _buf.add(bytes);
  int get length => _buf.length;

  Uint8List toBytes() => _buf.toBytes();
}

// Make _ByteOut usable inside _ZipBuilder
extension on _ByteOut {
  void add(Uint8List b) => _buf.add(b);
}


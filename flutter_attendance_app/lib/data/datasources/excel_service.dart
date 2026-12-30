import 'dart:typed_data';
import 'package:excel/excel.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import 'package:universal_html/html.dart' as html;
import '../../domain/entities/participant_entity.dart';
import '../../domain/entities/event_entity.dart';

class ExcelService {
  Future<bool> exportParticipants({
    required EventEntity event,
    required List<ParticipantEntity> participants,
  }) async {
    final ex = Excel.createExcel();
    final sheet = ex['Participants'];
    ex.delete('Sheet1');

    // ── Style en-tête vert CJM ──
    final headerStyle = CellStyle(
      bold: true,
      horizontalAlign: HorizontalAlign.Center,
      verticalAlign: VerticalAlign.Center,
      backgroundColorHex: ExcelColor.fromHexString('#006747'),
      fontColorHex: ExcelColor.fromHexString('#FFFFFF'),
      fontSize: 11,
    );

    // ── Style titre ──
    final titleStyle = CellStyle(
      bold: true,
      fontSize: 16,
      horizontalAlign: HorizontalAlign.Center,
      fontColorHex: ExcelColor.fromHexString('#006747'),
    );

    // ── Style info ──
    final infoStyle = CellStyle(
      fontSize: 10,
      fontColorHex: ExcelColor.fromHexString('#444444'),
    );

    // ── Style ligne paire ──
    final rowEvenStyle = CellStyle(
      backgroundColorHex: ExcelColor.fromHexString('#F0F7F4'),
    );

    // ── Ligne 1 : Titre fusionné A1:D1 ──
    sheet.merge(CellIndex.indexByString('A1'), CellIndex.indexByString('E1'));
    final titleCell = sheet.cell(CellIndex.indexByString('A1'));
    titleCell.value = TextCellValue('Club des Jeunes Motives — Rapport de Presence');
    titleCell.cellStyle = titleStyle;

    // ── Ligne 2 : Nom evenement ──
    sheet.merge(CellIndex.indexByString('A2'), CellIndex.indexByString('E2'));
    sheet.cell(CellIndex.indexByString('A2')).value =
        TextCellValue('Evenement : ${event.name}');
    sheet.cell(CellIndex.indexByString('A2')).cellStyle = infoStyle;

    // ── Ligne 3 : Date ──
    sheet.merge(CellIndex.indexByString('A3'), CellIndex.indexByString('E3'));
    sheet.cell(CellIndex.indexByString('A3')).value =
        TextCellValue('Date : ${DateFormat('dd/MM/yyyy').format(event.createdAt)}');
    sheet.cell(CellIndex.indexByString('A3')).cellStyle = infoStyle;

    // ── Ligne 4 : Lieu ──
    sheet.merge(CellIndex.indexByString('A4'), CellIndex.indexByString('E4'));
    sheet.cell(CellIndex.indexByString('A4')).value =
        TextCellValue('Lieu : ${event.location ?? 'Non specifie'}');
    sheet.cell(CellIndex.indexByString('A4')).cellStyle = infoStyle;

    // ── Ligne 5 : Nombre participants ──
    sheet.merge(CellIndex.indexByString('A5'), CellIndex.indexByString('E5'));
    sheet.cell(CellIndex.indexByString('A5')).value =
        TextCellValue('Nombre de participants : ${participants.length}');
    sheet.cell(CellIndex.indexByString('A5')).cellStyle = infoStyle;

    // ── Ligne 6 : Export ──
    sheet.merge(CellIndex.indexByString('A6'), CellIndex.indexByString('E6'));
    sheet.cell(CellIndex.indexByString('A6')).value =
        TextCellValue('Exporte le : ${DateFormat('dd/MM/yyyy a HH:mm').format(DateTime.now())}');
    sheet.cell(CellIndex.indexByString('A6')).cellStyle = infoStyle;

    // ── Ligne 7 : vide ──

    // ── Ligne 8 : En-têtes colonnes ──
    final headers = ['#', 'Nom complet', 'Événement', 'Date', 'Heure de pointage'];
    for (var i = 0; i < headers.length; i++) {
      final cell = sheet.cell(
        CellIndex.indexByColumnRow(columnIndex: i, rowIndex: 7),
      );
      cell.value = TextCellValue(headers[i]);
      cell.cellStyle = headerStyle;
    }

    // ── Lignes 9+ : Données ──
    for (var i = 0; i < participants.length; i++) {
      final p = participants[i];
      final row = i + 8;
      final isEven = i % 2 == 0;

      final numCell = sheet.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: row));
      numCell.value = IntCellValue(i + 1);
      if (isEven) numCell.cellStyle = rowEvenStyle;

      final nomCell = sheet.cell(CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: row));
      nomCell.value = TextCellValue(p.nom);
      if (isEven) nomCell.cellStyle = rowEvenStyle;

      final eventCell = sheet.cell(CellIndex.indexByColumnRow(columnIndex: 2, rowIndex: row));
      eventCell.value = TextCellValue(event.name);
      if (isEven) eventCell.cellStyle = rowEvenStyle;

      final dateCell = sheet.cell(CellIndex.indexByColumnRow(columnIndex: 3, rowIndex: row));
      dateCell.value = TextCellValue(DateFormat('dd/MM/yyyy').format(p.timestamp));
      if (isEven) dateCell.cellStyle = rowEvenStyle;

      final heureCell = sheet.cell(CellIndex.indexByColumnRow(columnIndex: 4, rowIndex: row));
      heureCell.value = TextCellValue(DateFormat('HH:mm:ss').format(p.timestamp));
      if (isEven) heureCell.cellStyle = rowEvenStyle;
    }

    // ── Largeur colonnes ──
    sheet.setColumnWidth(0, 6);   // #
    sheet.setColumnWidth(1, 35);  // Nom
    sheet.setColumnWidth(2, 35);  // Événement
    sheet.setColumnWidth(3, 18);  // Date
    sheet.setColumnWidth(4, 20);  // Heure de pointage

    // ── Hauteur ligne titre ──
    sheet.setRowHeight(0, 30);
    sheet.setRowHeight(7, 22);

    // ── Téléchargement ──
    final bytes = Uint8List.fromList(ex.encode()!);
    final sanitized = event.name.replaceAll(RegExp(r'[^\w\s]'), '_');
    final fileName = 'CJM_presence_${sanitized}_${DateFormat('yyyyMMdd_HHmm').format(DateTime.now())}.xlsx';

    const mimeType =
        'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet';
    if (kIsWeb) {
      final blob = html.Blob([bytes], mimeType);
      final url = html.Url.createObjectUrlFromBlob(blob);
      final anchor = html.document.createElement('a') as html.AnchorElement;
      anchor.href = url;
      anchor.download = fileName;
      html.document.body!.append(anchor);
      anchor.click();
      anchor.remove();
      html.Url.revokeObjectUrl(url);
      return true;
    }

    final result = await Share.shareXFiles(
      [XFile.fromData(bytes, name: fileName, mimeType: mimeType)],
      subject: fileName,
    );
    return result.status == ShareResultStatus.success;
  }
}
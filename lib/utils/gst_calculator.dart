import 'dart:convert';
import 'dart:math';

import '../models/business_profile.dart';
import '../models/document.dart';
import 'formatters.dart';

class GstCalculator {
  static DocLineItem calculateLine({
    required DocLineItem raw,
    required bool isInterState,
    required bool rateIncludesTax,
    bool applyGst = true,
  }) {
    final totalTaxRate = applyGst ? (raw.gstRate + raw.cessRate) : 0.0;
    final gross = raw.qty * raw.rate;

    // Extract base price if rate includes tax
    double baseBeforeDiscount;
    if (rateIncludesTax && totalTaxRate > 0) {
      baseBeforeDiscount = gross / (1 + totalTaxRate / 100);
    } else {
      baseBeforeDiscount = gross;
    }

    double discAmt = raw.discountAmount;
    if (raw.discountPercent > 0) {
      discAmt = baseBeforeDiscount * (raw.discountPercent / 100);
    }
    discAmt = discAmt.clamp(0.0, baseBeforeDiscount);

    final taxable = (baseBeforeDiscount - discAmt).clamp(0.0, double.infinity);

    double cgst = 0;
    double sgst = 0;
    double igst = 0;
    double cess = 0;

    if (applyGst && raw.gstRate > 0) {
      final gstAmt = taxable * (raw.gstRate / 100);
      if (isInterState) {
        igst = gstAmt;
      } else {
        cgst = gstAmt / 2;
        sgst = gstAmt / 2;
      }
    }
    if (applyGst && raw.cessRate > 0) {
      cess = taxable * (raw.cessRate / 100);
    }

    final total = taxable + cgst + sgst + igst + cess;

    return raw.copyWith(
      discountAmount: _round2(discAmt),
      taxableAmount: _round2(taxable),
      cgst: _round2(cgst),
      sgst: _round2(sgst),
      igst: _round2(igst),
      cess: _round2(cess),
      lineTotal: _round2(total),
    );
  }

  static BusinessDocument recalculateDocument(
    BusinessDocument doc, {
    required FirmProfile firm,
  }) {
    final applyGst = firm.gstRegType == 'Regular' &&
        doc.docType != DocType.deliveryChallan &&
        doc.docType != DocType.expense;
    final applyExpenseGst =
        doc.docType == DocType.expense && firm.gstRegType == 'Regular';
    final effectiveApplyGst = applyGst || applyExpenseGst;

    double subtotal = 0;
    double lineDiscountSum = 0;
    double taxableSum = 0;
    double cgstSum = 0;
    double sgstSum = 0;
    double igstSum = 0;
    double cessSum = 0;

    for (final line in doc.items) {
      subtotal += line.taxableAmount + line.discountAmount;
      lineDiscountSum += line.discountAmount;
      taxableSum += line.taxableAmount;
      cgstSum += line.cgst;
      sgstSum += line.sgst;
      igstSum += line.igst;
      cessSum += line.cess;
    }

    double chargesTaxable = 0;
    double chargesCgst = 0;
    double chargesSgst = 0;
    double chargesIgst = 0;

    for (final ch in doc.additionalCharges) {
      chargesTaxable += ch.amount;
      if (effectiveApplyGst && ch.gstRate > 0) {
        final tax = ch.amount * (ch.gstRate / 100);
        if (doc.isInterState) {
          chargesIgst += tax;
        } else {
          chargesCgst += tax / 2;
          chargesSgst += tax / 2;
        }
      }
    }

    final totalDiscount = _round2(lineDiscountSum + doc.extraDiscount);
    final totalTaxable =
        _round2((taxableSum - doc.extraDiscount + chargesTaxable).clamp(0, double.infinity));

    // Scale taxes proportionally if extraDiscount > 0
    double discountRatio = 1.0;
    if (taxableSum > 0 && doc.extraDiscount > 0) {
      discountRatio = ((taxableSum - doc.extraDiscount) / taxableSum).clamp(0.0, 1.0);
    }

    final totalCgst = _round2(cgstSum * discountRatio + chargesCgst);
    final totalSgst = _round2(sgstSum * discountRatio + chargesSgst);
    final totalIgst = _round2(igstSum * discountRatio + chargesIgst);
    final totalCess = _round2(cessSum * discountRatio);

    final beforeRound =
        totalTaxable + totalCgst + totalSgst + totalIgst + totalCess;

    final tcsAmount =
        doc.tcsPercent > 0 ? _round2(beforeRound * (doc.tcsPercent / 100)) : 0.0;
    final tdsAmount =
        doc.tdsPercent > 0 ? _round2(totalTaxable * (doc.tdsPercent / 100)) : 0.0;

    final rawNet = beforeRound + tcsAmount - tdsAmount;
    double roundOff = 0;
    double grandTotal = rawNet;
    if (firm.enableRoundOff) {
      final rounded = rawNet.roundToDouble();
      roundOff = _round2(rounded - rawNet);
      grandTotal = rounded;
    } else {
      grandTotal = _round2(rawNet);
    }

    String status = doc.status;
    if (doc.status != 'converted' && doc.status != 'cancelled') {
      if (doc.docType.affectsLedger || doc.docType == DocType.expense) {
        if (doc.paidAmount >= grandTotal - 0.01 && grandTotal > 0) {
          status = 'paid';
        } else if (doc.paidAmount > 0.01) {
          status = 'partial';
        } else {
          status = 'unpaid';
        }
      } else {
        status = 'open';
      }
    }

    return doc.copyWith(
      subtotal: _round2(subtotal),
      totalDiscount: totalDiscount,
      totalTaxable: totalTaxable,
      totalCgst: totalCgst,
      totalSgst: totalSgst,
      totalIgst: totalIgst,
      totalCess: totalCess,
      tcsAmount: tcsAmount,
      tdsAmount: tdsAmount,
      roundOff: roundOff,
      grandTotal: grandTotal,
      status: status,
    );
  }

  static String buildUpiLink({
    required FirmProfile firm,
    required double amount,
    required String refNumber,
  }) {
    if (firm.upiId.trim().isEmpty) return '';
    final pa = Uri.encodeComponent(firm.upiId.trim());
    final pn = Uri.encodeComponent(
      firm.upiPayeeName.trim().isNotEmpty ? firm.upiPayeeName.trim() : firm.name,
    );
    final tn = Uri.encodeComponent('Payment for $refNumber');
    final am = amount > 0 ? '&am=${amount.toStringAsFixed(2)}' : '';
    return 'upi://pay?pa=$pa&pn=$pn&tn=$tn$am&cu=INR';
  }

  static String generateIrnHash(BusinessDocument doc, FirmProfile firm) {
    final seed = '${firm.gstin}|${doc.docNumber}|${doc.date.toIso8601String()}|${doc.grandTotal}';
    final bytes = utf8.encode(seed);
    final rng = Random(bytes.fold<int>(0, (a, b) => a * 31 + b));
    const chars = '0123456789abcdef';
    return List.generate(64, (_) => chars[rng.nextInt(chars.length)]).join();
  }

  static String generateAckNumber(BusinessDocument doc) {
    final rng = Random(doc.docNumber.hashCode ^ doc.date.millisecondsSinceEpoch);
    return '1${List.generate(14, (_) => rng.nextInt(10)).join()}';
  }

  static String generateEWayBillNo(BusinessDocument doc) {
    final rng = Random(doc.id.hashCode ^ doc.grandTotal.toInt());
    return '3${List.generate(11, (_) => rng.nextInt(10)).join()}';
  }

  static Map<String, dynamic> buildEInvoiceJson(
      BusinessDocument doc, FirmProfile firm) {
    return {
      'Version': '1.1',
      'Irn': doc.irn.isNotEmpty ? doc.irn : generateIrnHash(doc, firm),
      'AckNo': doc.ackNo.isNotEmpty ? doc.ackNo : generateAckNumber(doc),
      'AckDt': (doc.ackDate ?? DateTime.now()).toIso8601String(),
      'TranDtls': {
        'TaxSch': 'GST',
        'SupTyp': doc.partyGstin.isNotEmpty ? 'B2B' : 'B2C',
        'RegRev': doc.reverseCharge ? 'Y' : 'N',
      },
      'DocDtls': {
        'Typ': doc.docType == DocType.creditNote ? 'CRN' : 'INV',
        'No': doc.docNumber,
        'Dt': AppFormatters.shortDate(doc.date),
      },
      'SellerDtls': {
        'Gstin': firm.gstin,
        'LglNm': firm.name,
        'Addr1': firm.address,
        'Loc': firm.state,
        'Pin': int.tryParse(firm.pincode) ?? 400001,
        'Stcd': firm.stateCode,
      },
      'BuyerDtls': {
        'Gstin': doc.partyGstin.isNotEmpty ? doc.partyGstin : 'URP',
        'LglNm': doc.partyName,
        'Pos': AppFormatters.stateCodeForName(doc.partyState),
        'Addr1': doc.partyAddress,
        'Stcd': AppFormatters.stateCodeForName(doc.partyState),
      },
      'ItemList': doc.items
          .asMap()
          .entries
          .map((e) => {
                'SlNo': '${e.key + 1}',
                'PrdDesc': e.value.name,
                'IsServc': e.value.isService ? 'Y' : 'N',
                'HsnCd': e.value.hsnSac,
                'Qty': e.value.qty,
                'Unit': e.value.unit,
                'UnitPrice': e.value.rate,
                'TotAmt': e.value.taxableAmount + e.value.discountAmount,
                'Discount': e.value.discountAmount,
                'AssAmt': e.value.taxableAmount,
                'GstRt': e.value.gstRate,
                'CgstAmt': e.value.cgst,
                'SgstAmt': e.value.sgst,
                'IgstAmt': e.value.igst,
                'CesAmt': e.value.cess,
                'TotItemVal': e.value.lineTotal,
              })
          .toList(),
      'ValDtls': {
        'AssVal': doc.totalTaxable,
        'CgstVal': doc.totalCgst,
        'SgstVal': doc.totalSgst,
        'IgstVal': doc.totalIgst,
        'CesVal': doc.totalCess,
        'RndOffAmt': doc.roundOff,
        'TotInvVal': doc.grandTotal,
      },
    };
  }

  static Map<String, dynamic> buildEWayBillJson(
      BusinessDocument doc, FirmProfile firm) {
    return {
      'supplyType': doc.docType.isSaleFamily ? 'O' : 'I',
      'subSupplyType': '1',
      'docType': 'INV',
      'docNo': doc.docNumber,
      'docDate': AppFormatters.shortDate(doc.date),
      'fromGstin': firm.gstin,
      'fromTrdName': firm.name,
      'fromAddr1': firm.address,
      'fromStateCode': int.tryParse(firm.stateCode) ?? 27,
      'toGstin': doc.partyGstin.isNotEmpty ? doc.partyGstin : 'URP',
      'toTrdName': doc.partyName,
      'toAddr1': doc.partyAddress,
      'toStateCode': int.tryParse(AppFormatters.stateCodeForName(doc.partyState)) ?? 27,
      'totalValue': doc.totalTaxable,
      'cgstValue': doc.totalCgst,
      'sgstValue': doc.totalSgst,
      'igstValue': doc.totalIgst,
      'cessValue': doc.totalCess,
      'totInvValue': doc.grandTotal,
      'transporterName': doc.transporterName,
      'transDocNo': doc.lrNumber,
      'vehicleNo': doc.vehicleNo,
      'ewayBillNo': doc.eWayBillNo,
      'itemList': doc.items
          .map((e) => {
                'productName': e.name,
                'hsnCode': int.tryParse(e.hsnSac) ?? 9983,
                'quantity': e.qty,
                'qtyUnit': e.unit,
                'taxableAmount': e.taxableAmount,
                'cgstRate': doc.isInterState ? 0 : e.gstRate / 2,
                'sgstRate': doc.isInterState ? 0 : e.gstRate / 2,
                'igstRate': doc.isInterState ? e.gstRate : 0,
              })
          .toList(),
    };
  }

  static Map<String, dynamic> buildGstr1Json({
    required FirmProfile firm,
    required List<BusinessDocument> salesDocs,
    required String filingPeriod,
  }) {
    final b2b = <Map<String, dynamic>>[];
    final b2cl = <Map<String, dynamic>>[];
    final b2cs = <Map<String, dynamic>>[];
    final cdnr = <Map<String, dynamic>>[];
    final hsnMap = <String, Map<String, dynamic>>{};

    for (final doc in salesDocs) {
      if (doc.status == 'cancelled') continue;
      if (doc.docType == DocType.creditNote) {
        cdnr.add({
          'ctin': doc.partyGstin.isNotEmpty ? doc.partyGstin : 'URP',
          'nt_num': doc.docNumber,
          'nt_dt': AppFormatters.shortDate(doc.date),
          'val': doc.grandTotal,
          'txval': doc.totalTaxable,
          'camt': doc.totalCgst,
          'samt': doc.totalSgst,
          'iamt': doc.totalIgst,
        });
      } else if (doc.docType == DocType.saleInvoice || doc.docType == DocType.posBill) {
        if (doc.partyGstin.trim().isNotEmpty) {
          b2b.add({
            'ctin': doc.partyGstin.trim(),
            'inum': doc.docNumber,
            'idt': AppFormatters.shortDate(doc.date),
            'val': doc.grandTotal,
            'pos': AppFormatters.stateCodeForName(doc.partyState),
            'txval': doc.totalTaxable,
            'camt': doc.totalCgst,
            'samt': doc.totalSgst,
            'iamt': doc.totalIgst,
          });
        } else if (doc.isInterState && doc.grandTotal > 250000) {
          b2cl.add({
            'inum': doc.docNumber,
            'idt': AppFormatters.shortDate(doc.date),
            'val': doc.grandTotal,
            'pos': AppFormatters.stateCodeForName(doc.partyState),
            'txval': doc.totalTaxable,
            'iamt': doc.totalIgst,
          });
        } else {
          b2cs.add({
            'inum': doc.docNumber,
            'idt': AppFormatters.shortDate(doc.date),
            'pos': AppFormatters.stateCodeForName(doc.partyState),
            'txval': doc.totalTaxable,
            'camt': doc.totalCgst,
            'samt': doc.totalSgst,
            'iamt': doc.totalIgst,
            'val': doc.grandTotal,
          });
        }
      }

      for (final line in doc.items) {
        final hsn = line.hsnSac.isEmpty ? 'N/A' : line.hsnSac;
        final existing = hsnMap.putIfAbsent(
          hsn,
          () => {
            'hsn_sc': hsn,
            'desc': line.name,
            'uqc': line.unit,
            'qty': 0.0,
            'val': 0.0,
            'txval': 0.0,
            'iamt': 0.0,
            'camt': 0.0,
            'samt': 0.0,
            'csamt': 0.0,
          },
        );
        existing['qty'] = (existing['qty'] as double) + line.qty;
        existing['val'] = _round2((existing['val'] as double) + line.lineTotal);
        existing['txval'] =
            _round2((existing['txval'] as double) + line.taxableAmount);
        existing['iamt'] = _round2((existing['iamt'] as double) + line.igst);
        existing['camt'] = _round2((existing['camt'] as double) + line.cgst);
        existing['samt'] = _round2((existing['samt'] as double) + line.sgst);
        existing['csamt'] = _round2((existing['csamt'] as double) + line.cess);
      }
    }

    return {
      'gstin': firm.gstin,
      'fp': filingPeriod,
      'b2b': b2b,
      'b2cl': b2cl,
      'b2cs': b2cs,
      'cdnr': cdnr,
      'hsn': {'data': hsnMap.values.toList()},
    };
  }

  static double _round2(double v) => (v * 100).roundToDouble() / 100;
}

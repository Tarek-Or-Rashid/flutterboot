import 'package:flutter/material.dart';
import 'package:tender_management/models/bid_model.dart';
import 'package:tender_management/models/tender.dart';
import 'package:tender_management/services/bid_service.dart';


class BidProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<Tender> _tenders = [];
  List<Tender> get tenders => _tenders;

  int? _selectedTenderId;
  int? get selectedTenderId => _selectedTenderId;

  List<Bid> _allBids = [];
  List<Bid> get allBids => _allBids;

  bool _isLoadingTenders = false;
  bool get isLoadingTenders => _isLoadingTenders;

  bool _isLoadingBids = false;
  bool get isLoadingBids => _isLoadingBids;

  List<Bid> get acceptedBids =>
      _allBids.where((bid) => bid.status == 'ACCEPTED').toList();
  List<Bid> get rejectedBids =>
      _allBids.where((bid) => bid.status == 'REJECTED').toList();

  Future<void> loadTenders() async {
    _isLoadingTenders = true;
    notifyListeners();
    try {
      _tenders = await _apiService.fetchTenders();
    } catch (_) {
      _tenders = [];
    }
    _isLoadingTenders = false;
    notifyListeners();
  }

  Future<void> selectTender(int? tenderId) async {
    _selectedTenderId = tenderId;
    _allBids = [];
    notifyListeners();

    if (tenderId != null) {
      await loadBids(tenderId);
    }
  }

  Future<void> loadBids(int tenderId) async {
    _isLoadingBids = true;
    notifyListeners();
    try {
      _allBids = await _apiService.fetchBids(tenderId);
    } catch (_) {
      _allBids = [];
    }
    _isLoadingBids = false;
    notifyListeners();
  }

  Future<bool> acceptBid(int bidId) async {
    if (_selectedTenderId == null) return false;

    final success = await _apiService.updateBidStatus(bidId, 'ACCEPTED');
    if (!success) return false;

    final otherBids = _allBids.where((b) => b.id != bidId && b.status != 'REJECTED');
    for (var bid in otherBids) {
      await _apiService.updateBidStatus(bid.id, 'REJECTED');
    }

    await loadBids(_selectedTenderId!);
    return true;
  }

  Future<bool> rejectBid(int bidId) async {
    if (_selectedTenderId == null) return false;

    final success = await _apiService.updateBidStatus(bidId, 'REJECTED');
    if (success) {
      await loadBids(_selectedTenderId!);
    }
    return success;
  }
}

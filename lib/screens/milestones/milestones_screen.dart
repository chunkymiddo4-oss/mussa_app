import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MilestonesScreen extends StatefulWidget {
  const MilestonesScreen({super.key});

  @override
  State<MilestonesScreen> createState() => _MilestonesScreenState();
}

class _MilestonesScreenState extends State<MilestonesScreen> {
  static const _primaryColor = Color(0xFFE8325A);
  List<Map<String, dynamic>> _events = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadEvents();
  }

  // ── KUVUTA DATA KUTOKA KWENYE SIMU ─────────────────────────────────────────
  Future<void> _loadEvents() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? eventsString = prefs.getString('saved_milestones');
      
      if (eventsString != null) {
        final List<dynamic> decodedList = jsonDecode(eventsString);
        setState(() {
          _events = decodedList.map((item) {
            return {
              'id': item['id'],
              'title': item['title'],
              'date': DateTime.parse(item['date']),
            };
          }).toList();
          _isLoading = false;
        });
      } else {
        setState(() => _isLoading = false);
      }
    } catch (e) {
      setState(() => _isLoading = false);
      debugPrint("Error ikisoma data: $e");
    }
  }

  // ── KUHIFADHI DATA KWENYE SIMU ─────────────────────────────────────────────
  Future<void> _saveEvents() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      final List<Map<String, dynamic>> targetList = _events.map((item) => {
        'id': item['id'],
        'title': item['title'],
        'date': (item['date'] as DateTime).toIso8601String(),
      }).toList();

      final String encodedData = jsonEncode(targetList);
      await prefs.setString('saved_milestones', encodedData);
    } catch (e) {
      debugPrint("Error ikihifadhi data: $e");
    }
  }

  String _calculateRemainingDays(DateTime targetDate) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(targetDate.year, targetDate.month, targetDate.day);
    
    final difference = target.difference(today).inDays;

    if (difference == 0) {
      return 'Ni leo! 🎉';
    } else if (difference == 1) {
      return 'Imebaki siku 1 kesho'; // Alama ya '=' ya ziada imeondolewa hapa
    } else if (difference < 0) {
      return 'Zimepita siku ${difference.abs()}';
    } else {
      return 'Zimebaki siku $difference';
    }
  }

  void _openEventCreationSheet() {
    final titleController = TextEditingController();
    DateTime? selectedDate;
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true, 
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return StatefulBuilder( 
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
                top: 20,
                left: 20,
                right: 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Weka Tukio Jipya',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.pop(context),
                      )
                    ],
                  ),
                  const SizedBox(height: 16),
                  
                  TextField(
                    controller: titleController,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: InputDecoration(
                      labelText: 'Jina la Kumbukumbu / Tukio',
                      labelStyle: const TextStyle(color: Colors.grey, fontSize: 14),
                      focusedBorder: OutlineInputBorder(
                        borderSide: const BorderSide(color: _primaryColor, width: 1.5),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  InkWell(
                    onTap: () async {
                      final pickedDate = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now(),
                        firstDate: DateTime(DateTime.now().year - 5),
                        lastDate: DateTime(DateTime.now().year + 10),
                        builder: (context, child) {
                          return Theme(
                            data: Theme.of(context).copyWith(
                              colorScheme: const ColorScheme.light(
                                primary: _primaryColor,
                                onPrimary: Colors.white,
                                onSurface: Colors.black87,
                              ),
                            ),
                            child: child!,
                          );
                        },
                      );
                      if (pickedDate != null) {
                        setModalState(() {
                          selectedDate = pickedDate;
                        });
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            selectedDate == null 
                                ? 'Chagua Tarehe' 
                                : DateFormat('dd MMMM, yyyy').format(selectedDate!),
                            style: TextStyle(
                              color: selectedDate == null ? Colors.grey.shade600 : Colors.black87,
                              fontSize: 14,
                            ),
                          ),
                          const Icon(Icons.calendar_today, color: _primaryColor, size: 20),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _primaryColor,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: 0,
                      ),
                      onPressed: () {
                        if (titleController.text.trim().isEmpty || selectedDate == null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Tafadhali jaza jina na tarehe!')),
                          );
                          return;
                        }

                        final eventTitle = titleController.text.trim();
                        final eventId = DateTime.now().millisecondsSinceEpoch;

                        setState(() {
                          _events.add({
                            'id': eventId,
                            'title': eventTitle,
                            'date': selectedDate,
                          });
                          _events.sort((a, b) => (a['date'] as DateTime).compareTo(b['date'] as DateTime));
                        });

                        _saveEvents();

                        Navigator.pop(context); 
                        
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Imehifadhiwa: $eventTitle')),
                        );
                      },
                      child: const Text(
                        'Hifadhi Kumbukumbu', 
                        style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF5F0),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Matukio na Kumbukumbu',
          style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold, fontSize: 18),
        ),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.black87),
      ),
      body: _isLoading 
          ? const Center(child: CircularProgressIndicator(color: _primaryColor))
          : _events.isEmpty 
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(color: _primaryColor.withOpacity(0.1), shape: BoxShape.circle),
                        child: const Icon(Icons.calendar_month_outlined, size: 64, color: _primaryColor),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Hakuna Matukio Bado',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
                      ),
                      const SizedBox(height: 6),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 40),
                        child: Text(
                          'Anza kuweka tarehe zako muhimu za maadhimisho na kumbukumbu hapa.',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 13, color: Colors.grey.shade500),
                        ),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _events.length,
                  itemBuilder: (context, index) {
                    final event = _events[index];
                    final formattedDate = DateFormat('dd MMMM, yyyy').format(event['date']);
                    final remainingStatus = _calculateRemainingDays(event['date'] as DateTime);
                    
                    return Card(
                      color: Colors.white,
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      elevation: 0.5, 
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                        leading: const CircleAvatar(
                          backgroundColor: Color(0xFFFDE8E0),
                          child: Icon(Icons.favorite, color: _primaryColor, size: 20),
                        ),
                        title: Text(
                          event['title'], 
                          style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black87),
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 4.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Tarehe: $formattedDate', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                              const SizedBox(height: 2),
                              Text(
                                remainingStatus, 
                                style: TextStyle(
                                  fontSize: 12, 
                                  fontWeight: FontWeight.w600, 
                                  color: remainingStatus.contains('leo') || remainingStatus.contains('siku 1') 
                                      ? _primaryColor 
                                      : Colors.blueGrey.shade700,
                                ),
                              ),
                            ],
                          ),
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 22),
                          onPressed: () {
                            setState(() {
                              _events.removeAt(index);
                            });
                            _saveEvents();
                          },
                        ),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: _primaryColor,
        onPressed: _openEventCreationSheet,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
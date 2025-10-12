// lib/presentation/screens/report_lost_item_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/logger.dart';
import '../../data/services/lost_items_api.dart';

class ReportLostItemScreen extends StatefulWidget {
  const ReportLostItemScreen({super.key});

  @override
  State<ReportLostItemScreen> createState() => _ReportLostItemScreenState();
}

class _ReportLostItemScreenState extends State<ReportLostItemScreen> {
  final _formKey = GlobalKey<FormState>();
  final LostItemsApi _lostItemsApi = LostItemsApi();
  
  // User data from SharedPreferences
  Map<String, dynamic> _userData = {};
  bool _isLoadingUserData = true;

  // Item details form controllers
  final TextEditingController _itemNameController = TextEditingController();
  final TextEditingController _brandModelController = TextEditingController();
  final TextEditingController _colorFeaturesController = TextEditingController();
  final TextEditingController _serialNumberController = TextEditingController();
  final TextEditingController _approximateValueController = TextEditingController();

  // Loss details form controllers
  final TextEditingController _dateTimeController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _circumstancesController = TextEditingController();
  final TextEditingController _lastSeenController = TextEditingController();

  // Additional information controllers
  final TextEditingController _identifiableMarksController = TextEditingController();
  final TextEditingController _witnessesController = TextEditingController();
  final TextEditingController _previousReportsController = TextEditingController();

  bool _declarationAccepted = false;
  List<String> _attachedPhotos = [];
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _loadUserData();
    // Set current date and time as default
    final now = DateTime.now();
    _selectedDate = now;
    _selectedTime = TimeOfDay.fromDateTime(now);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _updateDateTimeField();
  }

  Future<void> _loadUserData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      setState(() {
        _userData = {
          'fullName': prefs.getString('userName') ?? 'Unknown User',
          'contactNumber': prefs.getString('userPhone') ?? 'Not provided',
          'email': prefs.getString('userEmail') ?? 'Unknown',
          'studentId': prefs.getString('studentId') ?? 'Not provided',
          'address': prefs.getString('userAddress') ?? 'Not provided',
          'department': prefs.getString('userDepartment') ?? 'General',
        };
        _isLoadingUserData = false;
      });
      
      print('✅ Loaded user data: $_userData');
    } catch (e) {
      print('❌ Error loading user data: $e');
      setState(() {
        _isLoadingUserData = false;
      });
    }
  }

  void _updateDateTimeField() {
    if (_selectedDate != null && _selectedTime != null) {
      final dateTime = DateTime(
        _selectedDate!.year,
        _selectedDate!.month,
        _selectedDate!.day,
        _selectedTime!.hour,
        _selectedTime!.minute,
      );
      _dateTimeController.text = 
          '${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year} ${_selectedTime!.format(context)}';
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
        _updateDateTimeField();
      });
    }
  }

  Future<void> _selectTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? TimeOfDay.now(),
    );
    if (picked != null && picked != _selectedTime) {
      setState(() {
        _selectedTime = picked;
        _updateDateTimeField();
      });
    }
  }

  void _addPhoto() {
    AppLogger.i('Add photo tapped', tag: 'ReportLostItem');
    // TODO: Implement image picker
    setState(() {
      _attachedPhotos.add('photo_${_attachedPhotos.length + 1}');
    });
  }

  void _removePhoto(int index) {
    setState(() {
      _attachedPhotos.removeAt(index);
    });
  }

  void _submitReport() async {
    if (_formKey.currentState!.validate() && _declarationAccepted) {
      if (_isSubmitting) return; // Prevent multiple submissions
      
      setState(() {
        _isSubmitting = true;
      });

      try {
        AppLogger.i('Submitting lost item report...', tag: 'ReportLostItem');
        
        // Show loading indicator
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Submitting report...'),
            backgroundColor: Colors.blue,
            behavior: SnackBarBehavior.floating,
          ),
        );

        // Submit to backend API
        final result = await _lostItemsApi.reportLostItem(
          itemName: _itemNameController.text,
          colorFeatures: _colorFeaturesController.text,
          location: _locationController.text,
          circumstances: _circumstancesController.text,
          brandModel: _brandModelController.text.isEmpty ? null : _brandModelController.text,
          serialNumber: _serialNumberController.text.isEmpty ? null : _serialNumberController.text,
          approximateValue: _approximateValueController.text.isEmpty ? null : _approximateValueController.text,
          lastSeen: _lastSeenController.text.isEmpty ? null : _lastSeenController.text,
          identifiableMarks: _identifiableMarksController.text.isEmpty ? null : _identifiableMarksController.text,
          witnesses: _witnessesController.text.isEmpty ? null : _witnessesController.text,
          previousReports: _previousReportsController.text.isEmpty ? null : _previousReportsController.text,
          lossDateTime: _dateTimeController.text.isEmpty ? null : _dateTimeController.text,
          declarationAccepted: _declarationAccepted,
          attachedPhotos: _attachedPhotos,
        );

        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Report submitted successfully! ID: ${result['report_id']}'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            duration: const Duration(seconds: 5),
          ),
        );
        
        // Navigate back
        Navigator.pop(context);
        
      } catch (e) {
        // Show error message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to submit report: $e'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 5),
          ),
        );
        AppLogger.e('Error submitting report: $e', tag: 'ReportLostItem');
      } finally {
        setState(() {
          _isSubmitting = false;
        });
      }
    } else if (!_declarationAccepted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please accept the declaration to submit the report'),
          backgroundColor: Colors.orange,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  void dispose() {
    _itemNameController.dispose();
    _brandModelController.dispose();
    _colorFeaturesController.dispose();
    _serialNumberController.dispose();
    _approximateValueController.dispose();
    _dateTimeController.dispose();
    _locationController.dispose();
    _circumstancesController.dispose();
    _lastSeenController.dispose();
    _identifiableMarksController.dispose();
    _witnessesController.dispose();
    _previousReportsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          'Report Lost Item',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0.5,
        systemOverlayStyle: SystemUiOverlayStyle.dark,
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Section 1: Pre-filled User Information
              _buildSectionHeader(
                title: 'Your Information',
                subtitle: 'Pre-filled from your profile',
              ),
              _buildUserInfoCard(),
              const SizedBox(height: 24),

              // Section 2: Item Details
              _buildSectionHeader(
                title: 'Item Details',
                subtitle: 'Describe the item you lost',
              ),
              _buildItemDetailsForm(),
              const SizedBox(height: 24),

              // Section 3: Loss Details
              _buildSectionHeader(
                title: 'Loss Details',
                subtitle: 'When and where did you lose it?',
              ),
              _buildLossDetailsForm(),
              const SizedBox(height: 24),

              // Section 4: Additional Information
              _buildSectionHeader(
                title: 'Additional Information',
                subtitle: 'Optional details to help identify your item',
              ),
              _buildAdditionalInfoForm(),
              const SizedBox(height: 24),

              // Section 5: Declaration
              _buildSectionHeader(
                title: 'Declaration',
                subtitle: 'Final confirmation',
              ),
              _buildDeclarationSection(),
              const SizedBox(height: 32),

              // Submit Button
              SizedBox(
                width: double.infinity,
                height: 56,
                child: FilledButton(
                  onPressed: _isSubmitting ? null : _submitReport,
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF2563EB),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isSubmitting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation(Colors.white),
                          ),
                        )
                      : const Text(
                          'Submit Report',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader({required String title, required String subtitle}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: const TextStyle(
            fontSize: 14,
            color: Color(0xFF6B7280),
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildUserInfoCard() {
    if (_isLoadingUserData) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildInfoRow('Full Name', _userData['fullName']),
          _buildInfoRow('Contact Number', _userData['contactNumber']),
          _buildInfoRow('Email Address', _userData['email']),
          _buildInfoRow('Student ID', _userData['studentId']),
          _buildInfoRow('Department', _userData['department']),
          if (_userData['address'] != null && _userData['address'] != 'Not provided')
            _buildInfoRow('Address', _userData['address']!),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: Color(0xFF374151),
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: Color(0xFF6B7280),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildItemDetailsForm() {
    return Column(
      children: [
        _buildFormField(
          controller: _itemNameController,
          label: 'Item Name / Type *',
          hintText: 'e.g., Wallet, Phone, Keys, Backpack',
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter item name';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),
        _buildFormField(
          controller: _brandModelController,
          label: 'Brand / Model',
          hintText: 'e.g., Apple iPhone 14, Nike Backpack',
        ),
        const SizedBox(height: 16),
        _buildFormField(
          controller: _colorFeaturesController,
          label: 'Color / Size / Distinguishing Features *',
          hintText: 'e.g., Black leather wallet, Red backpack with blue stripes',
          maxLines: 2,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please describe the item appearance';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),
        _buildFormField(
          controller: _serialNumberController,
          label: 'Serial Number / Unique Identifier',
          hintText: 'If available',
        ),
        const SizedBox(height: 16),
        _buildFormField(
          controller: _approximateValueController,
          label: 'Approximate Value',
          hintText: 'e.g., ₹5,000',
          keyboardType: TextInputType.number,
        ),
      ],
    );
  }

  Widget _buildLossDetailsForm() {
    return Column(
      children: [
        // Date and Time Picker
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Date and Time of Loss *',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: Color(0xFF374151),
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _dateTimeController,
                    readOnly: true,
                    decoration: InputDecoration(
                      hintText: 'Select date and time',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: Color(0xFFD1D5DB)),
                      ),
                      suffixIcon: const Icon(Icons.calendar_today_rounded, size: 20),
                    ),
                    onTap: () => _selectDate(context),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please select date and time';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  width: 100,
                  child: FilledButton(
                    onPressed: () => _selectTime(context),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF2563EB),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: const Text(
                      'Set Time',
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 16),
        _buildFormField(
          controller: _locationController,
          label: 'Location of Loss *',
          hintText: 'e.g., Library 2nd Floor, Cafeteria, Parking Lot',
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter loss location';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),
        _buildFormField(
          controller: _circumstancesController,
          label: 'Circumstances of Loss *',
          hintText: 'e.g., Dropped, Misplaced, Left behind, Suspected theft',
          maxLines: 2,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please describe how you lost the item';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),
        _buildFormField(
          controller: _lastSeenController,
          label: 'Last Seen / Used',
          hintText: 'e.g., Used in morning class, Last seen at cafeteria',
          maxLines: 2,
        ),
      ],
    );
  }

  Widget _buildAdditionalInfoForm() {
    return Column(
      children: [
        // Photo Attachments
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Attach Photos (Optional)',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: Color(0xFF374151),
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                // Add Photo Button
                GestureDetector(
                  onTap: _addPhoto,
                  child: Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF3F4F6),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: Colors.grey,
                        width: 1,
                        style: BorderStyle.solid,
                      ),
                    ),
                    child: const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.add_photo_alternate_rounded, 
                            color: Color(0xFF6B7280), size: 24),
                        SizedBox(height: 4),
                        Text(
                          'Add',
                          style: TextStyle(
                            fontSize: 12,
                            color: Color(0xFF6B7280),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                // Attached Photos
                ..._attachedPhotos.asMap().entries.map((entry) {
                  final index = entry.key;
                  return Stack(
                    children: [
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: const Color(0xFFE5E7EB),
                          borderRadius: BorderRadius.circular(8),
                          image: const DecorationImage(
                            image: AssetImage('assets/placeholder.jpg'),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      Positioned(
                        top: 4,
                        right: 4,
                        child: GestureDetector(
                          onTap: () => _removePhoto(index),
                          child: Container(
                            width: 20,
                            height: 20,
                            decoration: const BoxDecoration(
                              color: Colors.red,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.close_rounded,
                              color: Colors.white,
                              size: 14,
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                }),
              ],
            ),
          ],
        ),
        const SizedBox(height: 16),
        _buildFormField(
          controller: _identifiableMarksController,
          label: 'Identifiable Marks',
          hintText: 'e.g., Scratches, stickers, engravings, custom modifications',
          maxLines: 2,
        ),
        const SizedBox(height: 16),
        _buildFormField(
          controller: _witnessesController,
          label: 'Witnesses (if any)',
          hintText: 'Names of people who saw the loss',
        ),
        const SizedBox(height: 16),
        _buildFormField(
          controller: _previousReportsController,
          label: 'Previous Reports',
          hintText: 'If reported to security or elsewhere before',
        ),
      ],
    );
  }

  Widget _buildDeclarationSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F9FF),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFBAE6FD)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Checkbox(
                value: _declarationAccepted,
                onChanged: (value) {
                  setState(() {
                    _declarationAccepted = value ?? false;
                  });
                },
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Declaration',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF0C4A6E),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'I hereby declare that the above information is true to the best of my knowledge and belief. I understand that providing false information may lead to appropriate action.',
                      style: TextStyle(
                        color: const Color(0xFF0C4A6E).withOpacity(0.8),
                        fontSize: 14,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Date: ${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}',
                      style: const TextStyle(
                        color: Color(0xFF0C4A6E),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFormField({
    required TextEditingController controller,
    required String label,
    required String hintText,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            color: Color(0xFF374151),
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          maxLines: maxLines,
          keyboardType: keyboardType,
          decoration: InputDecoration(
            hintText: hintText,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFD1D5DB)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFF2563EB)),
            ),
          ),
          validator: validator,
        ),
      ],
    );
  }
}
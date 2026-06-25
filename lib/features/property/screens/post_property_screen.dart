import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/constants/app_colors.dart';
import '../../../shared/models/models.dart';
import '../../../shared/providers/providers.dart';
import '../providers/property_provider.dart';

class PostPropertyScreen extends ConsumerStatefulWidget {
  const PostPropertyScreen({super.key});
  @override
  ConsumerState<PostPropertyScreen> createState() => _PostPropertyScreenState();
}

class _PostPropertyScreenState extends ConsumerState<PostPropertyScreen> {
  final _formKey = GlobalKey<FormState>();
  PropertyType _type = PropertyType.residentialRent;
  BhkType? _bhk;
  final _priceCtrl = TextEditingController();
  final _localityCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final List<String> _amenities = [];
  final List<XFile> _photos = [];
  bool _isSubmitting = false;

  static const _allAmenities = ['Parking', 'Lift', 'Water 24x7', 'Power Backup', 'Security', 'Garden', 'Gym', 'Furnished', 'Semi-furnished', 'AC', 'Geyser'];

  static const _agra_localities = [
    'Taj Ganj', 'Civil Lines', 'Shahganj', 'Kamla Nagar', 'Dayal Bagh',
    'Sikandra', 'Fatehabad Road', 'MG Road', 'Pratap Nagar', 'Bodla',
    'Kalindi Vihar', 'Sanjay Place', 'Vibhav Nagar', 'Belanganj',
    'Balkeshwar', 'Nunhai', 'Hari Parwat', 'Lohamandi',
  ];

  @override
  void dispose() {
    _priceCtrl.dispose(); _localityCtrl.dispose();
    _addressCtrl.dispose(); _descCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Post Your Property'), centerTitle: false),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // Free banner
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: AppColors.primaryLight, borderRadius: BorderRadius.circular(12)),
              child: Row(children: [
                const Icon(Icons.check_circle, color: AppColors.primary),
                const SizedBox(width: 10),
                Expanded(child: Text('Posting is 100% free. No dealer needed. Tenants contact you directly.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.primaryDark, fontWeight: FontWeight.w500))),
              ]),
            ),
            const SizedBox(height: 24),

            _sectionLabel('Property Type'),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8, runSpacing: 8,
              children: PropertyType.values.map((t) {
                final selected = _type == t;
                return ChoiceChip(
                  label: Text(_typeLabel(t)),
                  selected: selected,
                  onSelected: (_) => setState(() { _type = t; if (t != PropertyType.residentialRent && t != PropertyType.residentialSale) _bhk = null; }),
                  selectedColor: AppColors.primary,
                  labelStyle: TextStyle(color: selected ? Colors.white : AppColors.textPrimary, fontWeight: FontWeight.w500),
                );
              }).toList(),
            ),

            if (_type == PropertyType.residentialRent || _type == PropertyType.residentialSale) ...[
              const SizedBox(height: 20),
              _sectionLabel('BHK Type'),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8, runSpacing: 8,
                children: BhkType.values.map((b) {
                  final selected = _bhk == b;
                  return ChoiceChip(
                    label: Text(_bhkLabel(b)), selected: selected,
                    onSelected: (_) => setState(() => _bhk = b),
                    selectedColor: AppColors.primary,
                    labelStyle: TextStyle(color: selected ? Colors.white : AppColors.textPrimary),
                  );
                }).toList(),
              ),
            ],

            const SizedBox(height: 20),
            _sectionLabel(_type == PropertyType.residentialRent || _type == PropertyType.pgHostel ? 'Monthly Rent (₹)' : 'Price (₹)'),
            const SizedBox(height: 8),
            TextFormField(
              controller: _priceCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(prefixText: '₹ ', hintText: 'e.g. 8000'),
              validator: (v) => v == null || v.isEmpty ? 'Enter price' : null,
            ),

            const SizedBox(height: 20),
            _sectionLabel('Locality in Agra'),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(hintText: 'Select locality'),
              items: _agra_localities.map((l) => DropdownMenuItem(value: l, child: Text(l))).toList(),
              onChanged: (v) => _localityCtrl.text = v ?? '',
              validator: (v) => v == null ? 'Select a locality' : null,
            ),

            const SizedBox(height: 20),
            _sectionLabel('Full Address'),
            const SizedBox(height: 8),
            TextFormField(
              controller: _addressCtrl,
              maxLines: 2,
              decoration: const InputDecoration(hintText: 'Plot no, street, landmark...'),
              validator: (v) => v == null || v.isEmpty ? 'Enter address' : null,
            ),

            const SizedBox(height: 20),
            _sectionLabel('Description'),
            const SizedBox(height: 8),
            TextFormField(
              controller: _descCtrl,
              maxLines: 4,
              maxLength: 500,
              decoration: const InputDecoration(hintText: 'Describe the property — size, floor, nearby landmarks, any conditions...'),
              validator: (v) => v == null || v.length < 20 ? 'Write at least 20 characters' : null,
            ),

            const SizedBox(height: 16),
            _sectionLabel('Amenities (select all that apply)'),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8, runSpacing: 8,
              children: _allAmenities.map((a) {
                final selected = _amenities.contains(a);
                return FilterChip(
                  label: Text(a), selected: selected,
                  onSelected: (v) => setState(() => v ? _amenities.add(a) : _amenities.remove(a)),
                  selectedColor: AppColors.primaryLight,
                  checkmarkColor: AppColors.primary,
                );
              }).toList(),
            ),

            const SizedBox(height: 24),
            _sectionLabel('Photos (optional but recommended)'),
            const SizedBox(height: 10),
            GestureDetector(
              onTap: _pickPhotos,
              child: Container(
                height: 100,
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border, style: BorderStyle.solid),
                ),
                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  const Icon(Icons.add_photo_alternate_outlined, size: 32, color: AppColors.textHint),
                  const SizedBox(height: 6),
                  Text('Tap to add photos', style: Theme.of(context).textTheme.bodySmall),
                  Text('${_photos.length} selected', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.primary)),
                ]),
              ),
            ),

            const SizedBox(height: 32),
            // Phone ban warning
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: Color(0xFFFFF8E1), borderRadius: BorderRadius.circular(12), border: Border.all(color: Color(0xFFFFE082))),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Icon(Icons.warning_amber_rounded, color: Color(0xFFF57C00), size: 20),
                const SizedBox(width: 10),
                Expanded(child: Text('Fake or misleading listings result in your phone number being permanently banned from all app services.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Color(0xFF795548)))),
              ]),
            ),

            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _isSubmitting ? null : _submit,
              child: _isSubmitting
                  ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Text('Post Property — Free'),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Future<void> _pickPhotos() async {
    final picker = ImagePicker();
    final images = await picker.pickMultiImage(limit: 6);
    setState(() => _photos
      ..clear()
      ..addAll(images));
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSubmitting = true);

    final user = ref.read(currentUserProvider).valueOrNull;
    if (user == null) return;

    await ref.read(postPropertyProvider.notifier).post(
      ownerUid: user.uid,
      ownerPhone: user.phone,
      type: _type,
      bhk: _bhk,
      price: double.parse(_priceCtrl.text),
      locality: _localityCtrl.text,
      address: _addressCtrl.text,
      description: _descCtrl.text,
      amenities: _amenities,
    );

    setState(() => _isSubmitting = false);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Property posted! Tenants can now find you.'),
        backgroundColor: AppColors.success,
      ));
      Navigator.pop(context);
    }
  }

  Widget _sectionLabel(String text) =>
      Text(text, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600));

  String _typeLabel(PropertyType t) => switch (t) {
    PropertyType.residentialRent => 'Residential Rent', PropertyType.residentialSale => 'Residential Sale',
    PropertyType.commercial => 'Commercial', PropertyType.pgHostel => 'PG / Hostel',
  };
  String _bhkLabel(BhkType b) => switch (b) {
    BhkType.rk => 'RK', BhkType.bhk1 => '1 BHK', BhkType.bhk2 => '2 BHK',
    BhkType.bhk3 => '3 BHK', BhkType.bhk4plus => '4+ BHK',
  };
}

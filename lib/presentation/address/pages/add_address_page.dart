import 'package:ecommerce/domain/address/entity/address.dart';
import 'package:ecommerce/presentation/address/bloc/address_cubit.dart';
import 'package:ecommerce/presentation/address/bloc/address_state.dart';
import 'package:ecommerce/presentation/address/pages/map_picker_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class AddAddressPage extends StatefulWidget {
  const AddAddressPage({super.key});

  @override
  State<AddAddressPage> createState() => _AddAddressPageState();
}

class _AddAddressPageState extends State<AddAddressPage> {
  final _addressCon = TextEditingController();
  String _selectedLabel = 'Home';
  double _lat = 0.0;
  double _lng = 0.0;

  final _labels = ['Home', 'Work', 'Other'];

  @override
  void dispose() {
    _addressCon.dispose();
    super.dispose();
  }

  Future<void> _pickOnMap() async {
    final result = await Navigator.push<MapPickerResult>(
      context,
      MaterialPageRoute(
        builder: (_) => MapPickerPage(
          initialPosition: _lat != 0 ? LatLng(_lat, _lng) : null,
        ),
      ),
    );
    if (result != null) {
      setState(() {
        _addressCon.text = result.address;
        _lat = result.latLng.latitude;
        _lng = result.latLng.longitude;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AddressCubit, AddressState>(
      listener: (context, state) {
        if (state is AddressLoaded) {
          Navigator.of(context).pop();
        }
        if (state is AddressFailure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message), behavior: SnackBarBehavior.floating),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Add Address')),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Label', style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Row(
                children: _labels.map((label) {
                  final selected = _selectedLabel == label;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(label),
                      selected: selected,
                      onSelected: (_) => setState(() => _selectedLabel = label),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _addressCon,
                minLines: 2,
                maxLines: 4,
                decoration: InputDecoration(
                  labelText: 'Full Address',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _pickOnMap,
                icon: const Icon(Icons.map_outlined),
                label: const Text('Pick on Map'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 48),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const Spacer(),
              BlocBuilder<AddressCubit, AddressState>(
                builder: (context, state) {
                  final isSaving = state is AddressSaving;
                  return SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: isSaving
                          ? null
                          : () {
                              final address = _addressCon.text.trim();
                              if (address.isEmpty) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Please enter or pick an address'),
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                                return;
                              }
                              context.read<AddressCubit>().saveAddress(
                                    AddressEntity(
                                      id: '',
                                      label: _selectedLabel,
                                      fullAddress: address,
                                      lat: _lat,
                                      lng: _lng,
                                    ),
                                  );
                            },
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      child: isSaving
                          ? const SizedBox(
                              height: 20, width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                            )
                          : const Text('Save Address', style: TextStyle(fontSize: 16)),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

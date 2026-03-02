import 'package:ecommerce/domain/address/entity/address.dart';
import 'package:ecommerce/presentation/address/bloc/address_cubit.dart';
import 'package:ecommerce/presentation/address/bloc/address_state.dart';
import 'package:ecommerce/presentation/address/pages/add_address_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Pass [preSelected] to pre-select an address (checkout mode).
/// If this page returns a non-null [AddressEntity], the caller should use it.
class AddressListPage extends StatelessWidget {
  final AddressEntity? preSelected;
  const AddressListPage({this.preSelected, super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AddressCubit()..loadAddresses(preSelected: preSelected),
      child: _AddressListView(preSelected: preSelected),
    );
  }
}

class _AddressListView extends StatelessWidget {
  final AddressEntity? preSelected;
  const _AddressListView({this.preSelected});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Addresses'),
        actions: [
          BlocBuilder<AddressCubit, AddressState>(
            builder: (context, state) {
              if (state is AddressLoaded && state.selected != null) {
                return TextButton(
                  onPressed: () => Navigator.of(context).pop(state.selected),
                  child: const Text('Select', style: TextStyle(color: Colors.white)),
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
      body: BlocBuilder<AddressCubit, AddressState>(
        builder: (context, state) {
          if (state is AddressLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is AddressLoaded) {
            if (state.addresses.isEmpty) {
              return _emptyState(context);
            }
            return _addressList(context, state);
          }
          if (state is AddressFailure) {
            return Center(child: Text(state.message));
          }
          return const SizedBox.shrink();
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openAddAddress(context),
        icon: const Icon(Icons.add),
        label: const Text('Add Address'),
      ),
    );
  }

  Widget _emptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.location_off_outlined, size: 64, color: Colors.grey),
          const SizedBox(height: 16),
          const Text('No saved addresses', style: TextStyle(fontSize: 16, color: Colors.grey)),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () => _openAddAddress(context),
            icon: const Icon(Icons.add),
            label: const Text('Add Address'),
          ),
        ],
      ),
    );
  }

  Widget _addressList(BuildContext context, AddressLoaded state) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      itemCount: state.addresses.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final address = state.addresses[index];
        final isSelected = state.selected?.id == address.id;
        return Dismissible(
          key: Key(address.id),
          direction: DismissDirection.endToStart,
          background: Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 16),
            decoration: BoxDecoration(
              color: Colors.red,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.delete_outline, color: Colors.white),
          ),
          confirmDismiss: (_) async {
            return await showDialog<bool>(
              context: context,
              builder: (_) => AlertDialog(
                title: const Text('Delete Address'),
                content: const Text('Are you sure you want to delete this address?'),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
                  TextButton(
                    onPressed: () => Navigator.pop(context, true),
                    child: const Text('Delete', style: TextStyle(color: Colors.red)),
                  ),
                ],
              ),
            );
          },
          onDismissed: (_) => context.read<AddressCubit>().deleteAddress(address.id),
          child: InkWell(
            onTap: () => context.read<AddressCubit>().selectAddress(address),
            borderRadius: BorderRadius.circular(8),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                border: Border.all(
                  color: isSelected ? Theme.of(context).primaryColor : Colors.grey.shade300,
                  width: isSelected ? 2 : 1,
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(
                    address.label == 'Home'
                        ? Icons.home_outlined
                        : address.label == 'Work'
                            ? Icons.work_outline
                            : Icons.location_on_outlined,
                    color: isSelected ? Theme.of(context).primaryColor : Colors.grey,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          address.label,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: isSelected ? Theme.of(context).primaryColor : null,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          address.fullAddress,
                          style: const TextStyle(fontSize: 13, color: Colors.grey),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  Radio<String>(
                    value: address.id,
                    groupValue: state.selected?.id,
                    onChanged: (_) => context.read<AddressCubit>().selectAddress(address),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _openAddAddress(BuildContext context) async {
    final cubit = context.read<AddressCubit>();
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(value: cubit, child: const AddAddressPage()),
      ),
    );
  }
}

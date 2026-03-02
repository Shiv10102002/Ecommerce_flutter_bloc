import 'package:ecommerce/domain/address/entity/address.dart';
import 'package:ecommerce/domain/address/usecases/delete_address.dart';
import 'package:ecommerce/domain/address/usecases/get_addresses.dart';
import 'package:ecommerce/domain/address/usecases/save_address.dart';
import 'package:ecommerce/service_locator.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'address_state.dart';

class AddressCubit extends Cubit<AddressState> {
  AddressCubit() : super(AddressLoading());

  List<AddressEntity> _addresses = [];
  AddressEntity? _selected;

  Future<void> loadAddresses({AddressEntity? preSelected}) async {
    emit(AddressLoading());
    final result = await sl<GetAddressesUseCase>().call();
    result.fold(
      (error) => emit(AddressFailure(error)),
      (addresses) {
        _addresses = List<AddressEntity>.from(addresses);
        _selected = preSelected ??
            (_addresses.isNotEmpty ? _addresses.first : null);
        emit(AddressLoaded(addresses: _addresses, selected: _selected));
      },
    );
  }

  void selectAddress(AddressEntity address) {
    _selected = address;
    emit(AddressLoaded(addresses: _addresses, selected: _selected));
  }

  Future<void> saveAddress(AddressEntity address) async {
    emit(AddressSaving());
    final result = await sl<SaveAddressUseCase>().call(params: address);
    result.fold(
      (error) => emit(AddressFailure(error)),
      (saved) {
        final updated = List<AddressEntity>.from(_addresses);
        final idx = updated.indexWhere((a) => a.id == (saved as AddressEntity).id);
        if (idx >= 0) {
          updated[idx] = saved;
        } else {
          updated.add(saved);
        }
        _addresses = updated;
        _selected ??= saved;
        emit(AddressLoaded(addresses: _addresses, selected: _selected));
      },
    );
  }

  Future<void> deleteAddress(String id) async {
    final result = await sl<DeleteAddressUseCase>().call(params: id);
    result.fold(
      (error) => emit(AddressFailure(error)),
      (_) {
        _addresses = _addresses.where((a) => a.id != id).toList();
        if (_selected?.id == id) {
          _selected = _addresses.isNotEmpty ? _addresses.first : null;
        }
        emit(AddressLoaded(addresses: _addresses, selected: _selected));
      },
    );
  }
}

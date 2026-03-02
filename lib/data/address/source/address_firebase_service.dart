import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import 'package:ecommerce/data/address/models/address_model.dart';
import 'package:ecommerce/domain/address/entity/address.dart';
import 'package:firebase_auth/firebase_auth.dart';

abstract class AddressFirebaseService {
  Future<Either> getAddresses();
  Future<Either> saveAddress(AddressEntity address);
  Future<Either> deleteAddress(String id);
}

class AddressFirebaseServiceImpl extends AddressFirebaseService {
  final _firestore = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  CollectionReference get _addressCollection {
    final uid = _auth.currentUser!.uid;
    return _firestore.collection('Users').doc(uid).collection('Addresses');
  }

  @override
  Future<Either> getAddresses() async {
    try {
      final snapshot = await _addressCollection.get();
      final addresses = snapshot.docs
          .map((doc) => AddressModel.fromMap(doc.data() as Map<String, dynamic>).toEntity())
          .toList();
      return Right(addresses);
    } catch (e) {
      return Left(e.toString());
    }
  }

  @override
  Future<Either> saveAddress(AddressEntity address) async {
    try {
      final docRef = address.id.isEmpty
          ? _addressCollection.doc()
          : _addressCollection.doc(address.id);
      final id = docRef.id;
      final model = AddressModel.fromEntity(
        AddressEntity(
          id: id,
          label: address.label,
          fullAddress: address.fullAddress,
          lat: address.lat,
          lng: address.lng,
        ),
      );
      await docRef.set(model.toMap());
      return Right(model.toEntity());
    } catch (e) {
      return Left(e.toString());
    }
  }

  @override
  Future<Either> deleteAddress(String id) async {
    try {
      await _addressCollection.doc(id).delete();
      return const Right(null);
    } catch (e) {
      return Left(e.toString());
    }
  }
}

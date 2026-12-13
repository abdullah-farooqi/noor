import 'dart:ffi';

import 'package:drift/native.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:noor/core/database/app_database.dart';
import 'package:noor/features/auth/data/datasources/firebase_auth_datasource.dart';
import 'package:noor/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:sqlite3/open.dart';

class _Datasource extends Mock implements FirebaseAuthDatasource {}

class _Credential extends Mock implements UserCredential {}

class _User extends Mock implements User {}

void main() {
  setUpAll(() {
    open.overrideFor(OperatingSystem.linux, () {
      return DynamicLibrary.open('/lib/x86_64-linux-gnu/libsqlite3.so.0');
    });
  });

  late AppDatabase db;
  late _Datasource datasource;
  late AuthRepositoryImpl auth;

  setUp(() {
    db = AppDatabase.executor(NativeDatabase.memory());
    datasource = _Datasource();
    auth = AuthRepositoryImpl(datasource, db);
    when(() => datasource.signOut()).thenAnswer((_) async {});
  });

  tearDown(() => db.close());

  Future<void> signIn(String uid) async {
    final user = _User();
    when(() => user.uid).thenReturn(uid);
    final credential = _Credential();
    when(() => credential.user).thenReturn(user);
    when(
      () => datasource.signInWithEmail(any(), any()),
    ).thenAnswer((_) async => credential);
    expect((await auth.signInWithEmail('a@b.co', 'password1')).isRight(), true);
  }

  Future<void> logPrayer() => db
      .into(db.prayers)
      .insert(
        PrayersCompanion.insert(
          prayerName: 'FAJR',
          date: 1,
          status: 'PRAYED_ON_TIME',
          method: 'MANUAL',
        ),
      );

  Future<int> prayerCount() async => (await db.select(db.prayers).get()).length;

  test('the same account keeps its history', () async {
    await signIn('a');
    await logPrayer();
    await auth.signOut();
    await signIn('a');

    expect(await prayerCount(), 1);
  });

  test('a different account does not see it, even via guest mode', () async {
    await signIn('a');
    await logPrayer();
    await auth.signOut();
    await auth.continueAsGuest();
    await signIn('b');

    expect(await prayerCount(), 0);
  });

  test('a first-time guest keeps history when creating an account', () async {
    await auth.continueAsGuest();
    await logPrayer();
    await signIn('a');

    expect(await prayerCount(), 1);
  });
}

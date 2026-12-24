import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:jazireh_fandoghi/core/account/parent_account_api.dart';

String key(String role, {String issuer = 'fandoqi-parent-auth'}) => 'header.${base64Url.encode(utf8.encode(jsonEncode({'role': role, 'iss': issuer}))).replaceAll('=', '')}.signature';

Map<String, dynamic> session({bool confirmed = true}) => {
  'access_token': 'access-test',
  'refresh_token': 'refresh-test',
  'user': {
    'id': 'parent-id',
    'email': 'parent@example.test',
    'email_confirmed_at': confirmed ? '2026-01-01T00:00:00Z' : null,
  },
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('never accepts a service-role key or malformed key', () {
    expect(ParentAccountApi.validPublicKey(key('anon')), isTrue);
    expect(ParentAccountApi.validPublicKey(key('service_role')), isFalse);
    expect(ParentAccountApi.validPublicKey(key('anon', issuer:'nichmarket')), isFalse);
    expect(ParentAccountApi.validPublicKey(''), isFalse);
  });

  test('signup sends only parent credentials and the dedicated web callback', () async {
    final api = ParentAccountApi(anonKey: key('anon'),
      client: MockClient((r) async {
        expect(r.url.host, 'parsa-apps.ir');
        expect(r.url.path, '/fandoqi-api/auth/v1/signup');
        expect(r.url.queryParameters['redirect_to'], 'https://parsa-apps.ir/fandoqi-account/');
        expect(jsonDecode(r.body), {'email':'parent@example.test','password':'Strong-Password!'});
        return http.Response('{"id":"parent-id"}', 200);
      }));
    await api.signup('parent@example.test', 'Strong-Password!');
    expect(api.session, isNull);
    api.close();
  });

  test('rejects signup when server wrongly issues a session before confirmation', () async {
    final api = ParentAccountApi(anonKey:key('anon'),
      client: MockClient((_) async => http.Response(jsonEncode(session()),200)));
    await expectLater(api.signup('parent@example.test','Strong-Password!'), throwsA(isA<ParentAccountError>()));
    expect(api.session, isNull);
    api.close();
  });

  test('login requires a verified parent and supports logout', () async {
    final requests = <String>[];
    final api = ParentAccountApi(anonKey: key('anon'), client: MockClient((r) async {
      requests.add(r.url.path);
      if (r.url.path.endsWith('/token')) return http.Response(jsonEncode(session()), 200);
      expect(r.headers['authorization'], 'Bearer access-test');
      return http.Response('', 204);
    }));
    await api.signIn('parent@example.test', 'Strong-Password!');
    expect(api.session?.email, 'parent@example.test');
    await api.logout();
    expect(api.session, isNull);
    expect(requests, ['/fandoqi-api/auth/v1/token','/fandoqi-api/auth/v1/logout']);
    api.close();
  });

  test('unconfirmed email does not produce a session', () async {
    final api=ParentAccountApi(anonKey:key('anon'),
      client:MockClient((_) async => http.Response(jsonEncode(session(confirmed:false)),200)));
    await expectLater(api.signIn('parent@example.test','Strong-Password!'), throwsA(isA<ParentAccountError>()));
    expect(api.session,isNull);
    api.close();
  });

  test('recovery sends an email-only request and does not sign in', () async {
    final api=ParentAccountApi(anonKey:key('anon'),client:MockClient((r) async {
      expect(r.url.path, '/fandoqi-api/auth/v1/recover');
      expect(jsonDecode(r.body), {'email':'parent@example.test'});
      return http.Response('{}',200);
    }));
    await api.recover('parent@example.test');
    expect(api.session,isNull);
    api.close();
  });

  test('only ciphertext and the active account id are uploaded', () async {
    final api=ParentAccountApi(anonKey:key('anon'),client: MockClient((r) async {
      if(r.url.path.endsWith('/token')) return http.Response(jsonEncode(session()),200);
      expect(r.url.path, '/fandoqi-api/rest/v1/parent_backups');
      expect(jsonDecode(r.body), {'user_id':'parent-id','encrypted':{'v':1,'ciphertext':'encrypted-only'}});
      return http.Response('',204);
    }));
    await api.signIn('parent@example.test','Strong-Password!');
    await api.writeBackup({'v': 1, 'ciphertext':'encrypted-only'});
    api.close();
  });

  test('account deletion rechecks password and targets the authenticated RPC only', () async {
    final paths=<String>[];
    final api=ParentAccountApi(anonKey:key('anon'), client:MockClient((r) async {
      paths.add(r.url.path);
      if(r.url.path.endsWith('/token')) return http.Response(jsonEncode(session()),200);
      expect(r.headers['authorization'], 'Bearer access-test');
      expect(jsonDecode(r.body), isEmpty);
      return http.Response('',204);
    }));
    await api.signIn('parent@example.test','Strong-Password!');
    await api.deleteAccount('Strong-Password!');
    expect(paths,['/fandoqi-api/auth/v1/token','/fandoqi-api/auth/v1/token','/fandoqi-api/rest/v1/rpc/delete_parent_account']);
    expect(api.session,isNull);
    api.close();
  });
}

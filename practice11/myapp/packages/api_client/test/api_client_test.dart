import 'package:api_client/api_client.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';

void main() {
  test('создаёт клиент с базовым адресом', () {
    final client = ApiClient(baseUrl: 'https://jsonplaceholder.typicode.com');
    expect(client, isA<ApiClient>());
    client.close();
  });

  test('считает стабильный хэш тела запроса', () {
    final client = ApiClient(baseUrl: 'https://jsonplaceholder.typicode.com');
    expect(
      client.digestPayload('abc'),
      'ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad',
    );
    client.close();
  });

  test('разбирает успешный JSON-ответ', () async {
    final client = ApiClient(
      baseUrl: 'https://jsonplaceholder.typicode.com',
      client: MockClient((request) async {
        expect(request.url.path, '/posts/1');
        return http.Response('{"id":1,"title":"Test"}', 200);
      }),
    );

    expect(await client.getJson('/posts/1'), <String, dynamic>{
      'id': 1,
      'title': 'Test',
    });
    client.close();
  });
}

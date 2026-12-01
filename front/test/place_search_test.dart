import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:uri_move_app/services/place_search.dart';

void main() {
  test('atalho do câmpus aparece ao digitar "uri santo" sem acento', () {
    final matches = PlaceSearch.matchCampuses('uri santo angelo');
    expect(matches.single.label, startsWith('URI Santo Ângelo'));
    expect(PlaceSearch.matchCampuses('campus'), hasLength(6));
    expect(PlaceSearch.matchCampuses('rua tiradentes'), isEmpty);
  });

  test('Photon: monta rótulo legível e descarta fora do Brasil', () {
    final places = PlaceSearch.parsePhoton({
      'features': [
        {
          'geometry': {'coordinates': [-54.26187, -28.31264]},
          'properties': {
            'countrycode': 'BR',
            'name': 'Rua Antunes Ribas',
            'street': 'Rua Antunes Ribas',
            'housenumber': '1200',
            'district': 'Centro',
            'city': 'Santo Ângelo',
          },
        },
        {
          'geometry': {'coordinates': [-57.5, -25.3]},
          'properties': {'countrycode': 'PY', 'name': 'Asunción'},
        },
      ],
    });

    expect(places.single.label, 'Rua Antunes Ribas, 1200 - Centro - Santo Ângelo');
    expect(places.single.latitude, -28.31264);
  });

  test('Nominatim (reserva): rótulo curto com nome, rua e cidade', () {
    final places = PlaceSearch.parseNominatim([
      {
        'lat': '-28.27718',
        'lon': '-54.27096',
        'name': 'URI',
        'display_name': 'URI, Rua Universidade das Missões, Santo Ângelo, RS, Brasil',
        'address': {
          'road': 'Rua Universidade das Missões',
          'city': 'Santo Ângelo',
        },
      },
    ]);

    expect(places.single.label, 'URI - Rua Universidade das Missões - Santo Ângelo');
    expect(places.single.longitude, -54.27096);
  });

  test('remove o número da casa para buscar só a rua', () {
    expect(PlaceSearch.stripHouseNumber('Rua Carlos Vieceli 110'), 'Rua Carlos Vieceli');
    expect(PlaceSearch.stripHouseNumber('Rua Carlos Vieceli, 110'), 'Rua Carlos Vieceli');
    expect(PlaceSearch.stripHouseNumber('Rua Carlos Vieceli'), 'Rua Carlos Vieceli');
  });

  test('sem resultado com número: repete a busca só com a rua', () async {
    final queries = <String>[];
    final client = MockClient((request) async {
      final q = request.url.queryParameters['q']!;
      queries.add('${request.url.host} $q');
      if (request.url.host == 'photon.komoot.io' && q == 'Rua Carlos Vieceli') {
        return http.Response(
          '{"features":[{"geometry":{"coordinates":[-54.26,-28.30]},'
          '"properties":{"countrycode":"BR","name":"Rua Carlos Vieceli",'
          '"street":"Rua Carlos Vieceli","city":"Santo Ângelo"}}]}',
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }
      if (request.url.host == 'photon.komoot.io') {
        return http.Response('{"features":[]}', 200);
      }
      return http.Response('[]', 200);
    });

    final places = await PlaceSearch(client: client).search('Rua Carlos Vieceli 110');

    expect(places.single.label, startsWith('Rua Carlos Vieceli'));
    expect(queries, [
      'photon.komoot.io Rua Carlos Vieceli 110',
      'nominatim.openstreetmap.org Rua Carlos Vieceli 110',
      'photon.komoot.io Rua Carlos Vieceli',
    ]);
  });
}

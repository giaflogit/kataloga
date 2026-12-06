// Copyright (C) 2026 Gianmarco Florio
// SPDX-License-Identifier: GPL-3.0-or-later
//
// This file is part of Katáloga.
//
// Katáloga is free software: you can redistribute it and/or modify it under
// the terms of the GNU General Public License as published by the Free Software
// Foundation, either version 3 of the License, or (at your option) any later
// version.
//
// Katáloga is distributed in the hope that it will be useful, but WITHOUT ANY
// WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS FOR
// A PARTICULAR PURPOSE. See the GNU General Public License for more details.
//
// You should have received a copy of the GNU General Public License along with
// Katáloga. If not, see <https://www.gnu.org/licenses/>.

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// Come MockClient, ma una richiesta al proxy arriva a [handler] con la
/// ricerca nell'indirizzo, come una GET: l'app la manda nel corpo di una POST
/// (vedi BookLookup._send), e così le prove leggono i parametri sempre allo
/// stesso modo. Controlla anche che una POST non abbia niente nell'indirizzo.
MockClient catalogMock(MockClientHandler handler) => MockClient((request) async {
      if (request.method != 'POST') return handler(request);
      // Non expect: nelle prove con i widget sarebbe chiamato fuori tempo.
      if (request.url.hasQuery) throw StateError('la ricerca non deve stare nell\'indirizzo');
      final asGet = http.Request('GET', request.url.replace(queryParameters: request.bodyFields))
        ..headers.addAll(request.headers);
      return handler(asGet);
    });

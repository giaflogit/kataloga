#!/bin/sh
# Copyright (C) 2026 Gianmarco Florio
# SPDX-License-Identifier: GPL-3.0-or-later
#
# This file is part of Katáloga.
#
# Katáloga is free software: you can redistribute it and/or modify it under
# the terms of the GNU General Public License as published by the Free Software
# Foundation, either version 3 of the License, or (at your option) any later
# version.
#
# Katáloga is distributed in the hope that it will be useful, but WITHOUT ANY
# WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS FOR
# A PARTICULAR PURPOSE. See the GNU General Public License for more details.
#
# You should have received a copy of the GNU General Public License along with
# Katáloga. If not, see <https://www.gnu.org/licenses/>.

# Il numero di versione di Katáloga, lo stesso per il sito e per l'app Android:
# 1.1.0 per la prima versione, poi l'ultimo numero cresce di uno a ogni
# modifica del codice (1.1.1, 1.1.2...).
#
# Il numero 1.1.5 è già stato dato a un'app di prova che non è mai arrivata
# sul sito: non si usa più, per non confondere due versioni diverse con lo
# stesso numero. Dopo la 1.1.4 si passa direttamente alla 1.1.6.
n=$(( $(git rev-list --count HEAD) - 1 ))
if [ "$n" -ge 5 ]; then
  n=$(( n + 1 ))
fi
echo "1.1.$n"

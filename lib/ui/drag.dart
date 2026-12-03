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

import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Riconosce l'inizio di un trascinamento in due modi: col mouse parte
/// subito, appena ci si muove; col dito (o la penna) dopo averlo tenuto
/// premuto un attimo, così un semplice scorrimento muove ancora la pagina.
class HybridDragRecognizer extends MultiDragGestureRecognizer {
  HybridDragRecognizer({super.debugOwner});

  @override
  MultiDragPointerState createNewPointerState(PointerDownEvent event) => event.kind == PointerDeviceKind.mouse
      ? _ImmediateState(event.position, event.kind, gestureSettings)
      : _DelayedState(event.position, kLongPressTimeout, event.kind, gestureSettings);

  @override
  String get debugDescription => 'trascinamento';
}

/// Col mouse: il trascinamento parte appena il puntatore si sposta.
class _ImmediateState extends MultiDragPointerState {
  _ImmediateState(super.initialPosition, super.kind, super.gestureSettings);

  @override
  void checkForResolutionAfterMove() {
    if (pendingDelta!.distance > computeHitSlop(kind, gestureSettings)) {
      resolve(GestureDisposition.accepted);
    }
  }

  @override
  void accepted(GestureMultiDragStartCallback starter) => starter(initialPosition);
}

/// Col dito: il trascinamento parte se il dito resta fermo per [delay];
/// se invece si muove prima, è uno scorrimento e il trascinamento non parte.
class _DelayedState extends MultiDragPointerState {
  _DelayedState(super.initialPosition, Duration delay, super.kind, super.gestureSettings) {
    _timer = Timer(delay, _delayPassed);
  }

  Timer? _timer;
  GestureMultiDragStartCallback? _starter;

  void _delayPassed() {
    _timer = null;
    // Un piccolo colpo sotto il dito: il libro è "preso".
    HapticFeedback.selectionClick();
    if (_starter != null) {
      _starter!(initialPosition);
      _starter = null;
    } else {
      resolve(GestureDisposition.accepted);
    }
  }

  @override
  void accepted(GestureMultiDragStartCallback starter) {
    if (_timer == null) {
      starter(initialPosition);
    } else {
      _starter = starter;
    }
  }

  @override
  void checkForResolutionAfterMove() {
    if (_timer == null) return;
    if (pendingDelta!.distance > computeHitSlop(kind, gestureSettings)) {
      resolve(GestureDisposition.rejected);
      _timer?.cancel();
      _timer = null;
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _timer = null;
    super.dispose();
  }
}

/// I tocchi già presi da una maniglia: l'elemento che la contiene non deve
/// far partire un secondo trascinamento con lo stesso dito.
final _claimed = <int>{};

/// Rende trascinabile un elemento di una lista riordinabile: col mouse lo
/// si prende e lo si sposta, col dito lo si tiene premuto un attimo.
/// Con [handle] il trascinamento parte subito anche col dito: serve per la
/// maniglia (i puntini) accanto a ogni riga.
class ReorderGrip extends ReorderableDragStartListener {
  const ReorderGrip({super.key, required super.child, required super.index, super.enabled, this.handle = false});

  final bool handle;

  @override
  MultiDragGestureRecognizer createRecognizer() =>
      handle ? ImmediateMultiDragGestureRecognizer(debugOwner: this) : HybridDragRecognizer(debugOwner: this);

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: enabled
          ? (event) {
              if (handle) {
                _claimed.add(event.pointer);
              } else if (_claimed.remove(event.pointer)) {
                return;
              }
              final list = SliverReorderableList.maybeOf(context);
              list?.startItemDragReorder(
                index: index,
                event: event,
                recognizer: createRecognizer()..gestureSettings = MediaQuery.maybeGestureSettingsOf(context),
              );
            }
          : null,
      // Se la maniglia è l'ultima a ricevere il tocco, il segno va tolto.
      onPointerUp: handle ? (event) => _claimed.remove(event.pointer) : null,
      onPointerCancel: handle ? (event) => _claimed.remove(event.pointer) : null,
      child: child,
    );
  }
}

/// Un oggetto che si trascina come i libri sul ripiano: col mouse subito,
/// col dito dopo averlo tenuto premuto un attimo (vedi [HybridDragRecognizer]).
///
/// Chi lo riceve trova in [DragTargetDetails.offset] il punto esatto sotto
/// il dito o il mouse: il disegno che lo segue va spostato da [feedback]
/// stesso, se non deve stare in basso a destra del puntatore.
class HybridDraggable<T extends Object> extends Draggable<T> {
  const HybridDraggable({
    super.key,
    required super.child,
    required super.feedback,
    super.data,
    super.childWhenDragging,
    super.onDragStarted,
    super.onDragEnd,
  }) : super(dragAnchorStrategy: pointerDragAnchorStrategy);

  @override
  MultiDragGestureRecognizer createRecognizer(GestureMultiDragStartCallback onStart) =>
      HybridDragRecognizer(debugOwner: this)..onStart = onStart;
}

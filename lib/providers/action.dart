import 'dart:async';
import 'dart:ffi' show Abi;
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:longyunvpn/common/common.dart';
import 'package:longyunvpn/core/core.dart';
import 'package:longyunvpn/database/database.dart';
import 'package:longyunvpn/enum/enum.dart';
import 'package:longyunvpn/models/models.dart';
import 'package:longyunvpn/plugins/app.dart';
import 'package:longyunvpn/plugins/service.dart';
import 'package:longyunvpn/providers/providers.dart';
import 'package:longyunvpn/state.dart';
import 'package:longyunvpn/views/proxies/common.dart';
import 'package:longyunvpn/views/update_progress.dart';
import 'package:longyunvpn/widgets/dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hotkey_manager/hotkey_manager.dart';
import 'package:path/path.dart' as p;
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:url_launcher/url_launcher.dart';

// The business-logic notifiers are split by concern into part files under
// actions/ (they share this library's imports). Generated providers for all of
// them land in the single generated/action.g.dart below.
part 'generated/action.g.dart';
part 'actions/common_action.dart';
part 'actions/setup_action.dart';
part 'actions/backup_action.dart';
part 'actions/core_action.dart';
part 'actions/system_action.dart';
part 'actions/store_action.dart';
part 'actions/theme_action.dart';
part 'actions/proxies_action.dart';
part 'actions/profiles_action.dart';

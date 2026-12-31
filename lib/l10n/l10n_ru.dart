// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'l10n.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get androidVpnTitle => 'VPN и конфиденциальность';

  @override
  String get androidTunnelNotice =>
      'LongyunVPN использует VpnService в Android, чтобы передавать трафик выбранных приложений и адреса назначения по зашифрованному туннелю на выбранный VPN-сервер. Исключённые приложения и прямые подключения используют обычную сеть.\n\nМы временно используем ваш IP-адрес, чтобы ограничивать число устройств и предотвращать злоупотребления. В лимите трафика учитываются отправленные и полученные данные.\n\nЧтобы показать регион подключения, при проверке IP мы передаём сервису ipwho.is IP-адрес вашей сети или VPN. Отключиться можно в любой момент.';

  @override
  String get declineVpn => 'Отклонить';

  @override
  String get allowVpn => 'Разрешить VPN';

  @override
  String get appListNotice =>
      'Для выбора приложений, работающих через VPN, LongyunVPN читает список приложений в меню устройства. Список обрабатывается на устройстве для настройки маршрутов.';

  @override
  String get showApps => 'Показать приложения';

  @override
  String get probeNotice =>
      'Проверка обращается к ipify и службам DNS и STUN Google. В зависимости от маршрута им может быть виден ваш обычный IP или выходной IP VPN.';

  @override
  String get rule => 'Правило';

  @override
  String get global => 'Глобальный';

  @override
  String get direct => 'Прямой';

  @override
  String get dashboard => 'Панель управления';

  @override
  String get proxies => 'Серверы';

  @override
  String get premium => 'Премиум';

  @override
  String get profile => 'Профиль';

  @override
  String get profiles => 'Профили';

  @override
  String get tools => 'Инструменты';

  @override
  String get logs => 'Логи';

  @override
  String get logsDesc => 'Записи захвата логов';

  @override
  String get resources => 'Ресурсы';

  @override
  String get resourcesDesc => 'Информация, связанная с внешними ресурсами';

  @override
  String get trafficUsage => 'Использование трафика';

  @override
  String get networkSpeed => 'Скорость сети';

  @override
  String get outboundMode => 'Режим исходящего трафика';

  @override
  String get networkDetection => 'Обнаружение сети';

  @override
  String get upload => 'Загрузка';

  @override
  String get download => 'Скачивание';

  @override
  String get nullProfileDesc => 'Нет профиля, пожалуйста, добавьте профиль';

  @override
  String get settings => 'Настройки';

  @override
  String get language => 'Язык';

  @override
  String get defaultText => 'По умолчанию';

  @override
  String get more => 'Еще';

  @override
  String get other => 'Другое';

  @override
  String get about => 'О программе';

  @override
  String get en => 'Английский';

  @override
  String get ja => 'Японский';

  @override
  String get ru => 'Русский';

  @override
  String get zh_CN => 'Упрощенный китайский';

  @override
  String get zh_TW => 'Традиционный китайский';

  @override
  String get ko => 'Корейский';

  @override
  String get vi => 'Вьетнамский';

  @override
  String get bn => 'Бенгальский';

  @override
  String get theme => 'Тема';

  @override
  String get themeDesc => 'Установить темный режим, настроить цвет';

  @override
  String get overrideConfig => 'Переопределить';

  @override
  String get allowLan => 'Разрешить LAN';

  @override
  String get allowLanDesc => 'Разрешить доступ к прокси через локальную сеть';

  @override
  String get tun => 'TUN';

  @override
  String get tunDesc => 'действительно только в режиме администратора';

  @override
  String get minimizeOnExit => 'Свернуть при выходе';

  @override
  String get minimizeOnExitDesc =>
      'Изменить стандартное событие выхода из системы';

  @override
  String get autoLaunch => 'Автозапуск';

  @override
  String get autoLaunchDesc => 'Следовать автозапуску системы';

  @override
  String get silentLaunch => 'Тихий запуск';

  @override
  String get silentLaunchDesc => 'Запуск в фоновом режиме';

  @override
  String get autoRun => 'Автозапуск';

  @override
  String get autoRunDesc => 'Автоматический запуск при открытии приложения';

  @override
  String get logcat => 'Logcat';

  @override
  String get logcatDesc => 'Отключение скроет запись логов';

  @override
  String get autoCheckUpdate => 'Автопроверка обновлений';

  @override
  String get autoCheckUpdateDesc =>
      'Автоматически проверять обновления при запуске приложения';

  @override
  String get accessControl => 'Контроль доступа';

  @override
  String get accessControlDesc => 'Настройка доступа приложений к прокси';

  @override
  String get application => 'Приложение';

  @override
  String get applicationDesc => 'Изменение настроек, связанных с приложением';

  @override
  String get edit => 'Редактировать';

  @override
  String get confirm => 'Подтвердить';

  @override
  String get update => 'Обновить';

  @override
  String get add => 'Добавить';

  @override
  String get save => 'Сохранить';

  @override
  String get delete => 'Удалить';

  @override
  String get seconds => 'Секунд';

  @override
  String get qrcode => 'QR-код';

  @override
  String get qrcodeDesc => 'Сканируйте QR-код для получения профиля';

  @override
  String get url => 'URL';

  @override
  String get urlDesc => 'Получить профиль через URL';

  @override
  String get file => 'Файл';

  @override
  String get fileDesc => 'Прямая загрузка профиля';

  @override
  String get name => 'Имя';

  @override
  String get profileNameNullValidationDesc => 'Пожалуйста, введите имя профиля';

  @override
  String get profileUrlNullValidationDesc => 'Пожалуйста, введите URL профиля';

  @override
  String get profileUrlInvalidValidationDesc =>
      'Пожалуйста, введите действительный URL профиля';

  @override
  String get autoUpdate => 'Автообновление';

  @override
  String get autoUpdateInterval => 'Интервал автообновления (минуты)';

  @override
  String get profileAutoUpdateIntervalNullValidationDesc =>
      'Пожалуйста, введите интервал времени для автообновления';

  @override
  String get profileAutoUpdateIntervalInvalidValidationDesc =>
      'Пожалуйста, введите действительный формат интервала времени';

  @override
  String get themeMode => 'Режим темы';

  @override
  String get themeColor => 'Цвет темы';

  @override
  String get preview => 'Предпросмотр';

  @override
  String get auto => 'Авто';

  @override
  String get light => 'Светлый';

  @override
  String get dark => 'Темный';

  @override
  String get importFromURL => 'Импорт из URL';

  @override
  String get submit => 'Отправить';

  @override
  String get doYouWantToPass => 'Вы хотите пропустить';

  @override
  String get create => 'Создать';

  @override
  String get pleaseUploadValidQrcode =>
      'Пожалуйста, загрузите действительный QR-код';

  @override
  String get blacklistMode => 'Режим черного списка';

  @override
  String get whitelistMode => 'Режим белого списка';

  @override
  String get selectAll => 'Выбрать все';

  @override
  String get cancelSelectAll => 'Отменить выбор всего';

  @override
  String get appAccessControl => 'Контроль доступа приложений';

  @override
  String get accessControlAllowDesc =>
      'Разрешить только выбранным приложениям доступ к VPN';

  @override
  String get accessControlNotAllowDesc =>
      'Выбранные приложения будут исключены из VPN';

  @override
  String get selected => 'Выбрано';

  @override
  String get proxyPort => 'Порт прокси';

  @override
  String get port => 'Порт';

  @override
  String get logLevel => 'Уровень логов';

  @override
  String get show => 'Показать';

  @override
  String get hide => 'Скрыть';

  @override
  String get exit => 'Выход';

  @override
  String get systemProxy => 'Системный прокси';

  @override
  String get project => 'Проект';

  @override
  String get core => 'Ядро';

  @override
  String get tabAnimation => 'Анимация вкладок';

  @override
  String get desc =>
      'LongyunVPN предоставляет быстрые, безопасные и надёжные VPN-услуги, которые защищают вашу конфиденциальность в сети и улучшают работу в интернете. Благодаря оптимизированным серверам и современным технологиям безопасности вы можете безопасно подключаться и свободно пользоваться интернетом из любой точки мира.\n\nНаша цель — простое, стабильное и надёжное VPN-решение, которое постоянно совершенствуется ради лучшего опыта в сети.';

  @override
  String get startVpn => 'Запуск VPN...';

  @override
  String get stopVpn => 'Остановка VPN...';

  @override
  String get compatible => 'Режим совместимости';

  @override
  String get notSelectedTip => 'Текущая группа прокси не может быть выбрана.';

  @override
  String get tip => 'подсказка';

  @override
  String get account => 'Аккаунт';

  @override
  String get backup => 'Резервное копирование';

  @override
  String get backupSuccess => 'Резервное копирование успешно';

  @override
  String get noInfo => 'Нет информации';

  @override
  String get pleaseBindWebDAV => 'Пожалуйста, привяжите WebDAV';

  @override
  String get bind => 'Привязать';

  @override
  String get connectivity => 'Связь：';

  @override
  String get webDAVConfiguration => 'Конфигурация WebDAV';

  @override
  String get address => 'Адрес';

  @override
  String get addressHelp => 'Адрес сервера WebDAV';

  @override
  String get addressTip => 'Пожалуйста, введите действительный адрес WebDAV';

  @override
  String get password => 'Пароль';

  @override
  String get checkUpdate => 'Проверить обновления';

  @override
  String get rateUs => 'Оценить приложение';

  @override
  String get googlePlayUnavailable =>
      'Не удалось открыть Google Play. Попробуйте ещё раз.';

  @override
  String get discoverNewVersion => 'Обнаружена новая версия';

  @override
  String get checkUpdateError =>
      'Текущее приложение уже является последней версией';

  @override
  String get checkUpdateFailed => 'Не удалось проверить обновления';

  @override
  String get pruneCacheDone => 'Кэш очищен';

  @override
  String get logsTestDone => 'Тестовые журналы добавлены';

  @override
  String get goDownload => 'Перейти к загрузке';

  @override
  String get unknown => 'Неизвестно';

  @override
  String get country => 'Страна';

  @override
  String get search => 'Поиск';

  @override
  String get allowBypass => 'Разрешить приложениям обходить VPN';

  @override
  String get allowBypassDesc =>
      'Некоторые приложения могут обходить VPN при включении';

  @override
  String get externalController => 'Внешний контроллер';

  @override
  String get externalControllerDesc =>
      'При включении ядро Clash можно контролировать на порту 9090';

  @override
  String get ipv6Desc => 'При включении будет возможно получать IPv6 трафик';

  @override
  String get app => 'Приложение';

  @override
  String get general => 'Общие';

  @override
  String get systemProxyDesc => 'Прикрепить HTTP-прокси к VpnService';

  @override
  String get unifiedDelay => 'Унифицированная задержка';

  @override
  String get unifiedDelayDesc =>
      'Убрать дополнительные задержки, такие как рукопожатие';

  @override
  String get tcpConcurrent => 'TCP параллелизм';

  @override
  String get tcpConcurrentDesc =>
      'Включение позволит использовать параллелизм TCP';

  @override
  String get geodataLoader => 'Режим низкого потребления памяти для геоданных';

  @override
  String get geodataLoaderDesc =>
      'Включение будет использовать загрузчик геоданных с низким потреблением памяти';

  @override
  String get requests => 'Запросы';

  @override
  String get requestsDesc => 'Просмотр последних записей запросов';

  @override
  String get findProcessMode => 'Режим поиска процесса';

  @override
  String get init => 'Инициализация';

  @override
  String get infiniteTime => 'Долгосрочное действие';

  @override
  String get connections => 'Соединения';

  @override
  String get connectionsDesc => 'Просмотр текущих данных о соединениях';

  @override
  String get intranetIP => 'Внутренний IP';

  @override
  String get view => 'Просмотр';

  @override
  String get cut => 'Вырезать';

  @override
  String get copy => 'Копировать';

  @override
  String get paste => 'Вставить';

  @override
  String get testUrl => 'Тест URL';

  @override
  String get sync => 'Синхронизация';

  @override
  String get exclude => 'Скрыть из последних задач';

  @override
  String get excludeDesc =>
      'Когда приложение находится в фоновом режиме, оно скрыто из последних задач';

  @override
  String get expand => 'Стандартный';

  @override
  String get shrink => 'Сжать';

  @override
  String get min => 'Мин';

  @override
  String get tab => 'Вкладка';

  @override
  String get list => 'Список';

  @override
  String get delay => 'Задержка';

  @override
  String get style => 'Стиль';

  @override
  String get size => 'Размер';

  @override
  String get sort => 'Сортировка';

  @override
  String get columns => 'Столбцы';

  @override
  String get proxyGroup => 'Группа прокси';

  @override
  String get go => 'Перейти';

  @override
  String get externalLink => 'Внешняя ссылка';

  @override
  String get otherContributors => 'Другие участники';

  @override
  String get autoCloseConnections => 'Автоматическое закрытие соединений';

  @override
  String get autoCloseConnectionsDesc =>
      'Автоматически закрывать соединения после смены узла';

  @override
  String get onlyStatisticsProxy => 'Только статистика прокси';

  @override
  String get onlyStatisticsProxyDesc =>
      'При включении будет учитываться только трафик прокси';

  @override
  String get pureBlackMode => 'Чисто черный режим';

  @override
  String get keepAliveIntervalDesc => 'Интервал поддержания TCP-соединения';

  @override
  String get entries => ' записей';

  @override
  String get local => 'Локальный';

  @override
  String get remote => 'Удаленный';

  @override
  String get remoteBackupDesc =>
      'Резервное копирование локальных данных на WebDAV';

  @override
  String get localBackupDesc =>
      'Резервное копирование локальных данных на локальный диск';

  @override
  String get mode => 'Режим';

  @override
  String get time => 'Время';

  @override
  String get source => 'Источник';

  @override
  String get action => 'Действие';

  @override
  String get intelligentSelected => 'Интеллектуальный выбор';

  @override
  String get clipboardImport => 'Импорт из буфера обмена';

  @override
  String get clipboardExport => 'Экспорт в буфер обмена';

  @override
  String get layout => 'Макет';

  @override
  String get tight => 'Плотный';

  @override
  String get standard => 'Стандартный';

  @override
  String get loose => 'Свободный';

  @override
  String get profilesSort => 'Сортировка профилей';

  @override
  String get start => 'Старт';

  @override
  String get stop => 'Стоп';

  @override
  String get dnsDesc => 'Обновление настроек, связанных с DNS';

  @override
  String get key => 'Ключ';

  @override
  String get value => 'Значение';

  @override
  String get hostsDesc => 'Добавить Hosts';

  @override
  String get vpnTip => 'Изменения вступят в силу после перезапуска VPN';

  @override
  String get vpnEnableDesc =>
      'Автоматически направляет весь системный трафик через VpnService';

  @override
  String get options => 'Опции';

  @override
  String get loopback => 'Инструмент разблокировки Loopback';

  @override
  String get loopbackDesc => 'Используется для разблокировки Loopback UWP';

  @override
  String get providers => 'Провайдеры';

  @override
  String get proxyProviders => 'Провайдеры прокси';

  @override
  String get ruleProviders => 'Провайдеры правил';

  @override
  String get overrideDns => 'Переопределить DNS';

  @override
  String get overrideDnsDesc =>
      'Включение переопределит настройки DNS в профиле';

  @override
  String get status => 'Статус';

  @override
  String get statusDesc => 'Системный DNS будет использоваться при выключении';

  @override
  String get preferH3Desc => 'Приоритетное использование HTTP/3 для DOH';

  @override
  String get respectRules => 'Соблюдение правил';

  @override
  String get respectRulesDesc =>
      'DNS-соединение следует правилам, необходимо настроить proxy-server-nameserver';

  @override
  String get dnsMode => 'Режим DNS';

  @override
  String get fakeipRange => 'Диапазон Fakeip';

  @override
  String get fakeipFilter => 'Фильтр Fakeip';

  @override
  String get defaultNameserver => 'Сервер имен по умолчанию';

  @override
  String get defaultNameserverDesc => 'Для разрешения DNS-сервера';

  @override
  String get nameserver => 'Сервер имен';

  @override
  String get nameserverDesc => 'Для разрешения домена';

  @override
  String get useHosts => 'Использовать hosts';

  @override
  String get useSystemHosts => 'Использовать системные hosts';

  @override
  String get nameserverPolicy => 'Политика сервера имен';

  @override
  String get nameserverPolicyDesc =>
      'Указать соответствующую политику сервера имен';

  @override
  String get proxyNameserver => 'Прокси-сервер имен';

  @override
  String get proxyNameserverDesc => 'Домен для разрешения прокси-узлов';

  @override
  String get fallback => 'Резервный';

  @override
  String get fallbackDesc => 'Обычно используется оффшорный DNS';

  @override
  String get fallbackFilter => 'Фильтр резервного DNS';

  @override
  String get geoipCode => 'Код Geoip';

  @override
  String get ipcidr => 'IPCIDR';

  @override
  String get domain => 'Домен';

  @override
  String get reset => 'Сброс';

  @override
  String get action_view => 'Показать/Скрыть';

  @override
  String get action_start => 'Старт/Стоп';

  @override
  String get action_mode => 'Переключить режим';

  @override
  String get action_proxy => 'Системный прокси';

  @override
  String get action_tun => 'TUN';

  @override
  String get disclaimer => 'Отказ от ответственности';

  @override
  String get disclaimerDesc =>
      'LongyunVPN — это VPN-сервис, созданный для безопасного, приватного и надёжного доступа в интернет. Сервис предназначен для законных целей, включая защиту конфиденциальности, безопасный просмотр сайтов и улучшение качества соединения.\n\nПользователи несут ответственность за соблюдение законов и правил своей страны или региона при использовании LongyunVPN. LongyunVPN не поощряет и не поддерживает противоправные действия, злоупотребления или нарушения применимого законодательства.\n\nLongyunVPN не несёт ответственности за неправомерное использование сервиса пользователями и за любые последствия действий, совершённых через VPN-соединение. Используя сервис, пользователь соглашается соблюдать условия использования и применять VPN ответственно.';

  @override
  String get agree => 'Согласен';

  @override
  String get hotkeyManagement => 'Управление горячими клавишами';

  @override
  String get hotkeyManagementDesc =>
      'Использование клавиатуры для управления приложением';

  @override
  String get pressKeyboard => 'Пожалуйста, нажмите клавишу.';

  @override
  String get inputCorrectHotkey =>
      'Пожалуйста, введите правильную горячую клавишу';

  @override
  String get hotkeyConflict => 'Конфликт горячих клавиш';

  @override
  String get remove => 'Удалить';

  @override
  String get noHotKey => 'Нет горячей клавиши';

  @override
  String get noNetwork => 'Нет сети';

  @override
  String get ipv6InboundDesc => 'Разрешить входящий IPv6';

  @override
  String get exportLogs => 'Экспорт логов';

  @override
  String get copyEffectiveConfig => 'Копировать активную конфигурацию';

  @override
  String get exportEffectiveConfig => 'Экспортировать активную конфигурацию';

  @override
  String get exportCrashLog => 'Экспортировать журнал сбоев';

  @override
  String get noCrashLog => 'Журнала сбоев пока нет';

  @override
  String get exportSuccess => 'Экспорт успешен';

  @override
  String get iconStyle => 'Стиль иконки';

  @override
  String get onlyIcon => 'Только иконка';

  @override
  String get stackMode => 'Режим стека';

  @override
  String get network => 'Сеть';

  @override
  String get networkDesc => 'Изменение настроек, связанных с сетью';

  @override
  String get bypassDomain => 'Обход домена';

  @override
  String get bypassDomainDesc =>
      'Действует только при включенном системном прокси';

  @override
  String get resetTip => 'Убедитесь, что хотите сбросить';

  @override
  String get icon => 'Иконка';

  @override
  String get noData => 'Нет данных';

  @override
  String get fontFamily => 'Семейство шрифтов';

  @override
  String get toggle => 'Переключить';

  @override
  String get system => 'Система';

  @override
  String get routeMode => 'Режим маршрутизации';

  @override
  String get routeMode_bypassPrivate => 'Обход частных адресов маршрутизации';

  @override
  String get routeMode_config => 'Использовать конфигурацию';

  @override
  String get routeAddress => 'Адрес маршрутизации';

  @override
  String get routeAddressDesc => 'Настройка адреса прослушивания маршрутизации';

  @override
  String get pleaseInputAdminPassword =>
      'Пожалуйста, введите пароль администратора';

  @override
  String get copyEnvVar => 'Копирование переменных окружения';

  @override
  String get memoryInfo => 'Информация о памяти';

  @override
  String get cancel => 'Отмена';

  @override
  String get fileIsUpdate => 'Файл был изменен. Хотите сохранить изменения?';

  @override
  String get profileHasUpdate =>
      'Профиль был изменен. Хотите отключить автообновление?';

  @override
  String get hasCacheChange => 'Хотите сохранить изменения в кэше?';

  @override
  String get copySuccess => 'Копирование успешно';

  @override
  String get copyLink => 'Копировать ссылку';

  @override
  String get exportFile => 'Экспорт файла';

  @override
  String get cacheCorrupt => 'Кэш поврежден. Хотите очистить его?';

  @override
  String get detectionTip => 'Опирается на сторонний API, только для справки';

  @override
  String get listen => 'Слушать';

  @override
  String get undo => 'Отменить';

  @override
  String get redo => 'Повторить';

  @override
  String get none => 'Нет';

  @override
  String get basicConfig => 'Базовая конфигурация';

  @override
  String get basicConfigDesc => 'Глобальное изменение базовых настроек';

  @override
  String get advancedConfig => 'Расширенная конфигурация';

  @override
  String get advancedConfigDesc =>
      'Предоставляет разнообразные варианты конфигурации';

  @override
  String selectedCountTitle(Object count) {
    return 'Выбрано $count элементов';
  }

  @override
  String get addRule => 'Добавить правило';

  @override
  String get ruleName => 'Название правила';

  @override
  String get content => 'Содержание';

  @override
  String get subRule => 'Подправило';

  @override
  String get ruleTarget => 'Цель правила';

  @override
  String get sourceIp => 'Исходный IP';

  @override
  String get noResolve => 'Не разрешать IP';

  @override
  String get saveChanges => 'Сохранить изменения?';

  @override
  String get findProcessModeDesc =>
      'При включении возможны небольшие потери производительности';

  @override
  String get tabAnimationDesc => 'Действительно только в мобильном виде';

  @override
  String get colorSchemes => 'Цветовые схемы';

  @override
  String get palette => 'Палитра';

  @override
  String get tonalSpotScheme => 'Тональный акцент';

  @override
  String get fidelityScheme => 'Точная передача';

  @override
  String get monochromeScheme => 'Монохром';

  @override
  String get neutralScheme => 'Нейтральные';

  @override
  String get vibrantScheme => 'Яркие';

  @override
  String get expressiveScheme => 'Экспрессивные';

  @override
  String get contentScheme => 'Контентная тема';

  @override
  String get rainbowScheme => 'Радужные';

  @override
  String get fruitSaladScheme => 'Фруктовый микс';

  @override
  String get developerMode => 'Режим разработчика';

  @override
  String get developerModeEnableTip => 'Режим разработчика активирован.';

  @override
  String get messageTest => 'Тестирование сообщения';

  @override
  String get messageTestTip => 'Это сообщение.';

  @override
  String get clearData => 'Очистить данные';

  @override
  String get textScale => 'Масштабирование текста';

  @override
  String get internet => 'Интернет';

  @override
  String get systemApp => 'Системное приложение';

  @override
  String get noNetworkApp => 'Приложение без сети';

  @override
  String get restoreStrategy => 'Стратегия восстановления';

  @override
  String get restoreStrategy_override => 'Перезаписать';

  @override
  String get restoreStrategy_compatible => 'Совместимый';

  @override
  String get logsTest => 'Тест журналов';

  @override
  String emptyTip(Object label) {
    return '$label не может быть пустым';
  }

  @override
  String urlTip(Object label) {
    return '$label должен быть URL';
  }

  @override
  String numberTip(Object label) {
    return '$label должно быть числом';
  }

  @override
  String get interval => 'Интервал';

  @override
  String existsTip(Object label) {
    return 'Текущий $label уже существует';
  }

  @override
  String deleteTip(Object label) {
    return 'Вы уверены, что хотите удалить текущий $label?';
  }

  @override
  String deleteMultipTip(Object label) {
    return 'Вы уверены, что хотите удалить выбранные $label?';
  }

  @override
  String nullTip(Object label) {
    return '$label пока отсутствуют';
  }

  @override
  String get script => 'Скрипт';

  @override
  String get color => 'Цвет';

  @override
  String get rename => 'Переименовать';

  @override
  String get unnamed => 'Без имени';

  @override
  String get pleaseEnterScriptName => 'Пожалуйста, введите название скрипта';

  @override
  String get mixedPort => 'Смешанный порт';

  @override
  String get socksPort => 'Socks-порт';

  @override
  String get redirPort => 'Redir-порт';

  @override
  String get tproxyPort => 'Tproxy-порт';

  @override
  String portTip(Object label) {
    return '$label должен быть числом от 1024 до 65535';
  }

  @override
  String get portConflictTip => 'Введите другой порт';

  @override
  String get import => 'Импорт';

  @override
  String get importFile => 'Импорт из файла';

  @override
  String get importUrl => 'Импорт по URL';

  @override
  String get autoSetSystemDns => 'Автоматическая настройка системного DNS';

  @override
  String details(Object label) {
    return 'Детали $label';
  }

  @override
  String get creationTime => 'Время создания';

  @override
  String get process => 'процесс';

  @override
  String get host => 'Хост';

  @override
  String get destination => 'Назначение';

  @override
  String get destinationGeoIP => 'Геолокация назначения';

  @override
  String get destinationIPASN => 'ASN назначения';

  @override
  String get specialProxy => 'Специальный прокси';

  @override
  String get specialRules => 'Специальные правила';

  @override
  String get remoteDestination => 'Удалённое назначение';

  @override
  String get networkType => 'Тип сети';

  @override
  String get proxyChains => 'Цепочки прокси';

  @override
  String get log => 'Журнал';

  @override
  String get connection => 'Соединение';

  @override
  String get request => 'Запрос';

  @override
  String get connected => 'Подключено';

  @override
  String get disconnected => 'Отключено';

  @override
  String get connecting => 'Подключение...';

  @override
  String get restartCoreTip => 'Вы уверены, что хотите перезапустить ядро?';

  @override
  String get forceRestartCoreTip =>
      'Вы уверены, что хотите принудительно перезапустить ядро?';

  @override
  String get dnsHijacking => 'DNS-перехват';

  @override
  String get coreStatus => 'Основной статус';

  @override
  String get coreStartFailed =>
      'Не удалось запустить ядро VPN. Попробуйте ещё раз.';

  @override
  String get appendSystemDns => 'Добавить системный DNS';

  @override
  String get appendSystemDnsTip =>
      'Принудительно добавить системный DNS к конфигурации';

  @override
  String get editRule => 'Редактировать правило';

  @override
  String get overrideMode => 'Режим переопределения';

  @override
  String get standardModeDesc =>
      'Стандартный режим, переопределение базовой конфигурации, предоставление возможности простого добавления правил';

  @override
  String get scriptModeDesc =>
      'Режим скрипта, использование внешних расширяющих скриптов, предоставление возможности переопределения конфигурации одним кликом';

  @override
  String get addedRules => 'Добавленные правила';

  @override
  String get controlGlobalAddedRules =>
      'Управление глобальными добавленными правилами';

  @override
  String get overrideScript => 'Скрипт переопределения';

  @override
  String get goToConfigureScript => 'Перейти к настройке скрипта';

  @override
  String get editGlobalRules => 'Редактировать глобальные правила';

  @override
  String get externalFetch => 'Внешнее получение';

  @override
  String get confirmClearAllData =>
      'Вы уверены, что хотите очистить все данные?';

  @override
  String get loading => 'Загрузка...';

  @override
  String get loadTest => 'Тест загрузки';

  @override
  String yearsAgo(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count года назад',
      many: '$count лет назад',
      few: '$count года назад',
      one: '$count год назад',
    );
    return '$_temp0';
  }

  @override
  String monthsAgo(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count месяца назад',
      many: '$count месяцев назад',
      few: '$count месяца назад',
      one: '$count месяц назад',
    );
    return '$_temp0';
  }

  @override
  String daysAgo(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count дня назад',
      many: '$count дней назад',
      few: '$count дня назад',
      one: '$count день назад',
    );
    return '$_temp0';
  }

  @override
  String hoursAgo(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count часа назад',
      many: '$count часов назад',
      few: '$count часа назад',
      one: '$count час назад',
    );
    return '$_temp0';
  }

  @override
  String minutesAgo(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count минуты назад',
      many: '$count минут назад',
      few: '$count минуты назад',
      one: '$count минута назад',
    );
    return '$_temp0';
  }

  @override
  String get justNow => 'Только что';

  @override
  String get noLongerRemind => 'Больше не напоминать';

  @override
  String get skipThisVersion => 'Пропустить эту версию';

  @override
  String get accessControlSettings => 'Настройки контроля доступа';

  @override
  String get turnOn => 'Включить';

  @override
  String get turnOff => 'Выключить';

  @override
  String get vpnConfigChangeDetected => 'Обнаружено изменение конфигурации VPN';

  @override
  String get restart => 'Перезапустить';

  @override
  String get speedStatistics => 'Статистика скорости';

  @override
  String get resetPageChangesTip =>
      'На текущей странице есть изменения. Вы уверены, что хотите сбросить?';

  @override
  String get overwriteTypeCustom => 'Пользовательский';

  @override
  String get overwriteTypeCustomDesc =>
      'Пользовательский режим, полная настройка групп прокси и правил';

  @override
  String get unknownNetworkError => 'Неизвестная сетевая ошибка';

  @override
  String get restoreException => 'Ошибка восстановления';

  @override
  String get networkException =>
      'Ошибка сети, проверьте соединение и попробуйте еще раз';

  @override
  String get invalidBackupFile => 'Неверный файл резервной копии';

  @override
  String get pruneCache => 'Очистить кэш';

  @override
  String get backupAndRestore => 'Резервное копирование и восстановление';

  @override
  String get backupAndRestoreDesc =>
      'Синхронизация данных через WebDAV или файлы';

  @override
  String get restore => 'Восстановить';

  @override
  String get restoreSuccess => 'Восстановление успешно';

  @override
  String get restoreFromWebDAVDesc => 'Восстановить данные через WebDAV';

  @override
  String get restoreFromFileDesc => 'Восстановить данные из файла';

  @override
  String get restoreOnlyConfig => 'Восстановить только файлы конфигурации';

  @override
  String get restoreAllData => 'Восстановить все данные';

  @override
  String get addProfile => 'Добавить профиль';

  @override
  String get delayTest => 'Тест задержки';

  @override
  String get proxyGroupEmpty => 'Группа прокси пуста';

  @override
  String get proxyGroupNameEmpty => 'Имя группы прокси не может быть пустым';

  @override
  String get proxyGroupNameDuplicate => 'Имя группы прокси дублируется';

  @override
  String get confirmExitWindow =>
      'Вы уверены, что хотите выйти из текущего окна?';

  @override
  String get dataChangedSave =>
      'Обнаружены изменения данных, хотите сохранить?';

  @override
  String get selectProxyProviders => 'Выбрать провайдеров прокси';

  @override
  String get proxyFilter => 'Фильтр прокси';

  @override
  String get optional => 'Необязательно';

  @override
  String get maxFailedTimes => 'Макс. количество неудач';

  @override
  String get testInterval => 'Интервал тестирования';

  @override
  String get excludeProxyFilter => 'Исключить фильтр прокси';

  @override
  String get excludeType => 'Тип исключения';

  @override
  String get expectedStatus => 'Ожидаемый статус';

  @override
  String get selectProxies => 'Выбрать прокси';

  @override
  String get inputProxyGroupName => 'Введите имя группы прокси';

  @override
  String get hideFromList => 'Скрыть из списка';

  @override
  String get testWhenUsed => 'Тестировать при использовании';

  @override
  String get disableUDP => 'Отключить UDP';

  @override
  String get confirmDeleteProxyGroup =>
      'Вы уверены, что хотите удалить текущую группу прокси?';

  @override
  String get ruleEmpty => 'Правило пусто';

  @override
  String get inputRuleContent => 'Введите содержимое правила';

  @override
  String get ruleSet => 'Набор правил';

  @override
  String get selectRuleSet => 'Пожалуйста, выберите набор правил';

  @override
  String get splitStrategy => 'Стратегия разделения';

  @override
  String get selectSplitStrategy => 'Пожалуйста, выберите стратегию разделения';

  @override
  String get selectSubRule => 'Пожалуйста, выберите подправило';

  @override
  String get noResolveHostname => 'Не разрешать имя хоста';

  @override
  String get matchSourceIp => 'Сопоставить исходный IP';

  @override
  String get basicInfo => 'Основная информация';

  @override
  String get additionalParameters => 'Дополнительные параметры';

  @override
  String get proxyType => 'Тип прокси';

  @override
  String get basicStrategy => 'Базовая стратегия';

  @override
  String get editProxy => 'Редактировать прокси';

  @override
  String get includeAllProxyProviders => 'Включить всех провайдеров прокси';

  @override
  String get includeAllProxyProvidersTip =>
      'При включении это переопределит импортированных провайдеров прокси';

  @override
  String get addProxyProviders => 'Добавить провайдеров прокси';

  @override
  String get includeAllProxies => 'Включить все прокси';

  @override
  String get includeAllProxiesTip =>
      'Импорт всех прокси, не содержащих группы прокси, дополнительные группы прокси можно добавить ниже';

  @override
  String get proxiesEmpty => 'Список прокси пуст';

  @override
  String get addProxies => 'Добавить прокси';

  @override
  String get addProxyGroup => 'Добавить группу прокси';

  @override
  String get editProxyGroup => 'Редактировать группу прокси';

  @override
  String get confirmOverwriteTip =>
      'Существующие данные будут перезаписаны после подтверждения';

  @override
  String get configDataDetected => 'Данные обнаружены в конфигурации';

  @override
  String get quickFill => 'Быстрое заполнение';

  @override
  String get iconUrl => 'URL иконки';

  @override
  String get iconRecords => 'История иконок';

  @override
  String get noRecords => 'Нет записей';

  @override
  String get custom => 'Пользовательский';

  @override
  String get ruleActionDomainDesc => 'Сопоставить полный домен';

  @override
  String get ruleActionDomainSuffixDesc => 'Сопоставить суффикс домена';

  @override
  String get ruleActionDomainKeywordDesc => 'Сопоставить ключевое слово домена';

  @override
  String get ruleActionDomainRegexDesc =>
      'Сопоставление по маске, поддерживает только * и ?';

  @override
  String get ruleActionGeositeDesc => 'Сопоставить домены внутри Geosite';

  @override
  String get ruleActionIpCidrDesc => 'Сопоставить диапазон IP-адресов';

  @override
  String get ruleActionIpCidr6Desc =>
      'Сопоставить диапазон IP-адресов (IP-CIDR6 — это просто псевдоним)';

  @override
  String get ruleActionIpSuffixDesc => 'Сопоставить диапазон суффиксов IP';

  @override
  String get ruleActionIpAsnDesc => 'Сопоставить ASN IP-адреса';

  @override
  String get ruleActionGeoipDesc => 'Сопоставить код страны IP-адреса';

  @override
  String get ruleActionSrcGeoipDesc => 'Сопоставить код страны исходного IP';

  @override
  String get ruleActionSrcIpAsnDesc => 'Сопоставить ASN исходного IP';

  @override
  String get ruleActionSrcIpCidrDesc =>
      'Сопоставить диапазон исходных IP-адресов';

  @override
  String get ruleActionSrcIpSuffixDesc =>
      'Сопоставить диапазон исходных суффиксов IP';

  @override
  String get ruleActionDstPortDesc =>
      'Сопоставить диапазон портов назначения запроса';

  @override
  String get ruleActionSrcPortDesc =>
      'Сопоставить диапазон портов источника запроса';

  @override
  String get ruleActionInPortDesc => 'Сопоставить входящий порт';

  @override
  String get ruleActionInTypeDesc => 'Сопоставить входящий тип';

  @override
  String get ruleActionInUserDesc =>
      'Сопоставить входящее имя пользователя, поддерживает несколько имен через /';

  @override
  String get ruleActionInNameDesc => 'Сопоставить входящее имя';

  @override
  String get ruleActionProcessPathDesc =>
      'Сопоставить по полному пути процесса';

  @override
  String get ruleActionProcessPathRegexDesc =>
      'Сопоставить по регулярному выражению пути процесса';

  @override
  String get ruleActionProcessNameDesc =>
      'Сопоставить по имени процесса, на Android соответствует имени пакета';

  @override
  String get ruleActionProcessNameRegexDesc =>
      'Сопоставить по регулярному выражению имени процесса, на Android соответствует имени пакета';

  @override
  String get ruleActionUidDesc => 'Сопоставить Linux USER ID';

  @override
  String get ruleActionNetworkDesc => 'Сопоставить TCP или UDP';

  @override
  String get ruleActionDscpDesc =>
      'Сопоставить метку DSCP (только для tproxy udp inbound)';

  @override
  String get ruleActionRuleSetDesc =>
      'Ссылка на набор правил, требуется настройка rule-providers';

  @override
  String get ruleActionAndDesc => 'Логическое правило AND';

  @override
  String get ruleActionOrDesc => 'Логическое правило OR';

  @override
  String get ruleActionNotDesc => 'Логическое правило NOT';

  @override
  String get ruleActionSubRuleDesc =>
      'Сопоставить с подправилом, обратите внимание на использование скобок';

  @override
  String get ruleActionMatchDesc =>
      'Сопоставить все запросы, условия не требуются';

  @override
  String get subRuleEmpty => 'Подправило пусто';

  @override
  String get proxyProvidersNotEmpty =>
      'Провайдеры прокси не могут быть пустыми';

  @override
  String get contentNotEmpty => 'Содержимое не может быть пустым';

  @override
  String get subRuleNotEmpty => 'Подправило не может быть пустым';

  @override
  String get splitStrategyNotEmpty =>
      'Стратегия разделения не может быть пустой';

  @override
  String get proxyProvidersEmpty => 'Провайдеры прокси пусты';

  @override
  String get timeout => 'Таймаут';

  @override
  String invalidSubRule(Object subRule) {
    return '$subRule является недопустимым подправилом';
  }

  @override
  String invalidPolicy(Object target) {
    return '$target является недопустимой политикой';
  }

  @override
  String invalidProxyProvider(Object providerName) {
    return '$providerName является недопустимым провайдером прокси';
  }

  @override
  String invalidProxy(Object proxyName) {
    return '$proxyName является недопустимым прокси';
  }

  @override
  String get proxyGroupDetectedAbnormal =>
      'Обнаружена аномалия текущей группы прокси';

  @override
  String get proxyProviderDetectedAbnormal =>
      'Обнаружена аномалия выбранных провайдеров прокси';

  @override
  String get proxyDetectedAbnormal => 'Обнаружена аномалия выбранных прокси';

  @override
  String get createProfile => 'Create Profile';

  @override
  String get locationPermissionRequired => 'Location Permission Required';

  @override
  String locationPermissionGuide(Object appName) {
    return '1. Open System Settings > Privacy & Security\n2. Choose Location Services\n3. Find and check $appName in the right list\n\nAfter completing the setup, return to the app and use it normally. Thank you for your cooperation.';
  }

  @override
  String get prerequisites => 'Prerequisites';

  @override
  String get ignoreBatteryOptimization => 'Ignore Battery Optimization';

  @override
  String get batteryOptimizationDesc =>
      'To ensure background operation, please disable battery optimization for this app. Tap to go to settings.';

  @override
  String get batteryOptimizationStatusTip =>
      'Из-за особенностей системы этот статус не всегда может быть точным.';

  @override
  String get locationPermission => 'Location Permission';

  @override
  String get locationPermissionDesc =>
      'According to system requirements, obtaining the Wi-Fi name requires you to grant location permission.';

  @override
  String get excludeSsids => 'Exclude SSIDs';

  @override
  String get excludeSsidsDesc =>
      'When connected to an excluded SSID Wi-Fi, the app running state will be automatically switched.';

  @override
  String get ssidsEmpty => 'SSIDs is empty';

  @override
  String get onDemand => 'On Demand';

  @override
  String get onDemandDesc =>
      'Configure the program running state for specific scenarios';

  @override
  String get locationPermissionDeniedMessage =>
      'Разрешение на геолокацию отклонено, поэтому невозможно получить имя текущей Wi-Fi сети. Включите разрешение на геолокацию вручную в системных настройках.';

  @override
  String get addSsid => 'Добавить SSID';

  @override
  String get editSsid => 'Изменить SSID';

  @override
  String get authorized => 'Разрешено';

  @override
  String get tapToAuthorize => 'Нажмите, чтобы разрешить';

  @override
  String get suspended => 'Приостановлено...';

  @override
  String get signIn => 'Вход';

  @override
  String get email => 'Эл. почта';

  @override
  String get logIn => 'Войти';

  @override
  String get noAccountSignUp => 'Нет аккаунта? Зарегистрироваться';

  @override
  String get signUp => 'Регистрация';

  @override
  String get emailRequired => 'Укажите эл. почту.';

  @override
  String get emailInvalid => 'Введите корректный адрес эл. почты.';

  @override
  String emailDomainNotAllowed(Object domains) {
    return 'Домен почты не разрешён. Разрешено: $domains';
  }

  @override
  String get passwordRequired => 'Введите пароль.';

  @override
  String get passwordTooShort => 'Пароль должен содержать не менее 8 символов.';

  @override
  String get passwordsDoNotMatch => 'Пароли не совпадают.';

  @override
  String get verificationCodeRequired => 'Введите код подтверждения.';

  @override
  String signupConfigError(Object error) {
    return 'Не удалось загрузить требования регистрации: $error';
  }

  @override
  String get verificationCode => 'Код подтверждения';

  @override
  String get sendCode => 'Отправить код';

  @override
  String get confirmPassword => 'Подтвердите пароль';

  @override
  String get invitationCodeRequired => 'Введите код приглашения.';

  @override
  String get invitationCode => 'Код приглашения';

  @override
  String get invitationCodeOptional => 'Код приглашения (необязательно)';

  @override
  String get alreadyHaveAccountSignIn => 'Уже есть аккаунт? Войти';

  @override
  String get refresh => 'Обновить';

  @override
  String get retry => 'Повторить';

  @override
  String get buy => 'Купить';

  @override
  String get renew => 'Продлить';

  @override
  String get currentPlan => 'Текущий план';

  @override
  String get resetTraffic => 'Сбросить трафик';

  @override
  String get noPlansAvailable => 'Нет доступных планов.';

  @override
  String get noPaymentMethods => 'Нет доступных способов оплаты.';

  @override
  String get completePaymentInBrowser =>
      'Завершите оплату в браузере, затем нажмите «Я оплатил».';

  @override
  String get noActiveSubscriptionYet =>
      'Активная подписка ещё не найдена. Повторите позже.';

  @override
  String get subscriptionActiveImported =>
      'Подписка активна. Профиль импортирован.';

  @override
  String get subscriptionActive => 'Подписка активна';

  @override
  String get noSubscription => 'Нет подписки';

  @override
  String get lifetimePlan => 'Бессрочный план';

  @override
  String expiresDate(Object date) {
    return 'Истекает $date';
  }

  @override
  String get noActivePlanChoose =>
      'Нет активного плана — выберите один ниже, чтобы подключиться.';

  @override
  String get waitingForPayment =>
      'Ожидание оплаты. После оплаты нажмите ниже, чтобы активировать.';

  @override
  String get ivePaid => 'Я оплатил';

  @override
  String get checkout => 'Оформление';

  @override
  String get paymentMethod => 'Способ оплаты';

  @override
  String get couponCodeOptional => 'Промокод (необязательно)';

  @override
  String get continueToPayment => 'Перейти к оплате';

  @override
  String get periodMonthly => 'Месяц';

  @override
  String get periodQuarterly => 'Квартал';

  @override
  String get periodHalfYearly => 'Полгода';

  @override
  String get periodYearly => 'Год';

  @override
  String get periodTwoYears => '2 года';

  @override
  String get periodThreeYears => '3 года';

  @override
  String get periodOneTime => 'Разовый';

  @override
  String get diagnostics => 'Диагностика';

  @override
  String get diagnosticsDesc =>
      'Тесты TCP, DNS и задержки прокси по каждому узлу';

  @override
  String get copyReport => 'Копировать отчёт';

  @override
  String get fastTcpPing => 'Быстрый TCP Ping (устройство → узел)';

  @override
  String get runFullTests => 'Запустить полные тесты';

  @override
  String get runTest => 'Запустить';

  @override
  String get recheckExitIp => 'Проверить выходной IP снова';

  @override
  String get stepDnsLookup => 'DNS-запрос';

  @override
  String get stepTcpConnectivity => 'TCP-соединение';

  @override
  String get stepTlsHandshake => 'TLS / HTTPS рукопожатие';

  @override
  String get stepHttpDelay => 'Задержка HTTP (через прокси)';

  @override
  String get verdictTesting => 'Тестирование…';

  @override
  String get verdictNotTested => 'Ещё не проверено';

  @override
  String get verdictDnsFailed => 'Не удалось разрешить имя';

  @override
  String get verdictServerNotResponding => 'Сервер не отвечает';

  @override
  String get verdictTlsFailed => 'Сбой защищённого рукопожатия';

  @override
  String get verdictCantPassTraffic => 'Не пропускает трафик';

  @override
  String get verdictHealthy => 'Исправен';

  @override
  String get verdictIncomplete => 'Не завершено';

  @override
  String get adviceDnsExplanation =>
      'Не удалось определить адрес этого сервера. Почти всегда это проблема вашего интернета или DNS, а не сервера.';

  @override
  String get adviceDnsFix =>
      'Проверьте подключение к сети, затем обновите подписку.';

  @override
  String get adviceTcpExplanation =>
      'Этот сервер не отвечает из вашей сети. Возможно, он временно недоступен или заблокирован вашим провайдером/брандмауэром.';

  @override
  String get adviceTcpFix =>
      'Переключитесь на другой узел. Если не работают многие узлы, проверьте сеть или обратитесь в поддержку.';

  @override
  String get adviceTlsExplanation =>
      'Сервер доступен, но защищённое (TLS/Reality) рукопожатие не удалось. Ключи сервера в вашей подписке могут устареть.';

  @override
  String get adviceTlsFix =>
      'Обновите подписку. Если ошибка повторяется, смените узел или обратитесь в поддержку.';

  @override
  String get adviceHttpExplanation =>
      'Узел подключается, но не может выйти в интернет — обычно это временная проблема маршрутизации на стороне сервера.';

  @override
  String get adviceHttpFix =>
      'Переключитесь на другой узел. Если повторяется на всех узлах, обратитесь в поддержку.';

  @override
  String get adviceHealthyExplanation =>
      'Узел доступен и нормально пропускает трафик.';

  @override
  String get adviceHealthyFix =>
      'Всё готово — выберите этот узел для подключения.';

  @override
  String get adviceIncompleteExplanation => 'Тестирование не завершено.';

  @override
  String get adviceIncompleteFix => 'Попробуйте запустить снова.';

  @override
  String get exitIpChecking => 'Проверка реального выходного IP…';

  @override
  String get exitIpUnavailable =>
      'Выходной IP недоступен — активный узел не может выйти в интернет';

  @override
  String exitIpValue(Object value) {
    return 'Выходной IP: $value';
  }

  @override
  String nHealthy(Object count) {
    return 'исправных: $count';
  }

  @override
  String nFailing(Object count) {
    return 'с ошибками: $count';
  }

  @override
  String nTotal(Object count) {
    return 'всего: $count';
  }

  @override
  String get tapToTest => 'Нажмите ▶ для теста';

  @override
  String get noNodesFound => 'В активном профиле нет узлов.';

  @override
  String get noActiveProfileImport =>
      'Нет активного профиля. Сначала импортируйте подписку.';

  @override
  String get profileFileNotFound => 'Файл профиля не найден.';

  @override
  String failedToReadNodes(Object error) {
    return 'Не удалось прочитать узлы: $error';
  }

  @override
  String get reportCopied => 'Отчёт диагностики скопирован в буфер обмена';

  @override
  String detailReachableMs(Object ms) {
    return 'Доступен — $ms мс';
  }

  @override
  String detailMsViaProxy(Object ms) {
    return '$ms мс через прокси';
  }

  @override
  String get detailNoResponseProxy => 'Нет ответа через прокси';

  @override
  String get detailSkippedFastPing => 'Пропущено (быстрый ping)';

  @override
  String get detailNoServerAddress => 'Нет адреса сервера (из провайдера)';

  @override
  String detailDirectIp(Object server) {
    return 'Прямой IP ($server) — запрос не нужен';
  }

  @override
  String detailNoAddressRecords(Object server) {
    return 'Нет записей адреса для $server';
  }

  @override
  String get detailNoHostPort => 'Нет доступного host:port';

  @override
  String get detailTlsSkippedNoTcp => 'Пропущено — сервер не подключился';

  @override
  String get detailHandshakeOk => 'Рукопожатие успешно';

  @override
  String detailHandshakeOkCert(Object cn) {
    return 'Рукопожатие успешно (сертификат: $cn)';
  }

  @override
  String get timedOut => 'Истекло время ожидания';

  @override
  String get dataLabel => 'Трафик';

  @override
  String usedOfTotal(Object used, Object total) {
    return 'Использовано $used из $total';
  }

  @override
  String amountLeft(Object amount) {
    return 'осталось $amount';
  }

  @override
  String get planLabel => 'План';

  @override
  String get expires => 'Истекает';

  @override
  String get devices => 'Устройства';

  @override
  String get balance => 'Баланс';

  @override
  String get noExpiry => 'Бессрочно';

  @override
  String get lifetime => 'Бессрочно';

  @override
  String nDaysLeft(Object count) {
    return 'осталось $count дн.';
  }

  @override
  String get daysLeftLabel => 'дн. осталось';

  @override
  String get statusActive => 'Активно';

  @override
  String get statusExpiringSoon => 'Скоро истекает';

  @override
  String get statusExpired => 'Истёк';

  @override
  String get statusInactive => 'Неактивно';

  @override
  String get renewUpgrade => 'Продлить / Улучшить';

  @override
  String get getAPlan => 'Выбрать план';

  @override
  String get logOut => 'Выйти';

  @override
  String get renewNow => 'Продлить сейчас';

  @override
  String get managePlan => 'Управление планом';

  @override
  String get resetData => 'Сбросить трафик';

  @override
  String get currentVersion => 'Текущая версия';

  @override
  String get latestVersion => 'Последняя версия';

  @override
  String get updateNow => 'Обновить сейчас';

  @override
  String get downloadingUpdate => 'Загрузка обновления…';

  @override
  String get installerLaunched =>
      'Обновление LongyunVPN — приложение закроется и откроется снова автоматически.';

  @override
  String get updateDownloadFailed =>
      'Не удалось загрузить. Открываю страницу релизов.';

  @override
  String get updateVerificationFailed =>
      'Проверка обновления не удалась. Открываю страницу релизов.';

  @override
  String get installPermissionRequired =>
      'Разрешите LongyunVPN устанавливать приложения и нажмите «Обновить» ещё раз.';

  @override
  String reconnecting(Object current, Object total) {
    return 'Переподключение… ($current/$total)';
  }

  @override
  String get reconnectFailed =>
      'Не удалось переподключиться автоматически. Нажмите, чтобы повторить.';

  @override
  String get noActiveSubscription => 'Нет активной подписки';

  @override
  String get noSubscriptionServersMessage =>
      'У вас нет активного VPN-пакета.\nКупите план для доступа к VPN-серверам.';

  @override
  String get buyPremium => 'Купить Premium';

  @override
  String get nodeStatus => 'Состояние узлов';

  @override
  String get refreshStatus => 'Обновить состояние';

  @override
  String get totalNodes => 'Всего узлов';

  @override
  String get onlineNodes => 'Узлы онлайн';

  @override
  String get offlineNodes => 'Узлы офлайн';

  @override
  String get online => 'Онлайн';

  @override
  String get offline => 'Офлайн';

  @override
  String get noNodesAvailable => 'Нет доступных узлов';

  @override
  String get noNodesFoundTitle => 'Узлы не найдены';

  @override
  String get refreshSubscriptionHint => 'Пожалуйста, обновите подписку.';

  @override
  String get unknownNodes => 'Неизвестные узлы';

  @override
  String get lastUpdated => 'Обновлено';

  @override
  String get lastChecked => 'Проверено';

  @override
  String get never => 'Никогда';

  @override
  String get refreshing => 'Обновление…';

  @override
  String get completed => 'Готово';

  @override
  String checkingProgress(int done, int total) {
    return 'Проверка… ($done/$total)';
  }

  @override
  String get killSwitch => 'Аварийное отключение';

  @override
  String get killSwitchDesc =>
      'Блокировать интернет при разрыве VPN (постоянный VPN)';

  @override
  String get killSwitchGuide =>
      'В системных настройках включите для LongyunVPN «Постоянный VPN» и «Блокировать подключения без VPN». Это заблокирует весь трафик, когда VPN не подключён, предотвращая утечки.';

  @override
  String get openSettings => 'Открыть настройки';

  @override
  String get quickConnect => 'Быстрое подключение';

  @override
  String quickConnectedTo(Object name) {
    return 'Подключено к $name';
  }

  @override
  String get quickConnectNoNode => 'Ни один узел не ответил';

  @override
  String get close => 'Закрыть';

  @override
  String get whitelistYourIp => 'Добавить ваш IP в белый список';

  @override
  String get whitelistWhyTitle => 'Зачем нужно подтверждать IP-адрес?';

  @override
  String get whitelistInfo =>
      'В целях безопасности и оптимизации сети ваш текущий IP-адрес должен быть добавлен в белый список перед доступом к серверам.\n\nПосле проверки:\n✓ Пинг и статус серверов будут отображаться корректно\n✓ Все серверы станут доступны\n✓ Скорость и стабильность соединения улучшатся\n\nЕсли IP-адрес вашей сети изменится, потребуется повторная проверка для нового адреса. Это не ошибка — проверка нужна только один раз при смене сети или IP-адреса.';

  @override
  String get reload => 'Обновить';

  @override
  String get openInBrowser => 'Открыть в браузере';

  @override
  String get openInApp => 'Открыть в LongyunVPN';

  @override
  String get resetSubscribeUrl => 'Сбросить ключ доступа';

  @override
  String get resetSubscribeUrlTip =>
      'Будут созданы новый ключ доступа устройства и учётные данные серверов. На других авторизованных устройствах может потребоваться обновление для продолжения работы. Продолжить?';

  @override
  String get resetSubscribeUrlSuccess =>
      'Ключ доступа сброшен и синхронизирован';

  @override
  String get connectAction => 'Подключить';

  @override
  String get disconnectAction => 'Отключить';

  @override
  String get orderHistory => 'История заказов';

  @override
  String get noOrders => 'Заказов пока нет';

  @override
  String get orderPending => 'Не оплачен';

  @override
  String get orderProcessing => 'Обработка';

  @override
  String get orderCancelled => 'Отменён';

  @override
  String get orderCompleted => 'Завершён';

  @override
  String get orderDiscounted => 'Зачтён';

  @override
  String get cancelOrder => 'Отменить заказ';

  @override
  String get orderCancelled_success => 'Заказ отменён';

  @override
  String get payNow => 'Оплатить';

  @override
  String get orderNotPaidYet =>
      'Этот заказ ещё не оплачен. Завершите оплату, чтобы активировать его.';

  @override
  String get orderProcessingHint =>
      'Платёж получен. Активируем тариф, это займёт немного времени.';

  @override
  String get orderWasCancelled => 'Этот заказ отменён.';

  @override
  String get visitWebsite => 'Наш сайт';

  @override
  String get forgotPassword => 'Забыли пароль?';

  @override
  String get resetPassword => 'Сброс пароля';

  @override
  String get resetPasswordSubtitle =>
      'Мы отправим код подтверждения на вашу почту.';

  @override
  String get newPassword => 'Новый пароль';

  @override
  String get resetPasswordSuccess => 'Пароль изменён. Теперь можно войти.';

  @override
  String get backToSignIn => 'Вернуться ко входу';

  @override
  String get rememberMe => 'Запомнить меня';

  @override
  String get subscriptionApplyFailed =>
      'Подписка загружена, но применить новые настройки не удалось. Повторите попытку.';

  @override
  String get subscriptionDownloadFailed =>
      'Не удалось загрузить подписку. Проверьте подключение к интернету и повторите попытку.';

  @override
  String get appTranslocatedTitle =>
      'Переместите LongyunVPN в папку «Программы»';

  @override
  String get appTranslocatedMessage =>
      'LongyunVPN открыт прямо из загрузок или образа диска, поэтому macOS запускает его из временной копии только для чтения. В таком режиме нельзя включить режим TUN, а автозапуск перестанет работать после перезагрузки.\n\nЗакройте приложение, перетащите LongyunVPN в папку «Программы» и откройте его оттуда.';

  @override
  String get quitAndMove => 'Закрыть и переместить';

  @override
  String get notNow => 'Не сейчас';

  @override
  String get proxyOnlyWarning =>
      'Только прокси. WebRTC может раскрыть IP вашего провайдера.';

  @override
  String get tunDnsWarning =>
      'Без строгой маршрутизации DNS может уходить к провайдеру даже при включённом TUN.';

  @override
  String get enableStrictTun => 'Включить TUN и строгую маршрутизацию';

  @override
  String get proxyRestoreFailed =>
      'Не удалось восстановить системный прокси. Проверьте его настройки.';

  @override
  String get leakTestMismatch =>
      'Адрес отличается от выходного IP VPN. Проверьте маршрутизацию и правила.';

  @override
  String get desktopKillSwitchDesc =>
      'Строгая маршрутизация действует, пока работает TUN. В Windows она также ограничивает DNS вне TUN. При остановке TUN защита отключается.';

  @override
  String get leakTestTitle => 'Тест на утечки';

  @override
  String get leakTestMenuDesc =>
      'Проверить, действительно ли трафик идёт через туннель';

  @override
  String get leakTestIntro =>
      'Проверяет выходной IP по сравнению с прямым IPv4/IPv6, WebRTC UDP STUN и маршрутом DNS.';

  @override
  String get leakTestRun => 'Запустить тест';

  @override
  String get leakTestRunning => 'Проверка…';

  @override
  String get leakTestNotConnected =>
      'VPN не подключён. Сначала подключитесь, затем запустите тест.';

  @override
  String get leakTestVerdictProtected =>
      'В завершённых проверках расхождений нет';

  @override
  String get leakTestVerdictLeak =>
      'Обнаружена утечка — трафик не идёт через VPN';

  @override
  String get leakTestVerdictWarn => 'Возможна утечка — проверьте детали ниже';

  @override
  String get leakTestVerdictError => 'Не удалось завершить тест (ошибка сети)';

  @override
  String get leakTestRowExitIp => 'Выходной IP (через VPN)';

  @override
  String get leakTestRowRealIp => 'IP без HTTP-прокси';

  @override
  String get leakTestRowIpv6 => 'Раскрытие IPv6';

  @override
  String get leakTestRowDns => 'DNS (Fake-IP / UDP:53)';

  @override
  String get leakTestRowStun => 'WebRTC / UDP STUN';

  @override
  String get leakTestDnsTunCaptured => 'Запрос вернул адрес Fake-IP';

  @override
  String get leakTestDnsMatchExit => 'DNS по UDP совпадает с выходным IP VPN';

  @override
  String get leakTestDnsBypassWarn =>
      'UDP:53 идёт в обход HTTP-прокси — включите TUN';

  @override
  String get leakTestStunBlocked =>
      'Прямой UDP заблокирован — утечки WebRTC STUN нет';

  @override
  String get leakTestStunTunneled => 'STUN UDP совпадает с выходным IP VPN';

  @override
  String get leakTestStunLeak =>
      'WebRTC STUN раскрывает реальный IP по UDP — включите TUN';

  @override
  String get leakTestSameAsReal => 'Совпадает с вашим реальным IP';

  @override
  String get leakTestDiffersFromReal => 'Отличается от вашего реального IP';

  @override
  String get leakTestTunCapturesAll => 'Адрес совпадает с выходным IP VPN';

  @override
  String get leakTestIpv6None => 'Нет результата IPv6';

  @override
  String get leakTestIpv6Exposed =>
      'Доступен публичный IPv6 — может обходить туннель';

  @override
  String get leakTestCouldNotDetermine => 'Не удалось определить';

  @override
  String get leakTestUdp53Blocked => 'UDP:53 заблокирован';

  @override
  String get leakTestUdpStunClosed => 'UDP 19302 закрыт';

  @override
  String get leakTestFootnote =>
      'Проверяет маскировку IP, IPv4/IPv6, Fake-IP/UDP:53 DNS и WebRTC STUN по UDP.';

  @override
  String get splitTunnelTitle => 'Раздельный туннель';

  @override
  String get splitTunnelMenuDesc => 'Выберите, какие приложения используют VPN';

  @override
  String get splitTunnelIntro =>
      'Пропускайте отдельные приложения мимо VPN или направляйте через него только выбранные. Сопоставление по имени процесса, работает на десктопе.';

  @override
  String get splitTunnelModeOff => 'Выкл.';

  @override
  String get splitTunnelModeExclude => 'Исключить выбранные';

  @override
  String get splitTunnelModeInclude => 'Только выбранные';

  @override
  String get splitTunnelModeOffDesc => 'Весь трафик идёт через VPN.';

  @override
  String get splitTunnelModeExcludeDesc =>
      'Приложения из списка идут мимо VPN, остальное — через VPN.';

  @override
  String get splitTunnelModeIncludeDesc =>
      'Через VPN идут только приложения из списка, остальное — напрямую.';

  @override
  String get splitTunnelAppsHeader => 'Приложения';

  @override
  String get splitTunnelAddTitle => 'Добавить процесс';

  @override
  String get splitTunnelAddHint => 'Имя процесса, напр. chrome.exe';

  @override
  String get splitTunnelEmptyList => 'Приложения ещё не добавлены.';

  @override
  String get splitTunnelFootnote =>
      'Введите точное имя процесса/исполняемого файла, как его сообщает система (например, «chrome.exe» в Windows, «Telegram» в macOS/Linux).';

  @override
  String get splitTunnelPickRunningApp => 'Выбрать запущенное приложение';

  @override
  String get splitTunnelFilterProcessesHint => 'Фильтр запущенных процессов…';

  @override
  String get splitTunnelNoMatchingApps =>
      'Нет подходящих запущенных приложений';

  @override
  String get orderCredited => 'Зачтено при апгрейде';

  @override
  String get orderCreditedHint =>
      'Сумма этого заказа зачтена в счёт другого обновления тарифа.';

  @override
  String get orderStatusUnknownHint =>
      'Не удалось проверить статус этого заказа. Попробуйте ещё раз.';

  @override
  String get statusTrafficExhausted => 'Трафик исчерпан';

  @override
  String get trafficExhaustedBannerHint =>
      'Весь трафик за текущий период израсходован. Сбросьте трафик или обновите тариф для подключения.';

  @override
  String get trafficExhaustedServersMessage =>
      'Доступный трафик по вашему тарифу израсходован.\nСбросьте трафик, дождитесь следующего сброса или обновите тариф.';

  @override
  String get deviceLimit => 'Лимит устройств';

  @override
  String get unlimited => 'Без ограничений';

  @override
  String get resetsToday => 'Сброс сегодня';

  @override
  String resetsInDays(Object count) {
    return 'Сброс через $count дн.';
  }

  @override
  String get resetsInOneDay => 'Сброс через 1 день';

  @override
  String get dailyTraffic => 'Трафик по дням';

  @override
  String get hideChart => 'Скрыть график';

  @override
  String get announcements => 'Объявления';

  @override
  String get offlineCachedJustNow => 'Офлайн · Кэшировано только что';

  @override
  String offlineCachedMinutesAgo(Object count) {
    return 'Офлайн · Кэш $count мин назад';
  }

  @override
  String offlineCachedHoursAgo(Object count) {
    return 'Офлайн · Кэш $count ч назад';
  }

  @override
  String offlineCachedDaysAgo(Object count) {
    return 'Офлайн · Кэш $count дн. назад';
  }

  @override
  String get offlineCachedSnapshot => 'Офлайн · Кэшированные данные';

  @override
  String get resumePayment => 'Продолжить оплату';

  @override
  String get paymentReceivedUpdatingAccess =>
      'Оплата получена · Обновление доступа…';

  @override
  String get accessSyncFailedHint =>
      'Оплата подтверждена, но профиль аккаунта ещё не обновился.';

  @override
  String get retrySync => 'Повторить синхронизацию';

  @override
  String get planSwitchConfirm =>
      'Переход на другой тариф заменит текущую активную подписку по правилам апгрейда. Продолжить?';

  @override
  String get scanWithPaymentApp =>
      'Отсканируйте код в платёжном приложении для завершения оплаты:';

  @override
  String get applyCoupon => 'Применить';

  @override
  String couponApplied(Object name) {
    return 'Купон применён: $name';
  }

  @override
  String get planPrice => 'Стоимость тарифа';

  @override
  String get couponDiscount => 'Скидка по купону';

  @override
  String get paymentFee => 'Комиссия оплаты';

  @override
  String paymentFeeLabel(Object fee) {
    return 'Комиссия: $fee';
  }

  @override
  String get totalLabel => 'Итого';

  @override
  String get commissionLabel => 'Комиссия';

  @override
  String get preferencesSaved => 'Настройки сохранены';

  @override
  String get home => 'Главная';

  @override
  String get buyPlan => 'Тарифы';

  @override
  String get nodes => 'Серверы';

  @override
  String get traffic => 'Трафик';

  @override
  String get inviteAndEarn => 'Партнёрка';

  @override
  String get support => 'Поддержка';

  @override
  String get notConnected => 'Не подключено';

  @override
  String get ruleMode => 'По правилам';

  @override
  String get globalMode => 'Глобальный';

  @override
  String get tunMode => 'TUN-режим';

  @override
  String get switchNode => 'Сменить сервер';

  @override
  String get downloadSpeed => 'Скорость загрузки';

  @override
  String get uploadSpeed => 'Скорость отдачи';

  @override
  String get smartConnect => 'Автовыбор';

  @override
  String get untested => 'Не проверено';

  @override
  String get noNodeSelected => 'Сервер не выбран';

  @override
  String get viewAllNodes => 'Все серверы';

  @override
  String get logOutConfirm =>
      'Выйти из аккаунта и удалить синхронизированный профиль подписки на этом устройстве?';

  @override
  String get subscriptionRefreshed => 'Подписка обновлена';

  @override
  String get dailyUsageHistory => 'История трафика по дням';

  @override
  String get sessionTraffic => 'Трафик за сессию';

  @override
  String get giftCardTitle => 'Подарочная карта';

  @override
  String get collapseSidebar => 'Свернуть меню';

  @override
  String get expandSidebar => 'Развернуть меню';

  @override
  String get privacyPolicy => 'Политика конфиденциальности';

  @override
  String get termsOfService => 'Условия использования';

  @override
  String get legalAndPrivacy => 'Правовая информация и конфиденциальность';

  @override
  String get agreeToPoliciesLabel => 'Я принимаю';

  @override
  String get andWord => 'и';

  @override
  String get pleaseAgreeToPolicies =>
      'Чтобы продолжить, примите Условия использования и Политику конфиденциальности.';

  @override
  String get vpnDisclosureTitle => 'Уведомление о VPN и конфиденциальности';

  @override
  String get vpnDisclosureBody =>
      'LongyunVPN использует системный Android VpnService для создания зашифрованного туннеля на уровне устройства. Мы не ведём журналы посещений и не перенаправляем трафик в рекламных целях. Email аккаунта и данные подписки используются только для авторизации и работы сервиса.';

  @override
  String get deleteAccount => 'Удалить аккаунт';

  @override
  String get deleteAccountSubtitle =>
      'Навсегда удалить аккаунт и связанные с ним данные';

  @override
  String get deleteAccountConfirmTitle => 'Удалить аккаунт?';

  @override
  String deleteAccountConfirmBody(Object email) {
    return 'Будет отправлен запрос на безвозвратное удаление аккаунта $email. Профиль, активные сеансы и данные подписки будут полностью удалены в течение 72 часов. Это действие необратимо.';
  }

  @override
  String get deleteAccountSubmitted =>
      'Запрос на удаление аккаунта отправлен. Вы вышли из системы.';

  @override
  String get deleteAccountSubmitFailed =>
      'Не удалось отправить запрос автоматически. Вы можете удалить аккаунт на нашем сайте.';

  @override
  String get openWebDeletionPage => 'Открыть страницу удаления';

  @override
  String get playStorePlanManagementHint =>
      'Подписка управляется через ваш аккаунт LongyunVPN. Нажмите «Обновить» после внесения изменений для синхронизации доступа.';

  @override
  String get subscriptionStatusTitle => 'Статус подписки';

  @override
  String get generalSection => 'Основные';

  @override
  String get connectionSection => 'Подключение';

  @override
  String get diagnosticsAndMoreSection => 'Диагностика и прочее';

  @override
  String get blockQuic => 'Блокировать QUIC (HTTP/3)';

  @override
  String get blockQuicDesc =>
      'Блокирует UDP-порт 443 в режимах «По правилам» и «Глобальный». Приложения могут перейти на TCP.';

  @override
  String get accountAndSecuritySection => 'Аккаунт и безопасность';

  @override
  String get activeSessions => 'Активные сеансы';

  @override
  String get changePassword => 'Сменить пароль';

  @override
  String get expiryEmailReminders => 'Email-напоминания об истечении';

  @override
  String get lowTrafficEmailReminders => 'Email-напоминания о трафике';

  @override
  String get subscriptionCountdown => 'До окончания подписки';

  @override
  String get countdownDays => 'ДНЕЙ';

  @override
  String get countdownHours => 'ЧАСОВ';

  @override
  String get countdownMinutes => 'МИН';

  @override
  String get countdownSeconds => 'СЕК';

  @override
  String get vpnDisclosureBodyDesktop =>
      'LongyunVPN создаёт зашифрованный прокси- или TUN-туннель на вашем компьютере для приватного и безопасного подключения. Мы не ведём журналы просмотров и не перенаправляем трафик для рекламы.';

  @override
  String get systemProxyDescDesktop =>
      'Настроить системный прокси ОС для маршрутизации трафика через LongyunVPN';

  @override
  String get systemProxyFailed => 'Не удалось включить системный прокси';

  @override
  String get invalidFormatTip => 'Неверный формат';

  @override
  String get loopbackToolMissing => 'Утилита обратной петли не найдена';
}

-- Конфигурация Jitsi Meet с LDAP авторизацией и записью

VirtualHost "meet.jitsi"
    -- включить аутентификацию
    authentication = "internal_hashed"
    -- включить SSL
    ssl = {
        key = "/config/certs/meet.jitsi.key";
        certificate = "/config/certs/meet.jitsi.crt";
    }
    speakerstats_component = "speakerstats.meet.jitsi"
    conference_duration_component = "conferenceduration.meet.jitsi"
    -- AVModeration
    av_moderation_component = "avmoderation.meet.jitsi"
    -- Lobby
    main_muc = "conference.meet.jitsi"
    lobby_muc = "lobby.meet.jitsi"
    breakout_rooms_muc = "breakout.meet.jitsi"
    room_metadata_component = "metadata.meet.jitsi"
    -- Recording
    av_moderation_component = "avmoderation.meet.jitsi"

VirtualHost "auth.meet.jitsi"
    ssl = {
        key = "/config/certs/auth.meet.jitsi.key";
        certificate = "/config/certs/auth.meet.jitsi.crt";
    }
    modules_enabled = {
        "limits_exception";
    }
    authentication = "internal_hashed"

VirtualHost "guest.meet.jitsi"
    authentication = "anonymous"
    allow_empty_token = true
    c2s_require_encryption = false
    modules_enabled = {
        "speakerstats";
        "turncredentials";
        "conference_duration";
        "end_conference";
        "muc_lobby_rooms";
        "muc_breakout_rooms";
        "av_moderation";
        "room_metadata";
    }
    main_muc = "conference.meet.jitsi"
    lobby_muc = "lobby.meet.jitsi"
    breakout_rooms_muc = "breakout.meet.jitsi"
    speakerstats_component = "speakerstats.meet.jitsi"
    conference_duration_component = "conferenceduration.meet.jitsi"
    av_moderation_component = "avmoderation.meet.jitsi"
    room_metadata_component = "metadata.meet.jitsi"

VirtualHost "recorder.meet.jitsi"
    modules_enabled = {
        "ping";
    }
    authentication = "internal_hashed"

Component "conference.meet.jitsi" "muc"
    restrict_room_creation = false
    storage = "memory"
    modules_enabled = {
        "muc_meeting_id";
        "muc_domain_mapper";
        "polls";
        "muc_rate_limit";
        "muc_breakout_rooms";
    }
    admins = { "focus@auth.meet.jitsi", "jvb@auth.meet.jitsi" }
    muc_room_locking = false
    muc_room_default_public_jids = true

Component "breakout.meet.jitsi" "muc"
    restrict_room_creation = false
    storage = "memory"
    modules_enabled = {
        "muc_meeting_id";
        "muc_domain_mapper";
        "muc_rate_limit";
    }
    admins = { "focus@auth.meet.jitsi" }
    muc_room_locking = false
    muc_room_default_public_jids = true

Component "internal-muc.meet.jitsi" "muc"
    storage = "memory"
    modules_enabled = {
        "ping";
    }
    admins = { "focus@auth.meet.jitsi", "jvb@auth.meet.jitsi" }
    muc_room_locking = false
    muc_room_default_public_jids = true

Component "lobby.meet.jitsi" "muc"
    storage = "memory"
    restrict_room_creation = false
    modules_enabled = {
        "muc_rate_limit";
        "polls";
    }
    muc_room_locking = false
    muc_room_default_public_jids = true

Component "speakerstats.meet.jitsi" "speakerstats_component"
    muc_component = "conference.meet.jitsi"

Component "conferenceduration.meet.jitsi" "conference_duration_component"
    muc_component = "conference.meet.jitsi"

Component "avmoderation.meet.jitsi" "av_moderation_component"
    muc_component = "conference.meet.jitsi"

Component "metadata.meet.jitsi" "room_metadata_component"
    muc_component = "conference.meet.jitsi"
    breakout_rooms_component = "breakout.meet.jitsi"

Component "focus.meet.jitsi"
    component_secret = "s3cr37"

Component "jvb.meet.jitsi"
    component_secret = "s3cr37"

-- Настройки для записи
Component "jibri-brewery.meet.jitsi" "muc"
    storage = "memory"
    modules_enabled = {
        "ping";
    }
    admins = { "focus@auth.meet.jitsi", "jvb@auth.meet.jitsi" }
    muc_room_locking = false
    muc_room_default_public_jids = true

-- Глобальные модули
modules_enabled = {
    -- Generally required
        "roster"; -- Allow users to have a roster. Recommended ;)
        "saslauth"; -- Authentication for clients and servers. Recommended if you want to log in.
        "tls"; -- Add support for secure TLS on c2s/s2s connections
        "dialback"; -- s2s dialback support
        "disco"; -- Service discovery

    -- Not essential, but recommended
        "carbons"; -- Keep multiple clients in sync
        "pep"; -- Enables users to publish their mood, activity, playing music and more
        "private"; -- Private XML storage (for room bookmarks, etc.)
        "blocklist"; -- Allow users to block communications with other users
        "vcard"; -- Allow users to set vCards

    -- These are commented by default as they have a performance impact
        --"privacy"; -- Support privacy lists
        --"compression"; -- Stream compression

    -- Nice to have
        "version"; -- Replies to server version requests
        "uptime"; -- Report how long server has been running
        "time"; -- Let others know the time here on this server
        "ping"; -- Replies to XMPP pings with pongs
        "register"; -- Allow users to register on this server using a client and change passwords
        "mam"; -- Store messages in an archive and allow users to access it

    -- Admin interfaces
        "admin_adhoc"; -- Allows administration via an XMPP client that supports ad-hoc commands
        --"admin_telnet"; -- Opens telnet console interface on localhost port 5582

    -- HTTP modules
        "bosh"; -- Enable BOSH clients, aka "Jabber over HTTP"
        "websocket"; -- XMPP over WebSockets
        "http_files"; -- Serve static files from a directory over HTTP

    -- Other specific functionality
        --"limits"; -- Enable bandwidth limiting for XMPP connections
        --"groups"; -- Shared roster support
        --"server_contact_info"; -- Publish contact information for this service
        --"announce"; -- Send announcement to all online users
        --"welcome"; -- Welcome users who register accounts
        --"watchregistrations"; -- Alert admins of registrations
        --"motd"; -- Send a message of the day to users
};

-- Настройки для записи встреч
recording_enabled = true
max_recording_duration = 3600 -- 1 час в секундах
recording_base_url = "http://localhost:8000/recordings/"

-- Настройки LDAP для подключения к внешнему серверу
ldap = {
    hostname = "your-ldap-server.com";
    bind_dn = "cn=admin,dc=yourcompany,dc=com";
    bind_password = "your_ldap_password";
    base_dn = "dc=yourcompany,dc=com";
    filter = "(uid=%s)";
    scope = "subtree";
    secure = false;
    use_tls = false;
}

-- Логирование
log = {
    info = "/config/prosody.log"; -- Change 'info' to 'debug' for verbose logging
    error = "/config/prosody.err";
    -- "*syslog"; -- Uncomment this for logging to syslog
    -- "*console"; -- Log to the console, useful for debugging with daemonize=false
}

-- Позволить подключение клиентов в plaintext для локальных подключений
c2s_require_encryption = false
s2s_require_encryption = false
allow_registration = false

-- Настройки сертификатов
certificates = "certs"

-- Порты
c2s_ports = { 5222 }
s2s_ports = { 5269 }
http_ports = { 5280 }
https_ports = { 5281 }

-- Интерфейсы для прослушивания
c2s_interfaces = { "*" }
s2s_interfaces = { "*" }
http_interfaces = { "*" }
https_interfaces = { "*" }

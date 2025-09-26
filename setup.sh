#!/bin/bash

echo "Настройка корпоративной подсистемы видеоконференций и чата"
echo "=========================================================="

# Создание директорий для Jitsi Meet
echo "Создание директорий для Jitsi Meet..."
mkdir -p jitsi/web/{letsencrypt,certs}
mkdir -p jitsi/prosody/{config,prosody-plugins-custom}
mkdir -p jitsi/jicofo
mkdir -p jitsi/jvb
mkdir -p jitsi/jibri
mkdir -p jitsi/recordings
mkdir -p jitsi/transcripts

# Создание директорий для Rocket.Chat
echo "Создание директорий для Rocket.Chat..."
mkdir -p rocketchat/uploads
mkdir -p rocketchat/data/db
mkdir -p rocketchat/data/dump

# Установка прав доступа
echo "Установка прав доступа..."
chmod -R 755 jitsi/
chmod -R 755 rocketchat/

# Создание файла конфигурации Jibri для финализации записей
echo "Создание скрипта финализации записей..."
mkdir -p jitsi/jibri/config
cat > jitsi/jibri/config/finalize.sh << 'EOF'
#!/bin/bash

RECORDINGS_DIR="/tmp/recordings"
FINAL_DIR="/tmp/recordings/final"

# Создание директории для финальных записей
mkdir -p "$FINAL_DIR"

# Обработка всех записей
for recording in "$RECORDINGS_DIR"/*.mp4; do
    if [ -f "$recording" ]; then
        filename=$(basename "$recording")
        echo "Обработка записи: $filename"
        
        # Перемещение в финальную директорию
        mv "$recording" "$FINAL_DIR/"
        
        echo "Запись $filename обработана и перемещена в $FINAL_DIR"
    fi
done

echo "Обработка записей завершена"
EOF

chmod +x jitsi/jibri/config/finalize.sh

# Создание файла с примером конфигурации Prosody для LDAP
echo "Создание конфигурации Prosody для LDAP..."
mkdir -p jitsi/prosody/prosody-plugins-custom
cat > jitsi/prosody/prosody-plugins-custom/ldap_auth.cfg.lua << 'EOF'
-- LDAP Authentication Configuration
authentication = "ldap2"
ldap_server = "openldap"
ldap_rootdn = "cn=admin,dc=company,dc=com"
ldap_password = "admin_pass"
ldap_base = "dc=company,dc=com"
ldap_filter = "(uid=%s)"
ldap_scope = "subtree"
ldap_tls = false
ldap_mode = "bind"
EOF

echo ""
echo "Настройка завершена!"
echo "==================="
echo ""
echo "Следующие шаги:"
echo "1. Отредактируйте environment.env и укажите данные вашего LDAP сервера:"
echo "   - LDAP_HOST=your-ldap-server.com"
echo "   - LDAP_BASE_DN=dc=yourcompany,dc=com"
echo "   - LDAP_BIND_DN=cn=admin,dc=yourcompany,dc=com"
echo "   - LDAP_BIND_PASSWORD=your_ldap_password"
echo "2. Запустите систему: docker-compose up -d"
echo ""
echo "Доступ к сервисам:"
echo "- Jitsi Meet: http://localhost:8000"
echo "- Rocket.Chat: http://localhost:3000"
echo ""
echo "Настройка LDAP:"
echo "1. В Rocket.Chat: Administration → LDAP"
echo "2. Импортируйте настройки из rocketchat-ldap-config.json"
echo "3. Для Jitsi: настройте LDAP в конфигурации Prosody"
echo ""
echo "Не забудьте изменить пароли по умолчанию!"
EOF

# Настройка подключения к внешнему LDAP серверу

## Конфигурация для внешнего LDAP сервера

Система настроена для подключения к существующему LDAP серверу вместо создания собственного OpenLDAP.

## Настройка переменных окружения

Отредактируйте файл `environment.env` и укажите данные вашего LDAP сервера:

```bash
# Внешний LDAP сервер настройки
LDAP_HOST=your-ldap-server.com          # Адрес вашего LDAP сервера
LDAP_PORT=389                           # Порт LDAP (обычно 389 или 636 для SSL)
LDAP_SSL_PORT=636                       # Порт LDAP SSL
LDAP_ORGANISATION=YourCompany           # Название организации
LDAP_DOMAIN=yourcompany.com             # Домен организации
LDAP_BASE_DN=dc=yourcompany,dc=com      # Базовый DN для поиска
LDAP_BIND_DN=cn=admin,dc=yourcompany,dc=com  # DN для подключения
LDAP_BIND_PASSWORD=your_ldap_password    # Пароль для подключения
LDAP_USER_SEARCH_FILTER=(objectclass=inetOrgPerson)  # Фильтр поиска пользователей
LDAP_USER_SEARCH_FIELD=uid              # Поле для поиска пользователей
LDAP_GROUP_FILTER=(objectclass=posixGroup)  # Фильтр поиска групп
LDAP_GROUP_SEARCH_FIELD=cn              # Поле для поиска групп
LDAP_ENCRYPTION=plain                   # Тип шифрования (plain, tls, ssl)
LDAP_TLS=false                          # Использовать TLS
```

## Настройка Rocket.Chat

1. **Импорт конфигурации LDAP:**
   - Откройте файл `rocketchat-ldap-config.json`
   - Замените `your-ldap-server.com` на адрес вашего сервера
   - Замените `dc=yourcompany,dc=com` на ваш базовый DN
   - Замените `your_ldap_password` на пароль подключения

2. **Настройка в веб-интерфейсе:**
   - Откройте Rocket.Chat: http://localhost:3000
   - Войдите как администратор
   - Перейдите в Administration → LDAP
   - Введите настройки подключения:
     - **Host**: адрес вашего LDAP сервера
     - **Port**: 389 (или 636 для SSL)
     - **Base DN**: dc=yourcompany,dc=com
     - **Bind DN**: cn=admin,dc=yourcompany,dc=com
     - **Bind Password**: ваш пароль LDAP

3. **Настройка полей пользователей:**
   - **Username Field**: uid
   - **Email Field**: mail
   - **Name Field**: cn
   - **First Name Field**: givenName
   - **Last Name Field**: sn

## Настройка Jitsi Meet

1. **Конфигурация Prosody:**
   - Отредактируйте файл `jitsi-config.cfg.lua`
   - Замените настройки LDAP на данные вашего сервера:
   ```lua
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
   ```

2. **Копирование конфигурации в контейнер:**
   ```bash
   docker-compose exec prosody cp /path/to/jitsi-config.cfg.lua /config/conf.d/
   docker-compose restart prosody
   ```

## Проверка подключения

### Тест подключения к LDAP:
```bash
# Проверка доступности сервера
telnet your-ldap-server.com 389

# Тест поиска пользователей
ldapsearch -x -H ldap://your-ldap-server.com:389 \
  -D "cn=admin,dc=yourcompany,dc=com" \
  -w your_ldap_password \
  -b "dc=yourcompany,dc=com" \
  "(objectclass=inetOrgPerson)"
```

### Проверка в Rocket.Chat:
1. Перейдите в Administration → LDAP
2. Нажмите "Test Connection"
3. Проверьте логи на наличие ошибок

### Проверка в Jitsi:
1. Попробуйте войти с учетными данными LDAP
2. Проверьте логи Prosody:
   ```bash
   docker-compose logs prosody
   ```

## Типичные проблемы и решения

### Ошибка подключения к LDAP
- Проверьте доступность сервера: `ping your-ldap-server.com`
- Проверьте порт: `telnet your-ldap-server.com 389`
- Убедитесь в правильности DN и пароля

### Пользователи не синхронизируются
- Проверьте фильтры поиска в конфигурации
- Убедитесь что пользователи находятся в правильном DN
- Проверьте права доступа для bind DN

### Проблемы с группами
- Убедитесь что группы имеют правильный objectClass
- Проверьте атрибуты memberUid в группах
- Настройте правильные фильтры для групп

## Безопасность

⚠️ **Важные моменты безопасности:**

1. **Используйте SSL/TLS** для подключения к LDAP:
   ```bash
   LDAP_ENCRYPTION=tls
   LDAP_TLS=true
   LDAP_PORT=636
   ```

2. **Ограничьте права** bind DN только необходимыми операциями

3. **Используйте сильные пароли** для подключения

4. **Настройте firewall** для ограничения доступа к LDAP серверу

## Примеры конфигурации для разных LDAP серверов

### Active Directory
```bash
LDAP_HOST=ad.company.com
LDAP_BASE_DN=dc=company,dc=com
LDAP_BIND_DN=CN=ServiceAccount,OU=ServiceAccounts,DC=company,DC=com
LDAP_USER_SEARCH_FILTER=(objectClass=user)
LDAP_USER_SEARCH_FIELD=sAMAccountName
LDAP_GROUP_FILTER=(objectClass=group)
```

### OpenLDAP
```bash
LDAP_HOST=ldap.company.com
LDAP_BASE_DN=dc=company,dc=com
LDAP_BIND_DN=cn=admin,dc=company,dc=com
LDAP_USER_SEARCH_FILTER=(objectClass=inetOrgPerson)
LDAP_USER_SEARCH_FIELD=uid
LDAP_GROUP_FILTER=(objectClass=posixGroup)
```

### FreeIPA
```bash
LDAP_HOST=ipa.company.com
LDAP_BASE_DN=dc=company,dc=com
LDAP_BIND_DN=uid=admin,cn=users,cn=accounts,dc=company,dc=com
LDAP_USER_SEARCH_FILTER=(objectClass=person)
LDAP_USER_SEARCH_FIELD=uid
LDAP_GROUP_FILTER=(objectClass=group)
```

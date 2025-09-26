# Быстрый запуск корпоративной системы

## Пошаговая инструкция

### 1. Подготовка системы

```bash
# Клонирование или создание директории проекта
mkdir corporate-system && cd corporate-system

# Копирование всех файлов проекта в эту директорию
# docker-compose.yml, environment.env, setup.sh и др.

# Делаем setup.sh исполняемым и запускаем
chmod +x setup.sh
./setup.sh
```

### 2. Настройка переменных окружения

Отредактируйте файл `environment.env`:

```bash
# Обязательно измените:
DOCKER_HOST_ADDRESS=ВАШ_IP_АДРЕС
LDAP_ADMIN_PASSWORD=ваш_безопасный_пароль
ADMIN_PASS=пароль_для_rocketchat
```

### 3. Запуск системы

```bash
# Запуск всех сервисов
docker-compose up -d

# Проверка статуса
docker-compose ps

# Просмотр логов
docker-compose logs -f
```

### 4. Импорт структуры LDAP

```bash
# Ожидание запуска OpenLDAP (около 30 секунд)
sleep 30

# Импорт структуры каталога
docker-compose exec openldap ldapadd -x -D "cn=admin,dc=company,dc=com" \
  -w admin_pass -f /container/service/slapd/assets/config/bootstrap/ldif/custom/ldap-structure.ldif
```

### 5. Настройка Rocket.Chat

1. Откройте http://localhost:3000
2. Пройдите начальную настройку
3. Войдите как администратор (admin/changeme)
4. Перейдите в Administration → LDAP
5. Импортируйте настройки из файла `rocketchat-ldap-config.json`

### 6. Проверка Jitsi Meet

1. Откройте http://localhost:8000
2. Создайте комнату
3. Проверьте функцию записи (кнопка Record)

### 7. Управление пользователями

1. Откройте phpLDAPadmin: http://localhost:8080
2. Войдите: `cn=admin,dc=company,dc=com` / `admin_pass`
3. Добавьте пользователей в соответствующие группы

## Тестовые учетные записи

По умолчанию создаются следующие пользователи:

- **admin** / **admin_pass** - Администратор
- **demo-user** / **demo_pass** - Обычный пользователь  
- **manager** / **manager_pass** - Менеджер

## Порты сервисов

- **8000** - Jitsi Meet (HTTP)
- **8443** - Jitsi Meet (HTTPS)
- **3000** - Rocket.Chat
- **8080** - phpLDAPadmin
- **389** - OpenLDAP
- **10000/udp** - Jitsi Video Bridge

## Проверка работоспособности

### Jitsi Meet
```bash
curl -f http://localhost:8000 && echo "Jitsi OK"
```

### Rocket.Chat
```bash
curl -f http://localhost:3000 && echo "Rocket.Chat OK"
```

### LDAP
```bash
docker-compose exec openldap ldapsearch -x -b "dc=company,dc=com" -s base
```

## Устранение проблем

### Сброс пароля администратора Rocket.Chat
```bash
docker-compose exec rocketchat mongo --eval "
  use rocketchat;
  db.users.update(
    {username: 'admin'}, 
    {\$set: {services: {password: {bcrypt: '$2a$10$n9CM8OgInDlwpvjLKLPML.eizXIzLlRtgCh3GRLafOdR9ldAUh/KG'}}}}
  )
"
# Новый пароль: admin123
```

### Перезапуск отдельного сервиса
```bash
docker-compose restart jitsi-web
docker-compose restart rocketchat
docker-compose restart openldap
```

### Просмотр логов конкретного сервиса
```bash
docker-compose logs -f jitsi-web
docker-compose logs -f prosody
docker-compose logs -f rocketchat
```

### Очистка и полный перезапуск
```bash
docker-compose down -v
docker-compose up -d
```

## Резервное копирование

### Данные для бэкапа:
- `./rocketchat/data/` - База данных Rocket.Chat
- `./ldap/database/` - База данных LDAP
- `./jitsi/recordings/` - Записи встреч
- Конфигурационные файлы

### Команда бэкапа:
```bash
tar -czf backup-$(date +%Y%m%d).tar.gz \
  rocketchat/data ldap/database jitsi/recordings \
  *.yml *.env *.json *.ldif
```

## Безопасность

⚠️ **Перед продакшн использованием:**

1. Смените все пароли по умолчанию
2. Настройте SSL сертификаты
3. Ограничьте доступ к портам
4. Настройте резервное копирование
5. Обновите образы контейнеров
6. Настройте мониторинг

## Поддержка

При возникновении проблем:
1. Проверьте логи сервисов
2. Убедитесь в правильности настройки сети
3. Проверьте доступность портов
4. Проверьте правильность паролей и настроек

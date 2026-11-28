# ЮрЗабота — Сайт юриста Анны Королёвой

Современный лендинг с админкой для управления новостями, красивыми анимациями и безопасной авторизацией.

## 🏗 Архитектура

```
yrzabota/
├── frontend/          # Vite + Vanilla TypeScript + GSAP
│   ├── src/
│   │   ├── scripts/
│   │   │   ├── components/    # Header, Hero, Services, About, Prices, News, Contacts, Footer, Auth, Admin
│   │   │   ├── utils/         # API, Auth, Toast, ScrollReveal, GSAP, Validation
│   │   │   └── main.ts        # Entry point
│   │   └── styles/main.css    # Design system + all styles
│   ├── public/                # Static assets (images, favicon)
│   ├── index.html
│   ├── admin.html             # Admin panel page
│   └── package.json
├── backend/                   # PocketBase (Go + SQLite)
│   ├── pb_migrations/         # Database migrations (users, news, contacts)
│   ├── pb_hooks/              # Business logic hooks
│   ├── Dockerfile
│   └── fly.toml               # Fly.io deployment config
├── .github/workflows/         # CI/CD + CodeQL + CodeRabbit
├── docker-compose.yml         # Local development
└── README.md
```

## ✨ Особенности

### Фронтенд
- **Современный стек**: Vite + TypeScript + GSAP (анимации)
- **Дизайн-система**: CSS Custom Properties, адаптивная типографика (Inter + Space Grotesk)
- **Анимации**: Scroll-triggered reveal, параллакс, счетчики, hover-эффекты
- **Доступность**: Семантический HTML, ARIA, фокус-менеджмент, prefers-reduced-motion
- **Производительность**: Ленивая загрузка изображений, код-сплиттинг, предзагрузка шрифтов

### Бэкенд (PocketBase)
- **Готовый BaaS**: Auth, БД (SQLite), Realtime API, Админка из коробки
- **Безопасность**: JWT токены, HttpOnly куки, ролевой доступ (admin/user)
- **Данные не в браузере**: Все юзеры и новости только в БД на сервере
- **Админка для папы**: UI по адресу `https://your-pb.com/_/` — вход по email/паролю, управление новостями визуально

### CI/CD и безопасность
- **GitHub Actions**: Линт, типы, билд, тесты, Docker
- **CodeQL**: Статический анализ безопасности (JS/TS) — ищет XSS, инъекции, секреты
- **CodeRabbit**: AI code review в PR (бесплатно для приватных репо)
- **Dependency Review**: Проверка лицензий и уязвимостей в зависимостях

## 🚀 Быстрый старт (локально)

### Предварительные требования
- Docker + Docker Compose
- Node.js 20+ (для фронтенда вне Docker)

### Запуск одной командой
```bash
# Клонируем репозиторий
git clone <your-repo>
cd yrzabota

# Поднимаем всё (фронтенд на :3000, бэкенд на :8090)
docker-compose up -d

# Фронтенд: http://localhost:3000
# PocketBase админка: http://localhost:8090/_/
# API: http://localhost:8090/api/
```

### Ручной запуск (для разработки)
```bash
# Бэкенд
cd backend
docker build -t yrzabota-pb .
docker run -p 8090:8090 -v $(pwd)/pb_data:/pb_data yrzabota-pb

# Фронтенд (в другом терминале)
cd frontend
npm install
npm run dev
```

## 🔐 Создание админа для папы

После первого запуска PocketBase:

1. Откройте `http://localhost:8090/_/` (или продакшн URL)
2. Нажмите «Create account» — создайте аккаунт для себя (главный админ)
3. В интерфейсе PocketBase: Collections → users → создайте запись для папы:
   - Email: `papa@example.com`
   - Password: (надежный пароль)
   - Name: `Папа`
   - Role: `admin`
4. Папа заходит в админку по ссылке, логинится и видит только «News» — может создавать/редактировать/удалять

## 🌐 Деплой в продакшн

### Вариант 1: Railway (проще всего для PocketBase)
1. Создайте репозиторий на GitHub
2. В Railway: New Project → Deploy from GitHub → выберите репозиторий
3. Root Directory: `/backend`
4. Railway сам найдет `Dockerfile` и задеплоит
5. Добавьте Volume для `/pb_data` (Settings → Volumes)
6. Получите публичный URL: `https://yrzabota-pb.railway.app`

### Вариант 2: Fly.io (бесплатный тир щедрый)
```bash
cd backend
flyctl launch --config fly.toml
flyctl volumes create pb_data --size 1
flyctl deploy
```

### Фронтенд на Vercel
1. В Vercel: Add New Project → Import Git Repository
2. Root Directory: `frontend`
3. Framework Preset: Vite
4. Environment Variables:
   - `VITE_API_URL` = `https://your-pb-url.railway.app`
   - `VITE_PB_URL` = `https://your-pb-url.railway.app`
5. Deploy!

### Настройка домена
- `yrzabota.ru` → Vercel (фронтенд)
- `api.yrzabota.ru` → Railway/Fly.io (PocketBase)
- Настройте CORS в PocketBase: Settings → CORS → добавьте `https://yrzabota.ru`

## 🔧 Переменные окружения

### Frontend (.env.local для разработки)
```env
VITE_API_URL=http://localhost:8090
VITE_PB_URL=http://localhost:8090
```

### Production (в Vercel Dashboard)
```env
VITE_API_URL=https://api.yrzabota.ru
VITE_PB_URL=https://api.yrzabota.ru
```

## 📁 Структура контента

### Новости (управляются папой в админке)
Каждая новость имеет:
- Заголовок, Slug (URL), Категория
- Краткое описание (для карточки)
- Полный текст (HTML, поддерживается редактор)
- Изображение обложки (авто-ресайз: 80x45, 400x225, 800x450, 1200x675)
- Статус: Опубликовано / Черновик

### Услуги и цены
Редактируются в коде (`frontend/src/scripts/components/Services.ts`, `Prices.ts`) — это статический контент, меняется редко.

### Контакты и соцсети
В `frontend/src/scripts/utils/config.ts` — секция `social` и `contact`.

## 🛡 Безопасность

- **Auth токены**: Хранятся в localStorage (только на клиенте), отправляются в `Authorization: Bearer` заголовке
- **PocketBase правила**: `listRule`, `viewRule`, `createRule` на уровне коллекций
- **Админка**: Доступна только пользователям с `role = 'admin'`
- **CORS**: Настроен только для вашего домена
- **Rate limiting**: Встроен в PocketBase
- **HTTPS**: Принудительный на Vercel/Railway/Fly.io

## 🤖 AI Code Review (CodeRabbit)

1. Зайдите на [coderabbit.ai](https://coderabbit.ai)
2. Авторизуйтесь через GitHub
3. Добавьте репозиторий
4. Теперь каждый PR будет ревьюиться ИИ — найдет баги, предложит улучшения, проверит безопасность

## 📝 Полезные команды

```bash
# Линт и типы
cd frontend && npm run lint

# Форматирование
cd frontend && npm run format

# Продакшн билд
cd frontend && npm run build

# Превью билда
cd frontend && npm run preview

# PocketBase миграции (локально)
cd backend && docker run --rm -v $(pwd)/pb_data:/pb_data -v $(pwd)/pb_migrations:/pb/pb_migrations yrzabota-pb migrate

# Бэкап БД (SQLite файл)
cp backend/pb_data/data.db backup-$(date +%F).db
```

## 📸 Скриншоты

Добавьте сюда скриншоты после деплоя:
- Главная страница (Hero, Services, About, Prices, News, Contacts)
- Админка PocketBase (News management)
- Модалка авторизации

## 🤝 Вклад в проект

1. Fork репозитория
2. Создайте ветку: `git checkout -b feature/amazing-feature`
3. Коммитьте: `git commit -m 'Add amazing feature'`
4. Пушьте: `git push origin feature/amazing-feature`
5. Откройте Pull Request

## 📄 Лицензия

MIT License — используйте свободно для своих проектов.

---

**Сделано с ❤️ для мамы-юриста Анны Королёвой**

*Вопросы? Открывайте Issue или пишите в Telegram: @your_username*
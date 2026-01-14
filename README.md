# Habitum 📱

Una aplicación de hábitos elegante y minimalista para iOS, inspirada en apps premium como *Things*, *Streaks* y *Habitify*.

![iOS 17+](https://img.shields.io/badge/iOS-17%2B-blue)
![SwiftUI](https://img.shields.io/badge/SwiftUI-5.0-orange)
![Supabase](https://img.shields.io/badge/Backend-Supabase-green)

---

## ✨ Características

- 📋 **Gestión de hábitos**: Crear, editar y completar hábitos diarios
- 📅 **Vista por día**: Selector de días horizontal con navegación fluida
- 🌓 **Modo claro/oscuro**: Soporte completo con colores adaptativos
- 🌍 **Multilenguaje**: Español e Inglés
- 🔐 **Autenticación**: Email/Password, Apple Sign In, Google Sign In
- 📊 **Progreso visual**: Indicadores circulares y animaciones
- ⏰ **Frecuencia flexible**: Diario, días específicos, veces por día/semana
- 🎨 **Personalización**: Iconos y colores para cada hábito

---

## 📱 Screenshots

| Light Mode | Dark Mode |
|------------|-----------|
| ![Light](docs/light.png) | ![Dark](docs/dark.png) |

---

## 🛠️ Stack Tecnológico

- **Lenguaje**: Swift 5.9
- **UI Framework**: SwiftUI
- **Arquitectura**: MVVM
- **Backend**: Supabase (PostgreSQL + Auth)
- **Target**: iOS 17+

---

## 📦 Estructura del Proyecto

```
Habitum/
├── App/                    # Entry point
├── Config/                 # Supabase configuration
├── Models/                 # Data models
│   ├── Profile.swift
│   ├── Habit.swift
│   └── HabitCompletion.swift
├── Services/               # Backend services
│   ├── AuthService.swift
│   └── HabitService.swift
├── ViewModels/             # Business logic
│   ├── AuthViewModel.swift
│   └── HabitsViewModel.swift
├── Views/                  # UI components
│   ├── Main/              # Home, TabBar
│   ├── Auth/              # Login, Register
│   ├── Habits/            # Cards, Add/Edit
│   ├── Settings/          # Profile, Settings
│   └── Components/        # Reusable views
├── Extensions/             # Swift extensions
└── Resources/              # Assets, Localization
```

---

## 🚀 Instalación

### Requisitos
- macOS Sonoma 14.0+
- Xcode 15.0+
- Cuenta de Supabase

### Pasos

1. **Clona el repositorio**
   ```bash
   git clone https://github.com/tu-usuario/habitum.git
   cd habitum
   ```

2. **Sigue la guía de setup**

   Revisa el archivo [SETUP.md](Habitum/SETUP.md) para instrucciones detalladas.

3. **Configura Supabase**
   - Ejecuta el SQL de `SQL/schema.sql` en tu proyecto
   - Actualiza las credenciales en `SupabaseConfig.swift`

4. **Ejecuta en Xcode**
   ```bash
   open Habitum/Habitum.xcodeproj
   ```

---

## 🗄️ Base de Datos

### Tablas

| Tabla | Descripción |
|-------|-------------|
| `profiles` | Perfil de usuario (nombre, avatar) |
| `habits` | Hábitos con configuración de frecuencia |
| `habit_completions` | Registro de completados por día |

### Diagrama

```
profiles (1) ──────── (N) habits
    │                      │
    │                      │
    └──── (N) habit_completions
```

---

## 🎨 Diseño

### Paleta de colores

| Color | Light | Dark |
|-------|-------|------|
| Background | `#F2F3F5` | `#0F1114` |
| Card | `#FFFFFF` | `#1E2328` |
| Accent | `#5B7FFF` | `#5B7FFF` |
| Text Primary | `#16191C` | `#F8F9FA` |

### Tipografía

- **Títulos**: Georgia (serif)
- **Cuerpo**: SF Pro (system)

---

## 📝 Roadmap

- [x] MVP con CRUD de hábitos
- [x] Autenticación (Email, Apple, Google)
- [x] Localización ES/EN
- [ ] Estadísticas semanales/mensuales
- [ ] Rachas (streaks)
- [ ] Widgets para iOS
- [ ] Notificaciones de recordatorio
- [ ] iCloud Sync
- [ ] Apple Watch companion

---

## 🤝 Contribuir

Las contribuciones son bienvenidas. Por favor:

1. Fork el proyecto
2. Crea tu feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit tus cambios (`git commit -m 'Add AmazingFeature'`)
4. Push a la branch (`git push origin feature/AmazingFeature`)
5. Abre un Pull Request

---

## 📄 Licencia

Este proyecto está bajo la licencia MIT. Ver [LICENSE](LICENSE) para más detalles.

---

## 👤 Autor

**Ryuusei3**

---

<p align="center">
  Hecho con ❤️ y SwiftUI
</p>

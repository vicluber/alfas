# Alfas - Infinite Savings Plan Application

## Project Overview

The Infinite Savings Plan Application is a comprehensive platform designed to offer travelers and individual users access to discounted products in various cities. The application operates through partnerships with tourism agencies, local businesses, and accommodations, creating a collaborative ecosystem where all participants benefit.

## 🏗️ Architecture Overview

### Backend Stack
- **Framework**: Laravel 10+ with Sanctum authentication
- **Database**: MySQL with comprehensive migrations and seeders
- **API**: RESTful API with role-based endpoints
- **Authentication**: Laravel Sanctum for SPA authentication

### Frontend Stack
- **Framework**: Vue 3 with Composition API
- **State Management**: Pinia stores with hydration system
- **UI Library**: PrimeVue components with custom SCSS styling
- **Build Tool**: Vite with hot module replacement
- **Routing**: Vue Router with role-based guards

### Key Features
- **Multi-role System**: Admin, Agency, Business, Host, Tourist, External users
- **Geographic Integration**: City and state management
- **Product Marketplace**: Business listings and discount management
- **Agreement System**: Between agencies and accommodations
- **Payment Integration**: MercadoPago integration
- **Real-time Features**: Plan status tracking and notifications

## 🚀 Quick Start

### Prerequisites
- Docker and DDEV installed
- Node.js 18+ and npm
- PHP 8.1+ (for local development outside Docker)

### Installation

1. **Clone and Setup Environment**
   ```bash
   git clone [repository-url]
   cd alfas
   cp sample-env .env
   ```

2. **Start Development Environment**
   ```bash
   ddev start
   ```

3. **Database Setup**
   ```bash
   ddev exec php artisan migrate --seed
   ```

4. **Frontend Development**
   ```bash
   npm install
   npm run dev
   ```

5. **Access the Application**
   - Frontend: `http://localhost:3000` (Vite dev server)
   - Backend API: `https://alfas.ddev.site` (DDEV)

### Resetting Database
```bash
ddev exec php artisan migrate:fresh --seed
```

## 📁 Project Structure

```
alfas/
├── app/                        # Laravel Backend
│   ├── Http/Controllers/       # API Controllers (role-based)
│   ├── Models/                 # Eloquent Models
│   ├── Services/               # Business Logic Services
│   └── Middleware/             # Custom Authentication Middleware
├── resources/
│   ├── css/                    # SCSS Styling Architecture
│   │   ├── app.scss           # Main SCSS entry point
│   │   ├── variables.scss     # Brand colors & design tokens
│   │   ├── components.scss    # Global component styles
│   │   ├── login.scss         # Authentication pages
│   │   └── landing.scss       # Public pages
│   └── js/                     # Vue.js Frontend
│       ├── app.js             # Main application entry
│       ├── components/        # Vue Components
│       │   ├── common/        # Shared components
│       │   ├── dashboards/    # Role-specific dashboards
│       │   └── views/         # Public pages
│       ├── stores/            # Pinia State Management
│       ├── services/          # API & Utility Services
│       └── router/            # Vue Router Configuration
├── database/
│   ├── migrations/            # Database Schema
│   └── seeders/               # Sample Data
└── vite.config.js             # Frontend Build Configuration
```

## 🎨 UI Design System

### Brand Colors
- **Primary**: `#3291a1` - Core brand color used throughout
- **Gradient**: `linear-gradient(135deg, #3291a1 0%, #2c7d8c 25%, #267078 50%, #1f5a64 75%, #1a4d56 100%)`

### Component Patterns
- **Cards**: 20px+ border-radius with subtle shadows and hover transforms
- **Buttons**: Brand gradients with `translateY(-2px)` hover effects
- **Forms**: 12px border-radius with focus states using brand colors
- **Backgrounds**: SVG dot patterns with 30% opacity overlays

### Styling Architecture
```scss
// Global brand variables in variables.scss
$brand-primary: #3291a1;
$brand-gradient: linear-gradient(135deg, #{$brand-primary} 0%, ...);

// Component patterns in components.scss
.general-background {
  background: $brand-gradient;
  &::before {
    background: url('data:image/svg+xml,...'); // Dot pattern
    opacity: 0.3;
    pointer-events: none;
  }
}
```

## 👥 User Roles & Access

1. **Admin**: Full system access, manages agencies and businesses
2. **Agency User**: Creates agreements, manages sales and invoices
3. **Business User**: Manages product listings and business profile
4. **Host User**: Views agreements, creates plan invitations
5. **Tourist**: Browses products, makes purchases, uses discounts
6. **External User**: Limited marketplace access

### Role-Based API Endpoints
- `/admin/*` - Administrative functions
- `/agency/*` - Agency management
- `/business/*` - Product and business management
- `/host/*` - Accommodation features
- `/tourist/*` - Consumer marketplace

## 📊 Data Management

### Store Hydration System
The application uses a sophisticated data hydration system that loads static data once on app initialization:

**Static Data (Loaded Once)**:
- Geographic data (cities, states)
- User profile information
- Business listings
- Product catalogs

**Dynamic Data (Live Requests)**:
- Transactions and payments
- Real-time agreement status
- User-generated content

### Store Pattern
```javascript
// Standard store pattern used throughout
const useEntityStore = defineStore('entity', () => {
  const data = ref([]);
  const isLoaded = ref(false);
  const isLoading = ref(false);

  const loadData = async (force = false) => {
    if (isLoaded.value && !force) return data.value;
    if (isLoading.value) return data.value;
    
    isLoading.value = true;
    try {
      const response = await api.getData();
      data.value = response.data;
      isLoaded.value = true;
    } finally {
      isLoading.value = false;
    }
  };

  return { data, isLoaded, isLoading, loadData };
});
```

## 🛠️ Development Guidelines

### Adding New Features

1. **New Component**:
   ```bash
   # Create in appropriate directory
   resources/js/components/dashboards/[role]-components/NewComponent.vue
   ```

2. **New Store**:
   ```javascript
   // Follow standard pattern
   resources/js/stores/newEntity.js
   ```

3. **New API Endpoint**:
   ```php
   // Add to appropriate controller
   app/Http/Controllers/[Role]Controller.php
   ```

4. **Database Changes**:
   ```bash
   php artisan make:migration create_new_table
   php artisan make:seeder NewTableSeeder
   ```

### Styling Guidelines

1. **Always use brand color `#3291a1`** in primary elements
2. **Consistent border-radius**: 12px+ for modern appearance
3. **Include hover effects**: `translateY(-2px)` transforms
4. **Box shadows**: Subtle shadows for depth
5. **Transitions**: `all 0.3s ease` for smooth interactions
6. **Mobile-first**: Responsive breakpoints at 768px, 1024px
7. **Accessibility**: Proper contrast and focus states

### Testing

This project has **no automated test suite**. It was removed on 2026-08-04 (see
`Documentation/DataModelAudit.md` §6): the tests that existed had never run even
once, because they were pointed at SQLite while a migration uses `dropForeign`,
which SQLite does not support. All 63 of them crashed during setup.

Verification is manual:

```bash
npm run dev   # start the dev server, then click through the affected screens
```

## 🔒 Security Features

- **Authentication**: Laravel Sanctum SPA authentication
- **Authorization**: Role-based access control
- **CSRF Protection**: Automatic CSRF token handling
- **Email Verification**: Required for new accounts
- **File Upload Validation**: Secure file handling
- **API Rate Limiting**: Configured rate limits

## 📈 Performance Optimizations

- **Static Data Caching**: Reduce API calls through store hydration
- **Role-based Loading**: Only load relevant data per user role
- **Lazy Loading**: Components loaded on demand
- **Asset Optimization**: Vite build optimization
- **Database Indexing**: Optimized queries with proper indexes

## 🚢 Deployment

### Production Build
```bash
# Frontend build
npm run build

# Backend optimization
php artisan config:cache
php artisan route:cache
php artisan view:cache
```

### Environment Variables
Key variables to configure in production:
- `APP_ENV=production`
- `APP_DEBUG=false`
- Database configuration
- MercadoPago API keys
- Mail service configuration

## 🤝 Contributing

1. **Follow existing patterns** before implementing new features
2. **Use the established store hydration system** for static data
3. **Follow UI design guidelines** for consistent styling
4. **Test all role-based flows** thoroughly
5. **Update documentation** for significant changes

## 📚 Additional Resources

- **CLAUDE.md**: Comprehensive development guidelines and patterns
- **Laravel Documentation**: https://laravel.com/docs
- **Vue 3 Documentation**: https://vuejs.org/guide/
- **Pinia Documentation**: https://pinia.vuejs.org/
- **PrimeVue Documentation**: https://primevue.org/

## 🐛 Troubleshooting

### Common Issues

1. **DDEV not starting**: Check Docker service and restart DDEV
2. **Database connection errors**: Verify `.env` configuration
3. **Frontend build errors**: Clear `node_modules` and reinstall
4. **Authentication issues**: Clear browser storage and restart session

### Getting Help

- Check CLAUDE.md for development patterns
- Review existing components for implementation examples
- Examine store patterns for data management
- Test with different user roles to understand access patterns

---

**Built with ❤️ using Laravel, Vue.js, and modern web technologies**
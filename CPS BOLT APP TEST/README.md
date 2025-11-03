# CPS Quote & Invoice Application

A comprehensive business management system designed for CPS (Camera Protection Services). Built with Flutter and Supabase for multi-platform support including web, desktop, and mobile devices.

## Features

### Core Functionality
- **Quote & Invoice Management**: Create, edit, and track quotes and invoices
- **Client Management**: Maintain detailed client records with contact information
- **Product/Item Management**: Manage product catalog with pricing and images
- **User Access Control**: Role-based permissions and secure authentication
- **Real-time Data Synchronization**: Live updates across all devices
- **Reporting & Analytics**: Sales reports, quote conversion rates, and client statistics
- **Multi-platform Support**: Works on web, desktop, and mobile
- **Offline Capabilities**: Continue working without internet connection

### Security Features
- PIN-based secure login system
- Role-based access control (Admin, Manager, User)
- Row Level Security (RLS) at database level
- Encrypted password storage
- Session management
- Permission-based feature access

## Technology Stack

- **Frontend**: Flutter 3.0+
- **Backend**: Supabase (PostgreSQL database)
- **State Management**: Riverpod
- **Local Storage**: Hive
- **PDF Generation**: pdf & printing packages
- **Authentication**: Supabase Auth with custom PIN system

## Getting Started

### Prerequisites

- Flutter SDK (3.0 or higher)
- Dart SDK
- Supabase account and project

### Installation

1. Clone the repository:
```bash
git clone <repository-url>
cd cps_quote_invoice
```

2. Install dependencies:
```bash
flutter pub get
```

3. Configure Supabase:
   - The Supabase credentials are already configured in `lib/config/supabase_config.dart`
   - Database schema is automatically set up via migrations

4. Run the application:
```bash
flutter run
```

For web:
```bash
flutter run -d chrome
```

For desktop:
```bash
flutter run -d windows  # or macos, linux
```

## Project Structure

```
lib/
├── config/
│   └── supabase_config.dart       # Supabase configuration
├── models/
│   ├── user_model.dart             # User data model
│   ├── permission_model.dart       # Permissions model
│   ├── client_model.dart           # Client data model
│   ├── item_model.dart             # Product/Item model
│   ├── quote_model.dart            # Quote and quote items models
│   └── invoice_model.dart          # Invoice and invoice items models
├── services/
│   ├── auth_service.dart           # Authentication service
│   ├── client_service.dart         # Client management service
│   ├── item_service.dart           # Product management service
│   └── quote_service.dart          # Quote management service
├── screens/
│   ├── auth/
│   │   ├── modern_login_screen_new.dart
│   │   └── request_access_screen.dart
│   ├── home_screen.dart            # Main dashboard
│   ├── quotes/
│   │   ├── quotes_screen.dart
│   │   └── create_quote_screen.dart
│   ├── clients/
│   │   ├── clients_screen.dart
│   │   └── add_client_screen.dart
│   ├── admin/
│   │   └── admin_screen.dart
│   ├── reports/
│   │   └── reports_screen.dart
│   └── settings/
│       └── settings_screen.dart
└── main.dart                       # Application entry point
```

## Database Schema

The application uses Supabase PostgreSQL with the following main tables:

- **users_extended**: User profiles and authentication
- **permissions**: User permissions and access control
- **clients**: Client information and contact details
- **items**: Product catalog
- **quotes**: Quote headers
- **quote_items**: Quote line items
- **invoices**: Invoice headers
- **invoice_items**: Invoice line items
- **company_settings**: System-wide settings
- **access_requests**: User access requests

## User Roles

### Admin
- Full access to all features
- User management
- System settings configuration
- Access request approval

### Manager
- Create and edit quotes/invoices
- Manage clients and products
- View reports
- Limited user management

### User
- View quotes and invoices
- Limited client access
- Basic reporting
- Permissions configurable by admin

## First Time Setup

1. **Initial Admin Account**: You'll need to create the first admin user directly in the Supabase dashboard or via the request access screen (which will need manual approval in the database).

2. **Company Settings**: Configure company information in the `company_settings` table.

3. **User Access Requests**: New users can request access via the "Request Access" screen. Admins can approve these requests.

## Key Workflows

### Creating a Quote
1. Navigate to "Create Quote" from the home screen
2. Select a client (or create new)
3. Add items from the product catalog
4. Configure pricing, taxes, and discounts
5. Add terms and notes
6. Save as draft or send to client

### Managing Clients
1. Access "Clients" from the home screen
2. Add new clients with complete contact information
3. Add delivery and billing addresses
4. Track client history and statistics

### User Management (Admin Only)
1. Navigate to Admin panel
2. Review access requests
3. Create users with roles
4. Configure permissions per user
5. Manage user status (active/inactive)

## Development

### Adding New Features

The application follows a modular architecture:

1. **Models**: Add new data models in `lib/models/`
2. **Services**: Create service classes in `lib/services/`
3. **Screens**: Add UI screens in `lib/screens/`
4. **Database**: Create migrations for schema changes

### State Management

The app uses Riverpod for state management. To add new providers:

```dart
final myProvider = Provider((ref) {
  return MyService();
});
```

## Troubleshooting

### Common Issues

1. **Authentication Errors**: Ensure Supabase credentials are correct in `supabase_config.dart`

2. **Database Connection**: Verify network connectivity and Supabase project status

3. **Build Errors**: Run `flutter clean` and `flutter pub get`

## Security Best Practices

- Never commit sensitive credentials to version control
- Use environment variables for production deployments
- Regularly update dependencies
- Monitor Supabase logs for suspicious activity
- Implement regular database backups

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Test thoroughly
5. Submit a pull request

## License

[Specify your license here]

## Support

For support, please contact the development team or create an issue in the repository.

## Acknowledgments

- Flutter team for the excellent framework
- Supabase for the backend infrastructure
- All contributors to the open-source packages used

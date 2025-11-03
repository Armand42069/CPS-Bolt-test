# Services and Providers Documentation

## Core Services

### 1. Authentication and User Management
#### AuthService (`services/auth_service.dart`)
- Handles user authentication using PIN-based system
- Manages user sessions and tokens
- Integrates with Supabase Auth
- Handles permission validation
- User profile management
- Session persistence

#### UserRequestService (`services/user_request_service.dart`)
- Manages new user access requests
- Handles request approvals and rejections
- Integrates with email notifications
- Access request workflow management

#### PermissionService (`services/permission_service.dart`)
- Manages role-based access control
- Permission validation and enforcement
- Role assignment and management
- Access level checks

### 2. Business Logic Services
#### QuoteService (`services/quote_service.dart`)
- Quote creation and management
- Price calculations and validation
- Quote status tracking
- Document numbering system
- Quote to invoice conversion
- Integration with client and item services

#### ItemService (`services/item_service.dart`)
- Product/item management
- Inventory tracking
- Category management
- Image handling
- Price management
- Caching for performance

#### ClientService (`services/client_service.dart`)
- Client data management
- Contact information handling
- Address management
- Client categorization
- History tracking
- Data validation

### 3. Document and File Management
#### PDFService (`services/pdf_service.dart`)
- Quote/invoice PDF generation
- Document formatting
- Template management
- Print handling
- Custom layouts and styling
- Company branding integration

#### FilePickerService (`services/file_picker_service.dart`)
- Cross-platform file selection
- Image picking and validation
- File type validation
- Size restrictions
- Multiple file handling

#### WebImageStorageService (`services/web_image_storage_service.dart`)
- Web-specific image handling
- Image URL management
- Data URL processing
- File naming and organization

### 4. Data and Storage Management
#### StorageProviderFactory (`services/storage/storage_provider_factory.dart`)
- Storage provider initialization
- Provider selection based on platform
- Configuration management
- Error handling

#### StorageConfigService (`services/storage_config_service.dart`)
- Storage configuration management
- Path management
- Storage initialization
- Settings persistence

### 5. Data Synchronization and Caching
#### RealtimeManager (`services/realtime_manager.dart`)
- Real-time data synchronization
- WebSocket management
- Event handling
- Connection management
- Data consistency

#### CacheService (`services/cache_service.dart`)
- In-memory caching
- Cache invalidation
- Performance optimization
- Data persistence
- TTL management

### 6. Export and Import
#### ExcelService (`services/excel_service.dart`)
- Excel file generation
- Data import from Excel
- Category mapping
- Data validation
- Error handling

### 7. Communication Services
#### EmailService (`services/email_service.dart`)
- Email template management
- Email sending via Supabase Edge Functions
- HTML email formatting
- Event-based notifications
- Error handling

#### NotificationService (`services/notification_service.dart`)
- In-app notifications
- User alerts
- System notifications
- Notification preferences
- Read/unread status management

### 8. Session Management
#### SessionService (`services/session_service.dart`)
- User session management
- Token handling
- Session persistence
- Timeout management
- Security validation

### 9. Data Processing
#### AdvancedSearchService (`services/advanced_search_service.dart`)
- Complex search operations
- Filter management
- Search optimization
- Cross-entity search
- Result caching

#### QuoteVersionService (`services/quote_version_service.dart`)
- Version history tracking
- Change detection
- Comparison functionality
- Audit logging
- Rollback capabilities

## Providers

### 1. Theme Provider
- Theme management
- Dark/light mode switching
- Custom theme settings
- Theme persistence
- Dynamic theme updates

### 2. Storage Providers
#### SupabaseStorageProvider
- Cloud storage operations
- File upload/download
- Permission management
- URL generation
- Error handling

#### LocalStorageProvider
- Local file system operations
- Cache management
- Offline storage
- File organization
- Cleanup operations

## Integration Points

### 1. Supabase Integration
- Real-time data sync
- Authentication
- File storage
- Database operations
- Edge functions

### 2. Platform Integration
- Web platform support
- Desktop support
- Mobile platform support
- File system access
- Native features

## Security Features

### 1. Authentication
- PIN-based security
- Token management
- Session validation
- Permission enforcement
- Role-based access

### 2. Data Protection
- Input validation
- Data encryption
- Secure storage
- Token security
- Error handling

## Performance Considerations

### 1. Caching
- In-memory cache
- Persistent cache
- Cache invalidation
- Performance monitoring
- Resource management

### 2. Optimization
- Lazy loading
- Data pagination
- Image optimization
- Query optimization
- Background processing

## Error Handling

### 1. Error Management
- Graceful degradation
- User feedback
- Error logging
- Recovery procedures
- Fallback mechanisms

### 2. Validation
- Input validation
- Data consistency
- Permission checks
- Business rules
- Format validation
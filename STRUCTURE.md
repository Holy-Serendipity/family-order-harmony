# HarmonyOS Family Meal Ordering App - Project Structure

## Overview
A HarmonyOS app for family meal ordering with restricted access to family members only. The app includes a backend API using HarmonyOS Cloud Development (AGC) and a fully functional frontend interface using HarmonyOS Design System.

## Key Features
- **Family-Based Access**: Restricted to family members only via invite codes
- **Menu Management**: Admins can add/edit/delete menu items
- **Shopping Cart**: Add items, adjust quantities, checkout with special instructions
- **Order History**: View past orders with status tracking
- **Real-time Notifications**: Push notifications for order updates
- **Full Offline Support**: Cart persistence and offline order queuing
- **Role-Based Permissions**: Admin vs regular member roles

## Architecture
- **Frontend**: HarmonyOS ArkTS/ArkUI with HarmonyOS Design System
- **Backend**: AppGallery Connect (AGC) services (Auth, Cloud DB, Cloud Functions, Push Kit)
- **Authentication**: HarmonyOS Account via AGC Auth Service
- **Data Storage**: Cloud DB with offline caching using HarmonyOS Data Management
- **Real-time Updates**: AGC Push Kit for notifications

## Project Directory Structure

```
FamilyMealOrder/
├── entry/
│   ├── src/main/ets/
│   │   ├── entryability/
│   │   │   └── EntryAbility.ets          # App entry point with AGC initialization
│   │   ├── model/                        # Data models (6 files)
│   │   │   ├── User.ets                  # User profile
│   │   │   ├── Family.ets                # Family group
│   │   │   ├── MenuItem.ets              # Dish details
│   │   │   ├── Order.ets                 # Order with items
│   │   │   ├── OrderItem.ets             # Individual ordered item
│   │   │   └── Cart.ets                  # Offline shopping cart
│   │   ├── service/                      # Business logic services (6 files)
│   │   │   ├── AuthService.ets           # Authentication
│   │   │   ├── MenuService.ets           # Menu CRUD operations
│   │   │   ├── OrderService.ets          # Order placement & cart management
│   │   │   ├── NotificationService.ets   # Push Kit integration
│   │   │   ├── FamilyService.ets         # Family management
│   │   │   └── OfflineService.ets        # Local data persistence & sync
│   │   ├── utils/                        # Utility classes (4 files)
│   │   │   ├── DateFormatter.ets         # Date formatting utilities
│   │   │   ├── ValidationUtils.ets       # Input validation
│   │   │   ├── StorageUtils.ets          # Local storage wrapper
│   │   │   └── NetworkUtils.ets          # Network connectivity monitoring
│   │   ├── components/                   # Reusable UI components (4 files)
│   │   │   ├── MenuItemCard.ets          # Menu item card
│   │   │   ├── OrderCard.ets             # Order history card
│   │   │   ├── FamilyMemberCard.ets      # Family member card
│   │   │   └── LoadingSpinner.ets        # Loading indicator
│   │   └── pages/                        # UI pages (7 files)
│   │       ├── LoginPage.ets             # HarmonyOS Account authentication
│   │       ├── HomePage.ets              # Dashboard with quick stats
│   │       ├── MenuPage.ets              # Browse/search menu with filters
│   │       ├── CartPage.ets              # Shopping cart & checkout
│   │       ├── OrderHistoryPage.ets      # Past orders with status tracking
│   │       ├── ProfilePage.ets           # User profile & family settings
│   │       └── AdminPage.ets             # Menu management for admins
│   ├── src/main/resources/
│   │   ├── base/element/
│   │   │   ├── string.json               # String resources
│   │   │   └── color.json                # Color resources
│   │   ├── base/profile/
│   │   │   └── main_pages.json           # Page routing configuration
│   │   └── base/media/                   # Image assets
│   │       └── README.md                 # Media assets documentation
│   └── oh-package.json5                  # Module dependencies
├── cloudfunctions/                       # AGC Cloud Functions (4 functions)
│   ├── functions/
│   │   ├── processOrder/                 # Validate & save orders
│   │   │   └── index.js
│   │   ├── sendNotification/             # Send push notifications
│   │   │   └── index.js
│   │   ├── validateFamilyMember/         # Check family membership
│   │   │   └── index.js
│   │   └── syncOfflineOrders/            # Process offline orders
│   │       └── index.js
│   └── package.json                      # Cloud Functions dependencies
├── agconnect-services.json               # AGC configuration (mock for dev)
├── build-profile.json5                   # Build configuration
├── oh-package.json5                      # Root project dependencies
└── STRUCTURE.md                          # This file
```

## Key Files Description

### 1. Configuration Files
- **`oh-package.json5`**: Root dependencies including AGC SDKs (`@hw-agconnect/api-ohos`, `@hw-agconnect/auth-ohos`, etc.)
- **`agconnect-services.json`**: AGC service configuration (requires actual AGC project setup)
- **`build-profile.json5`**: Build settings with signing configuration
- **`entry/src/main/module.json5`**: App module configuration with abilities

### 2. Core Models (`model/`)
- **`User.ets`**: User profile with HarmonyOS Account ID, role, familyId
- **`Family.ets`**: Family group with admin, members, invite code
- **`MenuItem.ets`**: Dish details with price, category, availability
- **`Order.ets`**: Order with items, status, timestamps
- **`OrderItem.ets`**: Individual ordered item with quantity
- **`Cart.ets`**: Offline shopping cart with pending orders support

### 3. Services (`service/`)
- **`AuthService.ets`**: AGC Auth integration, family membership validation
- **`MenuService.ets`**: Menu CRUD operations with offline caching
- **`OrderService.ets`**: Order placement, cart management, offline sync
- **`NotificationService.ets`**: Push Kit integration for real-time alerts
- **`FamilyService.ets`**: Family management, invite codes, member management
- **`OfflineService.ets`**: Local data persistence and sync queue

### 4. UI Pages (`pages/`)
- **`LoginPage.ets`**: HarmonyOS Account authentication with family validation
- **`HomePage.ets`**: Dashboard showing recent orders, menu stats, quick actions
- **`MenuPage.ets`**: Browse menu with search, categories, add to cart functionality
- **`CartPage.ets`**: Shopping cart with item management, quantity adjustment, checkout
- **`OrderHistoryPage.ets`**: Past orders with status filters and order details
- **`ProfilePage.ets`**: User profile, family info, invite codes, offline sync
- **`AdminPage.ets`**: Menu management (add/edit/delete items) for family admins

### 5. Cloud Functions (`cloudfunctions/functions/`)
- **`processOrder/`**: Validate order, calculate total, save to Cloud DB, trigger notifications
- **`sendNotification/`**: Send push notifications to family members via Push Kit
- **`validateFamilyMember/`**: Check if user belongs to any family group
- **`syncOfflineOrders/`**: Process pending orders from offline queue

### 6. Utilities (`utils/`)
- **`DateFormatter.ets`**: Format timestamps for display
- **`ValidationUtils.ets`**: Validate email, password, form inputs
- **`StorageUtils.ets`**: Wrapper for HarmonyOS Data Management storage
- **`NetworkUtils.ets`**: Network connectivity monitoring and offline handling

### 7. Components (`components/`)
- **`MenuItemCard.ets`**: Reusable card for displaying menu items
- **`OrderCard.ets`**: Reusable card for order history
- **`FamilyMemberCard.ets`**: Card for displaying family members
- **`LoadingSpinner.ets`**: Reusable loading indicator

## Setup Instructions

### Prerequisites
1. HarmonyOS DevEco Studio 4.0+
2. HarmonyOS SDK
3. AppGallery Connect account
4. HarmonyOS test device or emulator

### Development Setup
1. **Clone/Initialize Project**: Create new HarmonyOS project in DevEco Studio
2. **Install Dependencies**: Run `ohpm install` to install AGC SDKs
3. **Configure AGC**: 
   - Create project in AppGallery Connect console
   - Enable Auth, Cloud DB, Cloud Functions, Push Kit services
   - Download `agconnect-services.json` and replace mock file
4. **Build & Run**: Use DevEco Studio to build and run on emulator/device

### Cloud Functions Deployment
1. Navigate to `cloudfunctions/` directory
2. Install dependencies: `npm install`
3. Deploy to AGC Cloud Functions via DevEco Studio or AGC console

## Security Model
- **Family Isolation**: All data queries scoped by `familyId`
- **Role-Based Access**: Admins can manage menu, members can only order
- **Invite System**: Unique 8-character invite codes for family joining
- **Database Security Rules**: Read/write permissions based on user role and family membership

## Offline Capabilities
- **Cart Persistence**: Shopping cart saved locally across app sessions
- **Offline Order Queue**: Orders placed offline are queued and synced when online
- **Menu Caching**: Entire menu cached locally with version checking
- **Network Monitoring**: Automatic detection of online/offline status

## Testing Strategy
1. **Unit Tests**: Test individual services and utilities
2. **Integration Tests**: Test AGC service integrations
3. **UI Tests**: Test page navigation and user interactions
4. **Offline Tests**: Test functionality without network connectivity
5. **Family Isolation Tests**: Ensure families cannot access each other's data

## Next Steps
1. Set up actual AGC project in AppGallery Connect console
2. Configure Cloud DB object types and security rules
3. Deploy cloud functions
4. Test on HarmonyOS emulator and real devices
5. Publish to AppGallery for family distribution

## Notes
- Current implementation uses mock services for development
- Actual AGC integration requires proper configuration in DevEco Studio
- Media assets need to be added to `entry/src/main/resources/base/media/`
- Page routing configured in `entry/src/main/resources/base/profile/main_pages.json`
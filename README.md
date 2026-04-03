# Family Meal Ordering App for HarmonyOS

A HarmonyOS application for ordering meals within the household with access restricted to family members only.

## Features
- **Family-Based Access Control**: Invite codes required to join family groups
- **Menu Management**: Admins can add, edit, and disable menu items
- **Shopping Cart**: Add items, adjust quantities, checkout with special instructions
- **Order History**: View past orders with status tracking (pending, preparing, ready, delivered, cancelled)
- **Real-time Notifications**: Push notifications for order updates via AGC Push Kit
- **Full Offline Support**: Cart persists locally, orders queue when offline and sync when online
- **Role-Based Permissions**: Family admins vs regular member roles

## Technology Stack
- **Frontend**: HarmonyOS ArkTS/ArkUI with HarmonyOS Design System
- **Backend**: AppGallery Connect (AGC) services
  - Authentication: HarmonyOS Account via AGC Auth Service
  - Database: AGC Cloud DB with offline persistence
  - Serverless: AGC Cloud Functions
  - Notifications: AGC Push Kit
- **Local Storage**: HarmonyOS Data Management for offline caching

## Project Structure
See [STRUCTURE.md](STRUCTURE.md) for detailed file structure.

## Getting Started

### Prerequisites
- HarmonyOS DevEco Studio 4.0+
- HarmonyOS SDK
- AppGallery Connect account
- HarmonyOS test device or emulator

### Setup
1. **Create AGC Project**
   - Go to [AppGallery Connect](https://developer.huawei.com/consumer/en/service/josp/agc/index.html)
   - Create new project
   - Enable Auth, Cloud DB, Cloud Functions, and Push Kit services
   - Download `agconnect-services.json` and replace the mock file in project root

2. **Configure Development Environment**
   - Open project in DevEco Studio
   - Install dependencies: `ohpm install`
   - Configure signing certificates (auto-generated or manual)

3. **Deploy Cloud Functions**
   - Navigate to `cloudfunctions/` directory
   - Install dependencies: `npm install`
   - Deploy via DevEco Studio or AGC console

4. **Configure Cloud DB**
   - In AGC console, create object types: User, Family, MenuItem, Order, OrderItem
   - Configure security rules for family-based access control
   - Set up indexes for frequently queried fields

5. **Build and Run**
   - Build project in DevEco Studio
   - Run on HarmonyOS emulator or real device

## Usage Flow

### For Family Admins
1. Create family group (first admin automatically becomes family creator)
2. Generate invite codes for family members
3. Add menu items with categories (main, side, drink, dessert)
4. Manage menu item availability
5. View all family orders

### For Family Members
1. Join family using invite code
2. Browse menu with search and category filters
3. Add items to cart
4. Place orders with special instructions
5. Track order status in real-time
6. View order history

## Offline Functionality
- **Cart Persistence**: Shopping cart saved locally across app sessions
- **Offline Ordering**: Orders placed offline are queued and synced automatically when online
- **Menu Caching**: Menu items cached locally for offline browsing
- **Network Awareness**: Automatic detection of online/offline status

## Security Features
- **Family Isolation**: All data queries scoped by `familyId`
- **Invite-Only Access**: 8-character alphanumeric invite codes required
- **Role-Based Permissions**: 
  - Admins: Manage menu, view all orders
  - Members: Place orders, view own orders
- **Data Encryption**: Local storage encrypted, secure cloud transmission

## Testing

### Test Scenarios
1. **Authentication**: Sign in with HarmonyOS Account, family validation
2. **Family Management**: Create family, generate invite codes, join family
3. **Menu Management**: Add/edit/delete menu items, toggle availability
4. **Ordering**: Add to cart, checkout, view order history
5. **Offline**: Place orders offline, verify sync when online
6. **Notifications**: Receive push notifications for order updates

### Test Devices
- HarmonyOS emulator (phone, tablet)
- Real HarmonyOS devices (recommended for Push Kit testing)

## Deployment

### AppGallery Publishing
1. Build release version with proper signing
2. Submit to AppGallery for review
3. Distribute to family members via AppGallery

### Family Distribution
- Share invite codes with family members
- Family members install app from AppGallery
- Use invite code to join family group

## Development Notes

### Mock Services
The current implementation uses mock services for development. To enable full functionality:

1. Replace mock AGC initialization in `AuthService.ets` with real AGC config
2. Implement actual Cloud DB operations in service files
3. Configure Push Kit device token registration in `NotificationService.ets`
4. Set up real Cloud Functions endpoints

### Customization
- **UI Theme**: Modify colors in `entry/src/main/resources/base/element/color.json`
- **Strings**: Update text in `entry/src/main/resources/base/element/string.json`
- **Images**: Add custom icons and illustrations to `entry/src/main/resources/base/media/`
- **Categories**: Modify menu categories in `MenuService.ets`

## Troubleshooting

### Common Issues
1. **AGC Initialization Failed**: Verify `agconnect-services.json` is properly configured
2. **Push Notifications Not Working**: Check device token registration and AGC Push Kit configuration
3. **Offline Sync Issues**: Verify network connectivity and Cloud DB security rules
4. **Family Validation Errors**: Ensure user has valid familyId and invite code

### Logging
- Console logs available in DevEco Studio
- AGC Cloud DB logs in AGC console
- Cloud Functions execution logs in AGC console

## License
Proprietary - For family use only

## Support
For technical issues, refer to:
- [HarmonyOS Developer Documentation](https://developer.harmonyos.com/en/docs/documentation/doc-guides/development-introduction-0000001263161453)
- [AppGallery Connect Documentation](https://developer.huawei.com/consumer/en/doc/development/AppGallery-connect-Guides/agc-get-started)
- [AGC HarmonyOS SDK](https://developer.huawei.com/consumer/en/doc/development/AppGallery-connect-Guides/agc-harmonyos-sdk)
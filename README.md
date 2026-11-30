<<<<<<< HEAD
# 🌱 GreenGrow

A Flutter-based mobile application for tree plantation management, monitoring, and community engagement. Users can plant trees, track growth, and compete on leaderboards while promoting environmental conservation.

## 📋 Features

### User Features
- **User Authentication**: Sign up and login with email/password
- **Tree Plantation**: Submit new tree plantations with photos, location, and date
- **Growth Tracking**: Monitor tree growth over time with regular updates
- **Leaderboard**: Compete with other users based on trees planted
- **Profile Management**: Customize user profile with avatar and details
- **Notifications**: Receive reminders for tree care and updates
- **Ask Botanist**: Get expert advice on tree care and maintenance

### Admin Features
- **Growth Updates Management**: Review and approve growth update submissions
- **User Management**: Monitor user activities and contributions
- **Verification System**: Approve pending tree submissions
- **Reports**: View overall platform metrics and growth data

## 🛠 Tech Stack

### Frontend
- **Framework**: Flutter 3.9.2
- **Language**: Dart
- **UI Components**: Material Design 3
- **State Management**: Provider 6.1.2

### Backend & Database
- **Database**: Supabase (PostgreSQL)
- **Authentication**: Supabase Auth
- **Storage**: Supabase Storage (Cloud file storage)
- **Real-time Updates**: Supabase Streams

### Libraries & Plugins
- `supabase_flutter: ^2.10.3` - Backend integration
- `path_provider: ^2.1.1` - File system access
- `flutter_local_notifications: ^17.2.1` - Push notifications
- `image_picker: ^1.1.2` - Camera and gallery access
- `cached_network_image: ^3.3.1` - Image caching
- `flutter_svg: ^2.0.10` - SVG support
- `google_fonts: ^6.2.1` - Custom fonts
- `intl: ^0.19.0` - Internationalization

## 📊 Database Structure

### Tables

#### `users`
| Column | Type | Description |
|--------|------|-------------|
| id | UUID | Primary Key (from Auth) |
| name | Text | User full name |
| email | Text | User email |
| role | Text | 'user' or 'admin' |

#### `profiles`
| Column | Type | Description |
|--------|------|-------------|
| id | UUID | Primary Key (FK → users.id) |
| full_name | Text | Display name |
| avatar_url | Text | Profile picture URL |
| updated_at | Timestamp | Last updated time |

#### `trees`
| Column | Type | Description |
|--------|------|-------------|
| id | UUID | Primary Key |
| tree_type | Text | Type of tree (e.g., Oak, Pine) |
| location | Text | Planting location |
| date | Text | Planting date |
| image_url | Text | Tree photo URL |
| status | Text | 'pending' or 'approved' |
| user_id | UUID | FK → users.id |

#### `growth_updates`
| Column | Type | Description |
|--------|------|-------------|
| id | UUID | Primary Key |
| tree_id | UUID | FK → trees.id |
| image_path | Text | Update photo path |
| created_at | Timestamp | Update timestamp |

### Storage Buckets
- `tree_images` - Tree plantation photos
- `user_assets` - User profile avatars
- `growth_updates` - Growth progress images

## 📁 Project Structure

```
lib/
├── main.dart                 # App entry point & configuration
├── screens/
│   ├── login.dart           # Login screen
│   ├── signup.dart          # Registration screen
│   └── admin_login.dart     # Admin authentication
├── user/
│   ├── add_tree.dart        # Tree submission form
│   ├── profile.dart         # User profile screen
│   ├── edit_profile.dart    # Profile editing
│   ├── leaderboard_screen.dart  # Rankings
│   ├── ask_botanist.dart    # Expert advice
│   ├── growth_update.dart   # Track growth
│   └── set_reminder.dart    # Notification setup
├── admin/
│   └── growth_updates.dart  # Admin dashboard
└── images/                  # App assets
```

## 🚀 Getting Started

### Prerequisites
- Flutter SDK 3.9.2 or higher
- Dart 3.9.2 or higher
- Android Studio / Xcode (for mobile platforms)
- Supabase account with project created

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd green_grow
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Configure Supabase**
   - Follow [`SUPABASE_SETUP.md`](SUPABASE_SETUP.md) and run the complete `database.sql` in the new project's SQL Editor.
   - The new Project URL is supplied as a build-time define. The publishable key is configured in `lib/supabase_config.dart`.

4. **Run the app**
   ```bash
   flutter run --dart-define=SUPABASE_URL=https://YOUR_NEW_PROJECT_ID.supabase.co
   ```

## 🔧 Configuration

### Supabase Setup

See [`SUPABASE_SETUP.md`](SUPABASE_SETUP.md) for the full setup, SQL install, Auth settings, admin bootstrap and storage policy instructions. Do not use the previous project's URL. The app is configured with a publishable key and the new project's URL must be passed with `--dart-define=SUPABASE_URL=...`.


## 📱 Platform Support

- ✅ Android
- ✅ iOS
- ✅ Web
- ✅ macOS
- ✅ Windows
- ✅ Linux

## 📝 Usage

### For Users
1. Sign up with email and password
2. Create a profile with avatar
3. Plant trees by submitting tree details and photos
4. Track tree growth with periodic updates
5. View leaderboard rankings
6. Consult with botanists for care tips

### For Admins
1. Login with admin credentials
2. Review pending tree submissions
3. Approve or reject growth updates
4. Monitor user contributions

## 🔐 Security

- **Authentication**: Supabase Auth handles secure user registration
- **RLS Policies**: Row-level security ensures users access only their data
- **Encrypted Storage**: Supabase handles encrypted data storage
- **Token Management**: Automatic token refresh and expiry handling

## 🐛 Troubleshooting

### Database Connection Issues
- Verify Supabase URL and anonymous key in `main.dart`
- Check network connectivity
- Ensure Supabase project is active

### Image Upload Failures
- Check storage bucket permissions
- Verify file size is under limits
- Ensure camera/gallery permissions are granted

### Authentication Errors
- Clear app cache and restart
- Verify email format during signup
- Check password requirements

## 📄 License

This project is licensed under the MIT License.

## 👥 Contributing

Pull requests are welcome. For major changes, please open an issue first to discuss proposed changes.

## 📧 Support

For issues or questions, please contact the development team or create an issue in the repository.

---

**Last Updated**: April 13, 2026
=======
# Green_Grow
>>>>>>> fd4e1cbd7a356885c504d2d0cc77a4d00aca1d7f

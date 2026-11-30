# Software Requirement Specification (SRS)
## Tree Plantation App (GreenGrow)

**Prepared by:**
- Alfi Shshrin Mimman [ID: 223071031]
- Jannatul Jahera [ID: 223071009]

**Submitted to:**
- Md. Akram Hossain
- Lecturer, Department of CSE and CSIT
- Shanto-Mariam University of Creative Technology

**Date:** January 21, 2026

---

## 1. Introduction

This document represents the Software Requirement Specification (SRS) for the **GreenGrow (Tree Plantation App)**, a mobile and web-based platform designed to encourage, monitor, and digitally promote tree plantation activities. The SRS provides a clear foundation of both Functional and Non-Functional requirements essential for the development of the project.

The GreenGrow application is built using Flutter and Supabase (PostgreSQL + Real-time Database), enabling cross-platform deployment on mobile (iOS/Android) and web platforms.

---

## 2. System Purpose

The main goal of the system is to address problems such as:
- Environmental pollution and deforestation
- Lack of environmental awareness and community engagement
- Inadequate monitoring and tracking of planted trees
- Difficulty in providing tree care guidance at scale

### Primary Objectives:
1. Guide users in tree plantation activities through an interactive interface
2. Provide comprehensive care-related information, grafting guidelines, and soil management tips
3. Enable tracking and monitoring of tree growth through photo documentation
4. Build a culture of digital environmental responsibility
5. Facilitate community engagement through leaderboards and community challenges
6. Provide administrative tools for verification and monitoring of plantation activities
7. Send automated reminders for tree maintenance (watering, fertilizer application, etc.)

---

## 3. System Actors / Users

The system will have two primary user roles:

### 3.1 General Users
- **Description:** Students, citizens, and environmental enthusiasts
- **Capabilities:**
  - Register and maintain user profiles
  - Log planted trees with species information and geolocation
  - Upload and manage growth updates with photo evidence
  - Set automated reminders for tree care activities
  - Access comprehensive care guidelines and grafting information
  - Ask questions to botanists and receive expert advice
  - Participate in community leaderboards
  - View their tree plantation statistics

### 3.2 Administrators / Organizations
- **Description:** Environmental organizations, government bodies, and system administrators
- **Capabilities:**
  - Login to admin dashboard with special credentials
  - Verify new tree plantations submitted by users
  - Approve or reject growth updates
  - Monitor overall statistics (total trees, survival rate, top contributors)
  - View and manage tree verification requests
  - Answer botanical questions from users
  - Generate reports on environmental impact
  - Track community participation metrics

---

## 4. System Requirements

### 4.1 Functional Requirements

| ID | Requirement | Description |
|---|---|---|
| FR1 | User Registration & Authentication | Users can create accounts with name, email, and password. Email-based authentication via Supabase. |
| FR2 | User Profile Management | Users can view and edit their profiles, including name and email information. |
| FR3 | Tree Plantation Logging | Users can log newly planted trees with: species type, plantation date, location (geolocation), and initial photos. |
| FR4 | Growth Updates Tracking | Users can add periodic growth updates with photos showing tree progress at different stages. All updates are timestamped and linked to specific trees. |
| FR5 | Care Guidelines | Display comprehensive care instructions including: watering schedules, fertilizer requirements, soil information, and seasonal care tips. |
| FR6 | Grafting Guidelines | Provide detailed information on grafting techniques with diagrams and step-by-step instructions. |
| FR7 | Ask Botanist Feature | Users can submit questions to botanists. Questions show as "Pending" until answered. Botanists can provide detailed responses. |
| FR8 | Notification & Reminder System | Users can set reminders for tree care activities (watering, fertilizing). System generates local notifications based on user-defined schedules. |
| FR9 | Community Leaderboard | Display rankings of users based on number of trees planted. Show user rank, tree count, and top contributors. |
| FR10 | Admin Verification System | Admins can view and verify newly planted trees. Status tracking: pending verification, verified, or rejected. |
| FR11 | Growth Update Verification | Admins can review and approve growth updates submitted by users to ensure data integrity. |
| FR12 | Environmental Dashboard | Display overall statistics including: total trees planted, total users, top 10 contributors, overall environmental impact. |
| FR13 | Browse Categories | Users can browse and learn about different tree categories with detailed information. |
| FR14 | Statistics & Analytics | Display user contribution statistics, tree survival metrics, and environmental impact data. |

### 4.2 Non-Functional Requirements

| ID | Type | Requirement |
|---|---|---|
| NFR1 | Technology Stack | Built using Flutter (frontend), Supabase (backend), PostgreSQL (database), and Dart programming language. |
| NFR2 | Cross-Platform Support | Application supports iOS, Android, and web platforms through single codebase. |
| NFR3 | Performance | App must load screens in less than 2 seconds. Smooth real-time updates using Supabase streaming. |
| NFR4 | Usability | Intuitive UI/UX design following Material Design 3 principles. Easy navigation for all user types. |
| NFR5 | Security | User passwords encrypted via Supabase Auth. Sensitive data protected with row-level security policies. Admin verification prevents spam. |
| NFR6 | Scalability | Cloud-hosted on Supabase, automatically scalable to handle growing user base. |
| NFR7 | Data Integrity | Real-time synchronization ensures data consistency across all devices. |
| NFR8 | Availability | 99% uptime target for backend services. Offline capability for viewing cached data. |
| NFR9 | Image Handling | Support for efficient image compression (max 1200px width, 80% quality) to optimize storage. |
| NFR10 | Localization | Support for multiple timezones and local notification scheduling. |

---

## 5. System Architecture

### 5.1 Architecture Overview

The GreenGrow application follows a **three-tier architecture**:

```
┌─────────────────────────────────────────┐
│         Presentation Layer              │
│  (Flutter Mobile/Web UI)                │
│  ├─ User Screens                        │
│  ├─ Admin Dashboard                     │
│  └─ Shared Components                   │
└─────────────────────────────────────────┘
                    ↕
┌─────────────────────────────────────────┐
│      Business Logic Layer               │
│  (Dart Services & Providers)            │
│  ├─ Authentication Service              │
│  ├─ Tree Management Service             │
│  ├─ Notification Service                │
│  └─ Data Processing                     │
└─────────────────────────────────────────┘
                    ↕
┌─────────────────────────────────────────┐
│      Data Access Layer                  │
│  (Supabase/PostgreSQL)                  │
│  ├─ User Data                           │
│  ├─ Tree Plantation Records             │
│  ├─ Growth Updates                      │
│  ├─ Verification Queue                  │
│  └─ Botanist Q&A                        │
└─────────────────────────────────────────┘
```

### 5.2 User Roles & Access Control

**General Users:**
- Can access: Home, Add Tree, Growth Updates, Browse Categories, Ask Botanist, Set Reminders, Leaderboard, Profile
- Cannot access: Admin Dashboard, Verification System

**Administrators:**
- Can access: Admin Dashboard, Tree Verification, Growth Update Approval, Statistics, Total Contribution View
- Cannot modify: User personal data (except for verification purposes)

### 5.3 Data Models

#### Users Table
- `id` (UUID) - Primary key
- `name` (text) - User's full name
- `email` (text) - Email address
- `created_at` (timestamp)
- `role` (enum) - 'user' or 'admin'

#### Trees Table
- `id` (UUID) - Primary key
- `user_id` (UUID) - Foreign key to users
- `species_type` (text) - Type of tree planted
- `plantation_date` (date)
- `location` (text) - Geolocation
- `status` (enum) - 'pending', 'verified', 'rejected'
- `photo_url` (text) - URL of tree photo
- `created_at` (timestamp)

#### Growth Updates Table
- `id` (UUID) - Primary key
- `tree_id` (UUID) - Foreign key to trees
- `user_id` (UUID) - Foreign key to users
- `description` (text)
- `photo_url` (text)
- `status` (enum) - 'pending', 'approved', 'rejected'
- `created_at` (timestamp)

#### Botanist Questions Table
- `id` (UUID) - Primary key
- `user_id` (UUID) - Foreign key to users
- `question` (text)
- `answer` (text) - Nullable until answered
- `status` (enum) - 'pending', 'answered'
- `created_at` (timestamp)

#### Reminders Table
- `id` (UUID) - Primary key
- `user_id` (UUID) - Foreign key to users
- `reminder_type` (text) - Type of reminder
- `scheduled_time` (timestamp)
- `active` (boolean)

---

## 6. User Interface Design

### 6.1 General User Screens

1. **Login Screen**
   - Email and password input
   - Login button
   - Signup link
   - Admin login option

2. **Signup Screen**
   - Name, email, password input fields
   - Password validation (minimum 6 characters)
   - Create account button
   - Login redirect link

3. **Home Screen**
   - Welcome message with user's name
   - Quick action buttons:
     - Add Tree (green button)
     - Browse Category
     - Ask Botanist
     - View Leaderboard
   - Latest activity feed
   - Profile access

4. **Add Tree Screen**
   - Form fields:
     - Tree species type (text input)
     - Plantation date (date picker)
     - Location (text input)
     - Photo upload
   - Submit button
   - Image picker integration

5. **Growth Update Screen**
   - List of user's trees
   - For each tree: ability to add new update
   - Growth update form:
     - Description textarea
     - Photo upload
   - View all updates in chronological order

6. **Reminders Screen**
   - Set reminder type (watering, fertilizing, etc.)
   - Date and time picker
   - Active reminders list
   - Remove/edit reminder options
   - Local notification trigger

7. **Leaderboard Screen**
   - Top 10 contributors by tree count
   - User's current rank
   - User's tree count
   - Ranking display

8. **Botanist Q&A Screen**
   - Two tabs: "Pending" and "Answered"
   - Question submission form
   - View pending questions status
   - View expert answers

9. **Care Guidelines Screen**
   - Static informational content
   - Watering guidelines
   - Fertilizer recommendations
   - Soil preparation tips

10. **Grafting Guidelines Screen**
    - Detailed grafting instructions
    - Step-by-step process
    - Best practices

11. **Browse Categories Screen**
    - Tree categories with descriptions
    - Species information
    - Care tips per category

12. **Profile Screen**
    - Display user information
    - Edit profile option
    - View statistics
    - Logout button

### 6.2 Admin Screens

1. **Admin Login Screen**
   - Admin email
   - Admin password
   - Special admin credentials

2. **Admin Home Dashboard**
   - Quick statistics cards
   - Navigation to key functions
   - Activity summary

3. **New Trees Verification Page**
   - List of pending tree verifications
   - For each tree: user info, photos, date
   - Verify/Reject buttons
   - Verification status tracking

4. **Growth Updates Review**
   - List of pending growth updates
   - Approve/Reject functionality
   - Timestamp and user details

5. **Overall Statistics**
   - Total trees planted
   - Total users
   - Average trees per user
   - Monthly trends

6. **Dashboard View**
   - Total contribution metrics
   - Environmental impact display
   - Top contributors list
   - Growth charts

---

## 7. Technological Considerations

### 7.1 Technology Stack

| Component | Technology | Reason |
|---|---|---|
| **Frontend Framework** | Flutter | Cross-platform development (iOS, Android, Web) |
| **Programming Language** | Dart | Flutter's native language, strongly typed |
| **Backend Service** | Supabase | Open-source Firebase alternative |
| **Database** | PostgreSQL | Reliable, ACID-compliant relational DB |
| **Authentication** | Supabase Auth | Built-in JWT-based authentication |
| **Real-time Features** | Supabase Realtime | Real-time data synchronization |
| **File Storage** | Supabase Storage | Cloud storage for tree images |
| **Notifications** | Flutter Local Notifications | Local push notifications for reminders |
| **UI Framework** | Material Design 3 | Modern, consistent UI components |
| **Package Management** | Pub.dev | Dart package ecosystem |
| **Image Processing** | Image Picker | Photo capture and selection |
| **Fonts** | Google Fonts | Modern typography |
| **State Management** | Provider | Efficient state management |

### 7.2 Development Requirements

- **Minimum Flutter SDK:** 3.9.2
- **Dart SDK:** ^3.9.2
- **IDE:** Android Studio, VS Code, or Xcode
- **Platforms Supported:** iOS 11+, Android 7+, Modern Web Browsers

### 7.3 Dependencies

```yaml
Key Dependencies:
- supabase_flutter: ^2.10.3 (Backend integration)
- flutter_local_notifications: ^17.2.1 (Reminders)
- image_picker: ^1.1.2 (Photo capture)
- google_fonts: ^6.2.1 (Typography)
- provider: ^6.1.2 (State management)
- cached_network_image: ^3.3.1 (Image caching)
- flutter_svg: ^2.0.10 (SVG support)
- timezone: ^0.9.4 (Timezone handling)
```

---

## 8. System Evolution and Feasibility

### 8.1 Technical Feasibility
**Status:** HIGHLY FEASIBLE
- **Rationale:** Flutter and Supabase are mature, well-documented technologies
- **Benefits:** Code reuse across platforms, rapid development, extensive community support
- **Infrastructure:** Cloud-hosted Supabase eliminates server management overhead
- **Performance:** Real-time capabilities ensure responsive user experience

### 8.2 Operational Feasibility
**Status:** FEASIBLE
- **User Interface:** Intuitive Material Design 3 interface suitable for students and citizens
- **Accessibility:** Cross-platform deployment reaches diverse user base
- **Maintenance:** Cloud infrastructure minimizes operational overhead
- **Scalability:** Supabase automatically scales with user growth

### 8.3 Economic Feasibility
**Status:** COST-EFFECTIVE
- **Development Cost:** Flutter reduces development time through code reuse
- **Infrastructure Cost:** Supabase pricing model is developer-friendly with free tier available
- **Maintenance Cost:** Minimal server management required
- **Comparison:** Significantly cheaper than traditional web + mobile development

### 8.4 Future Enhancements
- Integration with government environmental databases
- Advanced analytics and machine learning for tree survival prediction
- Augmented Reality (AR) for tree identification
- Integration with social media for viral campaigns
- Payment integration for tree sponsorships
- SMS/Email notifications
- API for third-party integrations

---

## 9. Use Cases

### User Use Cases

| ID | Use Case | Actor | Description |
|---|---|---|---|
| UC1 | User Registration | General User | User creates account with name, email, password. Email verified via Supabase. |
| UC2 | User Login | General User | User logs in with email/password credentials. Session maintained. |
| UC3 | Log Tree Plantation | General User | User logs newly planted tree with species, date, location, and photo. |
| UC4 | Add Growth Update | General User | User uploads progress photos and description for existing trees. |
| UC5 | Access Care Guidelines | General User | User views care instructions, watering schedules, and soil information. |
| UC6 | Access Grafting Guidelines | General User | User views detailed grafting instructions and techniques. |
| UC7 | Ask Botanist Question | General User | User submits agricultural question to expert botanists. |
| UC8 | View Question Response | General User | User sees expert answer to submitted question when answered. |
| UC9 | Set Care Reminder | General User | User creates reminder notification for tree maintenance activities. |
| UC10 | Receive Reminder Notification | General User | User receives local notification at scheduled reminder time. |
| UC11 | View Leaderboard | General User | User checks community rankings and their position. |
| UC12 | View Profile | General User | User views personal information and statistics. |
| UC13 | Edit Profile | General User | User updates name and email information. |
| UC14 | Browse Tree Categories | General User | User explores different tree species and information. |

### Admin Use Cases

| ID | Use Case | Actor | Description |
|---|---|---|---|
| UC15 | Admin Login | Administrator | Admin logs in with special admin credentials. |
| UC16 | View Pending Trees | Administrator | Admin reviews trees awaiting verification with user info and photos. |
| UC17 | Verify Tree Entry | Administrator | Admin approves or rejects tree plantation entry. |
| UC18 | Review Growth Updates | Administrator | Admin reviews pending growth update submissions. |
| UC19 | Approve/Reject Update | Administrator | Admin verifies authenticity and approves/rejects update. |
| UC20 | Answer Botanist Question | Administrator | Admin provides expert answer to pending questions. |
| UC21 | View Overall Statistics | Administrator | Admin accesses dashboard with total trees, users, impact metrics. |
| UC22 | View Top Contributors | Administrator | Admin sees list of users with most trees planted. |
| UC23 | Monitor Community Impact | Administrator | Admin tracks environmental metrics and participation trends. |
| UC24 | Logout | Administrator | Admin securely logs out from admin dashboard. |

---

## 10. Data Flow Diagram (DFD)

### Level 0 - Context Diagram
```
[Users] ←→ [GreenGrow App] ←→ [Supabase Backend]
[Admins] ←→ [GreenGrow App] ←→ [PostgreSQL DB]
            ↓                    ↓
      [Local Storage]      [Cloud Storage]
            ↓                    ↓
      [Reminders]          [Images & Files]
```

### Level 1 - Data Flow

**User Registration & Authentication:**
- User enters credentials → App validates → Supabase Auth creates user → User logged in

**Tree Plantation Logging:**
- User enters tree info → App compresses photo → Sends to Supabase → Stored in DB → Queue for verification

**Growth Update:**
- User submits update + photo → App sends to Supabase → Pending approval → Admin review → Approval/Rejection

**Reminder System:**
- User sets reminder → Saved to DB → App checks at scheduled time → Local notification triggered

**Leaderboard:**
- App queries `get_leaderboard()` function → Calculates rankings → Real-time update via Supabase streaming

---

## 11. Security Requirements

### 11.1 Authentication
- **Method:** Supabase Auth with JWT tokens
- **Password Requirements:** Minimum 6 characters
- **Session Management:** Automatic logout after inactivity
- **Admin Access:** Separate admin login credentials

### 11.2 Authorization
- **Row-Level Security (RLS):** PostgreSQL policies restrict data access
- **User Data:** Users can only access their own data
- **Admin Functions:** Only users with admin role can access verification features
- **Data Verification:** Admin verification required before public visibility

### 11.3 Data Protection
- **Encryption in Transit:** HTTPS/TLS for all communications
- **Image Storage:** Cloud storage with access control
- **Sensitive Data:** Passwords hashed by Supabase Auth
- **Backup:** Automatic Supabase backups

### 11.4 Data Privacy
- **GDPR Compliance:** User consent for data collection
- **Data Retention:** Clear policy on data deletion
- **Spam Prevention:** Admin verification prevents fraudulent entries

---

## 12. Testing Requirements

### 12.1 Unit Testing
- Authentication logic
- Data validation
- Reminder scheduling

### 12.2 Integration Testing
- Supabase integration
- Database operations
- API communication
- Image upload/download

### 12.3 User Acceptance Testing
- UI/UX validation
- Feature completeness
- Performance on different devices
- Cross-platform compatibility

### 12.4 Security Testing
- SQL injection prevention
- Authentication bypass attempts
- Data access control

---

## 13. Deployment Strategy

### 13.1 Development Environment
- Flutter dev channel
- Supabase local development option

### 13.2 Production Environment
- Google Play Store (Android)
- Apple App Store (iOS)
- Web deployment (Firebase Hosting or Netlify)

### 13.3 CI/CD Pipeline
- GitHub Actions for automated testing
- Automated builds for each platform
- Automated deployment on version tags

---

## 14. Glossary

| Term | Definition |
|---|---|
| **Supabase** | Open-source Firebase alternative with PostgreSQL backend |
| **Flutter** | Google's cross-platform mobile development framework |
| **Dart** | Programming language used by Flutter |
| **PostgreSQL** | Reliable open-source relational database |
| **JWT** | JSON Web Token for authentication |
| **RLS** | Row-Level Security - database-level access control |
| **Geo-location** | Physical location captured via GPS/map coordinates |
| **Real-time Sync** | Automatic data synchronization across devices |
| **Admin Verification** | Process of confirming tree plantation entries |
| **Growth Update** | Periodic photo and description documenting tree progress |
| **Grafting** | Horticultural technique of joining plants |
| **Leaderboard** | Ranking system based on tree plantation count |
| **Notification** | Alert message sent to user's device |
| **Reminder** | Scheduled notification for tree care activities |

---

## 15. Appendices

### Appendix A: Terminology Reference
- **API:** Application Programming Interface
- **CRUD:** Create, Read, Update, Delete operations
- **UI/UX:** User Interface / User Experience
- **Cloud Computing:** Hosting applications on remote servers
- **Authentication:** Verifying user identity
- **Authorization:** Granting permissions after authentication
- **Real-time:** Immediate data synchronization without delays
- **Image Compression:** Reducing file size while maintaining quality

### Appendix B: References & Resources
- Flutter Documentation: https://flutter.dev/docs
- Supabase Documentation: https://supabase.com/docs
- Material Design 3: https://m3.material.io/
- Dart Language Guide: https://dart.dev/guides

---

**Document Completion Status:** COMPLETE ✓

**Last Updated:** January 21, 2026

---

*Thank You*

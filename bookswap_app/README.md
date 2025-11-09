# BookSwap App

A Flutter-based marketplace application where students can list textbooks and initiate swap offers with other users.

## Features

- **User Authentication**: Firebase Authentication with email/password and email verification
- **Book Listings**: Full CRUD operations for textbook listings
- **Swap System**: Request, accept, or reject book swaps with real-time updates
- **Chat System**: Real-time messaging between users
- **State Management**: Provider pattern for reactive UI updates
- **Responsive UI**: Beautiful, intuitive interface with bottom navigation

## Tech Stack

- **Frontend**: Flutter
- **Backend**: Firebase (Auth, Firestore, Storage)
- **State Management**: Provider
- **Navigation**: Bottom Navigation Bar with 4 screens

## Setup Instructions

### Prerequisites

1. Flutter SDK (3.0 or higher)
2. Firebase account
3. Android Studio / Xcode for emulators

### Firebase Setup

1. Create a new Firebase project at [Firebase Console](https://console.firebase.google.com)
2. Enable Authentication (Email/Password)
3. Create a Firestore Database
4. Enable Firebase Storage
5. Download configuration files:
   - `google-services.json` for Android
   - `GoogleService-Info.plist` for iOS

### Installation

```bash
# Clone the repository
git clone https://github.com/estheredi0406/app_bookswapping
cd bookswap_app

# Install dependencies
flutter pub get

# Run the app
flutter run
```

## Project Structure

```
lib/
├── main.dart
├── models/
│   ├── user_model.dart
│   ├── book_model.dart
│   ├── swap_model.dart
│   └── message_model.dart
├── providers/
│   ├── auth_provider.dart
│   ├── book_provider.dart
│   ├── swap_provider.dart
│   └── chat_provider.dart
├── screens/
│   ├── auth/
│   │   ├── login_screen.dart
│   │   └── signup_screen.dart
│   ├── browse_listings_screen.dart
│   ├── my_listings_screen.dart
│   ├── chats_screen.dart
│   ├── chat_detail_screen.dart
│   └── settings_screen.dart
└── widgets/
    ├── book_card.dart
    ├── swap_card.dart
    └── message_bubble.dart
```

## Database Schema

### Users Collection

```
users/{userId}
  - email: string
  - displayName: string
  - createdAt: timestamp
  - emailVerified: boolean
  - notificationsEnabled: boolean
```

### Books Collection

```
books/{bookId}
  - title: string
  - author: string
  - condition: string (New, Like New, Good, Used)
  - imageUrl: string
  - ownerId: string
  - ownerName: string
  - createdAt: timestamp
  - status: string (available, pending, swapped)
```

### Swaps Collection

```
swaps/{swapId}
  - bookId: string
  - bookTitle: string
  - requesterId: string
  - requesterName: string
  - ownerId: string
  - ownerName: string
  - status: string (pending, accepted, rejected)
  - createdAt: timestamp
```

### Chats Collection

```
chats/{chatId}
  - participants: array[userId1, userId2]
  - lastMessage: string
  - lastMessageTime: timestamp
  - createdAt: timestamp

  messages (subcollection)
    /{messageId}
      - senderId: string
      - text: string
      - timestamp: timestamp
```

## Features Demonstration

See the demo video for:

- User authentication and email verification
- Creating, editing, and deleting book listings
- Browsing all available listings
- Initiating swap offers
- Real-time swap status updates
- Chat functionality between users

## License

MIT License

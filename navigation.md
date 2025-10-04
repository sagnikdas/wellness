# Wellness App Navigation Flow

This document outlines the complete navigation structure of the Wellness App, detailing how users move through different screens and features in the application.

## Main Navigation Structure

The Wellness App uses a bottom navigation bar as its primary navigation method, with two main sections:

1. **Home** - The main dashboard displaying all wellness features
2. **Settings** - Configuration options for all app features

Additionally, a Floating Action Button (FAB) on the Home screen provides access to quick actions.

## Navigation Flow Diagram

```
┌────────────────────────────────────────────────────────────────────┐
│                            App Launch                              │
└───────────────────────────────┬────────────────────────────────────┘
                                │
                                ▼
┌────────────────────────────────────────────────────────────────────┐
│                           Main Screen                              │
└───────────────┬─────────────────────────────────────┬──────────────┘
                │                                     │
                ▼                                     ▼
┌───────────────────────────────┐      ┌─────────────────────────────┐
│        Home Screen            │      │       Settings Screen       │
│   (Wellness Dashboard)        │      │                             │
└─┬─────────┬──────┬─────┬──────┘      └──────┬──────┬───────┬───────┘
  │         │      │     │                    │      │       │
  ▼         ▼      ▼     ▼                    ▼      ▼       ▼
┌─────┐  ┌─────┐ ┌───┐ ┌────┐        ┌──────────┐ ┌─────┐ ┌─────┐
│Break│  │Water│ │Pos│ │Exer│        │Appearance│ │Break│ │Water│
│Card │  │Card │ │ture│ │cise│        │Settings  │ │Set. │ │Set. │
└──┬──┘  └──┬──┘ └─┬─┘ └──┬─┘        └────┬─────┘ └──┬──┘ └──┬──┘
   │        │      │      │                │          │       │
   ▼        ▼      ▼      ▼                ▼          ▼       ▼
┌─────┐  ┌─────┐ ┌───┐ ┌────┐        ┌──────────┐ ┌─────┐ ┌─────┐
│Break│  │Water│ │Pos│ │Exer│        │Theme      │ │Work │ │Goal │
│Detail│ │Track│ │ture│ │cise│        │Selection │ │Break│ │Water│
│Screen│ │Scrn │ │Scrn│ │Scrn│        │          │ │Durat│ │Tgt  │
└─────┘  └─────┘ └───┘ └────┘        └──────────┘ └─────┘ └─────┘
```

## Detailed Navigation Paths

### 1. App Launch Flow
- App starts → Main Screen → Home Screen (default)

### 2. Bottom Navigation Bar
- **Home Tab**: Shows the Wellness Dashboard with all feature cards
- **Settings Tab**: Shows configuration options for all features

### 3. Home Screen Feature Cards

#### 3.1 Wellness Score Card
- Tap → Analytics Detail Screen
  - Shows detailed breakdown of wellness score
  - Displays historical data and trends
  - Provides export options for data

#### 3.2 Break Reminder Card
- Tap → Break Reminder Detail Screen
  - Shows detailed break history
  - Allows configuring custom break patterns
  - Displays stats about break adherence
- Toggle Switch → Activate/Deactivate break timer directly
- Action Buttons:
  - "Take Break Now" → Skips to break immediately
  - "End Break" → Ends current break and returns to work timer

#### 3.3 Water Tracker Card
- Tap → Water Tracker Detail Screen
  - Shows water intake history by day/week/month
  - Displays detailed statistics about hydration
- Quick Add Buttons → Add specific water amounts (100ml, 250ml, 500ml)

#### 3.4 Posture Monitor Card
- Tap → Posture Monitoring Detail Screen
  - Shows camera view with posture detection overlay
  - Displays posture history and statistics
  - Provides posture correction exercises
- Toggle Switch → Enable/Disable posture monitoring
- Sensitivity Slider → Adjust detection sensitivity

#### 3.5 Exercise Card
- Tap → Exercise Library Screen
  - Shows categorized list of exercises
  - Allows filtering by body part or duration
  - Displays exercise history and completion stats
- Exercise Item → Exercise Detail Screen
  - Shows step-by-step instructions
  - Includes timer for guided exercise session
  - Provides completion tracking

### 4. Floating Action Button (Quick Actions)
- Tap → Quick Actions Modal Bottom Sheet
  - "Start/Stop Break Timer" → Toggle break timer state
  - "Add Water (250ml)" → Quickly add water intake
  - "Quick Exercise" → Navigate to Quick Exercise Screen
    - Shows a recommended short exercise based on user history

### 5. Settings Screen

#### 5.1 Appearance Settings
- Theme Selection → Toggle between Light/Dark/System theme

#### 5.2 Break Reminder Settings
- Work Duration → Adjust work session length (5-120 minutes)
- Break Duration → Adjust break length (1-60 minutes)
- Smart Break Detection → Toggle accelerometer-based detection
- 20-20-20 Rule → Toggle eye strain prevention notifications

#### 5.3 Water Tracker Settings
- Daily Water Goal → Adjust target intake (1500-4000ml)
- Weather Adjusted Recommendation → View personalized hydration target

#### 5.4 Privacy & Security Settings
- Camera Permission → Manage posture monitoring permission
- Biometric Authentication → Enable/disable additional security
- Data Storage Information → View data privacy details

#### 5.5 About Section
- App Version → Display current version
- Terms of Service → View legal terms
- Privacy Policy → View privacy details

## Modal and Dialog Navigation

### Notifications
- Break Reminder Notification → Tap → Return to app on Break Timer screen
- 20-20-20 Rule Notification → Tap → Show eye exercise dialog
- Posture Alert Notification → Tap → Return to app on Posture Correction screen
- Water Reminder Notification → Tap → Return to app on Water Tracker screen

### Permission Requests
- Camera Permission Dialog → Grant/Deny camera access for posture monitoring
- Location Permission Dialog → Grant/Deny location access for work location detection
- Activity Recognition Dialog → Grant/Deny permission for step counting

## Deep Linking

The app supports deep linking to specific features:

- `wellness://break` → Open Break Reminder Detail Screen
- `wellness://water` → Open Water Tracker Detail Screen
- `wellness://posture` → Open Posture Monitoring Detail Screen
- `wellness://exercise` → Open Exercise Library Screen
- `wellness://analytics` → Open Analytics Detail Screen
- `wellness://settings` → Open Settings Screen

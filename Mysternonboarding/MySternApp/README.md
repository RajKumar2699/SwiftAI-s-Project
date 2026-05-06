# MyStern iOS App — Complete UIKit Project

## Files Overview

| File | Description |
|------|-------------|
| `AppDelegate.swift` | App entry point, global UIKit appearance |
| `SceneDelegate.swift` | Window setup, launches AppCoordinator |
| `AppCoordinator.swift` | All navigation flow in one place |
| `DesignSystem.swift` | Colors, fonts, spacing, reusable components |
| `Extensions.swift` | UIColor hex, layout helpers, keyboard utils |
| `SupabaseService.swift` | All Supabase API calls (auth + profile + storage) |
| `SignInViewController.swift` | Login screen |
| `SignUpViewController.swift` | Create account screen |
| `ForgotPasswordViewController.swift` | Reset password modal |
| `OnboardingWelcomeViewController.swift` | Onboarding step 1 — feature showcase |
| `CreateProfileViewController.swift` | Profile form (name, gender, birth date, etc.) |
| `PalmReadingViewController.swift` | Palm photo upload + tips |
| `CreditsWelcomeViewController.swift` | Welcome + 4 free credits screen |
| `DashboardViewController.swift` | Main app home screen |

---

## App Flow

```
App Launch
    │
    ├─ isLoggedIn? ──YES──► Dashboard
    │
    └─ NO ──► SignIn
                ├─ Sign Up ──► CreateAccount ──► Onboarding ──► CreateProfile ──► PalmReading ──► Credits ──► Dashboard
                ├─ Forgot Password ──► (email sent) ──► back to SignIn
                └─ Sign In ──► Dashboard (if profile exists)
```

---

## Xcode Setup

### Step 1 — Create Project
1. Open Xcode → **File → New → Project**
2. Select **iOS → App**
3. Set:
   - **Interface:** UIKit
   - **Life Cycle:** UIKit App Delegate  
   - **Language:** Swift
   - Minimum deployment: **iOS 15.0**

### Step 2 — Remove Storyboard
1. Select project target → **General** tab
2. Clear the **"Main Interface"** field (under Deployment Info)
3. Delete `Main.storyboard` from Project Navigator
4. In `Info.plist`, delete the key `UIMainStoryboardFile`

### Step 3 — Add All Swift Files
Drag all `.swift` files from this project into your Xcode project navigator.  
Make sure **"Copy items if needed"** is checked and **"Add to target"** is checked.

### Step 4 — Configure Supabase
Open `SupabaseService.swift` and replace:
```swift
private let supabaseURL = "https://YOUR_PROJECT_ID.supabase.co"
private let anonKey     = "YOUR_ANON_KEY"
```

Get these from: **Supabase Dashboard → Project Settings → API**

### Step 5 — Create Supabase Tables

Run this SQL in your Supabase SQL Editor:

```sql
-- Profiles table
CREATE TABLE profiles (
  user_id      UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  full_name    TEXT NOT NULL,
  relationship TEXT,
  gender       TEXT,
  birth_date   DATE,
  birth_time   TEXT,
  birth_place  TEXT,
  timezone     TEXT,
  palm_image_url TEXT,
  credits      INTEGER DEFAULT 4,
  created_at   TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Enable Row Level Security
ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;

-- Policy: users can only see their own profile
CREATE POLICY "Users can view own profile"
  ON profiles FOR SELECT USING (auth.uid() = user_id);

CREATE POLICY "Users can insert own profile"
  ON profiles FOR INSERT WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update own profile"
  ON profiles FOR UPDATE USING (auth.uid() = user_id);
```

### Step 6 — Create Storage Bucket

In Supabase Dashboard → **Storage**:
1. Create bucket named **`palms`**
2. Make it **private**
3. Add policy: authenticated users can upload to their own folder

```sql
CREATE POLICY "Users upload own palm"
ON storage.objects FOR INSERT
WITH CHECK (bucket_id = 'palms' AND auth.uid()::text = (storage.foldername(name))[1]);
```

### Step 7 — Add Photo Library Permission

In `Info.plist`, add:
```xml
<key>NSCameraUsageDescription</key>
<string>MyStern needs camera access to capture your palm for reading</string>
<key>NSPhotoLibraryUsageDescription</key>
<string>MyStern needs photo library access to select your palm image</string>
```

---

## Design System

| Token | Value |
|-------|-------|
| Background | `#0A0614` |
| Primary Purple | `#8B5CF6` |
| Card Background | `#150D2E` |
| Card Border | `#2D1F5E` |
| Text Primary | `#FFFFFF` |
| Text Secondary | `#9CA3AF` |
| Input Background | `#1E1340` |

---

## Architecture

- **Pattern:** MVC + Coordinator
- **No storyboards** — 100% programmatic UIKit
- **Async/await** for all network calls
- **Coordinator** handles all navigation (no push/pop scattered in VCs)

---

## Next Features to Build

- [ ] Birth Chart detail screen
- [ ] Daily Horoscope detail
- [ ] Numerology calculator
- [ ] Astrocartography map view
- [ ] In-app purchases / subscription paywall
- [ ] Push notifications for daily horoscope

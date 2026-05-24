# 🔧 HIRFLI — Services Marketplace App
## Complete Full-Stack Architecture Plan
### Laravel 12 API Backend + Flutter Frontend (iOS & Android)

---

## TABLE OF CONTENTS

1. [Tech Stack Decision](#1-tech-stack-decision)
2. [System Architecture Overview](#2-system-architecture-overview)
3. [Database Schema — Complete Tables & Columns](#3-database-schema)
4. [Laravel Backend Structure](#4-laravel-backend-structure)
5. [API Endpoints — Full Route Map](#5-api-endpoints)
6. [Real-Time System (WebSockets)](#6-real-time-system)
7. [Frontend (Flutter) — Screen Map & Navigation](#7-frontend-flutter)
8. [Authentication Flow](#8-authentication-flow)
9. [Location Engine](#9-location-engine)
10. [Push Notifications](#10-push-notifications)
11. [Admin Dashboard](#11-admin-dashboard)
12. [File & Image Handling](#12-file-and-image-handling)
13. [Deployment Architecture](#13-deployment-architecture)

---

## 1. TECH STACK DECISION

### Backend
| Layer | Technology | Reason |
|-------|-----------|--------|
| Framework | **Laravel 12.x** | Mature ecosystem, Sanctum auth, Reverb WebSockets, Eloquent ORM |
| Database | **MySQL 8.0+** | Spatial index support, ST_Distance_Sphere, mature & reliable |
| Cache | **Redis** | Session store, queue driver, real-time pub/sub for Reverb |
| WebSocket | **Laravel Reverb** | First-party, zero external dependency, Pusher-protocol compatible |
| Queue | **Laravel Horizon + Redis** | Background jobs: notifications, approvals, location broadcasts |
| Storage | **Laravel Storage (S3-compatible)** | Profile photos, product images, banners |
| Search | **Laravel Scout + Meilisearch** | Fast full-text search across professionals, products, categories |
| Auth | **Laravel Sanctum** | Token-based auth for mobile, SPA-friendly |
| API Docs | **Laravel Scribe** | Auto-generated interactive API documentation |

### Frontend (Mobile)
| Layer | Technology | Reason |
|-------|-----------|--------|
| Framework | **Flutter 3.x (Dart)** | Superior map/animation performance, pixel-perfect UI, single codebase iOS+Android |
| State Mgmt | **Riverpod 2.x** | Compile-safe, testable, scales well |
| HTTP Client | **Dio** | Interceptors for auth tokens, retry logic |
| Maps | **google_maps_flutter** | Native Google Maps with custom markers, polylines, live tracking |
| WebSocket | **laravel_echo_dart + web_socket_channel** | Connects to Laravel Reverb |
| Local Storage | **Hive / SharedPreferences** | Token storage, user preferences, dark/light theme |
| Push | **firebase_messaging** | FCM for both iOS and Android |
| Image Picker | **image_picker + image_cropper** | Profile photos, product uploads |
| Localization | **flutter_localizations + intl** | Arabic / English support |

---

## 2. SYSTEM ARCHITECTURE OVERVIEW

```
┌──────────────────────────────────────────────────────────────┐
│                    FLUTTER MOBILE APP                        │
│              (iOS + Android — Single Codebase)               │
│                                                              │
│  ┌──────────┐ ┌──────────┐ ┌──────────┐ ┌───────────────┐  │
│  │  Home    │ │Categories│ │  Chat    │ │  Marketplace  │  │
│  │  Screen  │ │& Search  │ │  System  │ │  (Show Work)  │  │
│  └────┬─────┘ └────┬─────┘ └────┬─────┘ └──────┬────────┘  │
│       │             │            │               │           │
│  ┌────▼─────────────▼────────────▼───────────────▼────────┐ │
│  │               API Service Layer (Dio)                   │ │
│  │          + Laravel Echo (WebSocket Client)              │ │
│  └────────────────────────┬───────────────────────────────┘ │
└───────────────────────────┼─────────────────────────────────┘
                            │ HTTPS + WSS
┌───────────────────────────▼─────────────────────────────────┐
│                     NGINX REVERSE PROXY                      │
│              (SSL Termination, Load Balancing)               │
└──────────┬──────────────────────────────┬───────────────────┘
           │ :80/:443                     │ :8080 (WSS)
┌──────────▼──────────┐       ┌───────────▼───────────────────┐
│   LARAVEL 12 API    │       │      LARAVEL REVERB           │
│                     │       │   (WebSocket Server)           │
│  ┌───────────────┐  │       │                               │
│  │  Controllers  │  │       │  • Live location tracking     │
│  │  Services     │  │       │  • Chat messages              │
│  │  Resources    │  │       │  • Order status updates       │
│  │  Policies     │  │       │  • Arrival notifications      │
│  └───────┬───────┘  │       └──────────────┬────────────────┘
│          │          │                      │
│  ┌───────▼───────┐  │            ┌─────────▼──────┐
│  │  Eloquent ORM │  │            │    Redis       │
│  └───────┬───────┘  │            │  (Pub/Sub +    │
│          │          │            │   Queue +      │
└──────────┼──────────┘            │   Cache)       │
           │                       └────────────────┘
┌──────────▼──────────┐
│     MySQL 8.0+      │
│  (Spatial Indexes)  │
└─────────────────────┘
```

---

## 3. DATABASE SCHEMA

### 3.1 `users`
The central user table — every person (customer, professional, admin) is a user first.

| Column | Type | Constraints | Description |
|--------|------|------------|-------------|
| id | BIGINT UNSIGNED | PK, AUTO_INCREMENT | |
| uuid | CHAR(36) | UNIQUE, NOT NULL | Public-facing identifier |
| full_name | VARCHAR(150) | NOT NULL | Display name |
| email | VARCHAR(255) | UNIQUE, NULLABLE | Login via email |
| email_verified_at | TIMESTAMP | NULLABLE | Email verification timestamp |
| phone | VARCHAR(20) | UNIQUE, NOT NULL | Primary phone (verified) |
| phone_verified_at | TIMESTAMP | NULLABLE | OTP verification timestamp |
| password | VARCHAR(255) | NOT NULL | Bcrypt hashed |
| avatar | VARCHAR(500) | NULLABLE | Profile photo path (S3) |
| role | ENUM('customer','professional','admin') | NOT NULL, DEFAULT 'customer' | User role |
| latitude | DECIMAL(10,7) | NULLABLE | Current GPS lat |
| longitude | DECIMAL(10,7) | NULLABLE | Current GPS lng |
| governorate_id | BIGINT UNSIGNED | FK → governorates.id, NULLABLE | Selected region |
| locale | VARCHAR(5) | DEFAULT 'ar' | Preferred language (ar/en) |
| theme | ENUM('light','dark') | DEFAULT 'light' | UI theme preference |
| fcm_token | VARCHAR(500) | NULLABLE | Firebase push token |
| is_online | BOOLEAN | DEFAULT false | Online status |
| last_seen_at | TIMESTAMP | NULLABLE | Last activity |
| is_blocked | BOOLEAN | DEFAULT false | Admin block flag |
| blocked_reason | VARCHAR(500) | NULLABLE | Reason for block |
| created_at | TIMESTAMP | | |
| updated_at | TIMESTAMP | | |
| deleted_at | TIMESTAMP | NULLABLE | Soft delete |

**Indexes:** `email`, `phone`, `role`, `governorate_id`, SPATIAL(`latitude`, `longitude`)

---

### 3.2 `governorates`
Regions / governorates for location filtering.

| Column | Type | Constraints | Description |
|--------|------|------------|-------------|
| id | BIGINT UNSIGNED | PK, AUTO_INCREMENT | |
| name_ar | VARCHAR(100) | NOT NULL | Arabic name |
| name_en | VARCHAR(100) | NOT NULL | English name |
| latitude | DECIMAL(10,7) | NULLABLE | Center point lat |
| longitude | DECIMAL(10,7) | NULLABLE | Center point lng |
| is_active | BOOLEAN | DEFAULT true | |
| sort_order | INT | DEFAULT 0 | Display ordering |
| created_at | TIMESTAMP | | |
| updated_at | TIMESTAMP | | |

---

### 3.3 `categories`
Main service categories (Cars, Homes, Health, etc.)

| Column | Type | Constraints | Description |
|--------|------|------------|-------------|
| id | BIGINT UNSIGNED | PK, AUTO_INCREMENT | |
| name_ar | VARCHAR(150) | NOT NULL | Arabic name |
| name_en | VARCHAR(150) | NOT NULL | English name |
| slug | VARCHAR(170) | UNIQUE, NOT NULL | URL-friendly slug |
| icon | VARCHAR(500) | NULLABLE | Category icon path |
| image | VARCHAR(500) | NULLABLE | Category cover image |
| description_ar | TEXT | NULLABLE | |
| description_en | TEXT | NULLABLE | |
| parent_id | BIGINT UNSIGNED | FK → categories.id, NULLABLE | NULL = main category; set = subcategory |
| sort_order | INT | DEFAULT 0 | Display ordering |
| is_active | BOOLEAN | DEFAULT true | Toggleable from admin |
| created_at | TIMESTAMP | | |
| updated_at | TIMESTAMP | | |
| deleted_at | TIMESTAMP | NULLABLE | |

**Self-referencing:** `parent_id` allows infinite nesting. Top-level categories have `parent_id = NULL`.

**Indexes:** `slug`, `parent_id`, `is_active`, `sort_order`

---

### 3.4 `professional_profiles`
Extended profile for users with role='professional'.

| Column | Type | Constraints | Description |
|--------|------|------------|-------------|
| id | BIGINT UNSIGNED | PK, AUTO_INCREMENT | |
| user_id | BIGINT UNSIGNED | FK → users.id, UNIQUE, NOT NULL | One-to-one with user |
| category_id | BIGINT UNSIGNED | FK → categories.id, NOT NULL | Main category |
| subcategory_id | BIGINT UNSIGNED | FK → categories.id, NULLABLE | Subcategory specialization |
| custom_category | VARCHAR(200) | NULLABLE | If category not listed |
| bio_ar | TEXT | NULLABLE | Arabic bio/description |
| bio_en | TEXT | NULLABLE | English bio/description |
| experience_years | TINYINT UNSIGNED | DEFAULT 0 | Years of experience |
| specialization_ar | VARCHAR(300) | NULLABLE | e.g. "American cars" |
| specialization_en | VARCHAR(300) | NULLABLE | |
| work_latitude | DECIMAL(10,7) | NOT NULL | Workshop/base lat |
| work_longitude | DECIMAL(10,7) | NOT NULL | Workshop/base lng |
| work_address | VARCHAR(500) | NULLABLE | Human-readable address |
| governorate_id | BIGINT UNSIGNED | FK → governorates.id, NULLABLE | Work region |
| is_available | BOOLEAN | DEFAULT true | Accepting orders now |
| is_mobile | BOOLEAN | DEFAULT false | Can travel to customer |
| approval_status | ENUM('pending','approved','rejected') | DEFAULT 'pending' | Admin approval |
| approved_at | TIMESTAMP | NULLABLE | |
| rejected_reason | VARCHAR(500) | NULLABLE | |
| avg_rating | DECIMAL(3,2) | DEFAULT 0.00 | Cached avg star rating (1.00–5.00) |
| total_ratings | INT UNSIGNED | DEFAULT 0 | Cached total rating count |
| completed_orders | INT UNSIGNED | DEFAULT 0 | Cached count |
| commission_rate | DECIMAL(5,2) | DEFAULT 10.00 | Percentage per order |
| created_at | TIMESTAMP | | |
| updated_at | TIMESTAMP | | |

**Indexes:** `user_id`, `category_id`, `subcategory_id`, `approval_status`, `is_available`, SPATIAL(`work_latitude`, `work_longitude`), `avg_rating`, `completed_orders`

---

### 3.5 `professional_galleries`
Portfolio images for professionals.

| Column | Type | Constraints | Description |
|--------|------|------------|-------------|
| id | BIGINT UNSIGNED | PK, AUTO_INCREMENT | |
| professional_profile_id | BIGINT UNSIGNED | FK → professional_profiles.id, NOT NULL | |
| image_path | VARCHAR(500) | NOT NULL | S3 path |
| caption | VARCHAR(300) | NULLABLE | |
| sort_order | INT | DEFAULT 0 | |
| created_at | TIMESTAMP | | |
| updated_at | TIMESTAMP | | |

---

### 3.6 `skill_showcases`
"Showcase Your Skill" feature — separate from professional registration.

| Column | Type | Constraints | Description |
|--------|------|------------|-------------|
| id | BIGINT UNSIGNED | PK, AUTO_INCREMENT | |
| user_id | BIGINT UNSIGNED | FK → users.id, NOT NULL | |
| title_ar | VARCHAR(200) | NOT NULL | |
| title_en | VARCHAR(200) | NULLABLE | |
| description_ar | TEXT | NOT NULL | Full skill description |
| description_en | TEXT | NULLABLE | |
| technical_details | TEXT | NULLABLE | Technical specs |
| category_id | BIGINT UNSIGNED | FK → categories.id, NULLABLE | |
| approval_status | ENUM('pending','approved','rejected') | DEFAULT 'pending' | |
| rejected_reason | VARCHAR(500) | NULLABLE | |
| avg_rating | DECIMAL(3,2) | DEFAULT 0.00 | |
| total_ratings | INT UNSIGNED | DEFAULT 0 | |
| completed_orders | INT UNSIGNED | DEFAULT 0 | |
| created_at | TIMESTAMP | | |
| updated_at | TIMESTAMP | | |

---

### 3.7 `skill_showcase_images`

| Column | Type | Constraints | Description |
|--------|------|------------|-------------|
| id | BIGINT UNSIGNED | PK, AUTO_INCREMENT | |
| skill_showcase_id | BIGINT UNSIGNED | FK → skill_showcases.id, NOT NULL | |
| image_path | VARCHAR(500) | NOT NULL | |
| sort_order | INT | DEFAULT 0 | |
| created_at | TIMESTAMP | | |

---

### 3.8 `banners`
Animated homepage banners (offers, ads, notifications).

| Column | Type | Constraints | Description |
|--------|------|------------|-------------|
| id | BIGINT UNSIGNED | PK, AUTO_INCREMENT | |
| title_ar | VARCHAR(200) | NOT NULL | |
| title_en | VARCHAR(200) | NULLABLE | |
| subtitle_ar | VARCHAR(300) | NULLABLE | |
| subtitle_en | VARCHAR(300) | NULLABLE | |
| image | VARCHAR(500) | NOT NULL | Banner image path |
| type | ENUM('offer','advertisement','notification') | NOT NULL | |
| action_type | ENUM('url','category','professional','product','none') | DEFAULT 'none' | What happens on tap |
| action_value | VARCHAR(500) | NULLABLE | URL or ID depending on action_type |
| starts_at | TIMESTAMP | NULLABLE | Scheduling |
| ends_at | TIMESTAMP | NULLABLE | Auto-expire |
| is_active | BOOLEAN | DEFAULT true | |
| sort_order | INT | DEFAULT 0 | |
| click_count | INT UNSIGNED | DEFAULT 0 | Analytics |
| created_at | TIMESTAMP | | |
| updated_at | TIMESTAMP | | |

---

### 3.9 `service_requests` (Orders)
Core order table — a customer requests service from a professional.

| Column | Type | Constraints | Description |
|--------|------|------------|-------------|
| id | BIGINT UNSIGNED | PK, AUTO_INCREMENT | |
| uuid | CHAR(36) | UNIQUE, NOT NULL | Public identifier |
| customer_id | BIGINT UNSIGNED | FK → users.id, NOT NULL | Who's requesting |
| professional_id | BIGINT UNSIGNED | FK → users.id, NOT NULL | Who's providing |
| professional_profile_id | BIGINT UNSIGNED | FK → professional_profiles.id, NULLABLE | |
| category_id | BIGINT UNSIGNED | FK → categories.id, NULLABLE | |
| subcategory_id | BIGINT UNSIGNED | FK → categories.id, NULLABLE | |
| title | VARCHAR(300) | NOT NULL | Brief request title |
| description | TEXT | NOT NULL | Detailed request |
| customer_latitude | DECIMAL(10,7) | NULLABLE | Where customer needs service |
| customer_longitude | DECIMAL(10,7) | NULLABLE | |
| customer_address | VARCHAR(500) | NULLABLE | |
| status | ENUM('pending','accepted','on_the_way','arrived','in_progress','completed','cancelled','rejected') | DEFAULT 'pending' | Order lifecycle |
| rejection_reason | VARCHAR(500) | NULLABLE | If professional declines |
| cancellation_reason | VARCHAR(500) | NULLABLE | |
| cancelled_by | ENUM('customer','professional','admin') | NULLABLE | |
| accepted_at | TIMESTAMP | NULLABLE | |
| started_at | TIMESTAMP | NULLABLE | Professional began work |
| completed_at | TIMESTAMP | NULLABLE | |
| estimated_price | DECIMAL(10,2) | NULLABLE | Quote from professional |
| final_price | DECIMAL(10,2) | NULLABLE | Actual final price |
| commission_amount | DECIMAL(10,2) | NULLABLE | Platform fee |
| commission_rate | DECIMAL(5,2) | NULLABLE | Snapshot of rate at order time |
| notes | TEXT | NULLABLE | Additional notes |
| created_at | TIMESTAMP | | |
| updated_at | TIMESTAMP | | |

**Indexes:** `uuid`, `customer_id`, `professional_id`, `status`, `created_at`

---

### 3.10 `service_request_images`
Images attached to a service request.

| Column | Type | Constraints | Description |
|--------|------|------------|-------------|
| id | BIGINT UNSIGNED | PK, AUTO_INCREMENT | |
| service_request_id | BIGINT UNSIGNED | FK → service_requests.id, NOT NULL | |
| image_path | VARCHAR(500) | NOT NULL | |
| uploaded_by | ENUM('customer','professional') | NOT NULL | |
| created_at | TIMESTAMP | | |

---

### 3.11 `location_tracks`
Real-time location breadcrumbs for live tracking.

| Column | Type | Constraints | Description |
|--------|------|------------|-------------|
| id | BIGINT UNSIGNED | PK, AUTO_INCREMENT | |
| service_request_id | BIGINT UNSIGNED | FK → service_requests.id, NOT NULL | Which active order |
| user_id | BIGINT UNSIGNED | FK → users.id, NOT NULL | The professional |
| latitude | DECIMAL(10,7) | NOT NULL | |
| longitude | DECIMAL(10,7) | NOT NULL | |
| heading | DECIMAL(5,2) | NULLABLE | Compass direction (0–360) |
| speed | DECIMAL(6,2) | NULLABLE | km/h |
| recorded_at | TIMESTAMP | NOT NULL | GPS timestamp |
| created_at | TIMESTAMP | | |

**Indexes:** `service_request_id`, `user_id`, `recorded_at`

> **Note:** This table stores historical breadcrumbs. For the live position, we broadcast via Reverb WebSocket and cache the latest position in Redis (`location:user:{id}`).

---

### 3.12 `conversations`

| Column | Type | Constraints | Description |
|--------|------|------------|-------------|
| id | BIGINT UNSIGNED | PK, AUTO_INCREMENT | |
| uuid | CHAR(36) | UNIQUE, NOT NULL | |
| service_request_id | BIGINT UNSIGNED | FK → service_requests.id, NULLABLE | Linked order (if any) |
| participant_one_id | BIGINT UNSIGNED | FK → users.id, NOT NULL | |
| participant_two_id | BIGINT UNSIGNED | FK → users.id, NOT NULL | |
| last_message_at | TIMESTAMP | NULLABLE | For sorting chat list |
| deleted_by_one | BOOLEAN | DEFAULT false | Soft delete per user |
| deleted_by_two | BOOLEAN | DEFAULT false | |
| created_at | TIMESTAMP | | |
| updated_at | TIMESTAMP | | |

**Indexes:** `participant_one_id`, `participant_two_id`, `last_message_at`

---

### 3.13 `messages`

| Column | Type | Constraints | Description |
|--------|------|------------|-------------|
| id | BIGINT UNSIGNED | PK, AUTO_INCREMENT | |
| uuid | CHAR(36) | UNIQUE, NOT NULL | |
| conversation_id | BIGINT UNSIGNED | FK → conversations.id, NOT NULL | |
| sender_id | BIGINT UNSIGNED | FK → users.id, NOT NULL | |
| body | TEXT | NULLABLE | Text content |
| type | ENUM('text','image','location','system') | DEFAULT 'text' | |
| image_path | VARCHAR(500) | NULLABLE | If type = image |
| latitude | DECIMAL(10,7) | NULLABLE | If type = location |
| longitude | DECIMAL(10,7) | NULLABLE | |
| is_read | BOOLEAN | DEFAULT false | |
| read_at | TIMESTAMP | NULLABLE | |
| created_at | TIMESTAMP | | |
| updated_at | TIMESTAMP | | |
| deleted_at | TIMESTAMP | NULLABLE | |

**Indexes:** `conversation_id`, `sender_id`, `created_at`, `is_read`

---

### 3.14 `reviews`

| Column | Type | Constraints | Description |
|--------|------|------------|-------------|
| id | BIGINT UNSIGNED | PK, AUTO_INCREMENT | |
| service_request_id | BIGINT UNSIGNED | FK → service_requests.id, UNIQUE, NOT NULL | One review per order |
| reviewer_id | BIGINT UNSIGNED | FK → users.id, NOT NULL | Customer |
| reviewee_id | BIGINT UNSIGNED | FK → users.id, NOT NULL | Professional |
| rating | TINYINT UNSIGNED | NOT NULL, CHECK (1–5) | Star rating |
| comment | TEXT | NULLABLE | Written review |
| is_visible | BOOLEAN | DEFAULT true | Admin can hide |
| created_at | TIMESTAMP | | |
| updated_at | TIMESTAMP | | |

**Indexes:** `reviewee_id`, `rating`, `service_request_id`

---

### 3.15 `favorites`

| Column | Type | Constraints | Description |
|--------|------|------------|-------------|
| id | BIGINT UNSIGNED | PK, AUTO_INCREMENT | |
| user_id | BIGINT UNSIGNED | FK → users.id, NOT NULL | |
| favorable_type | VARCHAR(100) | NOT NULL | Polymorphic: 'professional_profile', 'store', 'skill_showcase' |
| favorable_id | BIGINT UNSIGNED | NOT NULL | |
| created_at | TIMESTAMP | | |

**Unique constraint:** (`user_id`, `favorable_type`, `favorable_id`)

---

### 3.16 `notifications`

| Column | Type | Constraints | Description |
|--------|------|------------|-------------|
| id | CHAR(36) | PK (UUID) | Laravel's built-in notification UUID |
| type | VARCHAR(255) | NOT NULL | Notification class FQCN |
| notifiable_type | VARCHAR(255) | NOT NULL | Polymorphic |
| notifiable_id | BIGINT UNSIGNED | NOT NULL | |
| data | JSON | NOT NULL | Payload |
| read_at | TIMESTAMP | NULLABLE | |
| created_at | TIMESTAMP | | |

> Uses Laravel's built-in `notifications` table schema.

---

### 3.17 `stores` (In-App Marketplace / "Show Your Work")

| Column | Type | Constraints | Description |
|--------|------|------------|-------------|
| id | BIGINT UNSIGNED | PK, AUTO_INCREMENT | |
| user_id | BIGINT UNSIGNED | FK → users.id, NOT NULL | Store owner |
| name_ar | VARCHAR(200) | NOT NULL | Store display name |
| name_en | VARCHAR(200) | NULLABLE | |
| slug | VARCHAR(220) | UNIQUE, NOT NULL | |
| description_ar | TEXT | NULLABLE | |
| description_en | TEXT | NULLABLE | |
| cover_image | VARCHAR(500) | NULLABLE | Store banner |
| logo | VARCHAR(500) | NULLABLE | |
| store_type | ENUM('handmade','non_handmade','mixed') | DEFAULT 'mixed' | |
| approval_status | ENUM('pending','approved','rejected') | DEFAULT 'pending' | |
| rejected_reason | VARCHAR(500) | NULLABLE | |
| is_active | BOOLEAN | DEFAULT true | |
| governorate_id | BIGINT UNSIGNED | FK → governorates.id, NULLABLE | |
| phone | VARCHAR(20) | NULLABLE | Contact phone |
| whatsapp | VARCHAR(20) | NULLABLE | |
| avg_rating | DECIMAL(3,2) | DEFAULT 0.00 | |
| total_products | INT UNSIGNED | DEFAULT 0 | Cached |
| created_at | TIMESTAMP | | |
| updated_at | TIMESTAMP | | |
| deleted_at | TIMESTAMP | NULLABLE | |

---

### 3.18 `products` (Store items)

| Column | Type | Constraints | Description |
|--------|------|------------|-------------|
| id | BIGINT UNSIGNED | PK, AUTO_INCREMENT | |
| store_id | BIGINT UNSIGNED | FK → stores.id, NOT NULL | |
| name_ar | VARCHAR(200) | NOT NULL | |
| name_en | VARCHAR(200) | NULLABLE | |
| slug | VARCHAR(220) | UNIQUE, NOT NULL | |
| description_ar | TEXT | NULLABLE | |
| description_en | TEXT | NULLABLE | |
| price | DECIMAL(10,2) | NULLABLE | 0 or NULL = contact for price |
| category_id | BIGINT UNSIGNED | FK → categories.id, NULLABLE | |
| approval_status | ENUM('pending','approved','rejected') | DEFAULT 'pending' | |
| is_active | BOOLEAN | DEFAULT true | |
| view_count | INT UNSIGNED | DEFAULT 0 | |
| created_at | TIMESTAMP | | |
| updated_at | TIMESTAMP | | |
| deleted_at | TIMESTAMP | NULLABLE | |

---

### 3.19 `product_images`

| Column | Type | Constraints | Description |
|--------|------|------------|-------------|
| id | BIGINT UNSIGNED | PK, AUTO_INCREMENT | |
| product_id | BIGINT UNSIGNED | FK → products.id, NOT NULL | |
| image_path | VARCHAR(500) | NOT NULL | |
| is_primary | BOOLEAN | DEFAULT false | Featured thumbnail |
| sort_order | INT | DEFAULT 0 | |
| created_at | TIMESTAMP | | |

---

### 3.20 `reports`
Block / Report system.

| Column | Type | Constraints | Description |
|--------|------|------------|-------------|
| id | BIGINT UNSIGNED | PK, AUTO_INCREMENT | |
| reporter_id | BIGINT UNSIGNED | FK → users.id, NOT NULL | Who reported |
| reportable_type | VARCHAR(100) | NOT NULL | Polymorphic: 'user', 'review', 'product', 'store' |
| reportable_id | BIGINT UNSIGNED | NOT NULL | |
| reason | ENUM('spam','inappropriate','fraud','harassment','other') | NOT NULL | |
| description | TEXT | NULLABLE | |
| status | ENUM('pending','reviewed','resolved','dismissed') | DEFAULT 'pending' | |
| admin_notes | TEXT | NULLABLE | |
| resolved_at | TIMESTAMP | NULLABLE | |
| created_at | TIMESTAMP | | |
| updated_at | TIMESTAMP | | |

---

### 3.21 `blocks`
User-to-user blocking.

| Column | Type | Constraints | Description |
|--------|------|------------|-------------|
| id | BIGINT UNSIGNED | PK, AUTO_INCREMENT | |
| blocker_id | BIGINT UNSIGNED | FK → users.id, NOT NULL | |
| blocked_id | BIGINT UNSIGNED | FK → users.id, NOT NULL | |
| created_at | TIMESTAMP | | |

**Unique constraint:** (`blocker_id`, `blocked_id`)

---

### 3.22 `support_tickets`
Complaints & technical support.

| Column | Type | Constraints | Description |
|--------|------|------------|-------------|
| id | BIGINT UNSIGNED | PK, AUTO_INCREMENT | |
| uuid | CHAR(36) | UNIQUE, NOT NULL | |
| user_id | BIGINT UNSIGNED | FK → users.id, NOT NULL | |
| service_request_id | BIGINT UNSIGNED | FK → service_requests.id, NULLABLE | Related order |
| subject | VARCHAR(300) | NOT NULL | |
| description | TEXT | NOT NULL | |
| priority | ENUM('low','medium','high','urgent') | DEFAULT 'medium' | |
| status | ENUM('open','in_progress','waiting_reply','resolved','closed') | DEFAULT 'open' | |
| assigned_to | BIGINT UNSIGNED | FK → users.id, NULLABLE | Admin agent |
| resolved_at | TIMESTAMP | NULLABLE | |
| created_at | TIMESTAMP | | |
| updated_at | TIMESTAMP | | |

---

### 3.23 `support_ticket_replies`

| Column | Type | Constraints | Description |
|--------|------|------------|-------------|
| id | BIGINT UNSIGNED | PK, AUTO_INCREMENT | |
| ticket_id | BIGINT UNSIGNED | FK → support_tickets.id, NOT NULL | |
| user_id | BIGINT UNSIGNED | FK → users.id, NOT NULL | User or admin |
| body | TEXT | NOT NULL | |
| attachment | VARCHAR(500) | NULLABLE | |
| created_at | TIMESTAMP | | |
| updated_at | TIMESTAMP | | |

---

### 3.24 `otp_codes`
For phone OTP verification.

| Column | Type | Constraints | Description |
|--------|------|------------|-------------|
| id | BIGINT UNSIGNED | PK, AUTO_INCREMENT | |
| phone | VARCHAR(20) | NOT NULL | |
| code | VARCHAR(6) | NOT NULL | 6-digit OTP |
| purpose | ENUM('registration','login','password_reset','phone_verify') | NOT NULL | |
| expires_at | TIMESTAMP | NOT NULL | Typically now + 5 min |
| verified_at | TIMESTAMP | NULLABLE | |
| attempts | TINYINT UNSIGNED | DEFAULT 0 | Rate limit wrong attempts |
| created_at | TIMESTAMP | | |

**Index:** `phone`, `code`, `expires_at`

---

### 3.25 `settings` (App-wide key-value)

| Column | Type | Constraints | Description |
|--------|------|------------|-------------|
| id | BIGINT UNSIGNED | PK, AUTO_INCREMENT | |
| key | VARCHAR(100) | UNIQUE, NOT NULL | e.g. 'default_commission_rate' |
| value | TEXT | NULLABLE | |
| group | VARCHAR(50) | DEFAULT 'general' | For admin panel grouping |
| created_at | TIMESTAMP | | |
| updated_at | TIMESTAMP | | |

---

### 3.26 `commission_transactions`
Track commissions earned per order.

| Column | Type | Constraints | Description |
|--------|------|------------|-------------|
| id | BIGINT UNSIGNED | PK, AUTO_INCREMENT | |
| service_request_id | BIGINT UNSIGNED | FK → service_requests.id, NOT NULL | |
| professional_id | BIGINT UNSIGNED | FK → users.id, NOT NULL | |
| order_amount | DECIMAL(10,2) | NOT NULL | |
| commission_rate | DECIMAL(5,2) | NOT NULL | |
| commission_amount | DECIMAL(10,2) | NOT NULL | |
| status | ENUM('pending','collected','waived') | DEFAULT 'pending' | |
| created_at | TIMESTAMP | | |
| updated_at | TIMESTAMP | | |

---

### ENTITY RELATIONSHIP SUMMARY

```
users ──< professional_profiles
users ──< skill_showcases
users ──< stores ──< products ──< product_images
users ──< service_requests (as customer)
users ──< service_requests (as professional)
users ──< conversations (as participant_one or participant_two)
users ──< messages (as sender)
users ──< reviews (as reviewer or reviewee)
users ──< favorites
users ──< reports
users ──< blocks
users ──< support_tickets

categories (self-referencing via parent_id)
categories ──< professional_profiles
categories ──< products

service_requests ──< service_request_images
service_requests ──< location_tracks
service_requests ──< reviews (one-to-one)
service_requests ──< commission_transactions

professional_profiles ──< professional_galleries

conversations ──< messages
```

---

## 4. LARAVEL BACKEND STRUCTURE

### Directory Layout

```
app/
├── Http/
│   ├── Controllers/
│   │   └── Api/
│   │       └── V1/
│   │           ├── Auth/
│   │           │   ├── RegisterController.php
│   │           │   ├── LoginController.php
│   │           │   ├── OtpController.php
│   │           │   └── PasswordController.php
│   │           ├── HomeController.php
│   │           ├── CategoryController.php
│   │           ├── ProfessionalController.php
│   │           ├── ProfessionalRegistrationController.php
│   │           ├── ServiceRequestController.php
│   │           ├── LocationTrackingController.php
│   │           ├── ConversationController.php
│   │           ├── MessageController.php
│   │           ├── ReviewController.php
│   │           ├── SkillShowcaseController.php
│   │           ├── StoreController.php
│   │           ├── ProductController.php
│   │           ├── FavoriteController.php
│   │           ├── NotificationController.php
│   │           ├── ReportController.php
│   │           ├── BlockController.php
│   │           ├── SupportTicketController.php
│   │           ├── SettingsController.php
│   │           └── SearchController.php
│   │
│   ├── Middleware/
│   │   ├── EnsurePhoneVerified.php
│   │   ├── EnsureProfessionalApproved.php
│   │   └── SetLocale.php
│   │
│   ├── Requests/   (Form Request Validation)
│   │   ├── Auth/
│   │   │   ├── RegisterRequest.php
│   │   │   ├── LoginRequest.php
│   │   │   └── VerifyOtpRequest.php
│   │   ├── ServiceRequest/
│   │   │   ├── StoreServiceRequest.php
│   │   │   └── UpdateStatusRequest.php
│   │   ├── Professional/
│   │   │   └── RegisterProfessionalRequest.php
│   │   ├── Store/
│   │   │   ├── StoreStoreRequest.php
│   │   │   └── StoreProductRequest.php
│   │   └── ...
│   │
│   └── Resources/   (API Resource Transformers)
│       └── V1/
│           ├── UserResource.php
│           ├── CategoryResource.php
│           ├── ProfessionalResource.php
│           ├── ServiceRequestResource.php
│           ├── ConversationResource.php
│           ├── MessageResource.php
│           ├── ReviewResource.php
│           ├── StoreResource.php
│           ├── ProductResource.php
│           ├── BannerResource.php
│           ├── SkillShowcaseResource.php
│           └── NotificationResource.php
│
├── Models/
│   ├── User.php
│   ├── Governorate.php
│   ├── Category.php
│   ├── ProfessionalProfile.php
│   ├── ProfessionalGallery.php
│   ├── SkillShowcase.php
│   ├── SkillShowcaseImage.php
│   ├── Banner.php
│   ├── ServiceRequest.php
│   ├── ServiceRequestImage.php
│   ├── LocationTrack.php
│   ├── Conversation.php
│   ├── Message.php
│   ├── Review.php
│   ├── Favorite.php
│   ├── Report.php
│   ├── Block.php
│   ├── Store.php
│   ├── Product.php
│   ├── ProductImage.php
│   ├── SupportTicket.php
│   ├── SupportTicketReply.php
│   ├── OtpCode.php
│   ├── Setting.php
│   └── CommissionTransaction.php
│
├── Services/   (Business Logic)
│   ├── OtpService.php              # Send & verify OTP
│   ├── LocationService.php         # Haversine queries, nearest professionals
│   ├── ServiceRequestService.php   # Order lifecycle management
│   ├── NotificationService.php     # Push notification dispatch
│   ├── CommissionService.php       # Commission calculation
│   ├── ImageService.php            # Upload, resize, optimize
│   └── SearchService.php           # Meilisearch integration
│
├── Events/
│   ├── ServiceRequestAccepted.php
│   ├── ServiceRequestStatusChanged.php
│   ├── ProfessionalLocationUpdated.php
│   ├── NewMessageSent.php
│   ├── ProfessionalArrived.php
│   └── NewServiceRequest.php
│
├── Listeners/
│   ├── SendServiceRequestNotification.php
│   ├── BroadcastLocationUpdate.php
│   ├── UpdateOrderTracking.php
│   └── CalculateCommission.php
│
├── Notifications/
│   ├── ServiceRequestReceivedNotification.php
│   ├── ServiceRequestAcceptedNotification.php
│   ├── ProfessionalArrivedNotification.php
│   ├── ServiceCompletedNotification.php
│   ├── NewMessageNotification.php
│   └── ApprovalStatusNotification.php
│
├── Policies/
│   ├── ServiceRequestPolicy.php
│   ├── ConversationPolicy.php
│   ├── StorePolicy.php
│   ├── ProductPolicy.php
│   └── ReviewPolicy.php
│
├── Broadcasting/
│   ├── ServiceRequestChannel.php
│   └── ConversationChannel.php
│
├── Observers/
│   ├── ServiceRequestObserver.php    # Auto-calculate commission on complete
│   ├── ReviewObserver.php            # Recalculate avg_rating on new review
│   └── ProductObserver.php           # Update store total_products count
│
└── Traits/
    ├── HasLocation.php               # Shared Haversine scope
    ├── HasApproval.php               # Shared approval scopes
    └── Filterable.php                # Dynamic filter scopes
```

---

## 5. API ENDPOINTS

### Authentication
```
POST   /api/v1/auth/register                    # Register (email or phone)
POST   /api/v1/auth/login                        # Login
POST   /api/v1/auth/otp/send                     # Send OTP to phone
POST   /api/v1/auth/otp/verify                   # Verify OTP code
POST   /api/v1/auth/password/forgot              # Send reset link/OTP
POST   /api/v1/auth/password/reset               # Reset password
POST   /api/v1/auth/logout                       # Revoke token
GET    /api/v1/auth/me                           # Current user profile
PUT    /api/v1/auth/me                           # Update profile
POST   /api/v1/auth/me/avatar                    # Upload avatar
PUT    /api/v1/auth/me/password                  # Change password
PUT    /api/v1/auth/me/fcm-token                 # Update push token
PUT    /api/v1/auth/me/location                  # Update GPS position
```

### Home & Banners
```
GET    /api/v1/home                              # Banners + featured categories + nearby professionals
GET    /api/v1/banners                           # Active banners list
GET    /api/v1/governorates                      # List all governorates
```

### Categories
```
GET    /api/v1/categories                        # List main categories
GET    /api/v1/categories/{slug}                 # Category detail + subcategories
GET    /api/v1/categories/{slug}/subcategories   # Subcategories list
GET    /api/v1/categories/{slug}/professionals   # Professionals in category
```

### Professionals
```
GET    /api/v1/professionals                     # Search/filter professionals
GET    /api/v1/professionals/{id}                # Professional detail
GET    /api/v1/professionals/{id}/reviews        # Reviews for professional
GET    /api/v1/professionals/nearby              # Nearest professionals (lat/lng/radius)

POST   /api/v1/professional/register             # Apply as professional
GET    /api/v1/professional/profile              # My professional profile
PUT    /api/v1/professional/profile              # Update professional profile
POST   /api/v1/professional/gallery              # Upload gallery images
DELETE /api/v1/professional/gallery/{id}         # Remove gallery image
PUT    /api/v1/professional/availability         # Toggle available/unavailable
```

### Service Requests (Orders)
```
POST   /api/v1/service-requests                  # Create new request
GET    /api/v1/service-requests                  # My orders (customer or professional)
GET    /api/v1/service-requests/{uuid}           # Order detail
PUT    /api/v1/service-requests/{uuid}/accept    # Professional accepts
PUT    /api/v1/service-requests/{uuid}/reject    # Professional rejects
PUT    /api/v1/service-requests/{uuid}/status    # Update status (on_the_way, arrived, in_progress, completed)
PUT    /api/v1/service-requests/{uuid}/cancel    # Cancel order
POST   /api/v1/service-requests/{uuid}/images   # Attach images
```

### Live Location Tracking
```
POST   /api/v1/tracking/{requestUuid}/update     # Professional sends GPS update
GET    /api/v1/tracking/{requestUuid}/latest      # Get latest position + ETA
GET    /api/v1/tracking/{requestUuid}/history     # Route breadcrumbs
```

### Chat / Messaging
```
GET    /api/v1/conversations                     # My conversation list
POST   /api/v1/conversations                     # Start new conversation
GET    /api/v1/conversations/{uuid}              # Get conversation messages
POST   /api/v1/conversations/{uuid}/messages     # Send message
PUT    /api/v1/conversations/{uuid}/read         # Mark as read
DELETE /api/v1/conversations/{uuid}              # Delete (soft, per user)
```

### Reviews
```
POST   /api/v1/reviews                           # Submit review (after order complete)
GET    /api/v1/reviews/{id}                      # Single review
```

### Skill Showcases
```
GET    /api/v1/skill-showcases                   # Browse showcases
GET    /api/v1/skill-showcases/{id}              # Detail
POST   /api/v1/skill-showcases                   # Apply to showcase skill
PUT    /api/v1/skill-showcases/{id}              # Update
```

### Marketplace (Stores & Products)
```
GET    /api/v1/stores                            # Browse stores
GET    /api/v1/stores/{slug}                     # Store detail + products
POST   /api/v1/stores                            # Create my store
PUT    /api/v1/stores/{id}                       # Update store

GET    /api/v1/stores/{storeId}/products         # Products in store
POST   /api/v1/stores/{storeId}/products         # Add product
GET    /api/v1/products/{slug}                   # Product detail
PUT    /api/v1/products/{id}                     # Update product
DELETE /api/v1/products/{id}                     # Delete product
```

### Favorites
```
GET    /api/v1/favorites                         # My favorites list
POST   /api/v1/favorites                         # Add to favorites
DELETE /api/v1/favorites/{id}                    # Remove from favorites
```

### Notifications
```
GET    /api/v1/notifications                     # My notifications
PUT    /api/v1/notifications/read-all            # Mark all read
PUT    /api/v1/notifications/{id}/read           # Mark one read
```

### Reports & Blocks
```
POST   /api/v1/reports                           # Report user/content
POST   /api/v1/blocks                            # Block user
DELETE /api/v1/blocks/{userId}                   # Unblock user
GET    /api/v1/blocks                            # My blocked list
```

### Support
```
POST   /api/v1/support-tickets                   # Create ticket
GET    /api/v1/support-tickets                   # My tickets
GET    /api/v1/support-tickets/{uuid}            # Ticket detail + replies
POST   /api/v1/support-tickets/{uuid}/replies    # Reply to ticket
```

### Search
```
GET    /api/v1/search?q={query}&type={type}      # Global search (professionals, stores, products, skills)
```

---

## 6. REAL-TIME SYSTEM (Laravel Reverb)

### WebSocket Channels

| Channel | Type | Purpose |
|---------|------|---------|
| `private-user.{userId}` | Private | Personal notifications, order status updates |
| `private-service-request.{uuid}` | Private | Live tracking for specific order |
| `private-conversation.{uuid}` | Private | Real-time chat messages |
| `presence-professional.{professionalId}` | Presence | Online/availability status |

### Key Broadcast Events

```php
// Professional location update (every 5-10 seconds during active order)
ProfessionalLocationUpdated::class → Channel: private-service-request.{uuid}
  Payload: { lat, lng, heading, speed, eta_minutes, distance_km }

// Order status change
ServiceRequestStatusChanged::class → Channel: private-user.{userId}
  Payload: { request_uuid, old_status, new_status, timestamp }

// New chat message
NewMessageSent::class → Channel: private-conversation.{uuid}
  Payload: { message_id, sender_id, body, type, created_at }

// Professional arrived
ProfessionalArrived::class → Channel: private-user.{customerId}
  Payload: { request_uuid, professional_name, arrived_at }

// New service request (to professional)
NewServiceRequest::class → Channel: private-user.{professionalId}
  Payload: { request_uuid, customer_name, title, distance_km }
```

---

## 7. FRONTEND (FLUTTER) — SCREEN MAP & NAVIGATION

### Bottom Navigation Bar (5 Tabs)

```
┌──────┬───────────┬──────────┬───────────┬──────────┐
│ Home │ Categories│   Chat   │Marketplace│ Settings │
│  🏠  │    🗂️     │    💬    │    🛍️     │    ⚙️    │
└──────┴───────────┴──────────┴───────────┴──────────┘
```

### Complete Screen Tree

```
App
├── SplashScreen
├── OnboardingScreen (first launch)
│
├── Auth/
│   ├── LoginScreen
│   ├── RegisterScreen
│   ├── OtpVerificationScreen
│   ├── ForgotPasswordScreen
│   └── ResetPasswordScreen
│
├── MainShell (with BottomNavBar)
│   │
│   ├── Tab 1: HomeScreen
│   │   ├── BannerCarousel (auto-scroll, animated)
│   │   ├── GovernorateSelector
│   │   ├── CategoryGrid
│   │   ├── NearbyProfessionalsSection
│   │   └── FeaturedSkillShowcases
│   │
│   ├── Tab 2: CategoriesScreen
│   │   ├── CategoryListScreen
│   │   ├── SubcategoryListScreen
│   │   └── ProfessionalsListScreen
│   │       ├── FilterSheet (rating, distance, availability)
│   │       ├── SortOptions (nearest, highest rated)
│   │       └── ProfessionalCard → ProfessionalDetailScreen
│   │
│   ├── Tab 3: ChatsScreen
│   │   ├── ConversationListScreen
│   │   └── ChatRoomScreen
│   │       ├── TextInput + Send
│   │       ├── ImageAttachment
│   │       ├── LocationShare
│   │       └── CallButtons (phone, WhatsApp)
│   │
│   ├── Tab 4: MarketplaceScreen
│   │   ├── StoresListScreen
│   │   │   ├── StoreCard
│   │   │   └── Filters (handmade, non-handmade)
│   │   ├── StoreDetailScreen
│   │   │   ├── StoreHeader (banner, logo, info)
│   │   │   ├── ProductGrid
│   │   │   └── SearchBar
│   │   ├── ProductDetailScreen
│   │   ├── CreateStoreScreen
│   │   └── AddProductScreen
│   │
│   └── Tab 5: SettingsScreen
│       ├── ThemeToggle (Dark/Light)
│       ├── LanguageSelector
│       ├── ChangePasswordScreen
│       ├── MyFavoritesScreen
│       ├── MyOrdersScreen
│       ├── SupportScreen
│       │   ├── TicketListScreen
│       │   ├── CreateTicketScreen
│       │   └── TicketDetailScreen
│       ├── BlockedUsersScreen
│       ├── AboutScreen
│       └── LogoutAction
│
├── ProfessionalDetailScreen
│   ├── ProfileHeader (photo, name, rating, orders, distance)
│   ├── SpecializationInfo
│   ├── GalleryGrid
│   ├── ReviewsList
│   ├── MapPreview (professional location)
│   ├── RequestServiceButton
│   └── ContactButtons (call, WhatsApp, chat)
│
├── RequestServiceScreen
│   ├── TitleInput
│   ├── DescriptionInput
│   ├── ImagePicker (optional attachments)
│   ├── LocationPicker (customer location)
│   └── SubmitButton
│
├── OrderTrackingScreen
│   ├── StatusStepper (pending → accepted → on_the_way → arrived → in_progress → completed)
│   ├── LiveMapView (professional moving in real-time)
│   ├── ETADisplay
│   ├── DistanceDisplay
│   ├── ProfessionalInfoCard
│   ├── ChatButton
│   ├── CallButton
│   └── CancelButton (if applicable)
│
├── ReviewScreen
│   ├── StarRatingInput
│   ├── CommentInput
│   └── SubmitButton
│
├── ProfessionalRegistrationScreen
│   ├── CategoryPicker (or write custom)
│   ├── SubcategoryPicker
│   ├── FullNameInput
│   ├── PhoneInput
│   ├── ExperienceInput
│   ├── SpecializationInput
│   ├── MapPicker (work location)
│   ├── BioTextArea
│   └── SubmitButton
│
├── SkillShowcaseScreen
│   ├── SkillShowcaseListScreen
│   ├── SkillShowcaseDetailScreen
│   └── CreateSkillShowcaseScreen
│
├── ProfessionalDashboardScreen (for role=professional)
│   ├── IncomingRequestsList
│   ├── ActiveOrderScreen
│   │   ├── AcceptButton
│   │   ├── RejectButton
│   │   ├── StartNavigationButton
│   │   ├── UpdateStatusButtons
│   │   └── LiveBroadcastToggle (starts sending GPS)
│   ├── OrderHistoryScreen
│   ├── EarningsScreen (commissions)
│   └── ProfileManagementScreen
│
└── NotificationsScreen
    └── NotificationList (grouped by date)
```

### State Management Architecture (Riverpod)

```
providers/
├── auth_provider.dart           # Auth state, token, current user
├── home_provider.dart           # Banners, categories, nearby
├── category_provider.dart       # Category tree
├── professional_provider.dart   # Professional search, filters
├── service_request_provider.dart # Orders lifecycle
├── tracking_provider.dart       # Live GPS stream
├── chat_provider.dart           # Conversations, messages
├── marketplace_provider.dart    # Stores, products
├── notification_provider.dart   # Push + in-app
├── favorites_provider.dart      # Favorites list
├── location_provider.dart       # Device GPS, permissions
└── theme_provider.dart          # Dark/light mode
```

---

## 8. AUTHENTICATION FLOW

```
┌─────────────────────────────────────────────────────────────┐
│                    REGISTRATION FLOW                        │
│                                                              │
│  ┌──────────┐    ┌───────────┐    ┌──────────────────────┐  │
│  │  Enter   │───►│ Send OTP  │───►│ Verify OTP (6-digit) │  │
│  │  Phone   │    │  via SMS  │    │ 5-min expiry         │  │
│  └──────────┘    └───────────┘    └──────────┬───────────┘  │
│                                               │ ✅ Verified  │
│  ┌──────────────────────────────────┐        │              │
│  │  Complete Profile:               │◄───────┘              │
│  │  • Full name                     │                       │
│  │  • Email (optional)              │                       │
│  │  • Password                      │                       │
│  │  • Avatar (optional)             │                       │
│  └────────────┬─────────────────────┘                       │
│               │                                              │
│               ▼                                              │
│  ┌──────────────────────┐                                   │
│  │ Sanctum Token Issued │ → App Redirects to Home           │
│  └──────────────────────┘                                   │
│                                                              │
│  ─── OR (Email Registration) ───                             │
│                                                              │
│  ┌──────────┐    ┌──────────────┐    ┌──────────────────┐  │
│  │  Enter   │───►│ Create Acct  │───►│ Must Add Phone   │  │
│  │  Email   │    │ email + pass │    │ + Verify via OTP  │  │
│  └──────────┘    └──────────────┘    └──────────────────┘  │
└─────────────────────────────────────────────────────────────┘
```

---

## 9. LOCATION ENGINE

### Haversine Query Scope (on ProfessionalProfile model)

```php
// In HasLocation trait — shared across any model with lat/lng

public function scopeNearby(Builder $query, float $lat, float $lng, float $radiusKm = 50): Builder
{
    $haversine = "(6371 * acos(
        cos(radians(?)) * cos(radians(work_latitude)) *
        cos(radians(work_longitude) - radians(?)) +
        sin(radians(?)) * sin(radians(work_latitude))
    ))";

    return $query
        ->selectRaw("*, {$haversine} AS distance_km", [$lat, $lng, $lat])
        ->having('distance_km', '<=', $radiusKm)
        ->orderBy('distance_km', 'asc');
}
```

### Live Tracking Flow

```
Professional App                    Server (Laravel)              Customer App
     │                                   │                            │
     │  POST /tracking/{uuid}/update     │                            │
     │  { lat, lng, heading, speed }     │                            │
     │ ─────────────────────────────►    │                            │
     │                                   │  1. Save to location_tracks│
     │                                   │  2. Cache in Redis         │
     │                                   │  3. Calculate ETA          │
     │                                   │  4. Broadcast via Reverb   │
     │                                   │ ──────────────────────────►│
     │                                   │  ProfessionalLocationUpdated│
     │                                   │  { lat, lng, eta, dist }   │
     │                                   │                            │
     │                                   │  if distance < 100m:       │
     │                                   │  ProfessionalArrived event │
     │                                   │ ──────────────────────────►│
     │                                   │  Push notification:        │
     │                                   │  "Your pro has arrived!"   │
```

---

## 10. PUSH NOTIFICATIONS

### Notification Triggers

| Event | Recipient | Title | Body |
|-------|----------|-------|------|
| New service request | Professional | "New Request!" | "{customer} needs {category} service" |
| Request accepted | Customer | "Request Accepted ✅" | "{professional} accepted your request" |
| Professional on the way | Customer | "On The Way 🚗" | "{professional} is heading to you — ETA {min} min" |
| Professional arrived | Customer | "They're Here! 📍" | "{professional} has arrived at your location" |
| Service completed | Customer | "Service Completed ✅" | "Please rate {professional}" |
| New message | Recipient | "New Message 💬" | "{sender}: {preview}" |
| Professional approved | Professional | "Welcome! 🎉" | "Your professional account has been approved" |
| Professional rejected | Professional | "Application Update" | "Your application needs changes" |
| Store/Product approved | Owner | "Store Live! 🛍️" | "Your store is now visible" |

### FCM Implementation

```php
// NotificationService.php
public function sendPush(User $user, string $title, string $body, array $data = []): void
{
    if (!$user->fcm_token) return;

    Http::withHeaders([
        'Authorization' => 'Bearer ' . $this->getAccessToken(),
        'Content-Type' => 'application/json',
    ])->post("https://fcm.googleapis.com/v1/projects/{$projectId}/messages:send", [
        'message' => [
            'token' => $user->fcm_token,
            'notification' => ['title' => $title, 'body' => $body],
            'data' => $data,
            'android' => ['priority' => 'high'],
            'apns' => ['payload' => ['aps' => ['sound' => 'default']]],
        ],
    ]);
}
```

---

## 11. ADMIN DASHBOARD

Built with **Laravel Filament 3.x** — generates a full admin panel from Eloquent models.

### Admin Panels / Resources

```
Admin Dashboard
├── Dashboard (KPIs)
│   ├── Total users count
│   ├── Total professionals (approved / pending)
│   ├── Active service requests
│   ├── Revenue (commissions)
│   ├── New registrations (chart)
│   └── Orders per day (chart)
│
├── User Management
│   ├── List / search / filter users
│   ├── View user detail
│   ├── Block / unblock user
│   └── Change user role
│
├── Professional Management
│   ├── Pending approvals (with Approve / Reject actions)
│   ├── Approved professionals list
│   ├── Commission rate management
│   └── Professional detail view
│
├── Category Management
│   ├── CRUD main categories
│   ├── CRUD subcategories (tree view)
│   ├── Reorder (drag-and-drop sort)
│   └── Toggle active/inactive
│
├── Service Requests
│   ├── All orders list with status filters
│   ├── Order detail view
│   └── Cancel / resolve disputes
│
├── Banner Management
│   ├── CRUD banners
│   ├── Schedule start/end dates
│   ├── Toggle active/inactive
│   └── View click analytics
│
├── Skill Showcases
│   ├── Pending approvals
│   └── Approved list
│
├── Marketplace (Stores & Products)
│   ├── Pending store approvals
│   ├── Pending product approvals
│   └── Store / product management
│
├── Reviews & Reports
│   ├── Review moderation
│   ├── Report queue (pending)
│   └── Report resolution
│
├── Support Tickets
│   ├── Open tickets
│   ├── Assign to admin
│   └── Reply & resolve
│
├── Commission & Finance
│   ├── Commission transactions list
│   ├── Revenue reports
│   └── Payout management
│
├── Settings
│   ├── App-wide settings (key-value)
│   ├── Default commission rate
│   ├── OTP expiry duration
│   └── Maintenance mode
│
└── Governorates
    ├── CRUD governorates
    └── Toggle active/inactive
```

---

## 12. FILE & IMAGE HANDLING

### Upload Strategy

| Content | Max Size | Formats | Storage | Thumbnails |
|---------|---------|---------|---------|-----------|
| User avatar | 5 MB | jpg, png, webp | S3: `avatars/{userId}/` | 150x150, 400x400 |
| Professional gallery | 10 MB | jpg, png, webp | S3: `galleries/{profileId}/` | 300x300, 800x800 |
| Product images | 10 MB | jpg, png, webp | S3: `products/{productId}/` | 300x300, 800x800 |
| Service request images | 10 MB | jpg, png, webp | S3: `requests/{requestId}/` | 800x800 |
| Banner images | 5 MB | jpg, png, webp | S3: `banners/` | 1080xAuto |
| Store cover/logo | 5 MB | jpg, png, webp | S3: `stores/{storeId}/` | 200x200, 1080xAuto |
| Chat images | 10 MB | jpg, png, webp | S3: `chats/{conversationId}/` | 400x400 |

### Processing Pipeline

```php
// ImageService.php — uses Intervention Image 3.x
public function upload(UploadedFile $file, string $directory, array $sizes = []): array
{
    $filename = Str::uuid() . '.' . $file->getClientOriginalExtension();
    $paths = [];

    // Original (optimized)
    $original = Image::read($file)->scaleDown(width: 1920)->toWebp(quality: 85);
    Storage::disk('s3')->put("{$directory}/{$filename}", $original);
    $paths['original'] = "{$directory}/{$filename}";

    // Thumbnails
    foreach ($sizes as $key => [$w, $h]) {
        $thumb = Image::read($file)->cover($w, $h)->toWebp(quality: 80);
        Storage::disk('s3')->put("{$directory}/thumbs/{$key}_{$filename}", $thumb);
        $paths[$key] = "{$directory}/thumbs/{$key}_{$filename}";
    }

    return $paths;
}
```

---

## 13. DEPLOYMENT ARCHITECTURE

### Production Environment

```
┌──────────────────────────────────────────────────┐
│                 CLOUD SERVER (VPS)                │
│                                                    │
│  ┌──────────────┐    ┌──────────────────────────┐│
│  │    Nginx     │───►│  Laravel App (PHP-FPM)   ││
│  │  :80/:443    │    │  • API routes            ││
│  │  SSL (Let's  │    │  • Queue workers         ││
│  │  Encrypt)    │    │  • Scheduler             ││
│  └──────┬───────┘    └──────────────────────────┘│
│         │                                          │
│         │ :8080     ┌──────────────────────────┐  │
│         └──────────►│   Laravel Reverb         │  │
│                     │   (WebSocket Server)     │  │
│                     └──────────────────────────┘  │
│                                                    │
│  ┌──────────────┐    ┌──────────────────────────┐│
│  │   MySQL 8    │    │  Redis                   ││
│  │   :3306      │    │  :6379                   ││
│  └──────────────┘    └──────────────────────────┘│
│                                                    │
│  ┌──────────────┐    ┌──────────────────────────┐│
│  │  Meilisearch │    │  Laravel Horizon         ││
│  │  :7700       │    │  (Queue Dashboard)       ││
│  └──────────────┘    └──────────────────────────┘│
│                                                    │
│  ┌──────────────────────────────────────────────┐│
│  │           S3-Compatible Storage              ││
│  │      (AWS S3 / DigitalOcean Spaces /         ││
│  │       MinIO self-hosted)                     ││
│  └──────────────────────────────────────────────┘│
└──────────────────────────────────────────────────┘
```

### Supervisor Processes

```ini
[program:laravel-queue]
command=php artisan queue:work redis --sleep=3 --tries=3 --max-time=3600
numprocs=4

[program:laravel-reverb]
command=php artisan reverb:start --port=8080
numprocs=1
autorestart=true

[program:laravel-scheduler]
command=bash -c "while true; do php artisan schedule:run; sleep 60; done"
numprocs=1

[program:laravel-horizon]
command=php artisan horizon
numprocs=1
```

---

## SUMMARY — BUILD ORDER (for Claude Code Agent)

### Phase 1: Foundation
1. Create Laravel 12 project
2. Configure `.env` (MySQL, Redis, S3, Reverb, FCM)
3. Run all 26 migration files in order
4. Create all Eloquent models with relationships, casts, fillable
5. Create seeders (governorates, sample categories, admin user)

### Phase 2: Authentication
6. Sanctum setup + OTP system
7. Auth controllers + form requests
8. Phone verification middleware

### Phase 3: Core Features
9. Category CRUD (admin via Filament)
10. Professional registration + approval flow
11. Professional search with Haversine location queries
12. Service request lifecycle (create → accept → track → complete)
13. Review system with auto-recalculation of avg_rating

### Phase 4: Real-Time
14. Laravel Reverb setup
15. Location tracking broadcast events
16. Chat system with WebSocket messages
17. Push notifications (FCM)

### Phase 5: Marketplace
18. Store CRUD + approval
19. Product CRUD + approval
20. Product image gallery

### Phase 6: Supporting Features
21. Favorites (polymorphic)
22. Block/Report system
23. Support tickets
24. Skill showcases
25. Banner management
26. Global search (Scout + Meilisearch)

### Phase 7: Admin Dashboard
27. Install Filament 3.x
28. Build all admin resources
29. Dashboard KPI widgets
30. Approval workflows

### Phase 8: Flutter Frontend
31. Project setup + Riverpod architecture
32. Auth screens + token management
33. Home screen + banner carousel
34. Category browsing + professional listing
35. Professional detail + request service
36. Order tracking with live map
37. Chat screens
38. Marketplace (stores + products)
39. Settings + theme + notifications
40. Professional dashboard screens

---

> **This plan is designed to be executed sequentially by a Claude Code agent. Each section contains enough detail — table columns, route signatures, event payloads, file paths — to generate production-grade code without ambiguity.**

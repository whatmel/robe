# ClosetAI - Wardrobe Tracking App Specification

## 1. Project Overview

- **Project Name**: ClosetAI
- **Bundle Identifier**: com.robe.closetai
- **Core Functionality**: An AI-powered wardrobe tracking app that automatically catalogs clothing items from outfit photos, deduplicates similar items, and provides intelligent outfit suggestions through natural language queries.
- **Target Users**: Fashion-conscious individuals who want to organize their wardrobe and get outfit inspiration
- **iOS Version Support**: iOS 16.0+

## 2. UI/UX Specification

### Screen Structure

1. **MainTabView** - Root container with tab navigation
2. **ClosetView** - Grid display of all catalogued clothing items
3. **OutfitsView** - Timeline/grid of recorded outfits
4. **CameraView** - Capture new outfit photos
5. **SuggestionsView** - AI-powered outfit recommendations
6. **ItemDetailView** - Individual clothing item details
7. **OutfitDetailView** - Individual outfit details with wear count

### Navigation Structure
- UITabBarController with 4 tabs: Closet, Outfits, Camera, Suggestions
- Modal presentation for camera
- Push navigation for detail views

### Visual Design

#### Color Palette
- **Primary**: #1A1A2E (Deep Navy)
- **Secondary**: #16213E (Dark Blue)
- **Accent**: #E94560 (Coral Red)
- **Background**: #F8F9FA (Light Gray)
- **Card Background**: #FFFFFF (White)
- **Text Primary**: #1A1A2E
- **Text Secondary**: #6C757D

#### Typography
- **Headings**: SF Pro Display, Bold
  - H1: 28pt
  - H2: 22pt
  - H3: 18pt
- **Body**: SF Pro Text, Regular, 16pt
- **Caption**: SF Pro Text, Regular, 12pt

#### Spacing System (8pt grid)
- **xs**: 4pt
- **sm**: 8pt
- **md**: 16pt
- **lg**: 24pt
- **xl**: 32pt

### Views & Components

#### ClosetView
- Grid layout (2 columns)
- Each item shows: thumbnail, category badge, wear count
- Pull to refresh
- Search/filter by category

#### OutfitsView
- Vertical timeline or grid
- Each outfit shows: date, photo thumbnail, items worn
- Filter by date range

#### CameraView
- Full screen camera preview
- Capture button with animation
- Gallery import option
- Auto-detection of clothing items using Vision

#### SuggestionsView
- Natural language input field
- Query chips for quick suggestions
- Results displayed as outfit cards

#### ItemDetailView
- Large image
- Category, color, pattern tags
- Wear history
- Similar items section

## 3. Functionality Specification

### Core Features

#### P0 - Must Have
1. **Photo Capture/Import**
   - Camera integration for outfit photos
   - Photo library import
   - Multiple items per photo detection

2. **Clothing Deduplication**
   - Vision framework for clothing detection
   - Image similarity comparison using VNFeaturePrintObservation
   - Automatic matching of similar items
   - Manual merge/split option for user

3. **Closet Management**
   - View all unique items
   - Categorize items (tops, bottoms, shoes, accessories, outerwear)
   - Manual editing of item details
   - Delete/archive items

4. **Outfit Logging**
   - Save outfits with date
   - Associate multiple clothing items
   - View outfit history

5. **AI Suggestions**
   - Natural language query processing
   - "Casual summer outfits"
   - "Most worn tops"
   - Weather-appropriate suggestions (mock data)

#### P1 - Should Have
1. **Analytics**
   - Most worn items
   - Least worn items
   - Wardrobe composition stats

2. **Search & Filter**
   - Search by category, color
   - Filter by frequency of wear

### User Interactions
- Tap to view details
- Long press for quick actions (delete, favorite)
- Swipe to delete
- Pull to refresh
- Pinch to zoom on images

### Data Handling
- **Local Storage**: SQLite using SQLite.swift
- **Image Storage**: File system with UUID naming
- **Data Models**:
  - ClothingItem: id, imagePath, category, colors, patterns, dateAdded, wearCount
  - Outfit: id, imagePath, itemIds, date, notes
  - WearRecord: id, itemId, date

### Architecture Pattern
- MVVM (Model-View-ViewModel)
- Repository pattern for data access
- Service layer for Vision/AI processing

### Edge Cases & Error Handling
- No camera permission: Show settings prompt
- No photo library permission: Show settings prompt
- No items in closet: Show empty state with CTA
- Poor image quality: Show warning, allow retry
- AI service unavailable: Show cached suggestions or error state

## 4. Technical Specification

### Dependencies (Swift Package Manager)

1. **SQLite.swift** (0.14.1) - Local database
   - https://github.com/stephencelis/SQLite.swift

2. **Kingfisher** (7.10.0) - Image loading/caching
   - https://github.com/onevcat/Kingfisher

### Native Frameworks
- **Vision** - Clothing detection, image similarity
- **AVFoundation** - Camera capture
- **PhotosUI** - Photo picker
- **CoreImage** - Image processing

### Asset Requirements
- App Icon (1024x1024)
- Tab bar icons (SF Symbols)
- Empty state illustrations (SF Symbols)
- Onboarding images

### Monetization Strategy
- **Free Tier**:
  - Up to 50 clothing items
  - Basic outfit logging
  - 5 AI suggestions per day

- **Premium ($4.99/month)**:
  - Unlimited items
  - Unlimited AI suggestions
  - Advanced analytics
  - Export functionality
  - Priority processing

### PMF Considerations
1. **Simple Onboarding**: 3-step setup (permissions, first photo, categorization)
2. **Automatic Deduplication**: The key differentiator - users love not having to manually merge duplicates
3. **Natural Language Interface**: Intuitive way to get suggestions without complex filters
4. **Visual-First Design**: Photo-centric UI encourages engagement
5. **Shareable Outfits**: Easy export to social media (future feature)

## 5. File Structure

```
ClosetAI/
├── App/
│   ├── ClosetAIApp.swift
│   └── ContentView.swift
├── Models/
│   ├── ClothingItem.swift
│   ├── Outfit.swift
│   └── WearRecord.swift
├── Views/
│   ├── Closet/
│   │   ├── ClosetView.swift
│   │   ├── ClosetItemView.swift
│   │   └── ItemDetailView.swift
│   ├── Outfits/
│   │   ├── OutfitsView.swift
│   │   └── OutfitDetailView.swift
│   ├── Camera/
│   │   └── CameraView.swift
│   ├── Suggestions/
│   │   ├── SuggestionsView.swift
│   │   └── SuggestionResultView.swift
│   └── Components/
│       ├── CategoryBadge.swift
│       └── OutfitCard.swift
├── ViewModels/
│   ├── ClosetViewModel.swift
│   ├── OutfitViewModel.swift
│   └── SuggestionsViewModel.swift
├── Services/
│   ├── DatabaseService.swift
│   ├── ImageService.swift
│   ├── VisionService.swift
│   └── AIService.swift
├── Utilities/
│   ├── Constants.swift
│   └── Extensions.swift
└── Resources/
    └── Assets.xcassets/
```

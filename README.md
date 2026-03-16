#  Instagram Clone Feed (Flutter)

A beautifully crafted, high-fidelity Instagram Home Feed clone built with Flutter. This project focuses on delivering a pixel-perfect user interface and smooth, native-feeling interactions, including complex gesture handling and micro-animations.

##  Links 
* Demo Video: https://drive.google.com/file/d/1KX2zFzCHeeAsga9-0Nmalmg8IvZq8H8g/view?usp=sharing

##  Key Features

### Infinite Scroll Pagination
Seamlessly loads more posts as the user scrolls, complete with an **"end of feed" indicator**.

### Custom Pinch-to-Zoom
A highly responsive image zoom feature that mimics Instagram's behavior. It utilizes an `OverlayEntry` for the zoom state and includes a custom spring-back animation when the gesture ends.

### Micro-Animations
* **Double-tap to like** with a scale-animated heart burst over the image.
* Animated **like** and **save** buttons in the action bar.

### Image Carousels
Swipeable multi-image posts with smooth page indicators and dynamic **"current/total" badges**.

### Stories Tray
Horizontal scrollable stories with **gradient status rings** for unseen stories.

### Shimmer Loading States
Polished skeleton loaders for both the **initial app launch** and **pagination fetching**.

### Mock Network Layer
Simulated network latency using an `IPostRepository` interface mapped to public Unsplash imagery to demonstrate asynchronous state handling.

---

##  State Management: Riverpod

This project utilizes **Riverpod (`flutter_riverpod`)** for state management.

### Why Riverpod?

1. **Compile-Time Safety**  
   It catches `ProviderNotFound` exceptions during development rather than at runtime.

2. **Simplified Async Handling**  
   Features like `FutureProvider` make handling asynchronous mock network requests (like fetching the initial stories) incredibly clean.

3. **Complex State Encapsulation**  
   The feed state requires tracking multiple variables:
   - `posts`
   - `isLoadingInitial`
   - `isLoadingMore`
   - `hasReachedEnd`
   - `currentPage`

   By using a `NotifierProvider` (`FeedNotifier`), the business logic (pagination math, optimistic UI updates for liking/saving) is strictly separated from the UI widgets.

4. **Targeted Rebuilds**  
   Riverpod allows specific widgets to watch only the state they care about, ensuring smooth scrolling and animation performance even with a complex feed.

---

##  Project Structure

```
lib/
├── models/             # Data models (PostModel, UserModel, StoryModel)
├── providers/          # Riverpod state notifiers and providers (FeedProvider)
├── screens/            # Main UI screens (HomeFeedScreen)
├── services/           # Data layer and mock API logic (PostRepository)
├── utils/              # Theming, colors, text styles, and format helpers
└── widgets/
    ├── common/         # Reusable complex UI (PinchZoomImage)
    ├── feed/           # Feed-specific layout widgets (AppBar, NavBar, Shimmer)
    ├── post/           # Individual post components (Header, Actions, Image Area)
    └── story/          # Story tray components
```

---

##  How to Run the Build

Follow these steps to run the application on your local machine.

### Steps

#### 1. Clone the repository
```bash
git clone https://github.com/KrishPatel1605/insta_clone.git
cd insta_clone
```

#### 2. Fetch dependencies
Download all required Flutter packages.

```bash
flutter pub get
```

#### 3. Run the app
Ensure your emulator is running or your device is connected, then execute:

```bash
flutter run
```
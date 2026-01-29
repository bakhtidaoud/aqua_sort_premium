# 🌊 Aqua Sort Premium Edition

[![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)](https://dart.dev)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg?style=for-the-badge)](https://opensource.org/licenses/MIT)

> **Experience the ultimate liquid sorting puzzle with a state-of-the-art premium design, fluid animations, and 10,000+ levels of brain-teasing fun.**

---

## ✨ Premium Features

- **💎 Elite Design**: A stunning "Midnight Ocean" aesthetic featuring glassmorphism, vibrant gradients, and high-fidelity UI components.
- **🌊 Fluid Physics**: Realistic liquid animations with dynamic wave effects, shimmer, and tilting bottle physics.
- **🎮 10,000+ Levels**: A massive progression system with procedurally generated levels that increase in difficulty.
- **🛠️ Advanced Controls**: Full Undo/Redo functionality, smart hints, and level reset options.
- **🎵 Immersive Audio**: High-quality background music and satisfying aquatic sound effects for a relaxing experience.
- **📱 Responsive Layout**: Optimized for all screen sizes, ensuring a perfect fit for 8-bottle gameplay on any device.

---

## 🚀 Technical Excellence

This project is built with a focus on performance, scalability, and clean architecture.

### 🏗️ Architecture & State Management
- **Provider**: Robust and reactive state management for real-time game logic updates.
- **Hive**: Ultra-fast NoSQL local database for persisting game progress, settings, and high scores.
- **Service-Oriented Design**: Decoupled services for Audio, Ads, and Level Generation.

### 🎨 Visual Identity
- **Custom Painters**: Hand-crafted liquid rendering with sine-wave math for realistic water motion.
- **Glassmorphism**: Advanced CSS-like styling in Flutter using `BackdropFilter` and complex `BoxShadow` layering.
- **Lottie Animations**: High-quality vector animations for a polished splash screen experience.

### 💰 Monetization
- **Google Mobile Ads**: Seamless integration of Banner and Interstitial ads with a centralized `AdService` for easy management.

---

## 📸 Screenshots

| Home Screen | Level Selection | Gameplay |
| :---: | :---: | :---: |
| ![Home](https://via.placeholder.com/200x400?text=Home+Screen) | ![Levels](https://via.placeholder.com/200x400?text=Level+Selection) | ![Game](https://via.placeholder.com/200x400?text=Gameplay) |

---

## 🛠️ Getting Started

### Prerequisites
- Flutter SDK (Latest Stable)
- Android Studio / VS Code
- A valid AdMob App ID (configured in `AdService.dart`)

### Installation
1. **Clone the repository**:
   ```bash
   git clone https://github.com/your-repo/aqua_sort_premium.git
   ```
2. **Install dependencies**:
   ```bash
   flutter pub get
   ```
3. **Run the app**:
   ```bash
   flutter run
   ```

---

## 📂 Project Structure

```text
lib/
├── constants/    # App colors and theme tokens
├── models/       # Game entities (Tube, LiquidColor, GameLevel)
├── screens/      # UI Screens (Home, Game, Settings, etc.)
├── services/     # Core logic (GameState, Audio, Ads, LevelGen)
└── widgets/      # Reusable UI components (TubeWidget, LiquidWidget)
```

---

## 📄 License

Distributed under the MIT License. See `LICENSE` for more information.

---

<p align="center">
  Made with ❤️ for the ultimate puzzle lovers.
</p>

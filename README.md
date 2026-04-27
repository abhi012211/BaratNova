# BharatNova 🚀

BharatNova is a high-fidelity, premium Flutter application designed for a modern, cinematic user experience. It features a sophisticated UI/UX with glassmorphism, advanced animations, and robust system integrations.

## ✨ Premium Features

### 💎 Design & UI
*   **Modern AppBar**: Features a custom logo using the `Lora` serif font and a pixel-perfect "Bharat" branding. Includes a high-fidelity cascading menu icon and a refined `TabBar` with smooth state transitions.
*   **Floating Premium Dock**: A state-of-the-art bottom navigation bar with:
    *   **Glassmorphism**: 12.0 sigma blur with a semi-transparent frost effect.
    *   **Circular Notched FAB**: A glowing, gradient-filled center action button that sits perfectly within a circular notch.
    *   **Bouncy Micro-Interactions**: Custom `easeOutBack` physics for icon scaling when selected.
    *   **Animated Indicators**: Dynamic dots that bloom under active tabs.
    *   **Haptic Feedback**: Tactile `lightImpact` on navigation and `mediumImpact` on major actions.

### ⚙️ Architecture & Logic
*   **Permission-Gated Initialization**: A robust startup flow that handles Location and Notification permissions before landing on the HomeScreen, preventing runtime crashes.
*   **Resilient Data Providers**: Powered by `flutter_riverpod` and `Dio`. Includes a "High-Fidelity Fallback" mechanism that generates premium local content if the backend API is unreachable, ensuring the app always looks professional.
*   **Dynamic Location Services**: Integrated `geolocator` and `geocoding` to display the user's current city in the header with high accuracy and fallback support.

## 🛠 Tech Stack
*   **Framework**: Flutter
*   **State Management**: Riverpod
*   **Networking**: Dio
*   **Typography**: Google Fonts (Lora, Inter, Outfit)
*   **Storage/Services**: Geocoding, Permission Handler

---

*This project was meticulously crafted for an ultra-premium, production-ready user experience.*

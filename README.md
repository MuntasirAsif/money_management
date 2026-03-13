# Money Management

A premium, feature-rich personal finance tracking application built with Flutter. 

This app helps you take control of your financial life by providing a beautiful, intuitive interface to track expenses, manage income, and set saving goals.

## Features

- ✨ **Beautiful & Animated UI:** A premium user experience featuring smooth transitions and micro-animations powered by `flutter_animate`.
- 📊 **Dashboard Overview:** Get a quick glance at your financial health with an interactive summary card and pie charts for daily, weekly, and monthly limits.
- 💸 **Daily Expense Tracking:** Log your daily expenses easily. Group expenses by day and view your total daily spending at a glance. Manage custom categories with intuitive icons.
- 🎯 **Saving Goals:** Set yearly saving targets for things like a new car or vacation. Track your progress visually with progress bars and see exactly how much you need to save each month to hit your deadline.
- ⚙️ **Finance Setup:** Manage your core financial baselines on a monthly basis. Define your monthly Income Sources and Fixed Costs to accurately calculate your net disposable income.
- 🌗 **Theming:** Clean light mode and preparation for elegant dark mode support.
- 📱 **Responsive & Adaptive:** Supports a wide range of mobile devices.

## Tech Stack

- **Framework:** Flutter (SDK ^3.11.1)
- **State Management:** Riverpod (`flutter_riverpod`)
- **Routing:** GoRouter (`go_router`)
- **Local Storage:** Shared Preferences (`shared_preferences`)
- **Charts:** FL Chart (`fl_chart`)
- **Animations:** Flutter Animate (`flutter_animate`)
- **Icons:** Lucide Icons (`lucide_icons`), Cupertino Icons
- **Responsive UI:** Flutter ScreenUtil (`flutter_screenutil`)

## Getting Started

To run this project locally, ensure you have Flutter installed on your machine.

1.  **Clone the repository** (if applicable):
    ```bash
    git clone <repository-url>
    ```

2.  **Navigate to the project directory:**
    ```bash
    cd money_management
    ```

3.  **Get dependencies:**
    ```bash
    flutter pub get
    ```

4.  **Run the app:**
    ```bash
    flutter run
    ```

## Project Structure

- `lib/core/`: Contains core application setup, configurations, themes, constants, and routing logic.
- `lib/module/`: Contains the main business features of the app, organized by domain (e.g., `dashboard`, `expense`, `saving_goal`, `finance_setup`, `splash`). Each module typically follows a layered structure (e.g., `view`, `provider`, `model`).
- `lib/widgets/`: Shared, reusable UI widgets across the application.

## Generating Icons

If you need to regenerate the launcher icons based on `assets/images/logoIcon.png`, use the following command:

```bash
dart run flutter_launcher_icons -f flutter_launcher_icons.yaml
```

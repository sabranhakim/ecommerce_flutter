# Project Overview

This is a Flutter-based e-commerce application. It allows users to browse products and manage users. The application is structured with a clear separation of concerns, using a services layer to handle API requests, models to represent data, and screens to display the UI.

The application uses the `provider` package for state management and `http` for making API calls to two separate backend services:

*   **Product Service:** `http://127.0.0.1:3000`
*   **User Service:** `http://localhost:4000`

## Building and Running

To build and run this project, you will need to have the Flutter SDK installed.

1.  **Clone the repository:**
    ```bash
    git clone <repository-url>
    ```
2.  **Install dependencies:**
    ```bash
    flutter pub get
    ```
3.  **Run the application:**
    ```bash
    flutter run
    ```

**Note:** Ensure that the backend services for products and users are running on their respective ports before running the application.

## Development Conventions

*   **State Management:** The project uses the `provider` package for state management. When adding new features, it is recommended to follow the same pattern.
*   **API Requests:** API requests are handled in the `lib/services` and `lib/user/services` directories. When adding new API calls, add them to the appropriate service file.
*   **Models:** Data models are defined in the `lib/models` and `lib/user/models` directories.
*   **Styling:** The application uses a custom theme defined in `lib/main.dart`. It also uses `google_fonts` for custom fonts.
*   **Code Formatting:** Code should be formatted using `flutter format`.

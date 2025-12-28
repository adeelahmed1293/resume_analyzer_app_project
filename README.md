# Resume Analyzer

A Flutter project for analyzing resumes.

## Description

This application helps in analyzing resumes from files. It seems to use Firebase for authentication, allows users to pick files, and displays information, possibly using markdown format.

## Features

*   **Firebase Authentication:** Leverages Firebase for user authentication, including Google Sign-In.
*   **File Picking:** Allows users to select files from their device.
*   **API Interaction:** Uses HTTP requests to communicate with a server.
*   **Local Storage:** Uses shared preferences to store data locally.
*   **Rich Text Display:** Renders markdown content.

## Dependencies

This project uses the following dependencies:

*   [firebase_core](https://pub.dev/packages/firebase_core)
*   [firebase_auth](https://pub.dev/packages/firebase_auth)
*   [google_sign_in](https://pub.dev/packages/google_sign_in)
*   [fluttertoast](https://pub.dev/packages/fluttertoast)
*   [file_picker](https://pub.dev/packages/file_picker)
*   [http](https://pub.dev/packages/http)
*   [shared_preferences](https://pub.dev/packages/shared_preferences)
*   [flutter_markdown](https://pub.dev/packages/flutter_markdown)
*   [uuid](https://pub.dev/packages/uuid)

## Getting Started

To get a local copy up and running, follow these simple steps.

### Prerequisites

*   Flutter SDK
*   Android Studio or VS Code

### Installation

1.  Clone the repo
    ```sh
    git clone https://github.com/your_username_/resume_analyzer.git
    ```
2.  Install packages
    ```sh
    flutter pub get
    ```

## Project Structure

The project follows the standard Flutter project structure.

*   `lib/`: Contains the Dart source code for the application.
    *   `main.dart`: This is the main entry point of the application. It initializes Firebase services, sets up the main theme and font for the application, and sets the initial screen to be the `AIResumeWelcomeScreen`. The `ResumeAnalyzerApp` widget is the root of the application.
    *   `models/`: Contains the data models for the application.
        *   `chat_message.dart`: This file defines the `ChatMessage` class, a simple data model. It holds the content of a message (`text`), a boolean (`isUser`) to identify if the message is from the user or the AI, and a `timestamp` to record when the message was created.
    *   `screens/`: Contains the different screens or pages of the application.
        *   `home_screen.dart`: This screen is the main chat interface of the application. It manages the state of the chat, including the list of messages, and handles sending user messages to the AI and displaying the responses. It features a profile/history sidebar and contextual suggestions to start a conversation.
        *   `login_screen.dart`: This screen provides the user interface for logging into the application. It includes fields for email and password, a "Sign In" button, and an option to sign in with Google. It uses the `FirebaseAuthService` to handle authentication logic and displays toasts for feedback.
        *   `signup_screen.dart`: This screen allows new users to create an account. It includes fields for name, email, and password, and uses the `FirebaseAuthService` to handle the user registration process. It provides feedback to the user via toasts and navigates to the login screen upon successful signup.
        *   `splash_screen.dart`: This is the first screen the user sees when opening the app. It displays a simple animation with the app's icon and name. After a short delay, it automatically navigates the user to the `LoginScreen`.
        *   `welcome_screen.dart`: This screen is displayed to new users. It provides a brief introduction to the app's features and includes a "Get Started" button that navigates to the `SignupScreen`. It also contains a link to the terms and privacy policy.
        *   `resume_analysis_screen.dart`: This screen enables users to upload their resume (in PDF format) for analysis. It provides an interface for file picking and communicates with a backend API to get the analysis results. The screen displays loading indicators and handles potential errors during the process.
        *   `resume_dashboard_screen.dart`: This screen visualizes the results of the resume analysis. It displays an overall score in a circular progress indicator and provides a breakdown of scores by category. It also lists strengths, areas for improvement, and actionable suggestions to help the user enhance their resume.
    *   `services/`: Contains services that interact with external systems.
        *   `chat_service.dart`: This service is responsible for handling communication with the chat API. It provides a method to send a user's message, email, and a thread ID to the backend. It also includes a helper function to parse the AI's response from the API's JSON output.
        *   `firebase_auth_service.dart`: This service encapsulates all the logic for Firebase Authentication. It provides methods for signing up with email and password, signing in with email and password, signing in with Google, and signing out. It also includes robust error handling for various authentication scenarios.
    *   `utils/`: Contains utility functions and helper classes.
        *   `toast_helper.dart`: This file contains a helper class for showing toast notifications to the user. This is used to provide feedback for actions like successful login or error messages.
        *   `ai_response_helper.dart`: This utility file assists in managing the interaction with the AI backend. It helps in generating and managing thread IDs for conversations and processing the responses received from the AI service.
    *   `widgets/`: Contains reusable UI components.
        *   `chat_widgets.dart`: This file provides a collection of reusable widgets for building the chat interface. It includes widgets for message bubbles, the text input area, and suggestions for starting a conversation.
        *   `profile_widgets.dart`: This file contains widgets related to the user's profile. It is likely used to build the profile sidebar, which may include user information, chat history, and a sign-out button.
*   `assets/`: Contains images and other assets used by the application.
*   `android/`: Contains the Android-specific project files.
*   `ios/`: Contains the iOS-specific project files.
*   `pubspec.yaml`: Defines the project's metadata and dependencies.

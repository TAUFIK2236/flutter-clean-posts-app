# Clean Posts App

A Flutter learning project built with **Clean Architecture**, **BLoC**, **Dio**, **Pagination**, and **HydratedBloc**.

This app fetches posts from the JSONPlaceholder API and displays them in a scrollable list. It loads posts page by page using pagination, supports pull-to-refresh, handles API errors, and caches the loaded posts locally using HydratedBloc.

---

## Project Purpose

The main purpose of this project is to practice and understand a more professional Flutter project structure.

This project focuses on:

* Clean Architecture
* API integration using Dio
* BLoC state management
* Pagination
* Pull-to-refresh
* Error handling
* Local state caching using HydratedBloc
* Dependency injection using a simple custom injection container

---

## Tech Stack

* Flutter
* Dart
* flutter_bloc
* hydrated_bloc
* Dio
* pretty_dio_logger
* Equatable
* path_provider
* JSONPlaceholder API

---

## Features

* Fetch posts from API
* Show posts in a list
* Load posts page by page
* Infinite scrolling pagination
* Pull-to-refresh
* Refresh button in AppBar
* Loading indicator for first load
* Bottom loading indicator for pagination
* Error messages using SnackBar
* Local state cache using HydratedBloc
* Clean folder structure

---

## API Used

This project uses JSONPlaceholder:

```text
https://jsonplaceholder.typicode.com/posts
```

Pagination example:

```text
/posts?_page=1&_limit=10
/posts?_page=2&_limit=10
/posts?_page=3&_limit=10
```

---

## Project Structure

```text
lib/
│
├── core/
│   ├── constants/
│   │   └── api_constants.dart
│   │
│   ├── error/
│   │   ├── error_handler.dart
│   │   ├── exceptions.dart
│   │   └── failures.dart
│   │
│   └── network/
│       ├── dio_client.dart
│       └── network_info.dart
│
├── features/
│   └── posts/
│       ├── data/
│       │   ├── datasource/
│       │   │   ├── posts_remote_datasource.dart
│       │   │   └── posts_local_datasource.dart
│       │   │
│       │   ├── models/
│       │   │   └── post_model.dart
│       │   │
│       │   └── repositories/
│       │       └── post_repository_impl.dart
│       │
│       ├── domain/
│       │   ├── entities/
│       │   │   └── post_entity.dart
│       │   │
│       │   ├── repositories/
│       │   │   └── post_repository.dart
│       │   │
│       │   └── usecases/
│       │       └── get_posts_usecase.dart
│       │
│       └── presentation/
│           ├── bloc/
│           │   ├── post_bloc.dart
│           │   ├── post_event.dart
│           │   └── post_state.dart
│           │
│           └── screens/
│               └── posts_screen.dart
│
├── injection_container.dart
└── main.dart
```

---

## Clean Architecture Layers

This project is divided into three main layers:

### 1. Presentation Layer

The presentation layer handles the UI and state management.

Files:

```text
posts_screen.dart
post_bloc.dart
post_event.dart
post_state.dart
```

Responsibilities:

* Show UI
* Send events to Bloc
* Listen to state changes
* Show loading, posts, errors, and pagination loader

---

### 2. Domain Layer

The domain layer contains the main business rules of the app.

Files:

```text
post_entity.dart
post_repository.dart
get_posts_usecase.dart
```

Responsibilities:

* Define the pure Post object
* Define repository rules
* Define the use case for getting posts

The domain layer does not know about Dio, API, JSON, or Flutter UI.

---

### 3. Data Layer

The data layer handles API calls and data conversion.

Files:

```text
post_model.dart
posts_remote_datasource.dart
post_repository_impl.dart
```

Responsibilities:

* Call API
* Convert JSON into Dart objects
* Implement repository logic
* Handle data source communication

---

## App Flow

When the app starts:

```text
main.dart
↓
HydratedBloc storage setup
↓
MyApp
↓
PostsScreen
↓
PostBloc
↓
FetchPostsEvent
↓
GetPostsUseCase
↓
PostRepositoryImpl
↓
PostsRemoteDataSourceImpl
↓
DioClient
↓
API
↓
PostModel.fromJson
↓
PostState
↓
UI rebuild
```

---

## How Data Fetching Works

The UI does not call the API directly.

Instead, the flow is:

```text
PostsScreen sends FetchPostsEvent
↓
PostBloc handles the event
↓
PostBloc calls GetPostsUseCase
↓
GetPostsUseCase calls PostRepository
↓
PostRepositoryImpl calls RemoteDataSource
↓
RemoteDataSource uses DioClient to call the API
↓
API response is converted into PostModel
↓
Bloc emits new PostState
↓
UI updates
```

---

## Pagination

Pagination is handled using `page` and `limit`.

The app loads posts in small groups instead of loading everything at once.

Example:

```text
page = 1, limit = 10 → first 10 posts
page = 2, limit = 10 → next 10 posts
page = 3, limit = 10 → next 10 posts
```

Important pagination logic:

```dart
posts: [...state.posts, ...newPosts],
page: state.page + 1,
```

Meaning:

* Keep old posts
* Add new posts under old posts
* Increase page number for the next API call

When the user scrolls near the bottom, this condition triggers the next API call:

```dart
if (currentPosition >= maxPosition - 200) {
  widget.postBloc.add(const FetchPostsEvent());
}
```

This means the app starts loading more posts before the user reaches the exact bottom of the list.

---

## Refresh Flow

The app supports refresh using both:

* AppBar refresh button
* Pull-to-refresh

Refresh logic:

```dart
emit(PostState.initial());
add(const FetchPostsEvent());
```

Meaning:

* Clear old posts
* Reset page back to 1
* Fetch the first page again

---

## HydratedBloc Cache

This app uses HydratedBloc to save and restore the Bloc state.

HydratedBloc helps the app remember previously loaded posts after restarting the app.

Important idea:

```text
toJson = save state
fromJson = restore state
```

Save flow:

```text
Bloc emits new state
↓
HydratedBloc calls toJson
↓
State is saved locally
```

Restore flow:

```text
App opens again
↓
HydratedBloc finds saved state
↓
HydratedBloc calls fromJson
↓
Previous posts are restored
```

The app saves:

* Posts list
* Page number
* hasReachedMax value

The app does not save:

* Loading state
* Loading more state
* Error message

This prevents the app from reopening with a stuck loading spinner or old error message.

---

## Error Handling

API errors are handled in a clean way.

Error flow:

```text
Dio error
↓
Repository catches error
↓
ErrorHandler converts it into a user-friendly message
↓
Bloc updates errorMessage in state
↓
UI shows SnackBar
```

Example user-friendly messages:

```text
No Internet Connection. Please check your network and try again.
Connection timeout. Please try again.
Server error. Please try again later.
```

---

## Important Files

### `main.dart`

Starts the app and sets up HydratedBloc storage.

### `injection_container.dart`

Creates and connects all dependencies.

Dependency chain:

```text
DioClient
↓
PostsRemoteDataSourceImpl
↓
PostRepositoryImpl
↓
GetPostsUseCase
↓
PostBloc
```

### `dio_client.dart`

Handles Dio setup, base URL, timeout, headers, and logging.

### `api_constants.dart`

Stores API-related constants such as base URL, endpoint, and page limit.

### `post_entity.dart`

Defines the pure Post object used by the app.

### `post_model.dart`

Converts API JSON into Dart objects.

### `post_repository.dart`

Defines the repository contract.

### `get_posts_usecase.dart`

Calls the repository to get posts.

### `posts_remote_datasource.dart`

Makes the actual API call using DioClient.

### `post_repository_impl.dart`

Implements the repository and handles errors.

### `post_bloc.dart`

Handles events, pagination logic, refresh logic, API call flow, and HydratedBloc save/restore.

### `post_state.dart`

Stores the screen state and provides `toJson` and `fromJson` for caching.

### `posts_screen.dart`

Displays the UI, listens to Bloc state, sends events, handles scroll pagination, refresh, and SnackBar errors.

---

## How to Run the Project

Clone the project and run:

```bash
flutter pub get
```

Run the app on Chrome:

```bash
flutter run -d chrome
```

Analyze the project:

```bash
flutter analyze
```

Expected result:

```text
No issues found!
```

---

## Packages Used

```yaml
flutter_bloc
hydrated_bloc
dio
pretty_dio_logger
equatable
path_provider
```

---

## What I Learned

From this project, I practiced:

* How to structure a Flutter app using Clean Architecture
* How to separate UI, domain logic, and data logic
* How to use Dio for API calls
* How to use BLoC for state management
* How to handle pagination
* How to use ScrollController for infinite scrolling
* How to use HydratedBloc for local state caching
* How to convert JSON into Dart models
* How to handle API errors cleanly
* How to keep UI separate from API logic

---

## Future Improvements

Planned improvements:

* Add local data source
* Add network connection checker
* Improve UI design
* Add search feature
* Add post details screen
* Add unit tests
* Add better error UI
* Add shimmer loading effect

---

## Project Summary

This project is a Flutter posts app built for learning professional Flutter architecture.

It uses Clean Architecture to separate responsibilities, Dio for API calls, BLoC for state management, pagination for loading posts page by page, and HydratedBloc for caching state locally.

The UI only sends events and listens to states. The Bloc handles logic, the use case starts the action, the repository manages data flow, the remote data source calls the API, and the model converts JSON data into Dart objects.

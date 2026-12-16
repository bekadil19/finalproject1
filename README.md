# Book Finder

**Book Finder** is a UIKit app to search books, read free classics and keep your own reading shelf.

**Author:** Mustafa Nuradil (individual project, iOS Development final project, KBTU)

---

## APIs

| API | Used for | Documentation |
|---|---|---|
| Open Library Search API | Book search, covers, Project Gutenberg numbers | https://openlibrary.org/dev/docs/api/search |
| Open Library Works API | Book description, subjects, rating | https://openlibrary.org/dev/docs/api/books |
| Open Library Covers API | Book covers | https://openlibrary.org/dev/docs/api/covers |
| Project Gutenberg | Plain text of free (public-domain) books for the reader | https://www.gutenberg.org |
| Gutendex | Fallback search for a free edition on Project Gutenberg | https://gutendex.com |

No API keys are needed.

---

## Screenshots

| Search | Loading | Error | Empty |
|---|---|---|---|
| ![Search](screenshots/search.png) | ![Loading](screenshots/loading.png) | ![Error](screenshots/error.png) | ![Empty](screenshots/empty.png) |

| Book details | Add to Shelf | Reader | My Shelf |
|---|---|---|---|
| ![Details](screenshots/details.png) | ![Add to Shelf](screenshots/add-to-shelf.png) | ![Reader](screenshots/reader.png) | ![My Shelf](screenshots/my-shelf.png) |

| Sort & Filter | Launch screen | iPhone SE |
|---|---|---|
| ![Sort & Filter](screenshots/sort-filter.png) | ![Launch](screenshots/launch.png) | ![iPhone SE](screenshots/iphone-se.png) |

---

## Features

- Search books by title or author (search-as-you-type with debounce)
- Custom cells with covers, author, year, shelf status and "Available to read" badges
- Loading, error (with Try Again) and empty states
- Book details: cover, year, pages, rating, subjects, description
- Reader for free books from Project Gutenberg with font size controls
- Add to Shelf form: status, star rating, favorite, note (saved on the device)
- My Shelf tab with status filter and swipe-to-remove
- Sort & Filter: sort order, only available to read, published after a year

---

## Screens and navigation

```
UITabBarController
├── Search (UINavigationController)
│   ├── SearchViewController ──push──▶ BookDetailsViewController ──push──▶ ReaderViewController
│   │                                        └──modal──▶ AddToShelfViewController (delegate back)
│   └──modal──▶ SortFilterViewController (closure back)
└── My Shelf (UINavigationController)
    └── MyShelfViewController ──push──▶ BookDetailsViewController
```

- **Data forward:** `prepare(for:sender:)` passes the selected `Book` to the next screen.
- **Data back with a delegate:** `AddToShelfViewControllerDelegate` (custom protocol, `weak var delegate`).
- **Data back with a closure:** `SortFilterViewController.onApply`.

---

## Project structure

```
Models/       Book, BookDetails, ShelfEntry, SearchFilter, GutenbergBook
Services/     BookService (all networking), ShelfStorage (UserDefaults), NetworkError
Controllers/  Search, BookDetails, Reader, AddToShelf, MyShelf, SortFilter
Views/        BookCell (custom table view cell)
Extensions/   ShelfStatus+UI
```

Networking is kept out of view controllers: every request goes through `BookService`
(URLSession + Codable, results delivered on the main thread).

---

## Swift packages

| Package | Why |
|---|---|
| [Kingfisher](https://github.com/onevcat/Kingfisher) | Downloads and caches book covers. Cancelling the download in `prepareForReuse` prevents wrong images in reused cells while scrolling. |

---

## Topics covered

| Topic | Where |
|---|---|
| Storyboard, outlets and actions, Auto Layout, UIStackView | `Main.storyboard` (no constraints in code) |
| Standard components | UILabel, UIButton, UIImageView, UITextField, UITextView, UISwitch, UISegmentedControl, UIActivityIndicatorView, UISearchBar |
| Table view, custom cell, cell reuse | `BookCell`, `SearchViewController`, `MyShelfViewController` |
| UINavigationController, UITabBarController, modal | all screens |
| URLSession, Codable, CodingKeys | `BookService`, `Book`, `BookDetails` |
| Custom delegate protocol | `AddToShelfViewControllerDelegate` |
| Closure | `SortFilterViewController.onApply`, `BookService` completions |
| Enums | `ViewState`, `ShelfStatus`, `SortOrder`, `CoverSize`, `NetworkError` |
| Structs vs classes | Models are structs; `BookService`/`ShelfStorage` are classes (one shared instance) |
| Extensions, computed properties, access control | protocol conformances in extensions, `private` outlets |

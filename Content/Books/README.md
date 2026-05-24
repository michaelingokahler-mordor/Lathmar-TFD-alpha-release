# Library Books - Content Folder

This folder contains all book content for the Lathmar Library system.

## Folder Structure

```
Content/Books/
├── history/      # Historical books
├── bestiary/     # Monster and creature guides
├── magic/        # Magic and spell books
├── lore/         # Legends and myths
├── maps/         # Geography and travel guides
├── quests/       # Quest descriptions
├── images/       # Shared images for all books
└── icons/        # Book icon images
```

## How to Add New Books

### Step 1: Create HTML File
Create your book as an HTML file in the appropriate category folder.

Example HTML template:
```html
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Your Book Title</title>
    <style>
        body {
            font-family: 'Garamond', 'Georgia', serif;
            background: #F4E8D8;
            padding: 40px;
            color: #2c1810;
            line-height: 1.6;
        }
        h1 {
            color: #6B2C14;
            border-bottom: 3px solid #8B4513;
            padding-bottom: 10px;
        }
    </style>
</head>
<body>
    <h1>Your Book Title</h1>
    <p class="author">By Author Name</p>
    <p>Your content here...</p>
</body>
</html>
```

### Step 2: Add to Database via BookSeeder
Edit `src/Lathmar/Tools/BookSeeder.cs` and add your book:

```csharp
AddBook(repository, new Book
{
    BookId = "your_book_id",
    Title = "Your Book Title",
    TitleDe = "Deutscher Titel",
    Author = "Author Name",
    Category = BookCategory.History,
    HtmlFilePath = "Content/Books/history/your_book.html",
    Description = "A short description",
    CanDrop = true,
    DropRate = 0.05f,
    MinLevel = 1,
    SortOrder = 1
});
```

### Step 3: Seed the Database
1. Run the game in Visual Studio
2. Go to **Developer Tools** menu
3. Click **"Seed Library Books"**
4. The book will now appear in the Library!

## Image References

To use images in your HTML books:
1. Place images in `images/` folder
2. Reference them with relative path:
   ```html
   <img src="../images/your_image.png" alt="Description">
   ```

## Sample Book

See `history/the_fall_of_kragmor.html` for a complete example.

## Localization

Books support bilingual content (English/German):
- Use `Title` and `TitleDe` for titles
- Use `Author` and `AuthorDe` for authors
- Use `Description` and `DescriptionDe` for descriptions

The game will automatically show the appropriate language based on user settings.

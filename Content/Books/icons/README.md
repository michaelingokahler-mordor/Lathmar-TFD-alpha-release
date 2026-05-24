# Book Icons

This folder contains icon images for books displayed in the library list.

## Usage

Place your book icon images here (PNG recommended).

## Icon Guidelines
- Recommended size: 32x32 or 64x64 pixels
- Format: PNG with transparency
- Use square aspect ratio
- Keep file sizes small

## Naming Convention
Use descriptive names that match your books:
- `book_history_icon.png`
- `book_bestiary_icon.png`
- `book_magic_icon.png`
- `fall_of_kragmor_icon.png`

## Setting Icons in BookSeeder

When adding a book in `BookSeeder.cs`:
```csharp
IconPath = "Content/Books/icons/your_icon.png"
```

If no icon is specified, the library UI will use category-based color coding.

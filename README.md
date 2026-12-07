# Photobase app 
Team Member: Rahul Dighe

## Project Description:
This app improves on the Apple-provided app "Photos" with a search capability to filter photos based on user input text for each photo.
This improves the organization of the user's photo library on the iPhone and quickly finds the photos depending on the text.  
The app also provides a pre-canned list of text for quick association to the photos. In the settings, the user can add more to the pre-canned list of custom text.

The custom text that is entered by the user for every photo is saved as metadata on the user's phone and is associated with the image.
Photobase app provides selective addition of photos from the user's iPhone photo library into the Photobase managed library of photos.



### List of features("must have" and "nice to have" features):
#### Must Have List
1. Add photos from iPhone photo library to Photobase library.
2. Add custom text to each photo.
3. Add search capability based on custom text
4. Add a pre-canned list of custom text for quick addition of custom text.
5. Remove photo from Photobase library
6. Update custom text for the photo
   

#### Nice To Have List
1. Import pre-canned custom text from an external remote cloud database
2. Login authentication for the app
   

## Wireframes:
1. Home page
<img width="322" height="659" alt="Home-page" src="https://github.com/user-attachments/assets/9d1bac4a-0f2a-46f5-9325-898335d0835a" />
   
2. Settings page (To add custom pre-canned text)
<img width="334" height="664" alt="Settings-page" src="https://github.com/user-attachments/assets/078c642c-a382-4e36-954a-854e4a0a11c5" />

3. Add custom text to photo
<img width="336" height="654" alt="AddingNewText-page" src="https://github.com/user-attachments/assets/bd360189-fc7d-4537-a8a5-71debe5a0a1c" />

4. Search Photos based on Custom Text
<img width="320" height="652" alt="Search-page" src="https://github.com/user-attachments/assets/f9e22701-b4e9-4398-be66-e06ba766b0c5" />

5. Edit custom text associated with a photo
<img width="330" height="659" alt="AddCustomText-page" src="https://github.com/user-attachments/assets/a135e41f-a094-4995-8836-f4375dfb2701" />

6. Remove Photo from Photobase library
<img width="330" height="659" alt="RemovePhotoFromPhotoapp" src="https://github.com/user-attachments/assets/28e4392e-c6f1-493c-9345-3c250b771a09" />

## Architectural Principles
The IOS app should follow the clear separation of concerns principles, separating code into clear modules. Model View Controller (MVC) design with the delegation pattern or using closures is a popular approach in Swift applications and will be used.

### Use of optionals: 
All User input will be checked using the Swift optional mechanism, which will help prevent runtime errors and catch them at compile time. Wherever appropriate, optional containers will be unwrapped using either "If let", "Guard let", or "switch case" statements. 

### Error handling:
Use of an enum to create application-specific errors will be utilized. Functions will throw custom errors, which will be caught and checked in the calling modules.

### Use of struct:
Wherever possible, code will use structs over classes to avoid concurrency errors in Swift code.

### Data Model and Unit Test:
All application data will be in a model with necessary functions to operate on the data. All model data functions will incorporate unit test cases. There will be more than one unit test case for a function to test different flow/path inside the function.

### Model and View reuse: 
Care will be taken to ensure that Model and View code will never communicate with each other to maximize reuse for both model and view.

### View controller design:
In Photobase, ContentView acts as the central coordinator between the Model and the View components. It interacts directly with the PhotoRecord model and manages the different SwiftUI views, such as PhotoRowView, EditPhotoTextView, and FullScreenPhotoView. The child views communicate user actions back to ContentView through SwiftUI mechanisms such as closures, bindings, and state updates. For example, when a user edits a photo's custom text in EditPhotoTextView, the updated text can be passed back to ContentView through a closure. Similarly, ContentView manages photo selection, deletion, and updates to the SwiftData model through modelContext.


## Design Overview
- Photobase follows a component-based SwiftUI architecture.

- SwiftUI builds the user interface and manages presentation.

- SwiftData persists photo metadata.

- PhotoStorage manages image files.

- PhotoLibraryController coordinates photo import and deletion.

- PhotoRecord represents persistent photo metadata.

- PhotoTextPresetModel manages observable preset values.

- UserDefaults persists preset configuration.

- Closures allow child views to communicate user actions to their parent.

- Property wrappers connect state, environment values, bindings, and persistent models.

- Async/await and error handling support photo importing and storage operations.

The result is an application in which the user interface, data model, service operations, and storage mechanisms are separated into components.

## Test Cases
Test cases where created in a test target called "PhotobaseTests". Test cases focus on models :
1. PhotoRecord
2. PhotoTextPresetModel
3. PhotoStorageController
4. PhtoLibraryController

## Settings Data flow
```
┌──────────────────────────────────────────────┐
│                 SettingsView                 │
│                                              │
│       User enters a preset in the TextField  │
└──────────────────────────────────────────────┘
                       |
                       v
┌──────────────────────────────────────────────┐
│             PhotoTextPresetModel             │
│                                              │
│     Validates input and updates the          │
│                presets array                 │
└──────────────────────────────────────────────┘
                       |
                       v
┌──────────────────────────────────────────────┐
│                 JSONEncoder                  │
│                                              │
│           Converts the array into JSON       │
└──────────────────────────────────────────────┘
                       |
                       v
┌──────────────────────────────────────────────┐
│                 UserDefaults                 │
│                                              │
│   Stores the JSON string using the key:      │
│          photoTextPresetsJSON                │
└──────────────────────────────────────────────┘
```

## Import Photos Data flow
```
┌──────────────────────────────────────────────┐
│                    User                      │
│                                              │
│             Selects photos                   │
└──────────────────────────────────────────────┘
                       |
                       v
┌──────────────────────────────────────────────┐
│             PhotosPicker                     │
│                (ContentView)                 │
│                                              │
│          User selects photos                 │
└──────────────────────────────────────────────┘
                       |
                       | selectedItems changes
                       v
┌──────────────────────────────────────────────┐
│                 .onChange                    │
│                                              │
│             Detects selection                │
│                Creates Task                  │
└──────────────────────────────────────────────┘
                       |
                       v
┌──────────────────────────────────────────────┐
│                 ContentView                  │
│                importPhotos()                │
│                                              │
│       Calls the asynchronous service         │
└──────────────────────────────────────────────┘
                       |
                       v
┌──────────────────────────────────────────────┐
│            PhotoLibraryController            │
│               importPhotos()                 │
│                                              │
│          Loads and validates image           │
└──────────────────────────────────────────────┘
                       |
                       v
┌──────────────────────────────────────────────┐
│               PhotoStorage                   │
│             saveImageData()                  │
│                                              │
│        Writes image data to file system      │
│             Returns filename                 │
└──────────────────────────────────────────────┘
                       |
                       v
┌──────────────────────────────────────────────┐
│                PhotoRecord                   │
│                                              │
│       Stores filename and photo metadata     │
└──────────────────────────────────────────────┘
                       |
                       v
┌──────────────────────────────────────────────┐
│                ModelContext                  │
│                                              │
│          insert(record) and save()           │
└──────────────────────────────────────────────┘
                       |
                       v
┌──────────────────────────────────────────────┐
│                  SwiftData                   │
│                                              │
│          Persists PhotoRecord metadata       │
└──────────────────────────────────────────────┘
```

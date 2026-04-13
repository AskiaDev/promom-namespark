# ProMom Interview Assignment

Build `NameSpark Lite`, a small full-stack slice of ProMom.

## Local Run Instructions

### Backend

```bash
cd backend
npm install
npm run start:dev
```

Server starts at `http://localhost:3000`. Verify with `GET /v1/health`.

### iOS

```bash
cd ios
open ProMomStarter.xcodeproj
```

Select an iPhone Simulator target and press `Cmd+R`. Make sure the backend is running first.

### Tests

```bash
# Backend
cd backend
npm test

# iOS
# Open Xcode -> Cmd+U
```

## Tradeoffs and Known Limitations

- **Simple additive scoring (40/40/20).** Gender and origin are worth 40 points each, starting letter is 20. Same input always gives the same results. Downside is letter-only searches always rank lower than gender or origin matches.

- **Unisex names show up in girl and boy searches.** Searching for "girl" also returns unisex names like Eden. This feels right for a baby name app but means unisex names appear in every gendered search.

- **Favorites reset when the server restarts.** Everything lives in memory on a cloned copy of seed data. This is fine per the assignment constraints.

- **Favorite sync only goes one way.** Toggling a favorite in the detail screen updates the results list. The other direction isn't handled since the current flow doesn't need it.

- **No retry on errors.** If something fails, the user sees an error message but there's no retry button. Works for now, but a real app would do better here.

## Where AI Was Used

1. **Test cases.** Writing tests is repetitive, so I used AI to generate the initial test structure for both backend and iOS, then reviewed and adjusted.

2. **Search method.** There are a few ways to do filter-and-rank. I had my own approach using fuzzy matching, then compared it with what AI suggested (additive scoring). I went with additive scoring because it's simpler to read and easier to explain.

## How AI Output Was Validated

- **Backend tests:** I already know how to write Jest tests for NestJS, so I validated the output from experience. I also double-checked against the NestJS docs to make sure nothing was off.

- **iOS tests:** The AI-generated test tried to set a `private(set)` property directly, which doesn't compile. I caught this, refactored the mock client to return configurable results, and rewrote the test to go through `findNames()` instead.

- **Search implementation:** I read through the output line by line — checked edge cases like no filters, partial matches, and how unisex names are handled. Made sure the sort order was stable and the code was readable.

## Where AI Output Was Rewritten or Rejected

- **iOS test for favorite sync.** The AI set `viewModel.state.results` directly, but that property is `private(set)` so it won't compile from outside the class. I rewrote the test to populate results through `findNames()` using a mock client with a `searchResults` property. Also added `Task.sleep` to wait for the async search to finish before asserting. The original `MockNameSparkAPIClient` had to be updated too — changed it from returning a hardcoded empty array to using a configurable property.

## What I Would Refactor Next

- Pull the scoring weights (40/40/20) into named constants so they're easy to find and adjust.
- Add a retry button to error states instead of just showing a message.
- Use a shared favorites store instead of having the coordinator reach into the ViewController's viewModel directly.
- Add end-to-end tests for the full search -> detail -> favorite -> sync flow.

## Skipped Tasks

None.

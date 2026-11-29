# Online Career Guidance Portal for Underprivileged Students

Flutter + Firebase starter project with student registration/login, a separate admin login screen, student profiles, rule-based career recommendations, careers/courses/colleges/scholarships, favourites, career plans, and admin CRUD screens.

## Important setup

This project includes the application source, but Firebase is tied to your own project. You must connect your own Firebase project before the app can authenticate or save data.

### Requirements

* Flutter SDK (stable)
* Android Studio / Android SDK for an Android build
* VS Code with Flutter and Dart extensions
* A Firebase account

### Configure

1. Extract the ZIP and open the `career\\\_guidance\\\_portal` folder in VS Code. This download contains the complete app source; platform scaffolding may need to be generated on your computer.
2. If `android/` and `web/` folders are not present, run `flutter create --platforms=android,web .` in this folder. If Flutter asks about existing files, keep the supplied `lib/` source files. Then run `flutter pub get`.
3. Create a Firebase project in the Firebase console.
4. Enable **Authentication > Sign-in method > Email/Password**.
5. Create a **Cloud Firestore** database.
6. Install the FlutterFire CLI if you have not already, then run:

```bash
   dart pub global activate flutterfire\\\_cli
   flutterfire configure
   ```

Choose your Firebase project and Android app. This generates `lib/firebase\\\_options.dart`. Replace the included placeholder file with the generated file.

7. For Android, ensure your Android application package is registered in Firebase. FlutterFire usually configures the app; follow its output if it asks for additional Android setup.
8. In Firebase Console > Firestore > Rules, paste the rules from `firestore.rules` and publish them.
9. Run `flutter run`.

### Create the first admin safely

1. Register a normal account in the app.
2. In Firebase Console > Authentication, copy that account's UID.
3. In Firestore, open the `users` collection and the document whose ID is that UID.
4. Change its `role` field from `student` to `admin` manually. Do not expose a role-editing option to students.
5. Sign out and use the **Admin Login** page with that account.

The app checks the role in Firestore, and Firestore Security Rules protect admin writes. For a production deployment, prefer assigning admin privileges through a trusted server/Admin SDK custom-claims workflow and add Firebase App Check.

## Features included

* Student registration and login, password reset, persistent Firebase session, logout
* Separate Student Login and Admin Login entry points
* Student profile setup: SSC/HSC, marks, stream, subjects, interests, hobbies, skills, preferred location
* Short career-preference questionnaire and feedback form
* Course comparison view
* Rule-based career matching (transparent score, not an AI prediction or admission guarantee)
* Explore careers and courses
* Search/filter colleges and view details
* Scholarship directory with eligibility and official links
* Saved/favourite items
* Personal career plan checklist
* Admin dashboard to add, edit, and delete career/course/college/scholarship records
* Firestore rules and sample seed data

## Seed data

The app shows helpful sample career/course/college/scholarship records when a collection is empty. These are demo records, not verified admissions advice. Admins can add and maintain records. Verify actual eligibility, fees, deadlines, and official links before real-world use.

The Admin Dashboard's **Manage records > Scholarships** section displays the records in the bundled `scholarships.csv` when Firestore has no scholarship records. Use **Import scholarships.csv** to copy them into Firestore for editing and management. Importing updates records with matching names and uses stable document IDs, so repeating the import does not create duplicate CSV entries.

Alternatively, the optional Node importer in `scholarship_importer/` can import the CSV using Firebase Admin SDK credentials. From that directory, run `npm install`, set `GOOGLE_APPLICATION_CREDENTIALS` to the path of a service-account JSON file stored outside the project, then run `npm run import`. Never commit or bundle that credential file.

## Project layout

* `lib/main.dart`: Firebase startup and app entry
* `lib/app.dart`: session and role routing
* `lib/screens/auth\\\_screen.dart`: separate student/admin login and student registration
* `lib/screens/student\\\_home.dart`: student dashboard and all student modules
* `lib/screens/admin\\\_home.dart`: admin dashboard and record management
* `lib/services/`: Firebase and recommendation logic
* `lib/models/`: model helpers
* `firestore.rules`: database access rules

## Notes

* The sample matching weights are illustrative and should be tested and refined. The questionnaire is a reflection activity, not a validated psychometric test.
* The app does not guarantee admission, employment, scholarship eligibility, or the accuracy of unverified college data.
* Never put Firebase Admin SDK private keys or other server secrets inside Flutter code.









firebase id

career-guidance-portal-19e29

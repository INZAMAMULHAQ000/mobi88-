# Requirements Document

## Introduction

This feature enhances the guest management screen by providing comprehensive CRUD (Create, Read, Update, Delete) operations accessible through individual guest card interactions. Users will be able to tap on any guest card to open a detailed view where they can view complete guest information, edit guest details, manage documents and payments, and delete guests.

## Glossary

- **Guest Card**: A visual card component displaying summary information about a guest (name, apartment, rent, contract status)
- **Guest Detail View**: A modal bottom sheet that displays complete guest information and provides access to all CRUD operations
- **CRUD Operations**: Create, Read, Update, and Delete operations for managing guest data
- **Guest Entity**: A data object representing a tenant with properties including name, contact information, contract details, documents, and payment records
- **Modal Bottom Sheet**: A UI component that slides up from the bottom of the screen to display content
- **Payment Record**: A record of a payment made by a guest including amount, date, method, and reference
- **Guest Document**: A file associated with a guest such as ID, contract, or other documentation

## Requirements

### Requirement 1

**User Story:** As a property manager, I want to tap on a guest card to view complete guest details, so that I can access all information about a specific guest.

#### Acceptance Criteria

1. WHEN a user taps on a guest card THEN the system SHALL display a modal bottom sheet with complete guest details
2. WHEN the guest detail view opens THEN the system SHALL display guest name, contact information, apartment assignment, room assignment, contract dates, rent amount, security deposit, notes, documents list, and payments list
3. WHEN the guest detail view is displayed THEN the system SHALL show the contract progress indicator and days remaining
4. WHEN the guest detail view is displayed THEN the system SHALL calculate and display total paid amount and outstanding balance
5. WHEN the user taps outside the modal or swipes down THEN the system SHALL close the guest detail view

### Requirement 2

**User Story:** As a property manager, I want to edit guest information from the detail view, so that I can update guest details when they change.

#### Acceptance Criteria

1. WHEN a user taps the edit button in the guest detail view THEN the system SHALL display a guest edit form with all current guest information pre-filled
2. WHEN the edit form is displayed THEN the system SHALL allow editing of full name, phone number, email, apartment assignment, room assignment, contract start date, contract end date, monthly rent, security deposit, and notes
3. WHEN a user submits the edit form with valid data THEN the system SHALL update the guest record in the database
4. WHEN a guest is successfully updated THEN the system SHALL refresh the guest detail view with updated information
5. WHEN a user cancels the edit form THEN the system SHALL discard changes and return to the guest detail view

### Requirement 3

**User Story:** As a property manager, I want to delete a guest from the detail view, so that I can remove guests who are no longer tenants.

#### Acceptance Criteria

1. WHEN a user taps the delete button in the guest detail view THEN the system SHALL display a confirmation dialog
2. WHEN the confirmation dialog is displayed THEN the system SHALL show the guest name and ask for confirmation
3. WHEN a user confirms deletion THEN the system SHALL remove the guest record and all associated documents and payments from the database
4. WHEN a guest is successfully deleted THEN the system SHALL close the guest detail view and refresh the guest list
5. WHEN a user cancels the deletion THEN the system SHALL close the confirmation dialog and return to the guest detail view

### Requirement 4

**User Story:** As a property manager, I want to view and manage guest documents from the detail view, so that I can keep track of important files for each guest.

#### Acceptance Criteria

1. WHEN the guest detail view is displayed THEN the system SHALL show a list of all documents associated with the guest
2. WHEN the documents list is displayed THEN the system SHALL show document title, file name, file size, upload date, and note for each document
3. WHEN a user taps on a document THEN the system SHALL provide options to download, rename, or delete the document
4. WHEN a user taps the add document button THEN the system SHALL display a file picker to upload a new document
5. WHEN a document is uploaded, renamed, or deleted THEN the system SHALL update the documents list immediately

### Requirement 5

**User Story:** As a property manager, I want to view and manage payment records from the detail view, so that I can track rent payments for each guest.

#### Acceptance Criteria

1. WHEN the guest detail view is displayed THEN the system SHALL show a list of all payment records for the guest
2. WHEN the payments list is displayed THEN the system SHALL show payment amount, payment date, payment method, and reference for each payment
3. WHEN a user taps the add payment button THEN the system SHALL display a payment form to record a new payment
4. WHEN a user submits a valid payment form THEN the system SHALL create a new payment record and update the outstanding balance
5. WHEN a user taps on a payment record THEN the system SHALL provide an option to delete the payment

### Requirement 6

**User Story:** As a property manager, I want to see real-time updates in the guest detail view, so that I always see the most current information.

#### Acceptance Criteria

1. WHEN guest data is modified by another user or process THEN the system SHALL update the guest detail view automatically
2. WHEN a document is uploaded or deleted THEN the system SHALL refresh the documents list without closing the detail view
3. WHEN a payment is added or deleted THEN the system SHALL recalculate and display the updated outstanding balance
4. WHEN the guest is deleted by another user THEN the system SHALL close the guest detail view and show a notification
5. WHEN network connectivity is lost THEN the system SHALL display an error message and disable edit operations

### Requirement 7

**User Story:** As a property manager, I want form validation when editing guest information, so that I can ensure data integrity.

#### Acceptance Criteria

1. WHEN a user submits the edit form with an empty full name THEN the system SHALL display a validation error and prevent submission
2. WHEN a user submits the edit form with an invalid phone number format THEN the system SHALL display a validation error and prevent submission
3. WHEN a user submits the edit form with an invalid email format THEN the system SHALL display a validation error and prevent submission
4. WHEN a user submits the edit form with a contract end date before the contract start date THEN the system SHALL display a validation error and prevent submission
5. WHEN a user submits the edit form with a negative rent or deposit amount THEN the system SHALL display a validation error and prevent submission

### Requirement 8

**User Story:** As a property manager, I want to assign guests to apartments and rooms from the edit form, so that I can manage guest accommodations.

#### Acceptance Criteria

1. WHEN the edit form is displayed THEN the system SHALL show dropdown selectors for apartment and room assignment
2. WHEN a user selects an apartment THEN the system SHALL filter the room dropdown to show only rooms in that apartment
3. WHEN a user clears the apartment selection THEN the system SHALL clear the room selection and show all available rooms
4. WHEN a user submits the form with valid apartment and room selections THEN the system SHALL update the guest record with the new assignments
5. WHEN the apartment or room no longer exists THEN the system SHALL display a validation error and prevent submission

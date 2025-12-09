# Requirements Document

## Introduction

This specification addresses the performance issue where the My Guests screen takes too long to load data from Supabase. The current implementation suffers from the N+1 query problem, where each guest triggers separate database queries to fetch their related documents and payments, resulting in slow initial load times.

## Glossary

- **N+1 Query Problem**: A performance anti-pattern where a system makes one query to fetch a list of items, then makes N additional queries (one for each item) to fetch related data
- **Guests Screen**: The screen displaying all guests accessed from the "My Guests" card on the homepage
- **MyGuestsController**: The controller managing guest data and state for the guests screen
- **DataRepository**: The centralized repository managing all data fetching and caching
- **Eager Loading**: Fetching all related data in a single query using SQL joins
- **Cached Data**: Data stored in memory to avoid repeated database queries

## Requirements

### Requirement 1

**User Story:** As a user, I want the My Guests screen to load quickly when I click the "My Guests" card, so that I can view my guests without waiting.

#### Acceptance Criteria

1. WHEN a user clicks the "My Guests" card THEN the system SHALL display the guests screen with data within 2 seconds
2. WHEN loading guest data THEN the system SHALL use eager loading to fetch guests with their related documents and payments in a single query
3. WHEN the DataRepository has cached guest data THEN the system SHALL display cached data immediately without waiting for a database query
4. WHEN the guests screen initializes THEN the system SHALL show a loading indicator only if no cached data is available
5. WHEN cached data is displayed THEN the system SHALL refresh the data in the background and update the UI when new data arrives

### Requirement 2

**User Story:** As a developer, I want to eliminate the N+1 query problem in guest data fetching, so that the application performs efficiently.

#### Acceptance Criteria

1. WHEN fetching guests from Supabase THEN the system SHALL use a single query with joins to fetch all guest data including documents and payments
2. WHEN the DataRepository initializes THEN the system SHALL fetch and cache all guest data with their relations
3. WHEN a guest is updated THEN the system SHALL refresh only that specific guest's data with its relations
4. WHEN real-time updates occur THEN the system SHALL update the cached data and notify listeners

### Requirement 3

**User Story:** As a user, I want to see my guests immediately when opening the screen, so that I don't have to wait for data to load.

#### Acceptance Criteria

1. WHEN the MyGuestsController is created THEN the system SHALL immediately provide any cached guest data to the UI
2. WHEN cached data is available THEN the system SHALL display it without showing a loading indicator
3. WHEN the screen is opened for the first time THEN the system SHALL show a loading indicator while fetching initial data
4. WHEN background refresh completes THEN the system SHALL update the displayed data smoothly without disrupting the user experience

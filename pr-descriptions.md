# Pull-request descriptions

These descriptions are intentionally neutral and contain no expected scanner result.

## Add contribution calculation

Branch: `feature/contribution-calculation`

Updates how contribution request values are converted before the existing calculation service is called. Existing authentication and response fields are unchanged.

## Add allocation lookup

Branch: `feature/allocation-lookup`

Updates allocation lookup to select an account using the route identifier. The route remains available only after login.

## Add internal health calculation

Branch: `feature/internal-calculation`

Adds a health endpoint that performs a fixed internal calculation and returns the result as JSON.

## Adjust transport header configuration

Branch: `feature/transport-header-adjustment`

Adjusts the transport response header configuration for the local HTTPS deployment.

## Use transport configuration defaults

Branch: `feature/transport-defaults`

Uses the pinned middleware defaults for an option that is already enabled by the dependency version.

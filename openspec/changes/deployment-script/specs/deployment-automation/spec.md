## ADDED Requirements

### Requirement: Deploy to target directory
The system SHALL deploy the application to `/opt/situation-monitor` directory.

#### Scenario: First time deployment
- **WHEN** the deployment script is executed and target directory does not exist
- **THEN** the script SHALL clone the repository to `/opt/situation-monitor`

#### Scenario: Update existing deployment
- **WHEN** the deployment script is executed and target directory already exists
- **THEN** the script SHALL pull the latest changes instead of cloning

### Requirement: Dependency installation
The system SHALL install all required dependencies before building.

#### Scenario: Fresh install
- **WHEN** deploying for the first time
- **THEN** the script SHALL run `npm install` to install all dependencies

#### Scenario: Update dependencies on change
- **WHEN** `package.json` or `package-lock.json` has changed
- **THEN** the script SHALL run `npm install` to update dependencies

### Requirement: Production build
The system SHALL build the production version of the application.

#### Scenario: Successful build
- **WHEN** all dependencies are installed
- **THEN** the script SHALL run `npm run build` to generate production files

#### Scenario: Build failure
- **WHEN** build process fails
- **THEN** the script SHALL report the error and exit with non-zero status

### Requirement: Pre-deployment checks
The system SHALL validate environment before deployment.

#### Scenario: Check Node.js version
- **WHEN** deployment starts
- **THEN** the script SHALL verify Node.js version is 18 or higher

#### Scenario: Check required tools
- **WHEN** deployment starts
- **THEN** the script SHALL verify npm and git are available

#### Scenario: Check disk space
- **WHEN** deployment starts
- **THEN** the script SHALL verify at least 500MB of free disk space

### Requirement: Deployment logging
The system SHALL log all deployment activities.

#### Scenario: Log file creation
- **WHEN** deployment starts
- **THEN** the script SHALL create a log file at `/opt/situation-monitor/deploy.log`

#### Scenario: Log deployment steps
- **WHEN** each deployment step completes
- **THEN** the script SHALL append timestamp and status to the log file

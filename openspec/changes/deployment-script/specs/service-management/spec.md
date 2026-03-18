## ADDED Requirements

### Requirement: Background service execution
The system SHALL run the application as a background service using PM2.

#### Scenario: Start service
- **WHEN** deployment completes successfully
- **THEN** the script SHALL start the application using PM2

#### Scenario: Service auto-restart
- **WHEN** the application crashes unexpectedly
- **THEN** PM2 SHALL automatically restart the service

### Requirement: Service configuration
The system SHALL use a PM2 ecosystem configuration file.

#### Scenario: Configuration file exists
- **WHEN** `ecosystem.config.js` exists in the project root
- **THEN** PM2 SHALL use this configuration for service management

#### Scenario: Default configuration
- **WHEN** no ecosystem config exists
- **THEN** the script SHALL use default settings (name: situation-monitor, port: 4173)

### Requirement: Service status monitoring
The system SHALL provide commands to check service status.

#### Scenario: Check status
- **WHEN** user runs `deploy.sh --status`
- **THEN** the script SHALL display PM2 status including uptime and memory usage

#### Scenario: View logs
- **WHEN** user runs `deploy.sh --logs`
- **THEN** the script SHALL display the last 50 lines of application logs

### Requirement: Service restart
The system SHALL support restarting the service.

#### Scenario: Manual restart
- **WHEN** user runs `deploy.sh --restart`
- **THEN** the script SHALL restart the PM2 service

#### Scenario: Restart after update
- **WHEN** deployment completes and service was already running
- **THEN** the script SHALL restart the service to apply changes

### Requirement: Graceful shutdown
The system SHALL support graceful service shutdown.

#### Scenario: Stop service
- **WHEN** user runs `deploy.sh --stop`
- **THEN** the script SHALL gracefully stop the PM2 service

#### Scenario: Clean shutdown
- **WHEN** stopping the service
- **THEN** the script SHALL wait for active connections to complete before terminating

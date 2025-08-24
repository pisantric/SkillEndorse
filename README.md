# SkillEndorse

A decentralized professional skill endorsement and voting system built on the Stacks blockchain using Clarity smart contracts.

## Overview

SkillEndorse is a comprehensive smart contract system that enables professionals to create skill profiles, endorse each other's skills, and build a decentralized reputation system. The platform promotes trust and credibility in professional networks by allowing weighted endorsements with optional comments.

## Features

- **Skill Creation**: Create and categorize professional skills
- **User Profiles**: Create detailed user profiles with display names and bios
- **Skill Endorsements**: Endorse other users' skills with weighted ratings (1-10)
- **Reputation System**: Automatic calculation of skill scores based on endorsements
- **Anti-Gaming Measures**: Prevent self-endorsements and duplicate endorsements
- **Administrative Controls**: Contract owner can pause/unpause and deactivate skills
- **Transparent Scoring**: View endorsement history and calculated averages

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity 2.0
- **Epoch**: 2.5
- **Testing Framework**: Clarinet SDK with Vitest
- **License**: ISC

## Installation

### Prerequisites

- [Clarinet](https://docs.hiro.so/clarinet/installation) (v2.0+)
- [Node.js](https://nodejs.org/) (v16+)
- [npm](https://www.npmjs.com/) or [yarn](https://yarnpkg.com/)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd SkillEndorse
```

2. Navigate to the contract directory:
```bash
cd SkillEndorse_contract
```

3. Install dependencies:
```bash
npm install
```

4. Run tests:
```bash
npm test
```

## Usage Examples

### Creating a Skill

```clarity
(contract-call? .SkillEndorse create-skill "JavaScript" "Programming")
(contract-call? .SkillEndorse create-skill "Project Management" "Leadership")
```

### Creating a User Profile

```clarity
(contract-call? .SkillEndorse create-profile 
  (some u"John Developer") 
  (some u"Full-stack developer with 5 years experience"))
```

### Endorsing a Skill

```clarity
(contract-call? .SkillEndorse endorse-skill 
  u1                                    ;; skill-id
  'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM  ;; endorsed-user
  u8                                    ;; weight (1-10)
  (some u"Excellent JavaScript skills, very reliable")) ;; comment
```

## Contract Functions

### Public Functions

#### `create-skill (name (string-ascii 64)) (category (string-ascii 32))`
Creates a new skill category that users can be endorsed for.

**Parameters:**
- `name`: The skill name (max 64 ASCII characters)
- `category`: The skill category (max 32 ASCII characters)

**Returns:** `(ok skill-id)` on success

#### `create-profile (display-name (optional (string-utf8 64))) (bio (optional (string-utf8 256)))`
Creates or updates a user profile.

**Parameters:**
- `display-name`: Optional display name (max 64 UTF-8 characters)
- `bio`: Optional biography (max 256 UTF-8 characters)

**Returns:** `(ok true)` on success

#### `endorse-skill (skill-id uint) (endorsed-user principal) (weight uint) (comment (optional (string-utf8 256)))`
Endorses a user's skill with a weighted rating.

**Parameters:**
- `skill-id`: The ID of the skill being endorsed
- `endorsed-user`: Principal of the user being endorsed
- `weight`: Endorsement weight (1-10)
- `comment`: Optional comment (max 256 UTF-8 characters)

**Returns:** `(ok true)` on success

### Administrative Functions

#### `toggle-contract-pause`
Pauses or unpauses the contract (owner only).

#### `deactivate-skill (skill-id uint)`
Deactivates a skill category (owner only).

### Read-Only Functions

#### `get-skill (skill-id uint)`
Retrieves skill information by ID.

#### `get-user-skill-score (user principal) (skill-id uint)`
Gets a user's score for a specific skill.

#### `get-endorsement (skill-id uint) (endorser principal) (endorsed-user principal)`
Retrieves specific endorsement details.

#### `get-user-profile (user principal)`
Gets a user's profile information.

#### `has-endorsed (skill-id uint) (endorser principal) (endorsed-user principal)`
Checks if a user has already endorsed a specific skill for another user.

## Data Structures

### Skills Map
```clarity
{
  name: (string-ascii 64),
  category: (string-ascii 32),
  creator: principal,
  created-at: uint,
  total-endorsements: uint,
  is-active: bool
}
```

### Endorsements Map
```clarity
{
  endorsed-at: uint,
  weight: uint,
  comment: (optional (string-utf8 256))
}
```

### User Skill Scores Map
```clarity
{
  total-endorsements: uint,
  average-weight: uint,
  last-updated: uint
}
```

### User Profiles Map
```clarity
{
  display-name: (optional (string-utf8 64)),
  bio: (optional (string-utf8 256)),
  created-at: uint,
  total-skills: uint
}
```

## Deployment Guide

### Local Development (Devnet)

1. Start Clarinet console:
```bash
clarinet console
```

2. Deploy the contract:
```clarity
(contract-call? .SkillEndorse get-contract-owner)
```

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`

2. Deploy using Clarinet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply --testnet
```

### Mainnet Deployment

1. Configure your mainnet settings in `settings/Mainnet.toml`

2. Deploy using Clarinet:
```bash
clarinet deployments generate --mainnet
clarinet deployments apply --mainnet
```

## Testing

Run the test suite:

```bash
# Run all tests
npm test

# Run tests with coverage and cost analysis
npm run test:report

# Watch mode for development
npm run test:watch
```

## Security Considerations

### Built-in Protections

- **Self-Endorsement Prevention**: Users cannot endorse their own skills
- **Duplicate Endorsement Prevention**: Each user can only endorse a skill once per person
- **Weight Validation**: Endorsement weights must be between 1-10
- **Input Validation**: All string inputs are length-validated
- **Contract Pause**: Owner can pause contract in case of emergencies

### Best Practices

1. **Verify Skill Legitimacy**: Check skill names and categories before endorsing
2. **Meaningful Endorsements**: Only endorse skills you can genuinely assess
3. **Regular Monitoring**: Monitor endorsement patterns for suspicious activity
4. **Privacy Considerations**: Be mindful of information included in comments

### Error Codes

- `u100`: Owner only operation
- `u101`: Resource not found
- `u102`: Resource already exists
- `u103`: Unauthorized operation
- `u104`: Invalid skill parameters
- `u105`: Self-endorsement attempt
- `u106`: Already endorsed

## Contributing

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass
5. Submit a pull request

## License

This project is licensed under the ISC License.

## Support

For questions, issues, or contributions, please refer to the project's issue tracker or documentation.
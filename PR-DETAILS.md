## Overview

This PR introduces a blockchain-based rage measurement system that quantifies the emotional journey from "easy assembly" to existential crisis when assembling furniture. Two independent smart contracts track the metrics that truly matter during furniture assembly.

## Contracts Added

### 1. leftover-screw-anxiety-index.clar (285 lines)

Measures worry about mystery parts discovered after completion.

**Key Features:**
- Session-based anxiety tracking with unique IDs
- Records leftover screw counts and anxiety severity (0-100 scale)
- Stores furniture type and assembly completion time
- User statistics including total sessions, cumulative anxiety, and highest anxiety levels
- Global analytics for average anxiety across all users
- Weighted anxiety scoring system: `(screws × 10) + (anxiety_level × 5)`

**Public Functions:**
- `record-anxiety` - Create new anxiety session with validation
- `update-anxiety-level` - Modify existing session anxiety
- `resolve-session` - Mark anxiety as resolved

**Read-Only Functions:**
- `get-session-anxiety` - Retrieve specific session data
- `get-user-stats` - User's complete statistics
- `get-user-average-anxiety` - Calculated average per user
- `get-global-average-anxiety` - Platform-wide average
- `calculate-anxiety-score` - Weighted anxiety metric
- `get-last-session` - Most recent user session

### 2. diagram-comprehension-failure-rate.clar (414 lines)

Tracks when instruction pictograms transform into abstract art.

**Key Features:**
- Attempt-based tracking for each instruction step
- Success/failure recording with confusion ratings (0-10 scale)
- Recovery time measurement for each comprehension failure
- Step-specific statistics identifying problematic instructions
- User comprehension profiles with success rates
- Global failure rate analytics

**Public Functions:**
- `record-failure` - Log comprehension failure with confusion rating
- `record-success` - Log successful instruction understanding
- `update-failure-severity` - Adjust confusion rating post-recording

**Read-Only Functions:**
- `get-step-attempt` - Retrieve specific attempt details
- `get-step-stats` - Statistics for instruction step
- `get-user-profile` - User's comprehension history
- `calculate-step-failure-rate` - Per-step failure percentage
- `calculate-global-failure-rate` - Overall platform failure rate
- `get-step-average-confusion` - Average confusion per step
- `get-global-stats` - Complete platform statistics
- `get-user-success-rate` - User's success percentage
- `get-most-difficult-step-stats` - Comprehensive difficulty metrics

## Technical Implementation

**Architecture:**
- Two independent contracts with no cross-contract calls
- Pure Clarity implementation without trait dependencies
- Data persistence using maps and data variables
- Input validation for all user-provided data
- Atomic state updates within transactions

**Data Structures:**
- Multi-key maps for session/attempt tracking
- User-specific statistical aggregation
- Global counters for platform-wide metrics
- Existence registries for quick lookups

**Validation:**
- Anxiety levels capped at 0-100
- Screw counts limited to 0-1000
- Step numbers validated 1-500
- Confusion ratings bounded 0-10

## Testing

Both contracts pass `clarinet check` with only informational warnings about unchecked data (expected for string inputs and timestamps).

## Contract Statistics

- **Total Lines:** 699 lines of Clarity code
- **Public Functions:** 6 total (3 per contract)
- **Read-Only Functions:** 17 total
- **Data Maps:** 7 total
- **Constants:** 17 total (error codes, limits)

## Use Cases

1. **Personal Tracking** - Document your furniture assembly trauma timeline
2. **Manufacturer Feedback** - Data-driven evidence of instruction quality
3. **Social Comparison** - Discover you're not alone in your confusion
4. **Pattern Recognition** - Identify consistently problematic instruction steps
5. **Historical Analysis** - Track improvement (or decline) over multiple assemblies

## Future Enhancements

- Community voting on worst instruction steps
- Integration with furniture product databases
- Achievement NFTs for surviving particularly traumatic assemblies
- Anonymous support group matching based on shared struggles
- Manufacturer reputation scoring

## Notes

All functions are permissionless - no owner privileges required. Data is publicly visible on-chain for transparency and communal suffering documentation.

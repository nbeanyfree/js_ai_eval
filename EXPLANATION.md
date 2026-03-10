# Explanation

## What was the bug?

When `api: true`, the client should refresh the OAuth2 token when it is missing or invalid, then set the `Authorization` header. If `oauth2Token` was a **plain object** (e.g. from deserialized JSON like `{ accessToken: "stale", expiresAt: 0 }`), the code neither refreshed nor set the header, so the request went out with no `Authorization`.

## Why did it happen?

The refresh condition was: `!this.oauth2Token || (this.oauth2Token instanceof OAuth2Token && this.oauth2Token.expired)`. A plain object is truthy, so `!this.oauth2Token` is false. It is not an `OAuth2Token` instance, so the second part is false too. No refresh ran. The header is only set when `this.oauth2Token instanceof OAuth2Token`, so a plain object was skipped and no header was set.

## Why does your fix solve it?

The condition was changed to: `!(this.oauth2Token instanceof OAuth2Token) || this.oauth2Token.expired`. We now refresh whenever we do **not** have a valid, non-expired `OAuth2Token` instance. So we refresh when the token is null, a plain object, or an expired `OAuth2Token`. After refresh, `oauth2Token` is a real instance, so the existing logic sets the `Authorization` header correctly.

## One realistic case / edge case your tests still don’t cover

A plain object that **has** an `expired` property (e.g. `{ accessToken: "x", expiresAt: 0, get expired() { return true; } }`) or a malformed value like `expiresAt: "not-a-number"`. The fix treats any non-`OAuth2Token` as invalid and refreshes, but the tests do not assert that such duck-typed or malformed objects are never used and that refresh always happens. A test that passes such an object and asserts refresh and the correct header would close that gap.

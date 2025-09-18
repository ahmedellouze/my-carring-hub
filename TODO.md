# TODO: Add Proactive Token Refresh with Timer

- [x] Add getTokenExpirationTime method to AuthService.ts
- [ ] Add proactive refresh timer logic in SessionManager.tsx
- [ ] Handle refresh success: reset timer for new token
- [ ] Handle refresh failure: trigger auth error
- [ ] Ensure timer cleanup on component unmount
- [ ] Test the proactive refresh behavior

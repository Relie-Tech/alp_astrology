# ALP License — Single Device & Transfer Policy

**Status:** Draft for client approval (not implemented yet)  
**Date:** 2026-07-13  
**Goal:** One email → one unlock code → one active device at a time. No custom backend.

---

## Rules (summary)

| Rule | Detail |
|------|--------|
| Email | One email ID gets one unlock code |
| Device | Unlock works on **only one device** at a time |
| Move to new phone | Old device must **accept** the transfer |
| Old phone missing | User must ask **admin for a new unlock code** |
| Backend | **Not used** — transfer is done manually on both phones |

---

## Scenario 1 — Both phones available (normal transfer)

**Example:** Ravi is paid on **Phone A**. He buys **Phone B**. Phone A is still with him.

1. On **Phone B**, he pastes the unlock code.
2. App says: this license is already active on another device — please transfer.
3. **Phone B** shows a **Request code** (example: `B7K2`).
4. On **Phone A**: open **Transfer license** → enter `B7K2` → confirm warning that paid access will leave this phone → **OK**.
5. **Phone A** becomes free and shows a **Release code** (example: `R4M8`).
6. On **Phone B**: enter Release code `R4M8` (with unlock flow).
7. Result: **only Phone B is paid**. Phone A is free.

```
Phone B: "I need the license" → Request code
    ↓
Phone A: User OK → license removed + Release code
    ↓
Phone B: Release code → paid only on B
```

---

## Scenario 2 — Phone A missing / broken / lost

Transfer is **not possible** (Release code can only be created on Phone A).

1. User tries unlock on Phone B → app guides: *Old phone not available? Contact admin for a new unlock code.*
2. User contacts admin (same email, phone lost).
3. Admin issues a **new unlock code** (old code should stop working / be superseded).
4. User pastes new code on Phone B → paid.

If old Phone A is found later, the **old** unlock code should no longer keep paid access.

---

## Scenario 3 — User cancels on old phone

1. Phone B got a Request code.
2. On Phone A, user taps **Cancel** (does not approve transfer).
3. Result: **Phone A stays paid**. Phone B does **not** unlock.

---

## Quick reference

| Situation | What happens |
|-----------|----------------|
| Phone A + Phone B both available | Manual transfer (Request → OK on A → Release → B paid) |
| Phone A missing | Admin issues **new** unlock code only |
| Cancel on Phone A | Phone B does not get license; A stays paid |

---

## Out of scope for this draft

- Custom license server / backend  
- Automatic push notification to old phone when new phone tries unlock  
- Google Drive–based license seat sync (optional later; not part of this approval)

---

## Client approval

Please confirm:

- [ ] Scenario 1 (manual transfer) — approved  
- [ ] Scenario 2 (admin re-issue when old phone lost) — approved  
- [ ] Scenario 3 (cancel keeps old phone paid) — approved  

**Approved by:** _________________  
**Date:** _________________  

After approval, implementation can start on the mobile app (Purchase / Transfer UI + unlock binding rules).

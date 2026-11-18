# ALP Astrology — Release Notes v1.0.16 (Build 18)
**Release Date:** November 2, 2026  
**Artifact:** `app-release.aab` / `ALP_Astrology_v1.0.16_build18.aab` (75.8 MB, Production Keystore Signed)  
**Target:** Google Play Console Production Track  

---

## 📱 Google Play Console Release Notes (Ready to Copy-Paste)

### Language: English (en-US)
```text
What's new in v1.0.16:
• Enhanced Purchase Screen Layout: Reordered subscription plan selection to the top for intuitive choice.
• Streamlined Payment Flow: Payment bank details and support assistance moved to the end of the page for cleaner checkout.
• Updated Subscription Options: Cleaned up Basic Version and Advanced Version display labels.
• Performance optimizations, faster database startup, and stability improvements across all devices.
```

### Language: Tamil (ta-IN)
```text
பதிப்பு 1.0.16-ல் புதியவை:
• கொள்முதல் (Purchase) பக்க வடிவமைப்பு மேம்படுத்தப்பட்டது: சந்தா தேர்வுகள் பக்கத்தின் தொடக்கத்திலேயே எளிதாக தேர்வு செய்யும்படி அமைக்கப்பட்டுள்ளது.
• கட்டண விவரங்கள் & உதவி எண்கள் பக்கத்தின் இறுதியில் வைக்கப்பட்டு கொள்முதல் எளிமையாக்கப்பட்டுள்ளது.
• அடிப்படை பதிப்பு மற்றும் அட்வான்ஸ் பதிப்பு லேபிள்கள் நேர்த்தியாக மாற்றப்பட்டுள்ளன.
• செயல்திறன் மேம்பாடுகள், அதிவேக தொடக்கம் மற்றும் பிழை திருத்தங்கள்.
```

---

## 🛠️ Detailed Technical Changelog (v1.0.16+18)

### 1. Purchase Page Architecture (`purchase_page.dart`)
- **Subscription Selector First**: Kept `_PlanSelector` prominently placed right under active license info at the top of the purchase flow.
- **Removed Instant Auto Unlock**: Completely eliminated the experimental `_InstantCheckoutCard` block.
- **Payment Details Reordered to Bottom**: Moved `_PaymentDetailsCard` and `_HelpStrip` to the very bottom of the page, beneath the Key generation, Unlock code input, and Unlock submission button.
- **Basic Version Cleanup**: Removed the `LIFETIME` badge container from the Basic Version tile.
- **Advanced Version Amount Removal**: Cleaned up brackets and amount `(Rs 7500)` from the Advanced Version title in `purchase_payment_details.dart`, displaying purely as `Advanced Version`.
- **Version Bump**: Bumped to `1.0.16+18` across `apps/mobile_app/pubspec.yaml` and root `pubspec.yaml`.


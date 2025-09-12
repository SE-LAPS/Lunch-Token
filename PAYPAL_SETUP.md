# PayPal Payment Gateway Setup & Testing

This guide helps you set up and test the PayPal payment integration with **real PayPal sandbox accounts and test cards**.

## 🚀 Quick Start for Testing

### **Test Account (Already Configured):**
- **Email:** `sb-buyer@business.example.com`
- **Password:** `test1234`

### **How to Test Payments:**

1. **Click "Buy Token" → Select token quantity → "Pay with PayPal"**
2. **For Web:** Click "Open PayPal" → Complete payment → Click "Check Payment"
3. **For Mobile:** PayPal app/browser opens → Complete payment → Return to app → Click "Check Payment"

---

## 🔧 PayPal Developer Setup

### 1. Create PayPal Developer Account

1. Go to [PayPal Developer](https://developer.paypal.com/)
2. Sign in with your PayPal account (`isuruudantha2000@gmail.com`)
3. Navigate to **"My Apps & Credentials"**

### 2. Create Sandbox Application

1. Click **"Create App"**
2. **App Name:** `Lunch Token App`
3. **Merchant:** Select your business account
4. **Environment:** **Sandbox**
5. **Features:** Check ✅ **Payments**
6. Click **"Create App"**

### 3. Get Your Credentials

Copy these from your app dashboard:
- **Client ID** (replace in `paypal_service.dart`)
- **Client Secret** (replace in `paypal_service.dart`)

### 4. Update Code Configuration

In `lib/services/paypal_service.dart`:

```dart
static const String _clientId = 'YOUR_ACTUAL_CLIENT_ID_HERE';
static const String _clientSecret = 'YOUR_ACTUAL_CLIENT_SECRET_HERE';
```

---

## 💳 PayPal Test Accounts & Cards

### **Pre-configured Test Accounts:**

#### **Buyer Account (Customer):**
- **Email:** `sb-buyer@business.example.com`
- **Password:** `test1234`
- **Type:** Personal Account
- **Balance:** $9,999.00 USD

#### **Merchant Account (Your Business):**
- **Email:** `isuruudantha2000@gmail.com` 
- **Type:** Business Account

### **Test Credit Cards (Use in PayPal Checkout):**

#### **Visa:**
- **Number:** `4032035567749007`
- **Expiry:** `12/2028`
- **CVV:** `123`

#### **Mastercard:**
- **Number:** `5457631301081580`
- **Expiry:** `12/2028`  
- **CVV:** `123`

#### **American Express:**
- **Number:** `371449635370051`
- **Expiry:** `12/2028`
- **CVV:** `1234`

---

## 🧪 Testing Payment Flow

### **Scenario 1: Web Browser Testing**

1. **Open app in Chrome:** `flutter run -d chrome`
2. **Sign in/Register** in the app
3. **Click "Buy Token"** on home screen
4. **Select token quantity** (1-5 tokens)
5. **Click "Pay with PayPal"**
6. **Click "Open PayPal"** (opens PayPal in new tab)
7. **Login with test account:**
   - Email: `sb-buyer@business.example.com`
   - Password: `test1234`
8. **Complete payment** in PayPal tab
9. **Return to app tab**
10. **Click "Check Payment"** (app captures payment and adds tokens)

### **Scenario 2: Mobile Testing**

1. **Run on mobile device:** `flutter run -d [device]`
2. **Follow steps 1-5** from web testing
3. **PayPal app/browser opens externally**
4. **Complete payment in PayPal**
5. **Return to your app**
6. **Click "Check Payment"**

### **Scenario 3: Guest Checkout (No PayPal Account)**

1. **Follow steps 1-6** from web testing
2. **Click "Pay with Debit or Credit Card"** (in PayPal)
3. **Enter test card details:**
   - Card: `4032035567749007`
   - Expiry: `12/28`
   - CVV: `123`
   - Name: `Test User`
4. **Complete payment**
5. **Return to app and click "Check Payment"**

---

## 🔍 Debugging & Logs

### **Check Flutter Console for:**

```
PayPal Token Response: 200
PayPal Order Creation Response: 201
PayPal Order Creation Body: {"id":"ORDER_123..."}
PayPal Capture Response: 201
PayPal Capture Body: {"status":"COMPLETED"...}
```

### **Common Issues:**

#### **401 Unauthorized:**
- ❌ **Problem:** Wrong Client ID/Secret
- ✅ **Solution:** Update credentials in `paypal_service.dart`

#### **Payment Not Completing:**
- ❌ **Problem:** Payment not approved in PayPal
- ✅ **Solution:** Complete full PayPal flow before clicking "Check Payment"

#### **Index Error (Firebase):**
- ❌ **Problem:** Missing Firestore index
- ✅ **Solution:** Click the index creation link in console

---

## 🛡️ Security & Production

### **Sandbox vs Production:**

| Environment | Base URL | Purpose |
|-------------|----------|---------|
| **Sandbox** | `https://api.sandbox.paypal.com` | Development/Testing |
| **Production** | `https://api.paypal.com` | Live Payments |

### **For Production Deployment:**

1. **Create Production App** in PayPal Developer
2. **Update URLs** in `paypal_service.dart`:
   ```dart
   static const String _sandboxUrl = 'https://api.paypal.com'; // Production
   ```
3. **Update Return URLs** to your actual domain:
   ```dart
   static const String _returnUrl = 'https://yourdomain.com/success';
   static const String _cancelUrl = 'https://yourdomain.com/cancel';
   ```
4. **Use Production Credentials**

---

## 📱 Platform-Specific Notes

### **Web Platform:**
- ✅ Uses `url_launcher` to open PayPal in new tab
- ✅ User manually confirms payment completion
- ✅ Works with all browsers

### **Mobile Platform:**
- ✅ Redirects to PayPal app if installed
- ✅ Falls back to mobile browser
- ✅ User returns to app to confirm completion

### **Future Enhancements:**
- 🔄 **Webhook Integration:** Automatic payment confirmation
- 📱 **PayPal Mobile SDK:** Native in-app experience
- 🔐 **Return URL Handling:** Automatic redirect capture

---

## ✅ Success Indicators

**Payment Successful When:**
- ✅ Token balance increases in app
- ✅ Success message shows payment ID
- ✅ Transaction appears in PayPal Sandbox
- ✅ Console shows "COMPLETED" status

**Test Complete When:**
- ✅ Real PayPal sandbox account used
- ✅ Actual payment flow completed
- ✅ Tokens added to user account
- ✅ Payment captured via API

---

## 🎯 Next Steps

1. **Test with different payment methods** (card, PayPal balance)
2. **Try payment cancellation** flow
3. **Test with different token quantities**
4. **Verify Firebase token storage**
5. **Test on multiple devices/browsers**

Your PayPal integration is now configured for **real sandbox testing** with actual PayPal accounts and test cards! 🚀 
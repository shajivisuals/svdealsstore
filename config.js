/* ===== STORE SETTINGS: edit only this file ===== */
const CONFIG={
  // Orders database (Supabase, free). Settings > API in your Supabase project.
  SUPABASE_URL:"https://kxalscheloonubzhmihg.supabase.co",        // example: https://abcdxyz.supabase.co
  SUPABASE_ANON_KEY:"eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Imt4YWxzY2hlbG9vbnViemhtaWhnIiwicm9sZSI6ImFub24iLCJpYXQiOjE3OTc1NDA2MTgsImV4cCI6MjExMzExNjYxOH0.rfL8bnk-CfsBH4MNmrr7qmlag3uldMCjhHf1GVOGhpk",   // the "anon public" key (safe to put here)

  // PayPal Client ID (developer.paypal.com > Apps & Credentials > Live). Leave empty to hide PayPal.
  PAYPAL_CLIENT_ID:"",

  // Payoneer: customer places the order, then you send a Payoneer payment request to their email.
  PAYONEER_ENABLED:true,
  PAYONEER_MESSAGE:"We will email you a secure Payoneer payment request within 24 hours. Your order ships after payment is received.",

  // Countries you deliver to. Checkout shows only these (country list and phone codes).
  // Use exact names, for example: ["United States"] or ["United States","Canada","United Kingdom","Australia"]
  SHIP_TO:["United States","Canada","United Kingdom","Australia"],

  FREE_SHIP_OVER:35,      // free shipping at or above this subtotal
  SHIPPING_FLAT:4.99,     // otherwise this flat rate
  CURRENCY:"USD"
};
